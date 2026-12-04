# Completions for docker (the Docker CLI, with compose and buildx), in the completion language.
#
# Containers, images, networks, volumes, contexts and compose services come from
# `docker ... --format '{{json .}}'`, run against the line's `--context` / `--host`. Each command
# is declared once, under its management command (`docker container run`); the shorthands
# (`docker run`, `docker ps`, `docker rmi`, ...) expand to it with `@expand docker-shorthands`.
# `docker-containers`, `docker-images`, `docker-volumes` and `docker-networks` are user-facing
# commands that return the daemon's state as tables.
#
# Load with `use docker-completions.nu *`.

# --- Sources --------------------------------------------------------------------------------------

# Run docker quietly against the line's context or host and parse its `{{json .}}` lines: no
# rows when docker is missing, the daemon is down or the command fails.
def docker-json [args: list<string>, context?: string, host?: string]: nothing -> list<record> {
    let globals = (
        (if $context != null { [--context $context] } else { [] })
        | append (if $host != null { [--host $host] } else { [] })
    )
    let out = try { ^docker ...$globals ...$args --format '{{json .}}' | complete } catch { return [] }
    if $out.exit_code != 0 { return [] }
    $out.stdout | lines | where $it != '' | each {|line| try { $line | from json } catch { null } } | compact
}

# The containers, running or not, one row each: `id`, `name`, `image`, `state` (running, exited,
# ...) and the human `status` ("Up 2 hours").
@refresh 2sec
@example "Names of the containers that are running" { docker-containers | where state == running | get name }
@example "Containers started from an image" { docker-containers | where image =~ nginx }
export def docker-containers []: nothing -> table<id: string, name: string, image: string, state: string, status: string> {
    docker-json [ps --all] | each {|c| {id: $c.ID, name: $c.Names, image: $c.Image, state: $c.State, status: $c.Status} }
}

# The images, one row each: `id`, `repository`, `tag` and `size`.
@refresh 30sec
@example "The images over a gigabyte" { docker-images | where size > 1gb | get repository }
@example "Every tag of one repository" { docker-images | where repository == alpine | get tag }
export def docker-images []: nothing -> table<id: string, repository: string, tag: string, size: filesize> {
    docker-json [images] | each {|i|
        {id: $i.ID, repository: $i.Repository, tag: $i.Tag, size: (try { $i.Size | into filesize } catch { 0b })}
    }
}

# The volumes, one row each: `name` and `driver`.
@refresh 30sec
@example "Names of the local volumes" { docker-volumes | where driver == local | get name }
export def docker-volumes []: nothing -> table<name: string, driver: string> {
    docker-json [volume ls] | each {|v| {name: $v.Name, driver: $v.Driver} }
}

# The networks, one row each: `id`, `name` and `driver`.
@refresh 30sec
@example "Names of the bridge networks" { docker-networks | where driver == bridge | get name }
export def docker-networks []: nothing -> table<id: string, name: string, driver: string> {
    docker-json [network ls] | each {|n| {id: $n.ID, name: $n.Name, driver: $n.Driver} }
}

# Containers by name, with their `state` (running, exited, created, paused, ...), described by
# image and status. `@docker-container-list.name(state: running)` offers the running ones.
@refresh 2sec
def docker-container-list [--context: string, --host: string]: nothing -> table<name: string, state: string, description: string> {
    docker-json [ps --all] $context $host
    | each {|c| {name: $c.Names, state: $c.State, description: $"($c.Image) · ($c.Status)"} }
}

# Local images: `image` as repository:tag (the id when untagged), and the `repository` and `tag`
# parts for `docker-image-ref`, described by size and age.
@refresh 30sec
def docker-image-list [--context: string, --host: string]: nothing -> table<image: string, repository: string, tag: string, description: string> {
    docker-json [images] $context $host
    | each {|i|
        let image = if $i.Repository == '<none>' { $i.ID } else if $i.Tag == '<none>' { $i.Repository } else { $"($i.Repository):($i.Tag)" }
        {image: $image, repository: $i.Repository, tag: $i.Tag, description: $"($i.Size), ($i.CreatedSince)"}
    }
    | where repository != '<none>' or image != ''
}

# Networks by name, described by driver and scope.
@refresh 30sec
def docker-network-list [--context: string, --host: string]: nothing -> table<name: string, description: string> {
    docker-json [network ls] $context $host | each {|n| {name: $n.Name, description: $"($n.Driver), ($n.Scope)"} }
}

# Volumes by name, described by driver.
@refresh 30sec
def docker-volume-list [--context: string, --host: string]: nothing -> table<name: string, description: string> {
    docker-json [volume ls] $context $host | each {|v| {name: $v.Name, description: $v.Driver} }
}

# Contexts by name, described by endpoint (the current one is marked).
@refresh --watch [~/.docker/config.json ~/.docker/contexts]
def docker-context-list []: nothing -> table<name: string, description: string> {
    docker-json [context ls] | each {|c|
        {name: $c.Name, description: (if $c.Current { $"current, ($c.DockerEndpoint)" } else { $c.DockerEndpoint })}
    }
}

# The services of the compose project in the current directory (or the line's `--file`s).
@refresh --watch [compose.yaml compose.yml docker-compose.yaml docker-compose.yml]
def docker-compose-services [--file: string]: nothing -> table<service: string> {
    let files = if $file != null { [--file $file] } else { [] }
    let out = try { ^docker compose ...$files config --services | complete } catch { return [] }
    if $out.exit_code != 0 { return [] }
    $out.stdout | lines | where $it != '' | wrap service
}

# The top-level shorthands and what they stand for: `docker run` is `docker container run`.
const DOCKER_SHORTHANDS = [[name expansion description];
    [run "container run" "Create and run a new container from an image"]
    [exec "container exec" "Execute a command in a running container"]
    [ps "container ls" "List containers"]
    [create "container create" "Create a new container"]
    [logs "container logs" "Fetch the logs of a container"]
    [start "container start" "Start one or more stopped containers"]
    [stop "container stop" "Stop one or more running containers"]
    [restart "container restart" "Restart one or more containers"]
    [rm "container rm" "Remove one or more containers"]
    [kill "container kill" "Kill one or more running containers"]
    [attach "container attach" "Attach to a running container"]
    [top "container top" "Display the running processes of a container"]
    [stats "container stats" "Display a live stream of container resource usage"]
    [cp "container cp" "Copy files between a container and the local filesystem"]
    [pause "container pause" "Pause all processes within one or more containers"]
    [unpause "container unpause" "Unpause all processes within one or more containers"]
    [port "container port" "List port mappings of a container"]
    [rename "container rename" "Rename a container"]
    [diff "container diff" "Inspect changes to files on a container's filesystem"]
    [export "container export" "Export a container's filesystem as a tar archive"]
    [commit "container commit" "Create a new image from a container's changes"]
    [update "container update" "Update the configuration of one or more containers"]
    [wait "container wait" "Block until containers stop, then print their exit codes"]
    [build "image build" "Build an image from a Dockerfile"]
    [images "image ls" "List images"]
    [rmi "image rm" "Remove one or more images"]
    [pull "image pull" "Download an image from a registry"]
    [push "image push" "Upload an image to a registry"]
    [tag "image tag" "Create a tag that refers to a source image"]
    [save "image save" "Save images to a tar archive"]
    [load "image load" "Load an image from a tar archive or stdin"]
    [history "image history" "Show the history of an image"]
    [events "system events" "Get real-time events from the server"]
    [info "system info" "Display system-wide information"]
]

# For `@expand`: what each shorthand stands for.
@refresh once
def docker-shorthands []: nothing -> table<name: string, expansion: string, description: string> {
    $DOCKER_SHORTHANDS
}

const DOCKER_PROTOCOLS = [[value description]; [tcp "TCP (default)"] [udp "UDP"] [sctp "SCTP"]]

const DOCKER_RESTART_POLICIES = [[value description];
    [no "Never restart (default)"]
    [always "Always restart; also when the daemon starts"]
    [on-failure "Restart when the container exits non-zero (on-failure:N retries N times)"]
    [unless-stopped "Like always, unless it was stopped by hand"]
]

const DOCKER_CAPABILITIES = [
    ALL AUDIT_CONTROL AUDIT_READ AUDIT_WRITE BLOCK_SUSPEND BPF CHECKPOINT_RESTORE CHOWN DAC_OVERRIDE
    DAC_READ_SEARCH FOWNER FSETID IPC_LOCK IPC_OWNER KILL LEASE LINUX_IMMUTABLE MAC_ADMIN MAC_OVERRIDE
    MKNOD NET_ADMIN NET_BIND_SERVICE NET_BROADCAST NET_RAW PERFMON SETFCAP SETGID SETPCAP SETUID
    SYSLOG SYS_ADMIN SYS_BOOT SYS_CHROOT SYS_MODULE SYS_NICE SYS_PACCT SYS_PTRACE SYS_RAWIO
    SYS_RESOURCE SYS_TIME SYS_TTY_CONFIG WAKE_ALARM
]

const DOCKER_FORMATS = [[value description];
    [json "One JSON object per line"]
    [table "A table with column headers (default)"]
    ["{{json .}}" "Go template: the whole object as JSON"]
]

const DOCKER_LOG_DRIVERS = [json-file local journald syslog gelf fluentd awslogs splunk etwlogs gcplogs none]

# A published port: `[ip:][host:]container[/protocol]`, such as `8080:80` or `127.0.0.1:5432:5432/tcp`.
type docker-port = [(address: string@none ":")* port: string@none ("/" protocol: string@$DOCKER_PROTOCOLS)?]

# An image reference: `repository[:tag]`; the tags offered are those of the repository typed.
type docker-image-ref = [repository: string@docker-image-list.repository (":" tag: string@docker-image-list.tag)?]

# `NAME=value` for --env: a variable of this shell, then its value.
type docker-env = [name: string@env ("=" text)?]

# `key=value` for --label, --build-arg, --opt and the like.
type docker-key-value = [key: string@none ("=" text)?]

# A volume or a host path, then where it is mounted, then options: `data:/var/lib/db:ro`.
type docker-volume = [(volume: string@docker-volume-list.name | host: path) ":" target: string@none (":" options: list<string@[ro rw z Z nocopy]>)?]

# `--mount type=bind,source=./src,target=/app,readonly`.
type docker-mount = list<record<type: string@[bind volume tmpfs npipe cluster image], source: path, src: path, target: string@none, destination: string@none, dst: string@none, readonly: bool, ro: bool, volume-opt: string@none, bind-propagation: string@[rprivate private rshared shared rslave slave], tmpfs-size: string@none, tmpfs-mode: string@none>>

# A restart policy, with `on-failure:N` retries.
type docker-restart = [policy: string@$DOCKER_RESTART_POLICIES (":" retries: int@none)?]

# `CONTAINER:PATH` inside a container, or a local path, for `docker cp`.
type docker-cp-path = [container: string@docker-container-list.name ":" (text)?] | path

# --- docker ---------------------------------------------------------------------------------------

# Print the version or help instead of running a command.
@expand docker-shorthands
export extern docker [
    (
        --version(-v)  # Print version information and quit
        | --help  # Print usage
    )
]

# A self-sufficient runtime for containers. The short options are declared on their own, so that
# Nushell passes them on as written (`docker run -l k=v` keeps its label); the providers follow
# `--context` and `--host` (not `-c` and `-H`, which subcommands use for other things).
@expand docker-shorthands
@at-most-one [--context -c --host -H]
export extern docker [
    command?: string@docker-shorthands.name  # Command, or a shorthand such as run, ps or rmi
    --config: directory  # Location of client config files
    --context: string@docker-context-list.name  # Name of the context to use to connect to the daemon
    -c: string@docker-context-list.name  # Name of the context to use (short for --context)
    --debug  # Enable debug mode
    -D  # Enable debug mode (short for --debug)
    --host: string@none  # Daemon socket to connect to, like unix:///var/run/docker.sock or tcp://host:2376
    -H: string@none  # Daemon socket to connect to (short for --host)
    --log-level: string@[debug info warn error fatal]  # Set the logging level
    -l: string@[debug info warn error fatal]  # Set the logging level (short for --log-level)
    --tls  # Use TLS; implied by --tlsverify
    --tlscacert: path  # Trust certs signed only by this CA
    --tlscert: path  # Path to TLS certificate file
    --tlskey: path  # Path to TLS key file
    --tlsverify  # Use TLS and verify the remote
]

# --- Containers -----------------------------------------------------------------------------------

# Manage containers
export extern "docker container" []

# Create and run a new container from an image
@at-most-one [--detach --attach]
@at-most-one [--rm --restart]
export extern "docker container run" [
    image: docker-image-ref  # The image to create the container from
    ...command: string@command  # The command to run inside the container, and its arguments
    --detach(-d)  # Run container in background and print container ID
    --detach-keys: string@none  # Override the key sequence for detaching a container
    --sig-proxy  # Proxy received signals to the process
    --add-host*: [host: string@none ":" ip: string@none]  # Add a custom host-to-IP mapping (host:ip)
    --annotation*: string@none  # Add an annotation to the container (passed through to the OCI runtime)
    --attach(-a)*: string@[STDIN STDOUT STDERR]  # Attach to STDIN, STDOUT or STDERR
    --blkio-weight: string@none  # Block IO (relative weight), between 10 and 1000, or 0 to disable
    --blkio-weight-device: string@none  # Block IO weight (relative device weight)
    --cap-add*: list<string@$DOCKER_CAPABILITIES>  # Add Linux capabilities
    --cap-drop*: list<string@$DOCKER_CAPABILITIES>  # Drop Linux capabilities
    --cgroup-parent: string@none  # Optional parent cgroup for the container
    --cgroupns: string@[host private]  # Cgroup namespace to use
    --cidfile: path  # Write the container ID to the file
    --cpu-period: string@none  # Limit CPU CFS (Completely Fair Scheduler) period
    --cpu-quota: string@none  # Limit CPU CFS (Completely Fair Scheduler) quota
    --cpu-rt-period: string@none  # Limit CPU real-time period in microseconds
    --cpu-rt-runtime: string@none  # Limit CPU real-time runtime in microseconds
    --cpu-shares(-c): string@none  # CPU shares (relative weight)
    --cpus: string@none  # Number of CPUs
    --cpuset-cpus: string@none  # CPUs in which to allow execution (0-3, 0,1)
    --cpuset-mems: string@none  # MEMs in which to allow execution (0-3, 0,1)
    --device*: path  # Add a host device to the container
    --device-cgroup-rule: string@none  # Add a rule to the cgroup allowed devices list
    --device-read-bps: string@none  # Limit read rate (bytes per second) from a device
    --device-read-iops: string@none  # Limit read rate (IO per second) from a device
    --device-write-bps: string@none  # Limit write rate (bytes per second) to a device
    --device-write-iops: string@none  # Limit write rate (IO per second) to a device
    --disable-content-trust  # Skip image verification
    --dns*: string@none  # Set custom DNS servers
    --dns-option*: string@none  # Set DNS options
    --dns-search*: string@none  # Set custom DNS search domains
    --domainname: string@none  # Container NIS domain name
    --entrypoint: string@none  # Overwrite the default ENTRYPOINT of the image
    --env(-e)*: docker-env  # Set environment variables
    --env-file*: path  # Read in a file of environment variables
    --expose*: string@none  # Expose a port or a range of ports
    --gpus: string@none  # GPU devices to add to the container ('all' to pass all GPUs)
    --group-add*: string@groups  # Add additional groups to join
    --health-cmd: string@none  # Command to run to check health
    --health-interval: string@none  # Time between running the check (ms|s|m|h)
    --health-retries: string@none  # Consecutive failures needed to report unhealthy
    --health-start-interval: string@none  # Time between running the check during the start period (ms|s|m|h)
    --health-start-period: string@none  # Start period for the container to initialize before starting health-retries countdown
    --health-timeout: string@none  # Maximum time to allow one check to run (ms|s|m|h)
    --hostname(-h): string@none  # Container host name
    --init  # Run an init inside the container that forwards signals and reaps processes
    --interactive(-i)  # Keep STDIN open even if not attached
    --ip: string@none  # IPv4 address (e.g., 172.30.100.104)
    --ip6: string@none  # IPv6 address (e.g., 2001:db8::33)
    --ipc: string@none  # IPC mode to use
    --isolation: string@none  # Container isolation technology
    --kernel-memory: string@none  # Kernel memory limit (deprecated, ignored by current kernels)
    --label(-l)*: docker-key-value  # Set meta data on a container
    --label-file*: path  # Read in a line delimited file of labels
    --link*: [container: string@docker-container-list.name (":" alias: string@none)?]  # Add link to another container
    --link-local-ip: string@none  # Container IPv4/IPv6 link-local addresses
    --log-driver: string@$DOCKER_LOG_DRIVERS  # Logging driver for the container
    --log-opt*: string@none  # Log driver options
    --mac-address: string@none  # Container MAC address (e.g., 92:d0:c6:0a:29:33)
    --memory(-m): string@none  # Memory limit
    --memory-reservation: string@none  # Memory soft limit
    --memory-swap: string@none  # Swap limit equal to memory plus swap: '-1' to enable unlimited swap
    --memory-swappiness: string@none  # Tune container memory swappiness (0 to 100)
    --mount*: docker-mount  # Attach a filesystem mount to the container
    --name: string@none  # Assign a name to the container
    --network: string@docker-network-list.name  # Connect a container to a network
    --network-alias*: string@none  # Add network-scoped alias for the container
    --no-healthcheck  # Disable any container-specified HEALTHCHECK
    --oom-kill-disable  # Disable OOM Killer
    --oom-score-adj: string@none  # Tune host's OOM preferences (-1000 to 1000)
    --pid: string@none  # PID namespace to use
    --pids-limit: string@none  # Tune container pids limit (set -1 for unlimited)
    --platform: string@none  # Set platform if server is multi-platform capable
    --privileged  # Give extended privileges to this container
    --publish(-p)*: docker-port  # Publish a container's port(s) to the host ([ip:]host:container[/proto])
    --publish-all(-P)  # Publish all exposed ports to random ports
    --pull: string@[always missing never]  # Pull image before running
    --quiet(-q)  # Suppress the pull output
    --read-only  # Mount the container's root filesystem as read only
    --restart: docker-restart  # Restart policy to apply when a container exits
    --rm  # Automatically remove the container and its associated anonymous volumes when it exits
    --runtime: string@none  # Runtime to use for this container
    --security-opt*: string@none  # Security Options
    --shm-size: string@none  # Size of /dev/shm
    --stop-signal: string@signals  # Signal to stop the container
    --stop-timeout: string@none  # Timeout (in seconds) to stop a container
    --storage-opt*: string@none  # Storage driver options for the container
    --sysctl*: string@none  # Sysctl options
    --tmpfs*: string@none  # Mount a tmpfs directory
    --tty(-t)  # Allocate a pseudo-TTY
    --ulimit*: string@none  # Ulimit options
    --user(-u): string@users  # Username or UID (format: <name|uid>[:<group|gid>])
    --userns: string@none  # User namespace to use
    --uts: string@none  # UTS namespace to use
    --volume(-v)*: docker-volume  # Bind mount a volume
    --volume-driver: string@none  # Optional volume driver for the container
    --volumes-from*: string@docker-container-list.name  # Mount volumes from the specified container(s)
    --workdir(-w): string@none  # Working directory inside the container
    --help  # Print usage
]

# Create a new container
@at-most-one [--rm --restart]
export extern "docker container create" [
    image: docker-image-ref  # The image to create the container from
    ...command: string@command  # The command to run inside the container, and its arguments
    --add-host*: [host: string@none ":" ip: string@none]  # Add a custom host-to-IP mapping (host:ip)
    --annotation*: string@none  # Add an annotation to the container (passed through to the OCI runtime)
    --attach(-a)*: string@[STDIN STDOUT STDERR]  # Attach to STDIN, STDOUT or STDERR
    --blkio-weight: string@none  # Block IO (relative weight), between 10 and 1000, or 0 to disable
    --blkio-weight-device: string@none  # Block IO weight (relative device weight)
    --cap-add*: list<string@$DOCKER_CAPABILITIES>  # Add Linux capabilities
    --cap-drop*: list<string@$DOCKER_CAPABILITIES>  # Drop Linux capabilities
    --cgroup-parent: string@none  # Optional parent cgroup for the container
    --cgroupns: string@[host private]  # Cgroup namespace to use
    --cidfile: path  # Write the container ID to the file
    --cpu-period: string@none  # Limit CPU CFS (Completely Fair Scheduler) period
    --cpu-quota: string@none  # Limit CPU CFS (Completely Fair Scheduler) quota
    --cpu-rt-period: string@none  # Limit CPU real-time period in microseconds
    --cpu-rt-runtime: string@none  # Limit CPU real-time runtime in microseconds
    --cpu-shares(-c): string@none  # CPU shares (relative weight)
    --cpus: string@none  # Number of CPUs
    --cpuset-cpus: string@none  # CPUs in which to allow execution (0-3, 0,1)
    --cpuset-mems: string@none  # MEMs in which to allow execution (0-3, 0,1)
    --device*: path  # Add a host device to the container
    --device-cgroup-rule: string@none  # Add a rule to the cgroup allowed devices list
    --device-read-bps: string@none  # Limit read rate (bytes per second) from a device
    --device-read-iops: string@none  # Limit read rate (IO per second) from a device
    --device-write-bps: string@none  # Limit write rate (bytes per second) to a device
    --device-write-iops: string@none  # Limit write rate (IO per second) to a device
    --disable-content-trust  # Skip image verification
    --dns*: string@none  # Set custom DNS servers
    --dns-option*: string@none  # Set DNS options
    --dns-search*: string@none  # Set custom DNS search domains
    --domainname: string@none  # Container NIS domain name
    --entrypoint: string@none  # Overwrite the default ENTRYPOINT of the image
    --env(-e)*: docker-env  # Set environment variables
    --env-file*: path  # Read in a file of environment variables
    --expose*: string@none  # Expose a port or a range of ports
    --gpus: string@none  # GPU devices to add to the container ('all' to pass all GPUs)
    --group-add*: string@groups  # Add additional groups to join
    --health-cmd: string@none  # Command to run to check health
    --health-interval: string@none  # Time between running the check (ms|s|m|h)
    --health-retries: string@none  # Consecutive failures needed to report unhealthy
    --health-start-interval: string@none  # Time between running the check during the start period (ms|s|m|h)
    --health-start-period: string@none  # Start period for the container to initialize before starting health-retries countdown
    --health-timeout: string@none  # Maximum time to allow one check to run (ms|s|m|h)
    --hostname(-h): string@none  # Container host name
    --init  # Run an init inside the container that forwards signals and reaps processes
    --interactive(-i)  # Keep STDIN open even if not attached
    --ip: string@none  # IPv4 address (e.g., 172.30.100.104)
    --ip6: string@none  # IPv6 address (e.g., 2001:db8::33)
    --ipc: string@none  # IPC mode to use
    --isolation: string@none  # Container isolation technology
    --kernel-memory: string@none  # Kernel memory limit (deprecated, ignored by current kernels)
    --label(-l)*: docker-key-value  # Set meta data on a container
    --label-file*: path  # Read in a line delimited file of labels
    --link*: [container: string@docker-container-list.name (":" alias: string@none)?]  # Add link to another container
    --link-local-ip: string@none  # Container IPv4/IPv6 link-local addresses
    --log-driver: string@$DOCKER_LOG_DRIVERS  # Logging driver for the container
    --log-opt*: string@none  # Log driver options
    --mac-address: string@none  # Container MAC address (e.g., 92:d0:c6:0a:29:33)
    --memory(-m): string@none  # Memory limit
    --memory-reservation: string@none  # Memory soft limit
    --memory-swap: string@none  # Swap limit equal to memory plus swap: '-1' to enable unlimited swap
    --memory-swappiness: string@none  # Tune container memory swappiness (0 to 100)
    --mount*: docker-mount  # Attach a filesystem mount to the container
    --name: string@none  # Assign a name to the container
    --network: string@docker-network-list.name  # Connect a container to a network
    --network-alias*: string@none  # Add network-scoped alias for the container
    --no-healthcheck  # Disable any container-specified HEALTHCHECK
    --oom-kill-disable  # Disable OOM Killer
    --oom-score-adj: string@none  # Tune host's OOM preferences (-1000 to 1000)
    --pid: string@none  # PID namespace to use
    --pids-limit: string@none  # Tune container pids limit (set -1 for unlimited)
    --platform: string@none  # Set platform if server is multi-platform capable
    --privileged  # Give extended privileges to this container
    --publish(-p)*: docker-port  # Publish a container's port(s) to the host ([ip:]host:container[/proto])
    --publish-all(-P)  # Publish all exposed ports to random ports
    --pull: string@[always missing never]  # Pull image before running
    --quiet(-q)  # Suppress the pull output
    --read-only  # Mount the container's root filesystem as read only
    --restart: docker-restart  # Restart policy to apply when a container exits
    --rm  # Automatically remove the container and its associated anonymous volumes when it exits
    --runtime: string@none  # Runtime to use for this container
    --security-opt*: string@none  # Security Options
    --shm-size: string@none  # Size of /dev/shm
    --stop-signal: string@signals  # Signal to stop the container
    --stop-timeout: string@none  # Timeout (in seconds) to stop a container
    --storage-opt*: string@none  # Storage driver options for the container
    --sysctl*: string@none  # Sysctl options
    --tmpfs*: string@none  # Mount a tmpfs directory
    --tty(-t)  # Allocate a pseudo-TTY
    --ulimit*: string@none  # Ulimit options
    --user(-u): string@users  # Username or UID (format: <name|uid>[:<group|gid>])
    --userns: string@none  # User namespace to use
    --uts: string@none  # UTS namespace to use
    --volume(-v)*: docker-volume  # Bind mount a volume
    --volume-driver: string@none  # Optional volume driver for the container
    --volumes-from*: string@docker-container-list.name  # Mount volumes from the specified container(s)
    --workdir(-w): string@none  # Working directory inside the container
    --help  # Print usage
]

# Execute a command in a running container
export extern "docker container exec" [
    container: string@docker-container-list.name(state: running)  # The running container
    ...command: string@command  # The command to run, and its arguments
    --detach(-d)  # Detached mode: run command in the background
    --detach-keys: string@none  # Override the key sequence for detaching a container
    --env(-e)*: docker-env  # Set environment variables
    --env-file*: path  # Read in a file of environment variables
    --interactive(-i)  # Keep STDIN open even if not attached
    --privileged  # Give extended privileges to the command
    --tty(-t)  # Allocate a pseudo-TTY
    --user(-u): string@users  # Username or UID (format: "<name|uid>[:<group|gid>]")
    --workdir(-w): string@none  # Working directory inside the container
    --help  # Print usage
]

# List containers
@at-most-one [--quiet --format]
@alias [list ps]
export extern "docker container ls" [
    --all(-a)  # Show all containers (default shows just running)
    --filter(-f)*: string@none  # Filter output based on conditions provided
    --format: string@$DOCKER_FORMATS  # Format output using a custom template ('table', 'table TEMPLATE', 'json', 'TEMPLATE')
    (
        --last(-n): string@none  # Show n last created containers (includes all states)
        | --latest(-l)  # Show the latest created container (includes all states)
    )*
    --no-trunc  # Don't truncate output
    --quiet(-q)  # Only display container IDs
    --size(-s)  # Display total file sizes
    --help  # Print usage
]

# Fetch the logs of a container
export extern "docker container logs" [
    container: string@docker-container-list.name  # The container
    --details  # Show extra details provided to logs
    --follow(-f)  # Follow log output
    --since: string@none  # Show logs since timestamp (e.g. "2013-01-02T13:23:37Z") or relative (e.g. "42m")
    --tail(-n): string@none  # Number of lines to show from the end of the logs
    --timestamps(-t)  # Show timestamps
    --until: string@none  # Show logs before a timestamp or relative time
    --help  # Print usage
]

# Stop one or more running containers
export extern "docker container stop" [
    ...containers: string@docker-container-list.name(state: running)  # The containers to stop
    --signal(-s): string@signals  # Signal to send to the container
    --timeout(-t): string@none  # Seconds to wait before killing the container
    --time: string@none  # Deprecated alias of --timeout
    --help  # Print usage
]

# Restart one or more containers
export extern "docker container restart" [
    ...containers: string@docker-container-list.name  # The containers to restart
    --signal(-s): string@signals  # Signal to send to the container
    --timeout(-t): string@none  # Seconds to wait before killing the container
    --time: string@none  # Deprecated alias of --timeout
    --help  # Print usage
]

# Start one or more stopped containers
export extern "docker container start" [
    ...containers: string@docker-container-list.name(state: exited)  # The containers to start
    --attach(-a)  # Attach STDOUT/STDERR and forward signals
    --checkpoint: string@none  # Restore from this checkpoint
    --checkpoint-dir: directory  # Use a custom checkpoint storage directory
    --detach-keys: string@none  # Override the key sequence for detaching a container
    --interactive(-i)  # Attach container's STDIN
    --help  # Print usage
]

# Remove one or more containers
export extern "docker container rm" [
    ...containers: string@docker-container-list.name  # The containers to remove
    --force(-f)  # Force the removal of a running container (uses SIGKILL)
    --link(-l)  # Remove the specified link
    --volumes(-v)  # Remove anonymous volumes associated with the container
    --help  # Print usage
]

# Kill one or more running containers
export extern "docker container kill" [
    ...containers: string@docker-container-list.name(state: running)  # The containers to kill
    --signal(-s): string@signals  # Signal to send to the container
    --help  # Print usage
]

# Attach local standard input, output and error to a running container
export extern "docker container attach" [
    container: string@docker-container-list.name(state: running)  # The running container
    --detach-keys: string@none  # Override the key sequence for detaching a container
    --no-stdin  # Do not attach STDIN
    --sig-proxy  # Proxy all received signals to the process
    --help  # Print usage
]

# Display the running processes of a container
export extern "docker container top" [
    container: string@docker-container-list.name(state: running)  # The running container
    ...ps_options: string@none  # Options passed to ps
    --help  # Print usage
]

# Display a live stream of container resource usage
export extern "docker container stats" [
    ...containers: string@docker-container-list.name(state: running)  # The containers to watch (default: all running)
    --all(-a)  # Show all containers (default shows just running)
    --format: string@$DOCKER_FORMATS  # Format output using a custom template
    --no-stream  # Disable streaming stats and only pull the first result
    --no-trunc  # Do not truncate output
    --help  # Print usage
]

# Copy files between a container and the local filesystem
export extern "docker container cp" [
    source: docker-cp-path  # CONTAINER:SRC_PATH, or a local path (- for stdin)
    dest: docker-cp-path  # CONTAINER:DEST_PATH, or a local path (- for stdout)
    --archive(-a)  # Archive mode (copy all uid/gid information)
    --follow-link(-L)  # Always follow symbol link in SRC_PATH
    --quiet(-q)  # Suppress progress output during copy
    --help  # Print usage
]

# Pause all processes within one or more containers
export extern "docker container pause" [
    ...containers: string@docker-container-list.name(state: running)  # The containers to pause
    --help  # Print usage
]

# Unpause all processes within one or more containers
export extern "docker container unpause" [
    ...containers: string@docker-container-list.name  # The containers to unpause
    --help  # Print usage
]

# List port mappings, or a specific mapping, of a container
export extern "docker container port" [
    container: string@docker-container-list.name  # The container
    port?: string@none  # PRIVATE_PORT[/PROTO]
    --help  # Print usage
]

# Rename a container
export extern "docker container rename" [
    container: string@docker-container-list.name  # The container to rename
    new_name: string@none  # The new name
    --help  # Print usage
]

# Inspect changes to files or directories on a container's filesystem
export extern "docker container diff" [
    container: string@docker-container-list.name  # The container
    --help  # Print usage
]

# Export a container's filesystem as a tar archive
export extern "docker container export" [
    container: string@docker-container-list.name  # The container
    --output(-o): path  # Write to a file, instead of STDOUT
    --help  # Print usage
]

# Create a new image from a container's changes
export extern "docker container commit" [
    container: string@docker-container-list.name  # The container
    repository?: string@none  # REPOSITORY[:TAG] for the new image
    --author(-a): string@none  # Author (e.g., "John Hannibal Smith <hannibal@a-team.com>")
    --change(-c): string@none  # Apply Dockerfile instruction to the created image
    --message(-m): string@none  # Commit message
    --pause(-p)  # Pause container during commit
    --help  # Print usage
]

# Update the configuration of one or more containers
export extern "docker container update" [
    ...containers: string@docker-container-list.name  # The containers to update
    --blkio-weight: string@none  # Block IO (relative weight), between 10 and 1000, or 0 to disable
    --cpu-period: string@none  # Limit CPU CFS (Completely Fair Scheduler) period
    --cpu-quota: string@none  # Limit CPU CFS (Completely Fair Scheduler) quota
    --cpu-rt-period: string@none  # Limit the CPU real-time period in microseconds
    --cpu-rt-runtime: string@none  # Limit the CPU real-time runtime in microseconds
    --cpu-shares(-c): string@none  # CPU shares (relative weight)
    --cpus: string@none  # Number of CPUs
    --cpuset-cpus: string@none  # CPUs in which to allow execution (0-3, 0,1)
    --cpuset-mems: string@none  # MEMs in which to allow execution (0-3, 0,1)
    --memory(-m): string@none  # Memory limit
    --memory-reservation: string@none  # Memory soft limit
    --memory-swap: string@none  # Swap limit equal to memory plus swap: -1 to enable unlimited swap
    --pids-limit: string@none  # Tune container pids limit (set -1 for unlimited)
    --restart: docker-restart  # Restart policy to apply when a container exits
    --help  # Print usage
]

# Block until containers stop, then print their exit codes
export extern "docker container wait" [
    ...containers: string@docker-container-list.name(state: running)  # The containers to wait for
    --help  # Print usage
]

# Display detailed information on one or more containers
export extern "docker container inspect" [
    ...containers: string@docker-container-list.name  # The containers to inspect
    --format(-f): string@$DOCKER_FORMATS  # Format output using a custom template
    --size(-s)  # Display total file sizes
    --help  # Print usage
]

# Remove all stopped containers
export extern "docker container prune" [
    --filter*: string@none  # Provide filter values (e.g. "until=<timestamp>")
    --force(-f)  # Do not prompt for confirmation
    --help  # Print usage
]

# --- Images ---------------------------------------------------------------------------------------

# Manage images
export extern "docker image" []

# Build an image from a Dockerfile
@at-most-one [--quiet --progress]
export extern "docker image build" [
    context?: path  # Build context: a directory, a URL, or - for stdin
    --add-host*: [host: string@none ":" ip: string@none]  # Add a custom host-to-IP mapping ("host:ip")
    --allow*: string@none  # Allow extra privileged entitlement (e.g., "network.host", "security.insecure")
    --annotation*: string@none  # Add annotation to the image
    --attest: string@none  # Attestation parameters (format: "type=sbom,generator=image")
    --build-arg*: docker-key-value  # Set build-time variables
    --build-context*: string@none  # Additional build contexts (e.g., name=path)
    --builder: string@none  # Override the configured builder instance
    --cache-from*: string@none  # External cache sources (e.g., "user/app:cache", "type=local,src=path/to/dir")
    --cache-to*: string@none  # Cache export destinations (e.g., "user/app:cache", "type=local,dest=path/to/dir")
    --cgroup-parent: string@none  # Set the parent cgroup for the "RUN" instructions during build
    (
        --check  # Shorthand for "--call=check"
        | --call: string@[build check outline targets]  # Set method for evaluating build
    )*
    --compress  # Compress the build context using gzip (legacy builder)
    --file(-f): path  # Name of the Dockerfile (default: "PATH/Dockerfile")
    --iidfile: path  # Write the image ID to a file
    --isolation: string@none  # Container isolation technology (legacy builder)
    --label*: docker-key-value  # Set metadata for an image
    --load  # Shorthand for "--output=type=docker"
    --metadata-file: path  # Write build result metadata to a file
    --network: string@none  # Set the networking mode for the "RUN" instructions during build
    --no-cache  # Do not use cache when building the image
    --no-cache-filter: string@none  # Do not cache specified stages
    --output(-o): string@none  # Output destination (format: "type=local,dest=path")
    --platform: string@none  # Set target platform for build
    --progress: string@[auto quiet plain tty rawjson]  # Set type of progress output
    --provenance: string@none  # Shorthand for "--attest=type=provenance"
    --pull  # Always attempt to pull all referenced images
    --push  # Shorthand for "--output=type=registry"
    --quiet(-q)  # Suppress the build output and print image ID on success
    --sbom: string@none  # Shorthand for "--attest=type=sbom"
    --secret*: string@none  # Secret to expose to the build (format: "id=mysecret[,src=/local/secret]")
    --shm-size: string@none  # Shared memory size for build containers
    --ssh*: string@none  # SSH agent socket or keys to expose to the build
    --tag(-t)*: string@none  # Image identifier (format: "[registry/]repository[:tag]")
    --target: string@none  # Set the target build stage to build
    --ulimit*: string@none  # Ulimit options
    --help  # Print usage
]

# List images
@at-most-one [--quiet --format]
@alias [list]
export extern "docker image ls" [
    repository?: string@none  # Only show images of this repository[:tag]
    --all(-a)  # Show all images (default hides intermediate images)
    --digests  # Show digests
    --filter(-f)*: string@none  # Filter output based on conditions provided
    --format: string@$DOCKER_FORMATS  # Format output using a custom template ('table', 'table TEMPLATE', 'json', 'TEMPLATE')
    --no-trunc  # Don't truncate output
    --quiet(-q)  # Only show image IDs
    --tree  # List multi-platform images as a tree
    --help  # Print usage
]

# Remove one or more images
@alias [remove]
export extern "docker image rm" [
    ...images: string@docker-image-list.image  # The images to remove
    --force(-f)  # Force removal of the image
    --no-prune  # Do not delete untagged parents
    --platform: string@none  # Remove only the given platform variant
    --help  # Print usage
]

# Download an image from a registry
export extern "docker image pull" [
    image: docker-image-ref  # NAME[:TAG|@DIGEST]
    --all-tags(-a)  # Download all tagged images in the repository
    --disable-content-trust  # Skip image verification
    --platform: string@none  # Set platform if server is multi-platform capable
    --quiet(-q)  # Suppress verbose output
    --help  # Print usage
]

# Upload an image to a registry
@at-most-one [--all-tags --platform]
export extern "docker image push" [
    image: docker-image-ref  # NAME[:TAG]
    --all-tags(-a)  # Push all tags of an image to the repository
    --disable-content-trust  # Skip image signing
    --platform: string@none  # Push a platform-specific manifest as a single-platform image
    --quiet(-q)  # Suppress verbose output
    --help  # Print usage
]

# Create a tag that refers to a source image
export extern "docker image tag" [
    source: docker-image-ref  # SOURCE_IMAGE[:TAG]
    target: string@none  # TARGET_IMAGE[:TAG]
    --help  # Print usage
]

# Save one or more images to a tar archive
export extern "docker image save" [
    ...images: string@docker-image-list.image  # The images to save
    --output(-o): path  # Write to a file, instead of STDOUT
    --platform: string@none  # Save only the given platform variant
    --help  # Print usage
]

# Load an image from a tar archive or stdin
export extern "docker image load" [
    --input(-i): path  # Read from tar archive file, instead of STDIN
    --platform: string@none  # Load only the given platform variant
    --quiet(-q)  # Suppress the load output
    --help  # Print usage
]

# Show the history of an image
@at-most-one [--quiet --format]
export extern "docker image history" [
    image: docker-image-ref  # The image
    --format: string@$DOCKER_FORMATS  # Format output using a custom template
    --human(-H)  # Print sizes and dates in human readable format
    --no-trunc  # Don't truncate output
    --platform: string@none  # Show history for the given platform
    --quiet(-q)  # Only show image IDs
    --help  # Print usage
]

# Display detailed information on one or more images
export extern "docker image inspect" [
    ...images: string@docker-image-list.image  # The images to inspect
    --format(-f): string@$DOCKER_FORMATS  # Format output using a custom template
    --platform: string@none  # Inspect a specific platform of a multi-platform image
    --help  # Print usage
]

# Remove unused images
export extern "docker image prune" [
    --all(-a)  # Remove all unused images, not just dangling ones
    --filter*: string@none  # Provide filter values (e.g. "until=<timestamp>")
    --force(-f)  # Do not prompt for confirmation
    --help  # Print usage
]

# Return low-level information on Docker objects
export extern "docker inspect" [
    ...objects: string@docker-container-list.name  # Names or IDs of the objects to inspect
    --format(-f): string@$DOCKER_FORMATS  # Format output using a custom template
    --size(-s)  # Display total file sizes if the type is container
    --type: string@[config container image node network plugin secret service task volume]  # Only inspect objects of the given type
    --help  # Print usage
]

# Search Docker Hub for images
export extern "docker search" [
    term: string@none  # The search term
    --filter(-f)*: string@none  # Filter output based on conditions provided
    --format: string@$DOCKER_FORMATS  # Pretty-print search using a Go template
    --limit: string@none  # Max number of search results
    --no-trunc  # Don't truncate output
    --help  # Print usage
]

# Authenticate to a registry
@at-most-one [--password --password-stdin]
export extern "docker login" [
    server?: string@hosts  # The registry server (default: Docker Hub)
    --password(-p): string@none  # Password or Personal Access Token
    --password-stdin  # Take the password or token from stdin
    --username(-u): string@none  # Username
    --help  # Print usage
]

# Log out from a registry
export extern "docker logout" [
    server?: string@hosts  # The registry server (default: Docker Hub)
    --help  # Print usage
]

# --- Compose --------------------------------------------------------------------------------------

# Define and run multi-container applications
export extern "docker compose" [
    --all-resources  # Include all resources, even those not used by services
    --ansi: string@[never always auto]  # Control when to print ANSI control characters
    --compatibility  # Run compose in backward compatibility mode
    --dry-run  # Execute command in dry run mode
    --env-file*: path  # Specify an alternate environment file
    --file(-f): path  # Compose configuration files
    --parallel: string@none  # Control max parallelism, -1 for unlimited
    --profile: string@none  # Specify a profile to enable
    --progress: string@[auto tty plain json quiet]  # Set type of progress output
    --project-directory: directory  # Specify an alternate working directory
    --project-name(-p): string@none  # Project name
    --help  # Print usage
]

# Create and start containers
@at-most-one [--detach --abort-on-container-exit]
@at-most-one [--no-build --build]
@at-most-one [--force-recreate --no-recreate]
export extern "docker compose up" [
    ...services: string@docker-compose-services.service  # The services to start
    --abort-on-container-exit  # Stops all containers if any container was stopped
    --abort-on-container-failure  # Stops all containers if any container exited with failure
    --always-recreate-deps  # Recreate dependent containers
    --attach*: string@docker-compose-services.service  # Restrict attaching to the specified services
    --attach-dependencies  # Automatically attach to log output of dependent services
    --build  # Build images before starting containers
    --detach(-d)  # Detached mode: Run containers in the background
    --exit-code-from: string@docker-compose-services.service  # Return the exit code of the selected service container
    --force-recreate  # Recreate containers even if their configuration and image haven't changed
    --menu  # Enable interactive shortcuts when running attached
    --no-attach: string@docker-compose-services.service  # Do not attach (stream logs) to the specified services
    --no-build  # Don't build an image, even if it's policy
    --no-color  # Produce monochrome output
    --no-deps  # Don't start linked services
    --no-log-prefix  # Don't print prefix in logs
    --no-recreate  # If containers already exist, don't recreate them
    --no-start  # Don't start the services after creating them
    --pull: string@[always missing never]  # Pull image before running
    --quiet-pull  # Pull without printing progress information
    --remove-orphans  # Remove containers for services not defined in the Compose file
    --renew-anon-volumes(-V)  # Recreate anonymous volumes instead of retrieving data from the previous containers
    --scale: string@none  # Scale SERVICE to NUM instances (SERVICE=NUM)
    --timeout(-t): string@none  # Use this timeout in seconds for container shutdown
    --timestamps  # Show timestamps
    --wait  # Wait for services to be running|healthy. Implies detached mode
    --wait-timeout: string@none  # Maximum duration in seconds to wait for the project to be running|healthy
    --watch(-w)  # Watch source code and rebuild/refresh containers when files are updated
    --yes(-y)  # Assume "yes" as answer to all prompts and run non-interactively
    --dry-run  # Execute command in dry run mode
    --help  # Print usage
]

# Stop and remove containers and networks
export extern "docker compose down" [
    ...services: string@docker-compose-services.service  # The services to stop and remove
    --remove-orphans  # Remove containers for services not defined in the Compose file
    --rmi: string@[all local]  # Remove images used by services
    --timeout(-t): string@none  # Specify a shutdown timeout in seconds
    --volumes(-v)  # Remove named volumes declared in the "volumes" section and anonymous volumes
    --dry-run  # Execute command in dry run mode
    --help  # Print usage
]

# List containers
@at-most-one [--quiet --format]
export extern "docker compose ps" [
    ...services: string@docker-compose-services.service  # The services to list
    --all(-a)  # Show all stopped containers
    --filter*: string@none  # Filter services by a property (supported filters: status)
    --format: string@$DOCKER_FORMATS  # Format output using a custom template ('table', 'table TEMPLATE', 'json', 'TEMPLATE')
    --no-trunc  # Don't truncate output
    --orphans  # Include orphaned services (not declared by project)
    --quiet(-q)  # Only display IDs
    --services  # Display services
    --status: string@[paused restarting removing running dead created exited]  # Filter services by status
    --dry-run  # Execute command in dry run mode
    --help  # Print usage
]

# View output from containers
export extern "docker compose logs" [
    ...services: string@docker-compose-services.service  # The services whose logs to show
    --follow(-f)  # Follow log output
    --index: string@none  # Index of the container if service has multiple replicas
    --no-color  # Produce monochrome output
    --no-log-prefix  # Don't print prefix in logs
    --since: string@none  # Show logs since timestamp or relative (e.g. 42m)
    --tail(-n): string@none  # Number of lines to show from the end of the logs for each container
    --timestamps(-t)  # Show timestamps
    --until: string@none  # Show logs before a timestamp or relative time
    --help  # Print usage
]

# Build or rebuild services
export extern "docker compose build" [
    ...services: string@docker-compose-services.service  # The services to build
    --build-arg*: docker-key-value  # Set build-time variables for services
    --builder: string@none  # Set builder to use
    --check  # Check build configuration
    --memory(-m): string@none  # Set memory limit for the build container
    --no-cache  # Do not use cache when building the image
    --print  # Print equivalent bake file
    --pull  # Always attempt to pull a newer version of the image
    --push  # Push service images
    --quiet(-q)  # Don't print anything to STDOUT
    --ssh*: string@none  # Set SSH authentications used when building service images
    --with-dependencies  # Also build dependencies (transitively)
    --help  # Print usage
]

# Execute a command in a running container
export extern "docker compose exec" [
    service: string@docker-compose-services.service  # The service
    ...command: string@command  # The command to run, and its arguments
    --detach(-d)  # Detached mode: Run command in the background
    --env(-e)*: docker-env  # Set environment variables
    --index: string@none  # Index of the container if service has multiple replicas
    --no-TTY(-T)  # Disable pseudo-TTY allocation
    --privileged  # Give extended privileges to the process
    --user(-u): string@users  # Run the command as this user
    --workdir(-w): string@none  # Path to workdir directory for this command
    --help  # Print usage
]

# Run a one-off command on a service
export extern "docker compose run" [
    service: string@docker-compose-services.service  # The service
    ...command: string@command  # The command to run, and its arguments
    --build  # Build image before starting container
    --cap-add*: list<string@$DOCKER_CAPABILITIES>  # Add Linux capabilities
    --cap-drop*: list<string@$DOCKER_CAPABILITIES>  # Drop Linux capabilities
    --detach(-d)  # Run container in background and print container ID
    --entrypoint: string@none  # Override the entrypoint of the image
    --env(-e)*: docker-env  # Set environment variables
    --env-from-file: path  # Set environment variables from file
    --interactive(-i)  # Keep STDIN open even if not attached
    --label(-l)*: docker-key-value  # Add or override a label
    --name: string@none  # Assign a name to the container
    --no-TTY(-T)  # Disable pseudo-TTY allocation
    --no-deps  # Don't start linked services
    --publish(-p)*: docker-port  # Publish a container's port(s) to the host
    --pull: string@[always missing never]  # Pull image before running
    --quiet-pull  # Pull without printing progress information
    --remove-orphans  # Remove containers for services not defined in the Compose file
    --rm  # Automatically remove the container when it exits
    --service-ports  # Run command with all service's ports enabled and mapped to the host
    --use-aliases  # Use the service's network aliases in the network(s) the container connects to
    --user(-u): string@users  # Run as specified username or uid
    --volume(-v)*: docker-volume  # Bind mount a volume
    --workdir(-w): string@none  # Working directory inside the container
    --help  # Print usage
]

# Pull service images
export extern "docker compose pull" [
    ...services: string@docker-compose-services.service  # The services to pull
    --ignore-buildable  # Ignore images that can be built
    --ignore-pull-failures  # Pull what it can and ignores images with pull failures
    --include-deps  # Also pull services declared as dependencies
    --policy: string@[missing always]  # Apply pull policy
    --quiet(-q)  # Pull without printing progress information
    --help  # Print usage
]

# Restart service containers
export extern "docker compose restart" [
    ...services: string@docker-compose-services.service  # The services to restart
    --no-deps  # Don't restart dependent services
    --timeout(-t): string@none  # Specify a shutdown timeout in seconds
    --dry-run  # Execute command in dry run mode
    --help  # Print usage
]

# Stop services
export extern "docker compose stop" [
    ...services: string@docker-compose-services.service  # The services to stop
    --timeout(-t): string@none  # Specify a shutdown timeout in seconds
    --dry-run  # Execute command in dry run mode
    --help  # Print usage
]

# Start services
export extern "docker compose start" [
    ...services: string@docker-compose-services.service  # The services to start
    --wait  # Wait for services to be running|healthy
    --wait-timeout: string@none  # Maximum duration in seconds to wait for the project to be running|healthy
    --help  # Print usage
]

# --- Networks -------------------------------------------------------------------------------------

# Manage networks
export extern "docker network" []

# Create a network
export extern "docker network create" [
    name: string@none  # The name of the new network
    --attachable  # Enable manual container attachment
    --aux-address*: string@none  # Auxiliary IPv4 or IPv6 addresses used by Network driver
    --config-from: string@docker-network-list.name  # The network from which to copy the configuration
    --config-only  # Create a configuration only network
    --driver(-d): string@[bridge overlay macvlan ipvlan host none]  # Driver to manage the Network
    --gateway*: string@none  # IPv4 or IPv6 Gateway for the master subnet
    --ingress  # Create swarm routing-mesh network
    --internal  # Restrict external access to the network
    --ip-range*: string@none  # Allocate container ip from a sub-range
    --ipam-driver: string@none  # IP Address Management Driver
    --ipam-opt: string@none  # Set IPAM driver specific options
    --ipv4  # Enable or disable IPv4 address assignment
    --ipv6  # Enable or disable IPv6 address assignment
    --label*: docker-key-value  # Set metadata on a network
    --opt(-o)*: docker-key-value  # Set driver specific options
    --scope: string@[local swarm global]  # Control the network's scope
    --subnet*: string@none  # Subnet in CIDR format that represents a network segment
    --help  # Print usage
]

# List networks
@at-most-one [--quiet --format]
@alias [list]
export extern "docker network ls" [
    --filter(-f)*: string@none  # Provide filter values (e.g. "driver=bridge")
    --format: string@$DOCKER_FORMATS  # Format output using a custom template
    --no-trunc  # Do not truncate the output
    --quiet(-q)  # Only display network IDs
    --help  # Print usage
]

# Remove one or more networks
@alias [remove]
export extern "docker network rm" [
    ...networks: string@docker-network-list.name  # The networks to remove
    --force(-f)  # Do not error if the network does not exist
    --help  # Print usage
]

# Display detailed information on one or more networks
export extern "docker network inspect" [
    ...networks: string@docker-network-list.name  # The networks to inspect
    --format(-f): string@$DOCKER_FORMATS  # Format output using a custom template
    --verbose(-v)  # Verbose output for diagnostics
    --help  # Print usage
]

# Connect a container to a network
export extern "docker network connect" [
    network: string@docker-network-list.name  # The network
    container: string@docker-container-list.name  # The container to connect
    --alias: string@none  # Add network-scoped alias for the container
    --driver-opt: string@none  # Driver options for the network
    --gw-priority: string@none  # Highest gw-priority provides the default gateway
    --ip: string@none  # IPv4 address (e.g., "172.30.100.104")
    --ip6: string@none  # IPv6 address (e.g., "2001:db8::33")
    --link*: [container: string@docker-container-list.name (":" alias: string@none)?]  # Add link to another container
    --link-local-ip: string@none  # Add a link-local address for the container
    --help  # Print usage
]

# Disconnect a container from a network
export extern "docker network disconnect" [
    network: string@docker-network-list.name  # The network
    container: string@docker-container-list.name  # The container to disconnect
    --force(-f)  # Force the container to disconnect from a network
    --help  # Print usage
]

# Remove all unused networks
export extern "docker network prune" [
    --filter*: string@none  # Provide filter values (e.g. "until=<timestamp>")
    --force(-f)  # Do not prompt for confirmation
    --help  # Print usage
]

# --- Volumes --------------------------------------------------------------------------------------

# Manage volumes
export extern "docker volume" []

# Create a volume
export extern "docker volume create" [
    name?: string@none  # The name of the new volume
    --driver(-d): string@none  # Specify volume driver name
    --label*: docker-key-value  # Set metadata for a volume
    --opt(-o)*: docker-key-value  # Set driver specific options
    --help  # Print usage
]

# List volumes
@at-most-one [--quiet --format]
@alias [list]
export extern "docker volume ls" [
    --cluster  # Display only cluster volumes, and use cluster volume list formatting
    --filter(-f)*: string@none  # Provide filter values (e.g. "dangling=true")
    --format: string@$DOCKER_FORMATS  # Format output using a custom template
    --quiet(-q)  # Only display volume names
    --help  # Print usage
]

# Remove one or more volumes
@alias [remove]
export extern "docker volume rm" [
    ...volumes: string@docker-volume-list.name  # The volumes to remove
    --force(-f)  # Force the removal of one or more volumes
    --help  # Print usage
]

# Display detailed information on one or more volumes
export extern "docker volume inspect" [
    ...volumes: string@docker-volume-list.name  # The volumes to inspect
    --format(-f): string@$DOCKER_FORMATS  # Format output using a custom template
    --help  # Print usage
]

# Remove unused local volumes
export extern "docker volume prune" [
    --all(-a)  # Remove all unused volumes, not just anonymous ones
    --filter*: string@none  # Provide filter values (e.g. "label=<label>")
    --force(-f)  # Do not prompt for confirmation
    --help  # Print usage
]

# --- System and contexts --------------------------------------------------------------------------

# Manage Docker
export extern "docker system" []

# Show docker disk usage
export extern "docker system df" [
    --format: string@$DOCKER_FORMATS  # Format output using a custom template
    --verbose(-v)  # Show detailed information on space usage
    --help  # Print usage
]

# Remove unused data
export extern "docker system prune" [
    --all(-a)  # Remove all unused images not just dangling ones
    --filter*: string@none  # Provide filter values (e.g. "label=<key>=<value>")
    --force(-f)  # Do not prompt for confirmation
    --volumes  # Prune anonymous volumes
    --help  # Print usage
]

# Display system-wide information
export extern "docker system info" [
    --format(-f): string@$DOCKER_FORMATS  # Format output using a custom template
    --help  # Print usage
]

# Get real-time events from the server
export extern "docker system events" [
    --filter(-f)*: string@none  # Filter output based on conditions provided
    --format: string@$DOCKER_FORMATS  # Format output using a custom template
    --since: string@none  # Show all events created since timestamp
    --until: string@none  # Stream events until this timestamp
    --help  # Print usage
]

# Manage contexts
export extern "docker context" []

# List contexts
@at-most-one [--quiet --format]
@alias [list]
export extern "docker context ls" [
    --format: string@$DOCKER_FORMATS  # Format output using a custom template
    --quiet(-q)  # Only show context names
    --help  # Print usage
]

# Set the current docker context
export extern "docker context use" [
    context: string@docker-context-list.name  # The context to use
    --help  # Print usage
]

# Display detailed information on one or more contexts
export extern "docker context inspect" [
    ...contexts: string@docker-context-list.name  # The contexts to inspect
    --format(-f): string@$DOCKER_FORMATS  # Format output using a custom template
    --help  # Print usage
]

# Remove one or more contexts
@alias [remove]
export extern "docker context rm" [
    ...contexts: string@docker-context-list.name  # The contexts to remove
    --force(-f)  # Force the removal of a context in use
    --help  # Print usage
]

# Show the Docker version information
export extern "docker version" [
    --format(-f): string@$DOCKER_FORMATS  # Format output using a custom template
    --help  # Print usage
]

# --- Build ----------------------------------------------------------------------------------------

# Extended build capabilities with BuildKit
export extern "docker buildx" [
    --builder: string@none  # Override the configured builder instance
    --debug(-D)  # Enable debug logging
    --help  # Print usage
]

# List builder instances
export extern "docker buildx ls" [
    --format: string@$DOCKER_FORMATS  # Format the output
    --no-trunc  # Don't truncate output
    --help  # Print usage
]
