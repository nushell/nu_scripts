# Completions for docker (the Docker CLI, with compose, buildx and swarm), in the completion language.
#
# Containers, images, networks, volumes, contexts, plugins, swarm objects, builders and compose
# services come from `docker ... --format '{{json .}}'`, run against the line's `--context` /
# `--host`; nothing is offered, and nothing printed, when docker is missing or the daemon is down.
# Each command is declared once, under its management command (`docker container run`); the
# shorthands (`docker run`, `docker ps`, `docker rmi`, ...) expand to it with
# `@expand docker-shorthands`. `docker-containers`, `docker-images`, `docker-volumes` and
# `docker-networks` are user-facing commands that return the daemon's state as tables.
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
    let out = try { '' | ^docker ...$globals ...$args --format '{{json .}}' | complete } catch { return [] }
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

# Containers by name, with their `state` (running, exited, created, paused, ...) and `phase`
# (running, paused or stopped), described by image and status.
# `@docker-container-list.name(state: running)` offers the running ones.
@refresh 2sec
def docker-container-list [--context: string, --host: string]: nothing -> table<name: string, state: string, phase: string, description: string> {
    docker-json [ps --all] $context $host
    | each {|c|
        let state = $c.State? | default '' | str lowercase
        let phase = if $state in [running paused] { $state } else { 'stopped' }
        {name: $c.Names, state: $state, phase: $phase, description: $"($c.Image) · ($c.Status)"}
    }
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
        let endpoint = $c.DockerEndpoint? | default ''
        {name: $c.Name, description: (if ($c.Current? | default false) { $"current, ($endpoint)" } else { $endpoint })}
    }
}

# Engine plugins by name, with `enabled` (true or false), described by state and purpose.
@refresh 30sec
def docker-plugin-list [--context: string, --host: string]: nothing -> table<name: string, enabled: bool, description: string> {
    docker-json [plugin ls] $context $host | each {|p|
        let enabled = $p.Enabled? | default false
        {name: $p.Name, enabled: $enabled, description: $"(if $enabled { 'enabled' } else { 'disabled' }) · ($p.Description? | default '')"}
    }
}

# Swarm nodes by hostname, with `self` for this node, described by status and availability.
@refresh 10sec
def docker-node-list [--context: string, --host: string]: nothing -> table<name: string, description: string> {
    let nodes = docker-json [node ls] $context $host
        | each {|n| {name: $n.Hostname, description: ([$n.Status? $n.Availability? $n.ManagerStatus?] | compact --empty | str join ', ')} }
    if ($nodes | is-empty) { [] } else { [{name: self, description: 'This node'}] | append $nodes }
}

# Swarm services by name, described by image and replicas.
@refresh 10sec
def docker-service-list [--context: string, --host: string]: nothing -> table<name: string, description: string> {
    docker-json [service ls] $context $host | each {|s| {name: $s.Name, description: $"($s.Image? | default '') · ($s.Replicas? | default '')"} }
}

# Swarm stacks by name, described by how many services each has.
@refresh 10sec
def docker-stack-list [--context: string, --host: string]: nothing -> table<name: string, description: string> {
    docker-json [stack ls] $context $host | each {|s| {name: $s.Name, description: $"($s.Services? | default '') services"} }
}

# Swarm secrets by name, described by when they were created.
@refresh 30sec
def docker-secret-list [--context: string, --host: string]: nothing -> table<name: string, description: string> {
    docker-json [secret ls] $context $host | each {|s| {name: $s.Name, description: ($s.CreatedAt? | default '')} }
}

# Swarm configs by name, described by when they were created.
@refresh 30sec
def docker-config-list [--context: string, --host: string]: nothing -> table<name: string, description: string> {
    docker-json [config ls] $context $host | each {|c| {name: $c.Name, description: ($c.CreatedAt? | default '')} }
}

# Buildx builders by name, described by driver and status (the current one is marked).
@refresh 30sec
def docker-builder-list [--context: string, --host: string]: nothing -> table<name: string, description: string> {
    docker-json [buildx ls] $context $host
    | where {|b| ($b.Name? | default '') != '' }
    | uniq-by Name
    | each {|b|
        let current = if ($b.Current? | default false) { 'current, ' } else { '' }
        {name: $b.Name, description: $"($current)($b.Driver? | default '') · ($b.Status? | default '')"}
    }
}

# The checkpoints of the container on the line (`docker checkpoint ls` has no `--format`).
@refresh 5sec
def docker-checkpoint-list [container?: string, --checkpoint-dir: string, --context: string, --host: string]: nothing -> table<name: string> {
    if $container == null { return [] }
    let globals = (
        (if $context != null { [--context $context] } else { [] })
        | append (if $host != null { [--host $host] } else { [] })
    )
    let dir = if $checkpoint_dir != null { [--checkpoint-dir $checkpoint_dir] } else { [] }
    let out = try { '' | ^docker ...$globals checkpoint ls ...$dir $container | complete } catch { return [] }
    if $out.exit_code != 0 { return [] }
    $out.stdout | lines | skip 1 | str trim | where $it != '' | wrap name
}

# The services of the compose project in the current directory (or the line's `--file`s,
# `--project-directory` and `--profile`).
@refresh --watch [compose.yaml compose.yml docker-compose.yaml docker-compose.yml]
def docker-compose-services [--file: string, --project-directory: string, --profile: string]: nothing -> table<service: string> {
    let args = (
        (if $file != null { [--file $file] } else { [] })
        | append (if $project_directory != null { [--project-directory $project_directory] } else { [] })
        | append (if $profile != null { [--profile $profile] } else { [] })
    )
    let out = try { '' | ^docker compose ...$args config --services | complete } catch { return [] }
    if $out.exit_code != 0 { return [] }
    $out.stdout | lines | where $it != '' | wrap service
}

# The profiles of the compose project in the current directory (or the line's `--file`s).
@refresh --watch [compose.yaml compose.yml docker-compose.yaml docker-compose.yml]
def docker-compose-profiles [--file: string, --project-directory: string]: nothing -> table<profile: string> {
    let args = (
        (if $file != null { [--file $file] } else { [] })
        | append (if $project_directory != null { [--project-directory $project_directory] } else { [] })
    )
    let out = try { '' | ^docker compose ...$args config --profiles | complete } catch { return [] }
    if $out.exit_code != 0 { return [] }
    $out.stdout | lines | where $it != '' | wrap profile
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
    [import "image import" "Create an image from a tarball"]
    [history "image history" "Show the history of an image"]
    [events "system events" "Get real-time events from the server"]
    [info "system info" "Display system-wide information"]
]

# For `@expand`: what each shorthand stands for, and the aliases of the client config
# (`docker buildx install` makes `builder` stand for `buildx`).
@refresh --watch [~/.docker/config.json]
def docker-shorthands []: nothing -> table<name: string, expansion: string, description: string> {
    let config = $env.DOCKER_CONFIG? | default ($nu.home-dir | path join .docker) | path join config.json
    let aliases = try { open --raw $config | from json | get -o aliases | default {} } catch { {} }
    $aliases | transpose name expansion
    | each {|a| {name: $a.name, expansion: ($a.expansion | into string), description: $"Alias for ($a.expansion)"} }
    | append $DOCKER_SHORTHANDS
}

# --- Values ---------------------------------------------------------------------------------------

const DOCKER_PROTOCOLS = {
    tcp: "TCP (default)"
    udp: "UDP"
    sctp: "SCTP"
}

const DOCKER_BYTE_UNITS = {
    b: "Bytes"
    k: "KiB (1024 bytes)"
    m: "MiB (1024 KiB)"
    g: "GiB (1024 MiB)"
    kb: "KiB"
    mb: "MiB"
    gb: "GiB"
}

const DOCKER_DURATION_UNITS = {
    ns: "Nanoseconds"
    us: "Microseconds"
    ms: "Milliseconds"
    s: "Seconds"
    m: "Minutes"
    h: "Hours"
}

const DOCKER_RESTART_POLICIES = {
    no: "Never restart (default)"
    always: "Always restart; also when the daemon starts"
    on-failure: "Restart when the container exits non-zero (on-failure:N retries N times)"
    unless-stopped: "Like always, unless it was stopped by hand"
}

const DOCKER_CAPABILITIES = {
    ALL: "All Linux capabilities"
    AUDIT_CONTROL: "Enable and disable kernel auditing"
    AUDIT_READ: "Read audit log via multicast netlink socket"
    AUDIT_WRITE: "Write records to kernel auditing log"
    BLOCK_SUSPEND: "Employ features that can block system suspend"
    BPF: "Employ privileged BPF operations"
    CHECKPOINT_RESTORE: "Update /proc/sys/kernel/ns_last_pid and checkpoint/restore"
    CHOWN: "Make arbitrary changes to file UIDs and GIDs"
    DAC_OVERRIDE: "Bypass file read, write, and execute permission checks"
    DAC_READ_SEARCH: "Bypass file read and directory read/execute permission checks"
    FOWNER: "Bypass permission checks on operations requiring file owner UID"
    FSETID: "Do not clear set-user-ID and set-group-ID mode bits when modified"
    IPC_LOCK: "Lock memory (mlock, mlockall, mmap, shmctl)"
    IPC_OWNER: "Bypass permission checks for System V IPC objects"
    KILL: "Bypass permission checks for sending signals"
    LEASE: "Establish leases on arbitrary files"
    LINUX_IMMUTABLE: "Set the FS_APPEND_FL and FS_IMMUTABLE_FL inode flags"
    MAC_ADMIN: "Override Mandatory Access Control"
    MAC_OVERRIDE: "Allow MAC configuration or state changes"
    MKNOD: "Create special files using mknod(2)"
    NET_ADMIN: "Perform network-related operations"
    NET_BIND_SERVICE: "Bind a socket to privileged ports (< 1024)"
    NET_BROADCAST: "Make socket broadcasts and listen to multicasts"
    NET_RAW: "Use RAW and PACKET sockets"
    PERFMON: "Employ performance-monitoring mechanisms"
    SETFCAP: "Set arbitrary capabilities on a file"
    SETGID: "Make arbitrary manipulations of process GIDs"
    SETPCAP: "Modify process capabilities"
    SETUID: "Make arbitrary manipulations of process UIDs"
    SYSLOG: "Perform privileged syslog(2) operations"
    SYS_ADMIN: "Perform a range of system administration operations"
    SYS_BOOT: "Use reboot(2) and kexec_load(2)"
    SYS_CHROOT: "Use chroot(2) and change mount namespaces"
    SYS_MODULE: "Load and unload kernel modules"
    SYS_NICE: "Raise process nice value and change scheduling"
    SYS_PACCT: "Use acct(2)"
    SYS_PTRACE: "Trace arbitrary processes using ptrace(2)"
    SYS_RAWIO: "Perform I/O port operations"
    SYS_RESOURCE: "Override resource limits"
    SYS_TIME: "Set system clock and real-time hardware clock"
    SYS_TTY_CONFIG: "Use vhangup(2) and privileged tty ioctl(2) operations"
    WAKE_ALARM: "Trigger something that will wake up the system"
}

const DOCKER_ULIMIT_TYPES = {
    core: "Max core file size (bytes)"
    cpu: "Max CPU time (seconds)"
    data: "Max data segment size (bytes)"
    fsize: "Max file size created by process (bytes)"
    locks: "Max number of file locks"
    memlock: "Max locked-in-memory address space (bytes)"
    msgqueue: "Max bytes in POSIX message queues"
    nice: "Max nice priority allowed to raise to"
    nofile: "Max number of open file descriptors"
    nproc: "Max number of processes"
    rss: "Max resident set size (bytes)"
    rtprio: "Max real-time scheduling priority"
    rttime: "Max real-time scheduling CPU time (microseconds)"
    sigpending: "Max number of queued signals"
    stack: "Max stack size (bytes)"
}

const DOCKER_LOG_DRIVERS = {
    json-file: "JSON file logging driver (default)"
    local: "Local file format with minimal overhead"
    journald: "Write log messages to systemd journald"
    syslog: "Write log messages to syslog"
    gelf: "Graylog Extended Log Format (GELF)"
    fluentd: "Write log messages to fluentd"
    awslogs: "Amazon CloudWatch Logs"
    splunk: "Write log messages to Splunk HTTP Event Collector"
    etwlogs: "Event Tracing for Windows (ETW)"
    gcplogs: "Google Cloud Logging"
    none: "Disable container logging"
}

const DOCKER_FORMATS = {
    json: "One JSON object per line"
    table: "Table with column headers (default)"
    "{{json .}}": "Go template: full object as JSON"
}

const DOCKER_TEMPLATE_FIELDS = {
    ID: "Unique identifier"
    Name: "Object name"
    Names: "Container names"
    Image: "Image reference"
    Command: "Quoted command"
    CreatedAt: "Creation timestamp"
    CreatedSince: "Elapsed time since creation"
    RunningFor: "Elapsed time since start"
    Ports: "Exposed and published ports"
    State: "Execution state (running, exited, ...)"
    Status: "Human-readable status"
    Size: "Disk size"
    Labels: "Comma-separated labels"
    Mounts: "Mounted volumes"
    Networks: "Attached networks"
    Repository: "Image repository"
    Tag: "Image tag"
    Digest: "Content digest"
    Driver: "Storage, volume, or network driver"
    Scope: "Local, global, or swarm scope"
}

const DOCKER_VOLUME_OPTS = {
    ro: "Mount read-only"
    rw: "Mount read-write (default)"
    z: "Shared SELinux relabeling"
    Z: "Private unshared SELinux relabeling"
    nocopy: "Do not copy container data into volume"
    rprivate: "Recursively private mount propagation"
    private: "Private mount propagation"
    rshared: "Recursively shared mount propagation"
    shared: "Shared mount propagation"
    rslave: "Recursively slave mount propagation"
    slave: "Slave mount propagation"
}

# A size in bytes with an optional k/m/g suffix (`512m`, `2g`).
type docker-bytes = [size: int (unit: string@$DOCKER_BYTE_UNITS)?]

# A swap size (`-1` for unlimited, or a byte count).
type docker-swap-bytes = ["-1"] | [size: int (unit: string@$DOCKER_BYTE_UNITS)?]

# A Go `time.Duration` (`30s`, `1m30s`, `500ms`, or `0`).
type docker-duration = ["0"] | [(n: int unit: string@$DOCKER_DURATION_UNITS)+]

# `json`, `table`, or a Go template whose `{{.Field}}`s are completed (`table {{.ID}}\t{{.Names}}`).
type docker-format = string@$DOCKER_FORMATS | [(text | "{{" "." field: string@$DOCKER_TEMPLATE_FIELDS "}}")+]

# A platform, `os[/arch[/variant]]` (`linux/amd64`, `linux/arm64/v8`); `local` is the host's, for builds.
type docker-platform = [os: string@[linux windows darwin freebsd netbsd openbsd wasi local] ("/" arch: string@[amd64 arm64 arm 386 ppc64le s390x riscv64 loong64 mips64le wasm wasm32] ("/" variant: string@[v8 v7 v6 v5])?)?]

# A single port or port range (`80`, `8000-8010`).
type docker-port-range = [start: int ("-" end: int)?]

# A published port mapping: `[[ip:][host_port:]]container_port[/protocol]`.
type docker-port = [((ip: string ":")? (host_port: docker-port-range)? ":")? container_port: docker-port-range ("/" protocol: string@$DOCKER_PROTOCOLS)?]

# An image reference: `repository[:tag|@digest]`, joining `tag` to the typed `repository`.
type docker-image-ref = [repository: string@docker-image-list.repository (":" tag: string@docker-image-list.tag | "@" digest: string)?]

# Environment assignment `NAME[=value]`, completing variable names from the current shell.
type docker-env = [name: string@env ("=" (text)?)?]

# Generic `key[=value]` metadata or option pair.
type docker-kv = [key: string ("=" (text)?)?]

# Mandatory `key=value` assignment (`--sysctl`, `plugin set`).
type docker-assign = [key: string "=" (text)?]

# Custom host-to-IP mapping (`host:ip` or `host.docker.internal:host-gateway`).
type docker-host-ip = [host: string@hosts ":" ip: string@[host-gateway 127.0.0.1 "::1"]] | [host: string ":" ip: string]

# Ulimit specification `type=soft[:hard]`.
type docker-ulimit = [type: string@$DOCKER_ULIMIT_TYPES "=" soft: [("-1" | ["unlimited"] | int)] (":" hard: [("-1" | ["unlimited"] | int)])?]

# User and optional group `user[:group]`.
type docker-user = [user: string@users (":" group: string@groups)?]

# A restart policy, with `on-failure:N` retries.
type docker-restart = [policy: string@$DOCKER_RESTART_POLICIES (":" retries: int)?]

# Bind or named volume mount (`[source:]target[:options]`).
type docker-volume = [(volume: string@docker-volume-list.name | host: path) ":" target: string (":" options: list<string@$DOCKER_VOLUME_OPTS>)?] | [target: path]

# `--mount type=bind,source=./src,target=/app,readonly=true`.
type docker-mount = list<["type=" type: string@[bind volume tmpfs npipe cluster image] | "source=" source: [(string@docker-volume-list.name | path)] | "src=" src: [(string@docker-volume-list.name | path)] | "target=" target: string | "destination=" destination: string | "dst=" dst: string | "readonly=" readonly: bool | "ro=" ro: bool | "volume-driver=" volume-driver: string | "volume-subpath=" volume-subpath: string | "volume-opt=" volume-opt: string | "volume-nocopy=" volume-nocopy: bool | "bind-propagation=" bind-propagation: string@[rprivate private rshared shared rslave slave] | "bind-nonrecursive=" bind-nonrecursive: bool | "bind-recursive=" bind-recursive: string@[enabled disabled writable readonly] | "tmpfs-size=" tmpfs-size: docker-bytes | "tmpfs-mode=" tmpfs-mode: string | "consistency=" consistency: string@[consistent cached delegated default] | "image-subpath=" image-subpath: string]>

# `--network` mode, network name, `container:<name>`, or advanced comma-separated options.
type docker-network-attachment = string@docker-network-list.name | string@[bridge host none] | ["container:" container: string@docker-container-list.name] | list<["name=" name: string@docker-network-list.name | "alias=" alias: string | "ip=" ip: string | "ip6=" ip6: string | "gw-priority=" gw-priority: int | "link-local-ip=" link-local-ip: string | "driver-opt=" driver-opt: string]>

# Namespace modes (`--ipc`, `--pid`, `--uts`, `--userns`).
type docker-ipc-mode = string@[none private shareable host] | ["container:" container: string@docker-container-list.name]
type docker-pid-mode = ["host"] | ["container:" container: string@docker-container-list.name]

# Device mapping `host[:container[:permissions]]`.
type docker-device = [device: path (":" target: string (":" permissions: string@[r w m rw rm wm rwm])?)?]

# Device rate limit `device:rate`.
type docker-device-rate = [device: path ":" rate: docker-bytes]
type docker-device-iops = [device: path ":" iops: int]
type docker-device-weight = [device: path ":" weight: int]

# `CONTAINER:PATH` endpoint or local path (`-` for tar stream) for `docker cp`.
type docker-cp-path = ["-"] | [container: string@docker-container-list.name ":" (path: text)?] | path

# `SERVICE:PATH` endpoint or local path (`-` for tar stream) for `docker compose cp`.
type docker-compose-cp-path = ["-"] | [service: string@docker-compose-services.service ":" (path: text)?] | path

# `SERVICE=REPLICAS` pair for `docker service scale` and `docker compose scale`.
type docker-service-scale = [service: string@docker-service-list.name "=" replicas: int]
type docker-compose-scale = [service: string@docker-compose-services.service "=" replicas: int]

# Typed `--filter(-f)` records per object family.
type docker-container-filter = ["id=" id: string | "name=" name: string@docker-container-list.name | "label=" label: string | "exited=" exited: int | "status=" status: string@[created restarting running removing paused exited dead] | "ancestor=" ancestor: docker-image-ref | "before=" before: string@docker-container-list.name | "since=" since: string@docker-container-list.name | "volume=" volume: string@docker-volume-list.name | "network=" network: string@docker-network-list.name | "publish=" publish: string | "expose=" expose: string | "health=" health: string@[starting healthy unhealthy none] | "is-task=" is-task: bool | "isolation=" isolation: string@[default process hyperv]]
type docker-image-filter = ["dangling=" dangling: bool | "label=" label: string | "before=" before: docker-image-ref | "since=" since: docker-image-ref | "reference=" reference: string | "until=" until: string]
type docker-volume-filter = ["dangling=" dangling: bool | "driver=" driver: string | "label=" label: string | "name=" name: string@docker-volume-list.name]
type docker-network-filter = ["dangling=" dangling: bool | "driver=" driver: string@[bridge overlay macvlan ipvlan host none] | "id=" id: string | "label=" label: string | "name=" name: string@docker-network-list.name | "scope=" scope: string@[swarm global local] | "type=" type: string@[custom builtin]]
type docker-event-filter = ["config=" config: string@docker-config-list.name | "container=" container: string@docker-container-list.name | "daemon=" daemon: string | "event=" event: string | "image=" image: docker-image-ref | "label=" label: string | "network=" network: string@docker-network-list.name | "node=" node: string@docker-node-list.name | "plugin=" plugin: string@docker-plugin-list.name | "scope=" scope: string@[local swarm] | "secret=" secret: string@docker-secret-list.name | "service=" service: string@docker-service-list.name | "type=" type: string@[container image volume network daemon plugin node service secret config] | "volume=" volume: string@docker-volume-list.name]
type docker-prune-filter = ["until=" until: string | "label=" label: string]
type docker-search-filter = ["stars=" stars: int | "is-official=" is-official: bool | "is-automated=" is-automated: bool]
type docker-plugin-filter = ["capability=" capability: string@[volumedriver networkdriver ipamdriver logdriver authz metrics] | "enabled=" enabled: bool]
type docker-swarm-task-filter = ["id=" id: string | "name=" name: string | "service=" service: string@docker-service-list.name | "node=" node: string@docker-node-list.name | "label=" label: string | "desired-state=" desired-state: string@[running shutdown accepted]]

# --- Shared options -------------------------------------------------------------------------------

# Container creation and runtime options
type docker-container-create-flags = (
    --add-host*: docker-host-ip  # Add a custom host-to-IP mapping (host:ip)
    --annotation*: docker-kv  # Add an OCI runtime annotation (key=value)
    --attach(-a)*: string@[STDIN STDOUT STDERR]  # Attach to STDIN, STDOUT, or STDERR
    --blkio-weight: int  # Block IO relative weight (10..1000, or 0 to disable)
    --blkio-weight-device*: docker-device-weight  # Per-device Block IO weight (DEVICE:WEIGHT)
    --cap-add*: list<string@$DOCKER_CAPABILITIES>  # Add Linux capabilities
    --cap-drop*: list<string@$DOCKER_CAPABILITIES>  # Drop Linux capabilities
    --cgroup-parent: string  # Optional parent cgroup for the container
    --cgroupns: string@[host private]  # Cgroup namespace mode
    --cidfile: path  # Write the container ID to this file
    --cpu-count: int  # Number of usable CPUs (Windows only)
    --cpu-percent: int  # Usable percentage of the available CPUs (Windows only)
    --cpu-period: int  # Limit CPU CFS period in microseconds
    --cpu-quota: int  # Limit CPU CFS quota in microseconds
    --cpu-rt-period: int  # Limit CPU real-time period in microseconds
    --cpu-rt-runtime: int  # Limit CPU real-time runtime in microseconds
    --cpu-shares(-c): int  # CPU shares (relative weight)
    --cpus: string  # Number of CPUs (e.g. 1.5)
    --cpuset-cpus: string  # CPUs in which to allow execution (0-3, 0,1)
    --cpuset-mems: string  # MEMs in which to allow execution (0-3, 0,1)
    --device*: docker-device  # Add a host device to the container
    --device-cgroup-rule*: string  # Add a rule to the cgroup allowed devices list
    --device-read-bps*: docker-device-rate  # Limit read rate (bytes/sec) from a device
    --device-read-iops*: docker-device-iops  # Limit read rate (IO/sec) from a device
    --device-write-bps*: docker-device-rate  # Limit write rate (bytes/sec) to a device
    --device-write-iops*: docker-device-iops  # Limit write rate (IO/sec) to a device
    --disable-content-trust  # Skip image signature verification
    --dns*: string  # Custom DNS servers
    --dns-option*: string  # Custom DNS options
    --dns-search*: string  # Custom DNS search domains
    --domainname: string  # Container NIS domain name
    --entrypoint: string  # Overwrite the default ENTRYPOINT of the image
    --env(-e)*: docker-env  # Set environment variables (NAME[=value])
    --env-file*: path  # Read environment variables from a file
    --expose*: docker-port-range  # Expose a port or range of ports
    --gpus*: string  # GPU devices to add ('all' or driver options)
    --group-add*: string@groups  # Additional supplementary groups to join
    --health-cmd: string  # Command to run to check container health
    --health-interval: docker-duration  # Time between health checks (ms|s|m|h)
    --health-retries: int  # Consecutive failures needed to report unhealthy
    --health-start-interval: docker-duration  # Time between checks during the start period
    --health-start-period: docker-duration  # Grace period for container bootstrap
    --health-timeout: docker-duration  # Maximum time allowed for one health check
    --hostname(-h): string  # Container host name
    --init  # Run an init process inside the container
    --interactive(-i)  # Keep STDIN open even if not attached
    --io-maxbandwidth: docker-bytes  # Max IO bandwidth limit for system drive (Windows)
    --io-maxiops: int  # Max IOps limit for system drive (Windows)
    --ip: string  # Static IPv4 address
    --ip6: string  # Static IPv6 address
    --ipc: docker-ipc-mode  # IPC namespace mode
    --isolation: string@[default process hyperv]  # Container isolation technology
    --kernel-memory: docker-bytes  # Kernel memory limit (deprecated)
    --label(-l)*: docker-kv  # Set metadata labels on the container
    --label-file*: path  # Read line-delimited labels from a file
    --link*: [container: string@docker-container-list.name (":" alias: string)?]  # Add link to another container
    --link-local-ip*: string  # Container IPv4/IPv6 link-local address
    --log-driver: string@$DOCKER_LOG_DRIVERS  # Logging driver for the container
    --log-opt*: docker-kv  # Log driver options
    --mac-address: string  # Container MAC address
    --memory(-m): docker-bytes  # Memory limit
    --memory-reservation: docker-bytes  # Memory soft limit
    --memory-swap: docker-swap-bytes  # Total memory + swap limit (-1 for unlimited)
    --memory-swappiness: int  # Memory swappiness percentage (0..100)
    --mount*: docker-mount  # Attach a filesystem mount to the container
    --name: string  # Assign a name to the container
    --network*: docker-network-attachment  # Connect the container to a network
    --network-alias*: string  # Add network-scoped alias for the container
    --no-healthcheck  # Disable any container-specified HEALTHCHECK
    --oom-kill-disable  # Disable the OOM killer
    --oom-score-adj: int  # Tune host OOM killer preference (-1000..1000)
    --pid: docker-pid-mode  # PID namespace mode
    --pids-limit: int  # Tune container pids limit (-1 for unlimited)
    --platform: docker-platform  # Target platform if server is multi-platform capable
    --privileged  # Give extended privileges to this container
    --publish(-p)*: docker-port  # Publish container port(s) to the host
    --publish-all(-P)  # Publish all exposed ports to random host ports
    --pull: string@[always missing never]  # Pull image policy before creating
    --quiet(-q)  # Suppress image pull output
    --read-only  # Mount the container root filesystem as read-only
    --restart: docker-restart  # Restart policy when the container exits
    --rm  # Automatically remove the container and anonymous volumes when it exits
    --runtime: string  # OCI runtime to use for this container
    --security-opt*: string  # Security options (seccomp, apparmor, label)
    --shm-size: docker-bytes  # Size of /dev/shm
    --stop-signal: string@signals  # Signal used to stop the container
    --stop-timeout: int  # Timeout in seconds to stop the container
    --storage-opt*: docker-kv  # Storage driver options for the container
    --sysctl*: docker-assign  # Namespaced kernel parameters (key=value)
    --tmpfs*: string  # Mount a tmpfs directory
    --tty(-t)  # Allocate a pseudo-TTY
    --ulimit*: docker-ulimit  # Ulimit options (type=soft[:hard])
    --umask: string  # Set umask inside the container
    --use-api-socket  # Bind mount Docker API socket and required authentication
    --user(-u): docker-user  # Username or UID (name|uid[:group|gid])
    --userns: string  # User namespace mode
    --uts: string  # UTS namespace mode
    --volume(-v)*: docker-volume  # Bind mount a volume
    --volume-driver: string  # Optional volume driver for the container
    --volumes-from*: [container: string@docker-container-list.name (":" mode: string@[ro rw])?]  # Mount volumes from another container
    --workdir(-w): string  # Working directory inside the container
    --help  # Print usage
)

# Image build options
# (of `docker image build`, `docker builder build` and `docker buildx build`)
type docker-build-flags = (
    --add-host*: docker-host-ip  # Add a custom host-to-IP mapping (host:ip)
    --allow*: string@[network.host security.insecure]  # Allow extra privileged entitlement
    --annotation*: docker-kv  # Add annotation to the built image
    --attest*: string  # Attestation parameters (type=sbom,generator=image)
    --build-arg*: docker-kv  # Set build-time variables
    --build-context*: docker-kv  # Additional named build contexts (name=path|url)
    --builder: string@docker-builder-list.name  # Override the configured builder instance
    --cache-from*: string  # External cache sources
    --cache-to*: string  # Cache export destinations
    (
        --check  # Shorthand for --call=check
        | --call: string@[build check outline targets]  # Method for evaluating the build
    )*
    --cgroup-parent: string  # Parent cgroup for RUN instructions
    --compress  # Compress the build context using gzip (legacy builder)
    --cpu-period: int  # Limit CPU CFS period (legacy builder)
    --cpu-quota: int  # Limit CPU CFS quota (legacy builder)
    --cpu-shares(-c): int  # CPU shares (legacy builder)
    --cpuset-cpus: string  # CPUs in which to allow execution (legacy builder)
    --cpuset-mems: string  # MEMs in which to allow execution (legacy builder)
    --file(-f): path  # Name of the Dockerfile
    --force-rm  # Always remove intermediate containers (legacy builder)
    --iidfile: path  # Write the built image ID to a file
    --isolation: string@[default process hyperv]  # Container isolation technology (legacy builder)
    --label*: docker-kv  # Set metadata for the built image
    --load  # Shorthand for --output=type=docker
    --memory(-m): docker-bytes  # Memory limit (legacy builder)
    --memory-swap: docker-swap-bytes  # Memory + swap limit (legacy builder)
    --metadata-file: path  # Write build result metadata JSON to a file
    --network: string@[default none host]  # Networking mode for RUN instructions during build
    --no-cache  # Do not use cache when building the image
    --no-cache-filter*: string  # Do not cache the specified build stages
    --output(-o)*: string  # Output destination (type=local,dest=path)
    --platform*: list<docker-platform>  # Target platform(s) for the build
    --policy*: string  # Build policy configuration
    --progress: string@[auto quiet plain tty rawjson none]  # Type of progress output
    --provenance: string  # Shorthand for --attest=type=provenance
    --pull  # Always attempt to pull all referenced base images
    --push  # Shorthand for --output=type=registry
    --quiet(-q)  # Suppress build output and print image ID on success
    --resource*: docker-kv  # Resource limits for build containers (memory=2g)
    --rm  # Remove intermediate containers after a successful build (legacy builder)
    --sbom: string  # Shorthand for --attest=type=sbom
    --secret*: string  # Secret to expose to the build (id=mysecret[,src=path])
    --security-opt*: string  # Security options (legacy builder)
    --shm-size: docker-bytes  # Shared memory size for build containers
    --squash  # Squash newly built layers into a single layer (experimental)
    --ssh*: string  # SSH agent socket or keys to expose to the build
    --tag(-t)*: string  # Image name and optional tag (name[:tag])
    --target: string  # Target build stage to build
    --ulimit*: docker-ulimit  # Ulimit options (type=soft[:hard])
    --help  # Print usage
)

# Bake options
# (of `docker buildx bake` and `docker builder bake`)
type docker-bake-flags = (
    --allow*: string@[network.host security.insecure fs.read fs.write]  # Allow build to access specified resources
    --builder: string@docker-builder-list.name  # Override the configured builder instance
    (
        --check  # Shorthand for --call=check
        | --call: string@[build check outline targets]  # Method for evaluating the build
    )*
    --file(-f)*: path  # Build definition file (hcl, json, or compose yaml)
    --jobs(-j): string  # Target concurrency limit (N or mode[,parallel=N])
    --list: string@[targets variables]  # List targets or variables
    --load  # Shorthand for --set=*.output=type=docker
    --metadata-file: path  # Write bake result metadata JSON to a file
    --no-cache  # Do not use cache when building
    --policy*: string  # Global policy evaluation options
    --print  # Print the resolved options without building
    --progress: string@[auto quiet plain tty rawjson none]  # Type of progress output
    --provenance: string  # Shorthand for --set=*.attest=type=provenance
    --pull  # Always attempt to pull newer base images
    --push  # Shorthand for --set=*.output=type=registry
    --sbom: string  # Shorthand for --set=*.attest=type=sbom
    --set*: docker-kv  # Override target values (targetpattern.key=value)
    --var*: docker-kv  # Set a bake variable value (name=value)
    --help  # Print usage
)

# Swarm cluster options
# (of `docker swarm init` and `docker swarm update`)
type docker-swarm-cluster-flags = (
    --autolock  # Enable or update manager autolocking
    --cert-expiry: docker-duration  # Validity period for node certificates
    --dispatcher-heartbeat: docker-duration  # Dispatcher heartbeat period
    --external-ca*: string  # Specifications of external certificate signing endpoints
    --max-snapshots: int  # Number of additional Raft snapshots to retain
    --snapshot-interval: int  # Number of log entries between Raft snapshots
    --task-history-limit: int  # Task history retention limit
)

# Service options
# (of `docker service create` and `docker service update`)
type docker-service-common-flags = (
    --cap-add*: list<string@$DOCKER_CAPABILITIES>  # Add Linux capabilities
    --cap-drop*: list<string@$DOCKER_CAPABILITIES>  # Drop Linux capabilities
    --credential-spec: string  # Credential spec for managed service account (Windows)
    --detach(-d)  # Exit immediately instead of waiting for service convergence
    --endpoint-mode: string@[vip dnsrr]  # Endpoint mode (vip or dnsrr)
    --entrypoint: string  # Overwrite the default ENTRYPOINT of the image
    --health-cmd: string  # Command to run to check container health
    --health-interval: docker-duration  # Time between health checks
    --health-retries: int  # Consecutive failures needed to report unhealthy
    --health-start-interval: docker-duration  # Time between checks during start period
    --health-start-period: docker-duration  # Grace period before counting health retries
    --health-timeout: docker-duration  # Maximum time allowed for one health check
    --hostname: string  # Container hostname
    --init  # Run an init inside each service container
    --isolation: string@[default process hyperv]  # Service container isolation mode
    --limit-cpu: string  # Limit CPUs
    --limit-memory: docker-bytes  # Limit memory
    --limit-pids: int  # Limit maximum number of processes (0 for unlimited)
    --log-driver: string@$DOCKER_LOG_DRIVERS  # Logging driver for service
    --log-opt*: docker-kv  # Logging driver options
    --max-concurrent: int  # Number of job tasks to run concurrently
    --memory-swap: docker-swap-bytes  # Total memory + swap bytes (-1 for unlimited)
    --memory-swappiness: int  # Tune memory swappiness (0..100, -1 for default)
    --no-healthcheck  # Disable any container-specified HEALTHCHECK
    --no-resolve-image  # Do not query the registry to resolve image digest and platforms
    --oom-score-adj: int  # Tune host OOM preferences (-1000..1000)
    --quiet(-q)  # Suppress progress output
    --read-only  # Mount the container root filesystem as read-only
    --replicas: int  # Number of tasks
    --replicas-max-per-node: int  # Maximum number of tasks per node (0 for unlimited)
    --reserve-cpu: string  # Reserve CPUs
    --reserve-memory: docker-bytes  # Reserve memory
    --restart-condition: string@[none on-failure any]  # Restart when condition is met
    --restart-delay: docker-duration  # Delay between restart attempts
    --restart-max-attempts: int  # Maximum number of restarts before giving up
    --restart-window: docker-duration  # Window used to evaluate the restart policy
    --rollback-delay: docker-duration  # Delay between task rollbacks
    --rollback-failure-action: string@[pause continue]  # Action on rollback failure
    --rollback-max-failure-ratio: string  # Failure rate to tolerate during rollback
    --rollback-monitor: docker-duration  # Duration after each task rollback to monitor
    --rollback-order: string@[start-first stop-first]  # Rollback order
    --rollback-parallelism: int  # Max number of tasks rolled back simultaneously
    --stop-grace-period: docker-duration  # Time to wait before force killing a container
    --stop-signal: string@signals  # Signal to stop the container
    --tty(-t)  # Allocate a pseudo-TTY
    --update-delay: docker-duration  # Delay between task updates
    --update-failure-action: string@[pause continue rollback]  # Action on update failure
    --update-max-failure-ratio: string  # Failure rate to tolerate during update
    --update-monitor: docker-duration  # Duration after each task update to monitor
    --update-order: string@[start-first stop-first]  # Update order
    --update-parallelism: int  # Max number of tasks updated simultaneously
    --user(-u): docker-user  # Username or UID (name|uid[:group|gid])
    --with-registry-auth  # Send registry authentication details to swarm agents
    --workdir(-w): string  # Working directory inside the container
    --help  # Print usage
)

# --- docker ---------------------------------------------------------------------------------------

# Print the version or help instead of running a command.
@expand docker-shorthands
@example "Create an image from a specific container" "docker commit <container> <image>:<tag>"
@example "Apply a `CMD` Dockerfile instruction to the created image" 'docker commit -c "CMD <command>" <container> <image>:<tag>'
@example "Apply an `ENV` Dockerfile instruction to the created image" 'docker commit -c "ENV <name>=<value>" <container> <image>:<tag>'
@example "Create an image with a specific author in the metadata" 'docker commit -a "<author>" <container> <image>:<tag>'
@example "Create an image with a specific comment in the metadata" 'docker commit -m "<comment>" <container> <image>:<tag>'
@example "Create an image without pausing the container during commit" "docker commit -p false <container> <image>:<tag>"
@example "Display help" "docker commit --help"
@example "Copy a file or directory from the host to a container" "docker cp <path_to_file_or_directory_on_host> <container_name>:<path_to_file_or_directory_in_container>"
@example "Copy a file or directory from a container to the host" "docker cp <container_name>:<path_to_file_or_directory_in_container> <path_to_file_or_directory_on_host>"
@example "Copy a file or directory from the host to a container, following symlinks (copies the symlinked files directly, not the symlinks themselves)" "docker cp -L <path_to_symlink_on_host> <container_name>:<path_to_file_or_directory_in_container>"
@example "Inspect the changes to a container since it was created" "docker diff <container>"
@example "Display help" "docker diff --help"
@example "Enter an interactive shell session on an already-running container" "docker exec -it <container_name> <bin_bash>"
@example "Run a command in the background (detached) on a running container" "docker exec -d <container_name> <command>"
@example "Select the working directory for a given command to execute into" "docker exec -it -w <path_to_directory> <container_name> <command>"
@example "Run a command in background on existing container but keep `stdin` open" "docker exec -i -d <container_name> <command>"
@example "Set an environment variable in a running Bash session" "docker exec -it -e <variable_name>=<value> <container_name> <bin_bash>"
@example "Run a command as a specific user" "docker exec -u <user> <container_name> <command>"
@example "Print logs from a container" "docker logs <name_id>"
@example "Print logs and follow them" "docker logs <name_id> -f"
@example "Print last 5 lines" "docker logs <name_id> -n 5"
@example "Print logs and append them with timestamps" "docker logs <name_id> -t"
@example "Print logs from a certain point in time of container execution (i.e. 23m, 10s, 2013-01-02T13:23:37)" "docker logs <name_id> --until <time>"
@example "List all Docker containers (running and stopped)" "docker ps -a"
@example "Show the latest created container (includes all states)" "docker ps -l"
@example "Filter containers that contain a substring in their name" 'docker ps -f "name=<name>"'
@example "Filter containers that share a given image as an ancestor" 'docker ps -f "ancestor=<image>:<tag>"'
@example "Filter containers by exit status code" 'docker ps -f "exited=<code>" -a'
@example "Filter containers by status (created, running, removing, paused, exited, and dead)" 'docker ps -f "status=<status>"'
@example "Filter containers that mount a specific volume or have a volume mounted in a specific path" 'docker ps -f "volume=<path_to_directory>" --format "table \{\{.ID\}\}\t\{\{.Image\}\}\t\{\{.Names\}\}\t\{\{.Mounts\}\}"'
@example "Rename a container" "docker rename <container> <new_name>"
@example "Display help" "docker rename --help"
@example "Restart a container" "docker restart <container>"
@example "Restart multiple containers" "docker restart <container1> <container2>"
@example "Restart a container, waiting a specific number of seconds before forcibly killing it" "docker restart -t <seconds> <container>"
@example "Restart a container, sending a specific signal to stop it" "docker restart -s <signal> <container>"
@example "Display help" "docker restart --help"
@example "Remove containers" "docker rm <container1> <container2>"
@example "Force remove a container" "docker rm -f <container1> <container2>"
@example "Remove a container and its volumes" "docker rm -v <container>"
@example "Display help" "docker rm --help"
@example "Run command in a new container from a tagged image" "docker run <image_tag> <command>"
@example "Run command in a new container in background and display its ID" "docker run -d <image> <command>"
@example "Run command in a one-off container in interactive mode and pseudo-TTY" "docker run --rm -it <image> <command>"
@example "Run command in a new container with passed environment variables" "docker run -e '<variable>=<value>' -e <variable> <image> <command>"
@example "Run command in a new container with bind mounted volumes" "docker run -v /<path_to_host_directory>:/<path_to_container_directory> <image> <command>"
@example "Run command in a new container with published ports" "docker run -p <host_port>:<container_port> <image> <command>"
@example "Run command in a new container overwriting the entrypoint of the image" "docker run --entrypoint <command> <image>"
@example "Run command in a new container connecting it to a network" "docker run --network <network> <image>"
@example "Start a Docker container" "docker start <container>"
@example "Start a container, attaching `stdout` and `stderr`, and forwarding signals" "docker start -a <container>"
@example "Start one or more containers" "docker start <container1> <container2>"
@example "Display help" "docker start --help"
@example "Display a live stream for the statistics of all running containers" "docker stats"
@example "Display a live stream of statistics for one or more containers" "docker stats <container1> <container2>"
@example "Change the columns format to display container's CPU usage percentage" 'docker stats --format "\{\{.Name\}\}:\t\{\{.CPUPerc\}\}"'
@example "Display statistics for all containers (both running and stopped)" "docker stats -a"
@example "Disable streaming stats and only pull the current stats" "docker stats --no-stream"
@example "Stop a Docker container" "docker stop <container>"
@example "Stop a container, sending a specific signal to it" "docker stop -s <signal> <container>"
@example "Stop a container, waiting a specific number of seconds before forcibly killing it" "docker stop -t <seconds> <container>"
@example "Stop one or more containers" "docker stop <container1> <container2>"
@example "Display help" "docker stop --help"
@example "Display the running processes of a container" "docker top <container>"
@example "Display help" "docker top --help"
@example "Update restart policy to apply when a specific container exits" "docker update --restart <always_no_on-failure_unless-stopped> <container_name>"
@example "Update the policy to restart up to three times a specific container when it exits with non-zero exit status" "docker update --restart on-failure:3 <container_name>"
@example "Update the number of CPUs available to a specific container" "docker update --cpus <count> <container_name>"
@example "Update the memory limit in Megabytes for a specific container" "docker update -m <limit>M <container_name>"
@example "Update the maximum number of process IDs allowed inside a specific container (use `-1` for unlimited)" "docker update --pids-limit <count> <container_name>"
@example "Update the amount of memory in Megabytes a specific container can swap to disk (use `-1` for unlimited)" "docker update --memory-swap <limit>M <container_name>"
@example "Start one or more stopped containers" "docker start <container1_name> <container2_name>"
@example "Kill one or more running containers" "docker kill <container1_name> <container2_name>"
@example "Stop one or more running containers" "docker stop <container1_name> <container2_name>"
@example "Pause all processes within one or more containers" "docker pause <container1_name> <container2_name>"
@example "Export a container's filesystem as a `.tar` archive" "docker export <container_name>"
@example "Create a new image from a container's changes" "docker commit <container_name>"
@example "Load a Docker image from `stdin`" "open --raw <path_to_image_file_tar> | docker load"
@example "Load a Docker image from a specific file" "docker load -i <path_to_image_file_tar>"
@example "Load a Docker image from a specific file in quiet mode" "docker load -q -i <path_to_image_file_tar>"
@example "List all Docker images" "docker images"
@example "List all Docker images including intermediates" "docker images -a"
@example "List the output in quiet mode (only numeric IDs)" "docker images -q"
@example "List all Docker images not used by any container" "docker images -f dangling=true"
@example "List images that contain a substring in their name" 'docker images "<name>"'
@example "Download a specific Docker image" "docker pull <image>:<tag>"
@example "Download a specific Docker image in quiet mode" "docker pull -q <image>:<tag>"
@example "Download all tags of a specific Docker image" "docker pull -a <image>"
@example "Download a Docker images for a specific platform" "docker pull --platform <linux_amd64> <image>:<tag>"
@example "Display help" "docker pull --help"
@example "Remove one or more images given their names" "docker rmi <image1> <image2>"
@example "Force remove an image" "docker rmi -f <image>"
@example "Remove an image without deleting untagged parents" "docker rmi --no-prune <image>"
@example "Display help" "docker rmi --help"
@example "Save an image by redirecting `stdout` to a `.tar` archive" "docker save <image>:<tag> o> <path_to_file_tar>"
@example "Save an image to a `.tar` archive" "docker save -o <path_to_file_tar> <image>:<tag>"
@example "Save all tags of the image" "docker save -o <path_to_file_tar> <image_name>"
@example "Cherry-pick particular tags of an image to save" "docker save -o <path_to_file_tar> <image_name_tag1> <image_name_tag2>"
@example "Assign a name and tag to a specific image ID" "docker tag <image_id> <name>:<tag>"
@example "Assign a tag to a specific image" "docker tag <image>:<current_tag> <image>:<new_tag>"
@example "Display help" "docker tag"
@example "Show the history of a local Docker image" "docker history <image>"
@example "Start a container from an image, with a custom name" "docker run --name <container_name> <image>"
@example "Pull an image from a Docker registry" "docker pull <image>"
@example "Open an interactive tty with Bourne shell (`sh`) inside a running container" "docker exec -it <container_name> <sh>"
@example "Fetch and follow the logs of a container" "docker logs -f <container_name>"
@example "Start the docker daemon" "docker -d"
@example "Build a docker image" "docker build -t <image-tag-name> <path-of-Dockerfile>"
@example "Start a container with an interactive shell" "docker run -ti <image-name> /bin/bash"
@example "Run a docker container in the background" "docker run -d <image-name>"
@example '"shell" into a running container (docker-1.3+)' "docker exec -ti <container-name> bash"
@example "Copy files/folders between a container and your host" "docker cp foo.txt mycontainer:/foo.txt"
@example "Save image as tar archive" "docker save -o <archive-name>.tar <image-name>"
@example "Restore image from a saved tar archive" "docker load -i <archive-name>.tar"
@example "Push a docker image into dockerhub repository" "docker push <image-name>:<image-tag-name>"
@example "See the logs of a background or stopped container" "docker logs <container-id>"
@example "Publish a port of container on localhost" "docker run -p <localhost-port>:<container-port> <image-name>"
@example "Use a volume in the container" "docker run -v <volume-name>:<folder-path-in-container> <image>"
@example "Copy a file from the running container to host mechine" "docker cp <container-id>:<path/to/file> <host/copy/path>"
@example "Copy a file from host mechine to the running container" "docker cp <host/copy/path> <container-id>:<path/to/file>"
@example "Delete an image from the local image store" "docker rmi <image_id>"
@example "Build an image from the Dockerfile in the current directory and tag the image" "docker build -t <image>:<version> ."
@example "Pull an image from a registry" "docker pull <image>:<version>"
@example "Stop a running container through SIGTERM" "docker stop <container_id>"
@example "Stop a running container through SIGKILL" "docker kill <container_id>"
@example "Create a new bash process inside the container and connect it to the terminal" "docker exec -it <container_id> bash"
@example "Print the last lines of a container's logs" "docker logs --tail 100 <container_id> | less"
@example "Print the last lines of a container's logs and following its logs" "docker logs --tail 100 <container_id> -f"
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
    --context: string@docker-context-list.name  # Name of the context to connect to the daemon
    -c: string@docker-context-list.name  # Name of the context to use (short for --context)
    --debug  # Enable debug mode
    -D  # Enable debug mode (short for --debug)
    --host*: string  # Daemon socket(s) to connect to
    -H*: string  # Daemon socket(s) to connect to (short for --host)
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
@example "Start or stop an existing container" "docker container <start_stop> <container_name>"
export extern "docker container" [--help]

# Create and run a new container from an image
@at-most-one [--detach --attach]
@at-most-one [--rm --restart]
export extern "docker container run" [
    image: docker-image-ref  # Image to create the container from
    ...command: string@(remote image)  # Command and arguments to run inside the container
    --detach(-d)  # Run container in background and print container ID
    --detach-keys: string  # Override the key sequence for detaching a container
    --sig-proxy  # Proxy received signals to the process
    ...docker-container-create-flags
]

# Create a new container without starting it
@at-most-one [--rm --restart]
export extern "docker container create" [
    image: docker-image-ref  # Image to create the container from
    ...command: string@(remote image)  # Command and arguments for the container
    ...docker-container-create-flags
]

# Execute a command in a running container
export extern "docker container exec" [
    container: string@docker-container-list.name(state: running)  # Running container
    ...command: string@(remote container)  # Command and arguments to execute
    --detach(-d)  # Run command in the background
    --detach-keys: string  # Override the key sequence for detaching
    --env(-e)*: docker-env  # Set environment variables
    --env-file*: path  # Read environment variables from a file
    --interactive(-i)  # Keep STDIN open even if not attached
    --privileged  # Give extended privileges to the command
    --tty(-t)  # Allocate a pseudo-TTY
    --user(-u): docker-user  # Username or UID (name|uid[:group|gid])
    --workdir(-w): string  # Working directory inside the container
    --help  # Print usage
]

# List containers
@at-most-one [--quiet --format]
export extern "docker container ls(list ps)" [
    --all(-a)  # Show all containers (default shows only running)
    --filter(-f)*: docker-container-filter  # Filter output by key=value conditions
    --format: docker-format  # Format output ('table', 'json', or Go template)
    (
        --last(-n): int  # Show n last created containers (includes all states)
        | --latest(-l)  # Show the latest created container (includes all states)
    )*
    --no-trunc  # Do not truncate output
    --quiet(-q)  # Only display container IDs
    --size(-s)  # Display total file sizes
    --help  # Print usage
]

# Fetch the logs of a container
export extern "docker container logs" [
    container: string@docker-container-list.name  # Target container
    --details  # Show extra details provided to logs
    --follow(-f)  # Follow log output
    --since: string  # Show logs since timestamp or relative duration (e.g. 42m)
    --tail(-n): string  # Number of lines to show from the end of the logs (or 'all')
    --timestamps(-t)  # Show timestamps
    --until: string  # Show logs before a timestamp or relative time
    --help  # Print usage
]

# Stop one or more running containers
export extern "docker container stop" [
    ...containers: string@docker-container-list.name(state: running)  # Running containers to stop
    --signal(-s): string@signals  # Signal to send to the container
    --timeout(-t --time): int  # Seconds to wait before killing the container
    --help  # Print usage
]

# Restart one or more containers
export extern "docker container restart" [
    ...containers: string@docker-container-list.name  # Containers to restart
    --signal(-s): string@signals  # Signal to send to the container
    --timeout(-t --time): int  # Seconds to wait before killing the container
    --help  # Print usage
]

# Start one or more stopped containers
export extern "docker container start" [
    ...containers: string@docker-container-list.name(phase: stopped)  # Stopped containers to start
    --attach(-a)  # Attach STDOUT/STDERR and forward signals
    --checkpoint: string  # Restore from this checkpoint
    --checkpoint-dir: directory  # Custom checkpoint storage directory
    --detach-keys: string  # Override the key sequence for detaching
    --interactive(-i)  # Attach container STDIN
    --help  # Print usage
]

# Remove one or more containers
export extern "docker container rm(remove)" [
    ...containers: string@docker-container-list.name  # Containers to remove
    --force(-f)  # Force removal of a running container (uses SIGKILL)
    --link(-l)  # Remove the specified link
    --volumes(-v)  # Remove anonymous volumes associated with the container
    --help  # Print usage
]

# Kill one or more running containers
export extern "docker container kill" [
    ...containers: string@docker-container-list.name(state: running)  # Running containers to kill
    --signal(-s): string@signals  # Signal to send to the container
    --help  # Print usage
]

# Attach local standard input, output, and error streams to a running container
export extern "docker container attach" [
    container: string@docker-container-list.name(state: running)  # Running container
    --detach-keys: string  # Override the key sequence for detaching
    --no-stdin  # Do not attach STDIN
    --sig-proxy  # Proxy all received signals to the process
    --help  # Print usage
]

# Display the running processes of a container
export extern "docker container top" [
    container: string@docker-container-list.name(state: running)  # Running container
    ...ps_options: string  # Options passed to ps inside the container
    --help  # Print usage
]

# Display a live stream of container resource usage statistics
export extern "docker container stats" [
    ...containers: string@docker-container-list.name  # Containers to watch
    --all(-a)  # Show all containers (default shows only running)
    --format: docker-format  # Format output using a custom template
    --no-stream  # Disable streaming stats and only pull the first result
    --no-trunc  # Do not truncate output
    --help  # Print usage
]

# Copy files/folders between a container and the local filesystem
export extern "docker container cp" [
    source: docker-cp-path  # CONTAINER:SRC_PATH or local path (- for tar stdin)
    dest: docker-cp-path  # CONTAINER:DEST_PATH or local path (- for tar stdout)
    --archive(-a)  # Archive mode (copy all uid/gid information)
    --follow-link(-L)  # Always follow symlinks in SRC_PATH
    --quiet(-q)  # Suppress progress output during copy
    --help  # Print usage
]

# Pause all processes within one or more containers
export extern "docker container pause" [
    ...containers: string@docker-container-list.name(state: running)  # Running containers to pause
    --help  # Print usage
]

# Unpause all processes within one or more containers
export extern "docker container unpause" [
    ...containers: string@docker-container-list.name(state: paused)  # Paused containers to unpause
    --help  # Print usage
]

# List port mappings or a specific mapping for the container
export extern "docker container port" [
    container: string@docker-container-list.name  # Target container
    private_port?: [port: int ("/" protocol: string@$DOCKER_PROTOCOLS)?]  # PRIVATE_PORT[/PROTO]
    --help  # Print usage
]

# Rename a container
export extern "docker container rename" [
    container: string@docker-container-list.name  # Container to rename
    new_name: string  # New container name
    --help  # Print usage
]

# Inspect changes to files or directories on a container's filesystem
export extern "docker container diff" [
    container: string@docker-container-list.name  # Target container
    --help  # Print usage
]

# Export a container's filesystem as a tar archive
export extern "docker container export" [
    container: string@docker-container-list.name  # Target container
    --output(-o): path  # Write to a file instead of STDOUT
    --help  # Print usage
]

# Create a new image from a container's changes
export extern "docker container commit" [
    container: string@docker-container-list.name  # Source container
    repository?: string  # REPOSITORY[:TAG] for the new image
    --author(-a): string  # Author (e.g. "Jane Doe <jane@example.com>")
    --change(-c)*: string  # Apply Dockerfile instruction to the created image
    --message(-m): string  # Commit message
    --no-pause  # Disable pausing container during commit
    --pause(-p)  # Pause container during commit
    --help  # Print usage
]

# Update configuration of one or more containers
export extern "docker container update" [
    ...containers: string@docker-container-list.name  # Containers to update
    --blkio-weight: int  # Block IO relative weight (10..1000, or 0 to disable)
    --cpu-period: int  # Limit CPU CFS period
    --cpu-quota: int  # Limit CPU CFS quota
    --cpu-rt-period: int  # Limit CPU real-time period in microseconds
    --cpu-rt-runtime: int  # Limit CPU real-time runtime in microseconds
    --cpu-shares(-c): int  # CPU shares (relative weight)
    --cpus: string  # Number of CPUs
    --cpuset-cpus: string  # CPUs in which to allow execution (0-3, 0,1)
    --cpuset-mems: string  # MEMs in which to allow execution (0-3, 0,1)
    --kernel-memory: docker-bytes  # Kernel memory limit (deprecated)
    --memory(-m): docker-bytes  # Memory limit
    --memory-reservation: docker-bytes  # Memory soft limit
    --memory-swap: docker-swap-bytes  # Swap limit equal to memory + swap (-1 for unlimited)
    --pids-limit: int  # Tune container pids limit (-1 for unlimited)
    --restart: docker-restart  # Restart policy when the container exits
    --help  # Print usage
]

# Block until one or more containers stop, then print their exit codes
export extern "docker container wait" [
    ...containers: string@docker-container-list.name(state: running)  # Running containers to wait for
    --help  # Print usage
]

# Display detailed information on one or more containers
@example "Display detailed information on one or more containers" "docker container inspect <container1_name> <container2_name>"
export extern "docker container inspect" [
    ...containers: string@docker-container-list.name  # Containers to inspect
    --format(-f): docker-format  # Format output using a custom template
    --size(-s)  # Display total file sizes
    --help  # Print usage
]

# Remove all stopped containers
export extern "docker container prune" [
    --filter*: docker-prune-filter  # Filter values (until=<timestamp>, label=<key>=<val>)
    --force(-f)  # Do not prompt for confirmation
    --help  # Print usage
]

# --- Images ---------------------------------------------------------------------------------------

# Manage images
export extern "docker image" [--help]

# Build an image from a Dockerfile
@at-most-one [--quiet --progress]
export extern "docker image build" [
    context?: path  # Build context directory, URL, or - for stdin
    ...docker-build-flags
]

# List images
@at-most-one [--quiet --format]
@example "Only see all images id" "docker image ls -q"
export extern "docker image ls(list images)" [
    repository?: docker-image-ref  # Restrict to repository[:tag]
    --all(-a)  # Show all images (default hides intermediate images)
    --digests  # Show image digests
    --filter(-f)*: docker-image-filter  # Filter output based on conditions provided
    --format: docker-format  # Format output ('table', 'json', or Go template)
    --no-trunc  # Do not truncate output
    --quiet(-q)  # Only show image IDs
    --tree  # List multi-platform images as a tree
    --help  # Print usage
]

# Remove one or more images
@example "Remove an image" "docker image rm <image-name-or-id>"
@example "Remove an image" "docker image rm <image_id>"
export extern "docker image rm(remove rmi)" [
    ...images: string@docker-image-list.image  # Images to remove
    --force(-f)  # Force removal of the image
    --no-prune  # Do not delete untagged parent layers
    --platform*: list<docker-platform>  # Remove only the given platform variant(s)
    --help  # Print usage
]

# Download an image from a registry
@at-most-one [--all-tags --platform]
export extern "docker image pull" [
    image: docker-image-ref  # NAME[:TAG|@DIGEST]
    --all-tags(-a)  # Download all tagged images in the repository
    --disable-content-trust  # Skip image verification
    --platform: docker-platform  # Target platform if server is multi-platform capable
    --quiet(-q)  # Suppress verbose output
    --help  # Print usage
]

# Upload an image to a registry
@at-most-one [--all-tags --platform]
export extern "docker image push" [
    image: docker-image-ref  # NAME[:TAG]
    --all-tags(-a)  # Push all tags of an image to the repository
    --disable-content-trust  # Skip image signing
    --platform: docker-platform  # Push a platform-specific manifest
    --quiet(-q)  # Suppress verbose output
    --help  # Print usage
]

# Create a tag TARGET_IMAGE that refers to SOURCE_IMAGE
@example "Tag an image" "docker image tag <image-name>:<tag-name> <image-name>:<new-tag-name>"
export extern "docker image tag" [
    source: docker-image-ref  # SOURCE_IMAGE[:TAG]
    target: string  # TARGET_IMAGE[:TAG]
    --help  # Print usage
]

# Save one or more images to a tar archive
export extern "docker image save" [
    ...images: string@docker-image-list.image  # Images to save
    --output(-o): path  # Write to a file instead of STDOUT
    --platform*: list<docker-platform>  # Save only the given platform variant(s)
    --help  # Print usage
]

# Load an image from a tar archive or STDIN
export extern "docker image load" [
    --input(-i): path  # Read from tar archive file instead of STDIN
    --platform*: list<docker-platform>  # Load only the given platform variant(s)
    --quiet(-q)  # Suppress load output
    --help  # Print usage
]

# Import the contents from a tarball to create a filesystem image
export extern "docker image import" [
    file: path  # Tarball file, URL, or - for STDIN
    repository?: string  # REPOSITORY[:TAG] for the imported image
    --change(-c)*: string  # Apply Dockerfile instruction to the created image
    --message(-m): string  # Set commit message for imported image
    --platform: docker-platform  # Set platform if server is multi-platform capable
    --help  # Print usage
]

# Show the history of an image
@at-most-one [--quiet --format]
export extern "docker image history" [
    image: docker-image-ref  # Target image
    --format: docker-format  # Format output using a custom template
    --human(-H)  # Print sizes and dates in human-readable format
    --no-trunc  # Do not truncate output
    --platform: docker-platform  # Show history for the given platform
    --quiet(-q)  # Only show image IDs
    --help  # Print usage
]

# Display detailed information on one or more images
export extern "docker image inspect" [
    ...images: string@docker-image-list.image  # Images to inspect
    --format(-f): docker-format  # Format output using a custom template
    --platform: docker-platform  # Inspect a specific platform variant
    --help  # Print usage
]

# Remove unused images
@example "Delete all unused images (not just those without a tag)" "docker image prune -a"
export extern "docker image prune" [
    --all(-a)  # Remove all unused images, not just dangling ones
    --filter*: docker-prune-filter  # Filter values (until=<timestamp>, label=<key>=<val>)
    --force(-f)  # Do not prompt for confirmation
    --help  # Print usage
]

# --- Registries -----------------------------------------------------------------------------------

# Authenticate to a registry
@at-most-one [--password --password-stdin]
@example "Log into a registry with a specific username (user will be prompted for a password)" "docker login -u <username>"
@example "Log into a registry with username and password" "docker login -u <username> -p <password> <server>"
export extern "docker login" [
    server?: string@hosts  # Registry server (default: Docker Hub)
    --password(-p): string  # Password or Personal Access Token
    --password-stdin  # Read password or token from STDIN
    --username(-u): string  # Registry username
    --help  # Print usage
]

# Log out from a registry
export extern "docker logout" [
    server?: string@hosts  # Registry server (default: Docker Hub)
    --help  # Print usage
]

# Search Docker Hub for images
@example "Search for Docker images by name or keyword" "docker search <keyword>"
@example "Search for images and only show official ones" "docker search -f is-official=true <keyword>"
@example "Search for images and only show automated builds" "docker search -f is-automated=true <keyword>"
@example "Search for images with a minimum number of stars" "docker search -f stars=<number> <keyword>"
@example "Limit the number of results" "docker search --limit <number> <keyword>"
@example "Customize the output format" 'docker search -f "\{\{.Name\}\}: \{\{.Description\}\}" <keyword>'
export extern "docker search" [
    term: string  # Search term
    --filter(-f)*: docker-search-filter  # Filter output (stars=N, is-official=true, is-automated=true)
    --format: docker-format  # Format output using a Go template
    --limit: int  # Max number of search results
    --no-trunc  # Do not truncate output
    --help  # Print usage
]

# --- Networks -------------------------------------------------------------------------------------

# Manage networks
export extern "docker network" [--help]

# Create a network
@example "Create a user-defined network" "docker network create -d <driver_name> <network_name>"
@example "Create a specific network" 'docker network create "<network_name>"'
@example "Create new network" "docker network create <network_name>"
export extern "docker network create" [
    name: string  # Name of the new network
    --attachable  # Enable manual container attachment
    --aux-address*: docker-kv  # Auxiliary IPv4 or IPv6 addresses used by Network driver
    --config-from: string@docker-network-list.name  # Network from which to copy configuration
    --config-only  # Create a configuration-only network
    --driver(-d): string@[bridge overlay macvlan ipvlan host none]  # Driver to manage the network
    --gateway*: string  # IPv4 or IPv6 gateway for the master subnet
    --ingress  # Create swarm routing-mesh network
    --internal  # Restrict external access to the network
    --ip-range*: string  # Allocate container IP from a sub-range
    --ipam-driver: string  # IP Address Management driver
    --ipam-opt*: docker-kv  # Set IPAM driver-specific options
    --ipv4  # Enable or disable IPv4 address assignment
    --ipv6  # Enable or disable IPv6 address assignment
    --label*: docker-kv  # Set metadata on the network
    --opt(-o)*: docker-kv  # Set driver-specific options
    --scope: string@[local swarm global]  # Control the network's scope
    --subnet*: string  # Subnet in CIDR format
    --help  # Print usage
]

# List networks
@at-most-one [--quiet --format]
export extern "docker network ls(list)" [
    --filter(-f)*: docker-network-filter  # Filter values (driver=bridge, scope=local, ...)
    --format: docker-format  # Format output using a custom template
    --no-trunc  # Do not truncate network IDs
    --quiet(-q)  # Only display network IDs
    --help  # Print usage
]

# Remove one or more networks
@example "Remove one or more unused networks" "docker network rm <network_name1> <network_name2>"
export extern "docker network rm(remove)" [
    ...networks: string@docker-network-list.name  # Networks to remove
    --force(-f)  # Do not error if the network does not exist
    --help  # Print usage
]

# Display detailed information on one or more networks
@example "Display detailed information about one or more networks" "docker network inspect <network_name1> <network_name2>"
export extern "docker network inspect" [
    ...networks: string@docker-network-list.name  # Networks to inspect
    --format(-f): docker-format  # Format output using a custom template
    --verbose(-v)  # Verbose output for diagnostics
    --help  # Print usage
]

# Connect a container to a network
@example "Connect a container to a network using a name or ID" "docker network connect <network_name> <container_name_id>"
@example "Connect a specific container to a network" 'docker network connect "<network_id|name>" "<container_id|name>"'
export extern "docker network connect" [
    network: string@docker-network-list.name  # Target network
    container: string@docker-container-list.name  # Container to connect
    --alias*: string  # Add network-scoped alias for the container
    --driver-opt*: docker-kv  # Driver options for the network
    --gw-priority: int  # Highest gw-priority provides the default gateway
    --ip: string  # Static IPv4 address
    --ip6: string  # Static IPv6 address
    --link*: [container: string@docker-container-list.name (":" alias: string)?]  # Add link to another container
    --link-local-ip*: string  # Link-local address for the container
    --help  # Print usage
]

# Disconnect a container from a network
@example "Disconnect a container from a network" "docker network disconnect <network_name> <container_name_id>"
@example "Disconnect a specific container from network" 'docker network disconnect "<network_id|name>" "<container_id|name>"'
export extern "docker network disconnect" [
    network: string@docker-network-list.name  # Target network
    container: string@docker-container-list.name  # Container to disconnect
    --force(-f)  # Force the container to disconnect
    --help  # Print usage
]

# Remove all unused networks
export extern "docker network prune" [
    --filter*: docker-prune-filter  # Filter values (until=<timestamp>, label=<key>=<val>)
    --force(-f)  # Do not prompt for confirmation
    --help  # Print usage
]

# --- Volumes --------------------------------------------------------------------------------------

# Manage volumes
@example "Display help for a subcommand" "docker volume <subcommand> --help"
export extern "docker volume" [--help]

# Create a volume
@example "Create a volume" "docker volume create <volume_name>"
@example "Create a volume with a specific label" "docker volume create --label <label> <volume_name>"
@example "Create a `tmpfs` volume a size of 100 MiB and a uid of 1000" "docker volume create -o <type>=<tmpfs> -o <device>=<tmpfs> -o <o>=<size_100m_uid_1000> <volume_name>"
@example "Create a docker volume" "docker volume create <volume-name>"
export extern "docker volume create" [
    name?: string  # Name of the new volume
    --availability: string@[active pause drain]  # Cluster volume availability
    --driver(-d): string  # Volume driver name
    --group: string  # Cluster volume group
    --label*: docker-kv  # Set metadata for a volume
    --limit-bytes: docker-bytes  # Maximum size of the cluster volume
    --name: string  # Specify volume name via flag
    --opt(-o)*: docker-kv  # Set driver-specific options
    --required-bytes: docker-bytes  # Minimum size of the cluster volume
    --scope: string@[single multi]  # Cluster volume access scope
    --secret*: docker-kv  # Cluster volume secrets (key=secret)
    --sharing: string@[none readonly onewriter all]  # Cluster volume sharing mode
    --topology-preferred*: string  # Preferred topology for cluster volume
    --topology-required*: string  # Required topology for cluster volume
    --type: string@[block mount]  # Cluster volume access type
    --help  # Print usage
]

# List volumes
@at-most-one [--quiet --format]
export extern "docker volume ls(list)" [
    --cluster  # Display only cluster volumes
    --filter(-f)*: docker-volume-filter  # Filter values (dangling=true, driver=local, ...)
    --format: docker-format  # Format output using a custom template
    --quiet(-q)  # Only display volume names
    --help  # Print usage
]

# Remove one or more volumes
@example "Remove a volume" "docker volume rm <volume_name>"
export extern "docker volume rm(remove)" [
    ...volumes: string@docker-volume-list.name  # Volumes to remove
    --force(-f)  # Force removal of one or more volumes
    --help  # Print usage
]

# Display detailed information on one or more volumes
@example "Display information about a volume" "docker volume inspect <volume_name>"
@example "See information of a docker volume" "docker volume inspect <volume-name>"
export extern "docker volume inspect" [
    ...volumes: string@docker-volume-list.name  # Volumes to inspect
    --format(-f): docker-format  # Format output using a custom template
    --help  # Print usage
]

# Remove unused local volumes
export extern "docker volume prune" [
    --all(-a)  # Remove all unused volumes, not just anonymous ones
    --filter*: docker-prune-filter  # Filter values (label=<key>=<val>)
    --force(-f)  # Do not prompt for confirmation
    --help  # Print usage
]

# Update a volume (cluster volumes only)
export extern "docker volume update" [
    volume?: string@docker-volume-list.name  # Cluster volume to update
    --availability: string@[active pause drain]  # Cluster volume availability
    --help  # Print usage
]

# --- System ---------------------------------------------------------------------------------------

# Manage Docker
export extern "docker system" [--help]

# Show docker disk usage
@example "Show detailed information on disk usage" "docker system df -v"
export extern "docker system df" [
    --format: docker-format  # Format output using a custom template
    --verbose(-v)  # Show detailed information on space usage
    --help  # Print usage
]

# Remove unused data
@example "Remove unused data created more than a specified amount of time in the past" 'docker system prune --filter "until=<hours>h<minutes>m"'
@example "Remove all unused data" "docker system prune -a --volumes"
export extern "docker system prune" [
    --all(-a)  # Remove all unused images, not just dangling ones
    --filter*: docker-prune-filter  # Filter values (until=<timestamp>, label=<key>=<val>)
    --force(-f)  # Do not prompt for confirmation
    --volumes  # Prune anonymous volumes
    --help  # Print usage
]

# Display system-wide information
export extern "docker system info" [
    --format(-f): docker-format  # Format output using a custom template
    --help  # Print usage
]

# Get real-time events from the server
@example "Display real-time events from containers streamed as valid JSON Lines" r#'docker system events -f 'type=container' --format '\{\{json .\}\}''#
export extern "docker system events" [
    --filter(-f)*: docker-event-filter  # Filter events by condition (type=container, event=start, ...)
    --format: docker-format  # Format output using a custom template
    --since: string  # Show all events created since timestamp
    --until: string  # Stream events until this timestamp
    --help  # Print usage
]

# Return low-level information on Docker objects
@example "Display information about a container, image, or volume using a name or ID" "docker inspect <container_image_id>"
@example "Display a container's IP address" r#'docker inspect -f '\{\{range.NetworkSettings.Networks\}\}\{\{.IPAddress\}\}\{\{end\}\}' <container>'#
@example "Display the path to the container's log file" r#'docker inspect -f '\{\{.LogPath\}\}' <container>'#
@example "Display the image name of the container" r#'docker inspect -f '\{\{.Config.Image\}\}' <container>'#
@example "Display the configuration information as JSON" r#'docker inspect -f '\{\{json .Config\}\}' <container>'#
@example "Display all port bindings" r#'docker inspect -f '\{\{range $p, $conf := .NetworkSettings.Ports\}\} \{\{$p\}\} -> \{\{(index $conf 0).HostPort\}\} \{\{end\}\}' <container>'#
@example "Inspect a running container" "docker inspect <container-name> (or <container-id>)"
@example "Get the process ID for a container" "docker inspect --format {{.State.Pid}} <container-name-or-id>"
@example "List (and pretty-print) the current mounted volumes for a container" "docker inspect --format='{{json .Volumes}}' <container-id> | python -mjson.tool"
export extern "docker inspect" [
    ...objects: [(string@docker-container-list.name | string@docker-image-list.image | string@docker-network-list.name | string@docker-volume-list.name)]  # Objects to inspect
    --format(-f): docker-format  # Format output using a custom template
    --size(-s)  # Display total file sizes if the type is container
    --type: string@[config container image node network plugin secret service task volume]  # Only inspect objects of the given type
    --help  # Print usage
]

# Show the Docker version information
export extern "docker version" [
    --format(-f): docker-format  # Format output using a custom template
    --help  # Print usage
]

# --- Contexts -------------------------------------------------------------------------------------

# Manage contexts
export extern "docker context" [--help]

# Create a context
@example "Create a context using a specific Docker endpoint" 'docker context create <context_name> --docker "host=<tcp_remote-host_2375>"'
@example "Create a context based on the `$DOCKER_HOST` environment variable" "docker context create <context_name>"
export extern "docker context create" [
    context: string  # Name of the context to create
    --description: string  # Description of the context
    --docker: list<["host=" host: string | "ca=" ca: path | "cert=" cert: path | "key=" key: path | "skip-tls-verify=" skip-tls-verify: bool]>  # Set the docker endpoint configuration
    --from: string@docker-context-list.name  # Create context from an existing named context
    --help  # Print usage
]

# Export a context to a tar archive or STDOUT
export extern "docker context export" [
    context: string@docker-context-list.name  # Context to export
    file?: path  # Output archive path (- for STDOUT)
    --help  # Print usage
]

# Import a context from a tar or zip file
export extern "docker context import" [
    context: string  # Name for the imported context
    file: path  # Archive file path (- for STDIN)
    --help  # Print usage
]

# Display detailed information on one or more contexts
export extern "docker context inspect" [
    ...contexts: string@docker-context-list.name  # Contexts to inspect
    --format(-f): docker-format  # Format output using a custom template
    --help  # Print usage
]

# List contexts
@at-most-one [--quiet --format]
export extern "docker context ls(list)" [
    --format: docker-format  # Format output using a custom template
    --quiet(-q)  # Only show context names
    --help  # Print usage
]

# Remove one or more contexts
export extern "docker context rm(remove)" [
    ...contexts: string@docker-context-list.name  # Contexts to remove
    --force(-f)  # Force removal of a context in use
    --help  # Print usage
]

# Print the name of the current context
export extern "docker context show" [--help]

# Update a context
export extern "docker context update" [
    context: string@docker-context-list.name  # Context to update
    --description: string  # Description of the context
    --docker: list<["host=" host: string | "ca=" ca: path | "cert=" cert: path | "key=" key: path | "skip-tls-verify=" skip-tls-verify: bool]>  # Set the docker endpoint configuration
    --help  # Print usage
]

# Set the default docker context
@example "Switch to a context" "docker context use <context_name>"
export extern "docker context use" [
    context: string@docker-context-list.name  # Context to activate
    --help  # Print usage
]

# --- Manifests ------------------------------------------------------------------------------------

# Manage Docker image manifests and manifest lists
export extern "docker manifest" [--help]

# Add additional information to a local image manifest
export extern "docker manifest annotate" [
    manifest_list: docker-image-ref  # Local manifest list
    manifest: docker-image-ref  # Manifest to annotate
    --arch: string@[amd64 arm64 arm 386 ppc64le s390x riscv64]  # Set architecture
    --os: string@[linux windows darwin freebsd wasi]  # Set operating system
    --os-features*: string  # Set operating system feature
    --os-version: string  # Set operating system version
    --variant: string@[v8 v7 v6 v5]  # Set architecture variant
    --help  # Print usage
]

# Create a local manifest list for annotating and pushing to a registry
export extern "docker manifest create" [
    manifest_list: string  # Name of the manifest list to create
    ...manifests: docker-image-ref  # Component image manifests
    --amend(-a)  # Amend an existing manifest list
    --insecure  # Allow communication with an insecure registry
    --help  # Print usage
]

# Display an image manifest or manifest list
export extern "docker manifest inspect" [
    manifest_list: docker-image-ref  # Manifest or manifest list
    manifest?: docker-image-ref  # Specific manifest when inspecting a list
    --insecure  # Allow communication with an insecure registry
    --verbose(-v)  # Output additional info including layers and platform
    --help  # Print usage
]

# Push a manifest list to a repository
export extern "docker manifest push" [
    manifest_list: docker-image-ref  # Manifest list to push
    --insecure  # Allow push to an insecure registry
    --purge(-p)  # Remove the local manifest list after push
    --help  # Print usage
]

# Delete one or more manifest lists from local storage
export extern "docker manifest rm" [
    ...manifest_lists: docker-image-ref  # Manifest lists to delete
    --help  # Print usage
]

# --- Plugins --------------------------------------------------------------------------------------

# Manage plugins
export extern "docker plugin" [--help]

# Create a plugin from a rootfs and config.json directory
export extern "docker plugin create" [
    plugin: string  # Name for the new plugin
    plugin_data_dir: directory  # Directory containing config.json and rootfs
    --compress  # Compress the context using gzip
    --help  # Print usage
]

# Disable a plugin
export extern "docker plugin disable" [
    plugin: string@docker-plugin-list.name(enabled: true)  # Enabled plugin to disable
    --force(-f)  # Force disable of an active plugin
    --help  # Print usage
]

# Enable a plugin
export extern "docker plugin enable" [
    plugin: string@docker-plugin-list.name(enabled: false)  # Disabled plugin to enable
    --timeout: int  # HTTP client timeout in seconds
    --help  # Print usage
]

# Display detailed information on one or more plugins
export extern "docker plugin inspect" [
    ...plugins: string@docker-plugin-list.name  # Plugins to inspect
    --format(-f): docker-format  # Format output using a custom template
    --help  # Print usage
]

# Install a plugin
export extern "docker plugin install" [
    plugin: string  # Remote plugin reference
    ...settings: docker-assign  # Initial plugin KEY=VALUE settings
    --alias: string  # Local name for plugin
    --disable  # Do not enable the plugin on install
    --disable-content-trust  # Skip image verification
    --grant-all-permissions  # Grant all permissions required to run the plugin
    --help  # Print usage
]

# List plugins
@at-most-one [--quiet --format]
export extern "docker plugin ls(list)" [
    --filter(-f)*: docker-plugin-filter  # Filter values (enabled=true, capability=volumedriver)
    --format: docker-format  # Format output using a custom template
    --no-trunc  # Do not truncate output
    --quiet(-q)  # Only display plugin IDs
    --help  # Print usage
]

# Push a plugin to a registry
export extern "docker plugin push" [
    plugin: string@docker-plugin-list.name  # Plugin[:tag] to push
    --disable-content-trust  # Skip image signing
    --help  # Print usage
]

# Remove one or more plugins
export extern "docker plugin rm(remove)" [
    ...plugins: string@docker-plugin-list.name  # Plugins to remove
    --force(-f)  # Force removal of an active plugin
    --help  # Print usage
]

# Change settings for a plugin
export extern "docker plugin set" [
    plugin: string@docker-plugin-list.name  # Target plugin
    ...settings: docker-assign  # Plugin KEY=VALUE settings
    --help  # Print usage
]

# Upgrade an existing plugin
export extern "docker plugin upgrade" [
    plugin: string@docker-plugin-list.name  # Local plugin to upgrade
    remote?: string  # Remote plugin image reference
    --disable-content-trust  # Skip image verification
    --grant-all-permissions  # Grant all permissions required to run the plugin
    --skip-remote-check  # Do not check if remote matches existing plugin image
    --help  # Print usage
]

# --- Trust ----------------------------------------------------------------------------------------

# Manage trust on Docker images
export extern "docker trust" [--help]

# Return low-level information about keys and signatures
export extern "docker trust inspect" [
    ...images: docker-image-ref  # IMAGE[:TAG] references to inspect
    --pretty  # Print information in a human-friendly format
    --help  # Print usage
]

# Remove trust for an image
export extern "docker trust revoke" [
    image: docker-image-ref  # IMAGE[:TAG] to revoke trust for
    --yes(-y)  # Do not prompt for confirmation
    --help  # Print usage
]

# Sign an image
export extern "docker trust sign" [
    image: docker-image-ref  # IMAGE:TAG to sign
    --local  # Sign a locally tagged image
    --help  # Print usage
]

# Manage keys for signing Docker images
export extern "docker trust key" [--help]

# Generate and load a signing key-pair
export extern "docker trust key generate" [
    name: string  # Key name
    --dir: directory  # Directory to generate key in (default: current directory)
    --help  # Print usage
]

# Load a private key file for signing
export extern "docker trust key load" [
    keyfile: path  # Private key file to load
    --name: string  # Name for the loaded key
    --help  # Print usage
]

# Manage entities who can sign Docker images
export extern "docker trust signer" [--help]

# Add a signer
export extern "docker trust signer add" [
    name: string  # Signer name
    ...repositories: string  # Repositories to authorize the signer on
    --key*: path  # Path to the signer's public key file
    --help  # Print usage
]

# Remove a signer
export extern "docker trust signer remove" [
    name: string  # Signer name
    ...repositories: string  # Repositories to remove the signer from
    --force(-f)  # Do not prompt for confirmation
    --help  # Print usage
]

# --- Checkpoints ----------------------------------------------------------------------------------

# Manage checkpoints
export extern "docker checkpoint" [--help]

# Create a checkpoint from a running container
export extern "docker checkpoint create" [
    container: string@docker-container-list.name(state: running)  # Running container
    checkpoint: string  # Checkpoint name
    --checkpoint-dir: directory  # Custom checkpoint storage directory
    --leave-running  # Leave the container running after checkpoint
    --help  # Print usage
]

# List checkpoints for a container
export extern "docker checkpoint ls(list)" [
    container: string@docker-container-list.name  # Target container
    --checkpoint-dir: directory  # Custom checkpoint storage directory
    --help  # Print usage
]

# Remove a checkpoint
export extern "docker checkpoint rm(remove)" [
    container: string@docker-container-list.name  # Target container
    checkpoint: string@docker-checkpoint-list.name  # Checkpoint to remove
    --checkpoint-dir: directory  # Custom checkpoint storage directory
    --help  # Print usage
]

# --- Swarm ----------------------------------------------------------------------------------------

# Manage Swarm
export extern "docker swarm" [--help]

# Display and rotate the root CA
@example "Rotate the current CA certificate and display the new certificate" "docker swarm ca --rotate"
export extern "docker swarm ca" [
    --ca-cert: path  # PEM-formatted root CA certificate for the cluster
    --ca-key: path  # PEM-formatted root CA key for the cluster
    --cert-expiry: docker-duration  # Validity period for node certificates
    --detach(-d)  # Exit immediately instead of waiting for root rotation to converge
    --external-ca*: string  # External certificate signing endpoint specification
    --quiet(-q)  # Suppress progress output
    --rotate  # Rotate the swarm CA
    --help  # Print usage
]

# Initialize a swarm
export extern "docker swarm init" [
    --advertise-addr: string  # Advertised address (<ip|interface>[:port])
    --availability: string@[active pause drain]  # Availability of the node
    --data-path-addr: string  # Address or interface for data path traffic
    --data-path-port: int  # Port number for data path traffic (1024..49151)
    --default-addr-pool*: string  # Default address pool in CIDR format
    --default-addr-pool-mask-length: int  # Default address pool subnet mask length
    --force-new-cluster  # Force creation of a new cluster from current state
    --listen-addr: string  # Listen address (<ip|interface>[:port])
    ...docker-swarm-cluster-flags
    --help  # Print usage
]

# Join a swarm as a node and/or manager
@example "Join a new node to the cluster" "docker swarm join --token <token> <manager_node_url_2377>"
export extern "docker swarm join" [
    remote: string  # Manager HOST:PORT to join
    --advertise-addr: string  # Advertised address (<ip|interface>[:port])
    --availability: string@[active pause drain]  # Availability of the node
    --data-path-addr: string  # Address or interface for data path traffic
    --listen-addr: string  # Listen address (<ip|interface>[:port])
    --token: string  # Join token for entry into the swarm
    --help  # Print usage
]

# Manage join tokens
@example "Display the token to join a manager or a worker" "docker swarm join-token <worker_manager>"
export extern "docker swarm join-token" [
    role: string@[worker manager]  # Node role to inspect or rotate token for
    --quiet(-q)  # Only display token
    --rotate  # Rotate join token
    --help  # Print usage
]

# Leave the swarm
export extern "docker swarm leave" [
    --force(-f)  # Force this node to leave the swarm, ignoring warnings
    --help  # Print usage
]

# Unlock a locked swarm manager
export extern "docker swarm unlock" [--help]

# Manage the swarm unlock key
export extern "docker swarm unlock-key" [
    --quiet(-q)  # Only display token
    --rotate  # Rotate unlock key
    --help  # Print usage
]

# Update the swarm
@example "Change the valid period for node certificates" "docker swarm update --cert-expiry <hours>h<minutes>m<seconds>s"
export extern "docker swarm update" [
    ...docker-swarm-cluster-flags
    --help  # Print usage
]

# Manage Swarm nodes
export extern "docker node" [--help]

# Demote one or more nodes from manager in the swarm
@example "Demote one or more nodes from manager in the swarm" "docker node demote <node1> <node2> <node3>"
export extern "docker node demote" [
    ...nodes: string@docker-node-list.name  # Manager nodes to demote
    --help  # Print usage
]

# Promote one or more nodes to manager in the swarm
@example "Promote one or more nodes to manager in the swarm" "docker node promote <node1> <node2> <node3>"
export extern "docker node promote" [
    ...nodes: string@docker-node-list.name  # Worker nodes to promote
    --help  # Print usage
]

# Display detailed information on one or more nodes
@example "Display detailed information on one or more nodes" "docker node inspect <node1> <node2> <node3>"
export extern "docker node inspect" [
    ...nodes: string@docker-node-list.name  # Nodes to inspect (or 'self')
    --format(-f): docker-format  # Format output using a custom template
    --pretty  # Print information in a human-friendly format
    --help  # Print usage
]

# List nodes in the swarm
@at-most-one [--quiet --format]
export extern "docker node ls(list)" [
    --filter(-f)*: ["id=" id: string | "label=" label: string | "membership=" membership: string@[accepted pending] | "name=" name: string@docker-node-list.name | "node.label=" node_label: string | "role=" role: string@[manager worker]]  # Filter nodes
    --format: docker-format  # Format output using a custom template
    --quiet(-q)  # Only display node IDs
    --help  # Print usage
]

# List tasks running on one or more nodes
@at-most-one [--quiet --format]
@example "List tasks running on one or more nodes, defaults to the current node" "docker node ps <node1> <node2> <node3>"
export extern "docker node ps" [
    ...nodes: string@docker-node-list.name  # Nodes whose tasks to list (default: self)
    --filter(-f)*: docker-swarm-task-filter  # Filter tasks
    --format: docker-format  # Format output using a Go template
    --no-resolve  # Do not map IDs to Names
    --no-trunc  # Do not truncate output
    --quiet(-q)  # Only display task IDs
    --help  # Print usage
]

# Remove one or more nodes from the swarm
@example "Remove one or more nodes from the swarm" "docker node rm <node1> <node2> <node3>"
export extern "docker node rm(remove)" [
    ...nodes: string@docker-node-list.name  # Nodes to remove
    --force(-f)  # Force remove a node from the swarm
    --help  # Print usage
]

# Update a node
@example "Update metadata about a node, such as its availability, labels, or roles" "docker node update --<availability_role_label-add> <active_worker> <node1>"
export extern "docker node update" [
    node: string@docker-node-list.name  # Node to update
    --availability: string@[active pause drain]  # Availability of the node
    --label-add*: docker-kv  # Add or update a node label (key=value)
    --label-rm*: string  # Remove a node label if it exists
    --role: string@[worker manager]  # Role of the node
    --help  # Print usage
]

# Manage Swarm services
export extern "docker service" [--help]

# Create a new Swarm service
@example "Create a new service" "docker service create --name <service_name> <image>:<tag>"
export extern "docker service create" [
    image: docker-image-ref  # Service container image
    ...command: string@(remote image)  # Command and arguments for service tasks
    --config*: string@docker-config-list.name  # Swarm configs to expose to the service
    --constraint*: string  # Placement constraints (e.g. node.role==worker)
    --container-label*: docker-kv  # Labels applied to service containers
    --dns*: string  # Custom DNS servers
    --dns-option*: string  # Custom DNS options
    --dns-search*: string  # Custom DNS search domains
    --env(-e)*: docker-env  # Set environment variables
    --env-file*: path  # Read environment variables from a file
    --generic-resource*: docker-kv  # User-defined resources
    --group*: string@groups  # Supplementary user groups for service containers
    --host*: docker-host-ip  # Custom host-to-IP mappings (host:ip)
    --label(-l)*: docker-kv  # Service metadata labels
    --mode: string@[replicated global replicated-job global-job]  # Service scheduling mode
    --mount*: docker-mount  # Attach a filesystem mount to the service
    --name: string  # Service name
    --network*: docker-network-attachment  # Network attachments
    --placement-pref*: string  # Placement preference (e.g. spread=node.labels.rack)
    --publish(-p)*: string  # Publish a port as a node or ingress port
    --secret*: string@docker-secret-list.name  # Swarm secrets to expose to the service
    --sysctl*: docker-assign  # Sysctl options
    --ulimit*: docker-ulimit  # Ulimit options
    ...docker-service-common-flags
]

# Display detailed information on one or more services
@example "Display detailed information about one or more services" "docker service inspect <service_name_or_id1> <service_name_or_id2>"
export extern "docker service inspect" [
    ...services: string@docker-service-list.name  # Services to inspect
    --format(-f): docker-format  # Format output using a custom template
    --pretty  # Print information in a human-friendly format
    --help  # Print usage
]

# List services
@at-most-one [--quiet --format]
export extern "docker service ls(list)" [
    --filter(-f)*: ["id=" id: string | "label=" label: string | "mode=" mode: string@[replicated global replicated-job global-job] | "name=" name: string@docker-service-list.name]  # Filter services
    --format: docker-format  # Format output using a custom template
    --quiet(-q)  # Only display service IDs
    --help  # Print usage
]

# Fetch the logs of a service or task
export extern "docker service logs" [
    service: string@docker-service-list.name  # Service or task ID
    --details  # Show extra details provided to logs
    --follow(-f)  # Follow log output
    --no-resolve  # Do not map IDs to Names in output
    --no-task-ids  # Do not include task IDs in output
    --no-trunc  # Do not truncate output
    --raw  # Do not neatly format logs
    --since: string  # Show logs since timestamp or relative duration
    --tail(-n): string  # Number of lines to show from the end of the logs
    --timestamps(-t)  # Show timestamps
    --help  # Print usage
]

# List the tasks of one or more services
@at-most-one [--quiet --format]
@example "List the tasks of one or more services" "docker service ps <service_name_or_id1> <service_name_or_id2>"
export extern "docker service ps" [
    ...services: string@docker-service-list.name  # Services whose tasks to list
    --filter(-f)*: docker-swarm-task-filter  # Filter tasks
    --format: docker-format  # Format output using a Go template
    --no-resolve  # Do not map IDs to Names
    --no-trunc  # Do not truncate output
    --quiet(-q)  # Only display task IDs
    --help  # Print usage
]

# Remove one or more services
@example "Remove one or more services" "docker service rm <service_name_or_id1> <service_name_or_id2>"
export extern "docker service rm(remove)" [
    ...services: string@docker-service-list.name  # Services to remove
    --help  # Print usage
]

# Revert changes to a service's configuration
export extern "docker service rollback" [
    service: string@docker-service-list.name  # Service to roll back
    --detach(-d)  # Exit immediately instead of waiting for convergence
    --quiet(-q)  # Suppress progress output
    --help  # Print usage
]

# Scale one or multiple replicated services
@example "Scale to a specific number of replicas for a space-separated list of services" "docker service scale <service_name>=<count_of_replicas>"
export extern "docker service scale" [
    ...services: docker-service-scale  # SERVICE=REPLICAS targets
    --detach(-d)  # Exit immediately instead of waiting for convergence
    --help  # Print usage
]

# Update an existing Swarm service
export extern "docker service update" [
    service: string@docker-service-list.name  # Service to update
    --args: string  # Service command arguments list
    --config-add*: string@docker-config-list.name  # Add or update a Swarm config on the service
    --config-rm*: string@docker-config-list.name  # Remove a Swarm config
    --constraint-add*: string  # Add or update a placement constraint
    --constraint-rm*: string  # Remove a placement constraint
    --container-label-add*: docker-kv  # Add or update a container label
    --container-label-rm*: string  # Remove a container label by key
    --dns-add*: string  # Add or update a custom DNS server
    --dns-option-add*: string  # Add or update a DNS option
    --dns-option-rm*: string  # Remove a DNS option
    --dns-rm*: string  # Remove a custom DNS server
    --dns-search-add*: string  # Add or update a custom DNS search domain
    --dns-search-rm*: string  # Remove a DNS search domain
    --env-add*: docker-env  # Add or update an environment variable
    --env-rm*: string  # Remove an environment variable
    --force  # Force update even if no specification changes require it
    --generic-resource-add*: docker-kv  # Add a generic resource
    --generic-resource-rm*: string  # Remove a generic resource
    --group-add*: string@groups  # Add a supplementary user group
    --group-rm*: string@groups  # Remove a supplementary user group
    --host-add*: docker-host-ip  # Add a custom host-to-IP mapping (host:ip)
    --host-rm*: string  # Remove a custom host-to-IP mapping
    --image: docker-image-ref  # Updated service image reference
    --label-add*: docker-kv  # Add or update a service label
    --label-rm*: string  # Remove a service label by key
    --mount-add*: docker-mount  # Add or update a mount on the service
    --mount-rm*: string  # Remove a mount by its target path
    --network-add*: docker-network-attachment  # Add a network attachment
    --network-rm*: string@docker-network-list.name  # Remove a network attachment
    --placement-pref-add*: string  # Add a placement preference
    --placement-pref-rm*: string  # Remove a placement preference
    --publish-add*: string  # Add or update a published port
    --publish-rm*: string  # Remove a published port by target port
    --rollback  # Roll back to previous service specification
    --secret-add*: string@docker-secret-list.name  # Add or update a secret on the service
    --secret-rm*: string@docker-secret-list.name  # Remove a secret from the service
    --sysctl-add*: docker-assign  # Add or update a sysctl option
    --sysctl-rm*: string  # Remove a sysctl option
    --ulimit-add*: docker-ulimit  # Add or update a ulimit option
    --ulimit-rm*: string@$DOCKER_ULIMIT_TYPES  # Remove a ulimit option
    ...docker-service-common-flags
]

# Manage Swarm stacks
export extern "docker stack" [
    --orchestrator: string@[swarm all]  # Orchestrator to use
    --help  # Print usage
]

# Output the final merged and interpolated stack config
export extern "docker stack config" [
    --compose-file(-c)*: path  # Path to a Compose file, or - to read from STDIN
    --skip-interpolation  # Skip variable interpolation and output only merged config
    --help  # Print usage
]

# Deploy a new stack or update an existing stack
export extern "docker stack deploy(up)" [
    stack: string@docker-stack-list.name  # Stack name
    --compose-file(-c)*: path  # Path to a Compose file, or - to read from STDIN
    --detach(-d)  # Exit immediately instead of waiting for stack convergence
    --prune  # Prune services that are no longer referenced
    --quiet(-q)  # Suppress progress output
    --resolve-image: string@[always changed never]  # Query registry to resolve image digests
    --with-registry-auth  # Send registry authentication details to Swarm agents
    --help  # Print usage
]

# List stacks
export extern "docker stack ls(list)" [
    --format: docker-format  # Format output using a custom template
    --help  # Print usage
]

# List the tasks in the stack
@at-most-one [--quiet --format]
export extern "docker stack ps" [
    stack: string@docker-stack-list.name  # Target stack
    --filter(-f)*: docker-swarm-task-filter  # Filter tasks
    --format: docker-format  # Format output using a custom template
    --no-resolve  # Do not map IDs to Names
    --no-trunc  # Do not truncate output
    --quiet(-q)  # Only display task IDs
    --help  # Print usage
]

# Remove one or more stacks
export extern "docker stack rm(remove down)" [
    ...stacks: string@docker-stack-list.name  # Stacks to remove
    --detach(-d)  # Do not wait for stack removal
    --help  # Print usage
]

# List the services in the stack
@at-most-one [--quiet --format]
export extern "docker stack services" [
    stack: string@docker-stack-list.name  # Target stack
    --filter(-f)*: ["id=" id: string | "label=" label: string | "mode=" mode: string@[replicated global] | "name=" name: string]  # Filter services
    --format: docker-format  # Format output using a custom template
    --quiet(-q)  # Only display service IDs
    --help  # Print usage
]

# Manage Swarm secrets
export extern "docker secret" [--help]

# Create a secret from a file or STDIN
@example "Create a new secret from a file" "docker secret create <secret_name> <path_to_file>"
export extern "docker secret create" [
    secret: string  # Secret name
    file?: path  # Secret content file (- for STDIN)
    --driver(-d): string  # Secret driver
    --label(-l)*: docker-kv  # Secret labels
    --template-driver: string  # Template driver
    --help  # Print usage
]

# Display detailed information on one or more secrets
@example "Display detailed information on one or multiple secrets in a human friendly format" "docker secret inspect --pretty <secret_name1> <secret_name2>"
export extern "docker secret inspect" [
    ...secrets: string@docker-secret-list.name  # Secrets to inspect
    --format(-f): docker-format  # Format output using a custom template
    --pretty  # Print information in a human-friendly format
    --help  # Print usage
]

# List secrets
@at-most-one [--quiet --format]
export extern "docker secret ls(list)" [
    --filter(-f)*: ["id=" id: string | "label=" label: string | "name=" name: string@docker-secret-list.name]  # Filter secrets
    --format: docker-format  # Format output using a custom template
    --quiet(-q)  # Only display secret IDs
    --help  # Print usage
]

# Remove one or more secrets
@example "Remove one or more secrets" "docker secret rm <secret_name1> <secret_name2>"
export extern "docker secret rm(remove)" [
    ...secrets: string@docker-secret-list.name  # Secrets to remove
    --help  # Print usage
]

# Manage Swarm configs
export extern "docker config" [--help]

# Create a config from a file or STDIN
export extern "docker config create" [
    config: string  # Config name
    file: path  # Config content file (- for STDIN)
    --label(-l)*: docker-kv  # Config labels
    --template-driver: string  # Template driver
    --help  # Print usage
]

# Display detailed information on one or more configs
export extern "docker config inspect" [
    ...configs: string@docker-config-list.name  # Configs to inspect
    --format(-f): docker-format  # Format output using a custom template
    --pretty  # Print information in a human-friendly format
    --help  # Print usage
]

# List configs
@at-most-one [--quiet --format]
export extern "docker config ls(list)" [
    --filter(-f)*: ["id=" id: string | "label=" label: string | "name=" name: string@docker-config-list.name]  # Filter configs
    --format: docker-format  # Format output using a custom template
    --quiet(-q)  # Only display config IDs
    --help  # Print usage
]

# Remove one or more configs
export extern "docker config rm(remove)" [
    ...configs: string@docker-config-list.name  # Configs to remove
    --help  # Print usage
]

# --- Build ----------------------------------------------------------------------------------------

# Manage builds
export extern "docker builder" [
    --builder: string@docker-builder-list.name  # Override the configured builder instance
    --help  # Print usage
]

# Build from a file
export extern "docker builder bake" [
    ...targets: string  # Bake targets to build
    ...docker-bake-flags
]

# Start a build
@at-most-one [--quiet --progress]
export extern "docker builder build" [
    context?: path  # Build context directory, URL, or - for stdin
    ...docker-build-flags
]

# Remove build cache
export extern "docker builder prune" [
    --all(-a)  # Remove all unused build cache, not just dangling ones
    --filter*: docker-prune-filter  # Filter build cache entries
    --force(-f)  # Do not prompt for confirmation
    --keep-storage: docker-bytes  # Amount of disk space to keep for build cache
    --max-used-space: docker-bytes  # Maximum amount of disk space allowed for cache
    --min-free-space: docker-bytes  # Target amount of free disk space after pruning
    --reserved-space: docker-bytes  # Amount of disk space always reserved for cache
    --verbose  # Provide more verbose output
    --help  # Print usage
]

# Extended build capabilities with BuildKit
@global [--builder --debug]
export extern "docker buildx" [
    --builder: string@docker-builder-list.name  # Override the configured builder instance
    --debug(-D)  # Enable debug logging
    --timeout: docker-duration  # Timeout for loading builder status
    --help  # Print usage
]

# Build from a bake definition file
export extern "docker buildx bake(f)" [
    ...targets: string  # Bake targets to build
    ...docker-bake-flags
]

# Start a BuildKit build
@at-most-one [--quiet --progress]
@example "Build an image from the Dockerfile in the current directory" "docker buildx build ."
@example "Build an image and tag it" "docker buildx build -t <image_tag> ."
@example "Build an image using a specific Dockerfile" "docker buildx build -f <path_to_Dockerfile> ."
@example "Build an image passing build-time variables" "docker buildx build --build-arg <HTTP_PROXY_http_proxy_example_com> --build-arg <VERSION_1_0> ."
@example "Build an image without using the build cache" "docker buildx build --no-cache ."
@example "Build an image and load it into `docker images`" "docker buildx build --load -t <image_tag> ."
@example "Build for multiple platforms and push to a registry" "docker buildx build --platform <linux_amd64_linux_arm64> --push -t <registry_example_com_image_tag> ."
@example "Build a specific stage from a multi-stage Dockerfile" "docker buildx build --target <stage_name> -t <image_tag> ."
export extern "docker buildx build(b)" [
    context?: path  # Build context directory, URL, or - for stdin
    ...docker-build-flags
]

# Create a new builder instance
@example "Create a new builder instance with a specific name" "docker buildx create --name <builder_name>"
@example "Create a new builder instance and immediately set it as the current active builder" "docker buildx create --name <builder_name> --use"
@example "Create a new builder instance using a specific driver (defaults to `docker`)" "docker buildx create --driver <docker-container_kubernetes_remote>"
@example "Create a new builder instance with specific supported platforms" "docker buildx create --platform <linux_amd64_linux_arm64>"
@example "Append a new node to an existing builder" "docker buildx create --name <builder_name> --append <context_endpoint>"
@example "Create a new builder instance with specific BuildKit daemon flags" 'docker buildx create --buildkitd-flags "<--debug_--debugaddr_0_0_0_0_6666>"'
@example "Create a new builder instance and boot it immediately" "docker buildx create --name <builder_name> --bootstrap"
export extern "docker buildx create" [
    endpoint?: [(string@docker-context-list.name | string)]  # Docker context or endpoint URI
    --append  # Append a node to an existing builder instead of modifying it
    --bootstrap  # Boot builder after creation
    --buildkitd-config: path  # BuildKit daemon TOML config file
    --buildkitd-flags: string  # Flags for the BuildKit daemon
    --driver: string@[docker docker-container kubernetes remote]  # Builder driver to use
    --driver-opt*: docker-kv  # Options for the builder driver
    --leave  # Remove a node from builder instead of modifying it
    --name: string  # Builder instance name
    --node: string  # Create or modify node with given name
    --platform*: list<docker-platform>  # Fixed platforms for current node
    --use  # Set as the current builder instance
    --help  # Print usage
]

# Start Debug Adapter Protocol (DAP) debugger
export extern "docker buildx dap" [--help]

# Start Buildx monitor debugger
export extern "docker buildx debug" [
    --invoke: string  # Launch a monitor executing the specified command
    --on: string@[always error]  # When to launch the monitor
    --help  # Print usage
]

# Proxy current stdio streams to builder instance
export extern "docker buildx dial-stdio" [
    --platform: docker-platform  # Target platform used for node selection
    --progress: string@[auto plain rawjson tty]  # Type of progress output
    --help  # Print usage
]

# Show BuildKit disk usage
@example "Filter output based on a specific condition" 'docker buildx du --filter "<description_golang>"'
@example "Show verbose output" "docker buildx du --verbose"
@example "Format the output using a Go template" 'docker buildx du --format "table \{\{.ID\}\}    \{\{.Description\}\}"'
@example "Pretty print output as JSON with `jq` command" "docker buildx du --format json | jq ."
@example "Inspect the disk usage of a specific builder" "docker buildx du --builder <builder_name>"
export extern "docker buildx du" [
    --filter*: docker-kv  # Filter cache records
    --format: docker-format  # Format output
    --verbose  # Shorthand for --format=pretty
    --help  # Print usage
]

# Inspect current or named builder instance
@example "Inspect a specific builder instance by name" "docker buildx inspect <builder_name>"
@example "Ensure the builder is running before inspecting" "docker buildx inspect --bootstrap"
@example "Override the default timeout for loading builder status (default: 20 seconds)" "docker buildx inspect --timeout <seconds>"
export extern "docker buildx inspect" [
    name?: string@docker-builder-list.name  # Builder instance name
    --bootstrap  # Ensure builder has booted before inspecting
    --help  # Print usage
]

# Install buildx as a 'docker builder' alias (deprecated)
export extern "docker buildx install" [--help]

# Uninstall the 'docker builder' alias (deprecated)
export extern "docker buildx uninstall" [--help]

# List builder instances
@example "Format the output using a Go template" 'docker buildx ls --format "\{\{.NAME\}\}: \{\{.DriverEndpoint\}\}"'
export extern "docker buildx ls" [
    --format: docker-format  # Format output
    --no-trunc  # Do not truncate output
    --help  # Print usage
]

# Remove build cache
@example "Remove cache records based on a specific filter" 'docker buildx prune --filter "<type_source_local>"'
@example "Remove the least recently used cache records until the cache size is below a specific limit" "docker buildx prune --max-used-space <128mb>"
@example "Remove the least recently used cache records until a specific amount of free disk space is available" "docker buildx prune --reserved-space <2gb>"
export extern "docker buildx prune" [
    --all(-a)  # Include internal/frontend images
    --filter*: docker-prune-filter  # Filter build cache records
    --force(-f)  # Do not prompt for confirmation
    --keep-storage: docker-bytes  # Amount of disk space to keep for cache
    --max-used-space: docker-bytes  # Maximum disk space allowed to keep for cache
    --min-free-space: docker-bytes  # Target free disk space after pruning
    --reserved-space: docker-bytes  # Disk space always reserved for cache
    --verbose  # Provide more verbose output
    --help  # Print usage
]

# Remove one or more builder instances
@example "Remove a builder instance" "docker buildx rm <builder_name>"
@example "Remove all inactive builders" "docker buildx rm --all-inactive"
@example "Remove all inactive builders without prompting for confirmation" "docker buildx rm --all-inactive -f"
export extern "docker buildx rm" [
    ...names: string@docker-builder-list.name  # Builder instances to remove
    --all-inactive  # Remove all inactive builders
    --force(-f)  # Do not prompt for confirmation
    --keep-daemon  # Keep the BuildKit daemon running
    --keep-state  # Keep BuildKit state volume
    --help  # Print usage
]

# Stop builder instance
@example "Stop a specific builder instance" "docker buildx stop <builder_name>"
export extern "docker buildx stop" [
    name?: string@docker-builder-list.name  # Builder instance to stop
    --help  # Print usage
]

# Set the current builder instance
@example "Set a specific builder instance as the current one" "docker buildx use <builder_name>"
@example "Set a builder as the default for the current context" "docker buildx use --default <builder_name>"
@example "Set a builder and persist the changes across contexts" "docker buildx use --global <builder_name>"
export extern "docker buildx use" [
    name: string@docker-builder-list.name  # Builder instance to use
    --default  # Set builder as default for current context
    --global  # Builder persists across context changes
    --help  # Print usage
]

# Show buildx version information
export extern "docker buildx version" [--help]

# Commands to work on images in registry
export extern "docker buildx imagetools" [--help]

# Create a new multi-platform image in a registry from source images
@example "Create a multi-platform image from existing single-platform images in a registry" "docker buildx imagetools create -t <image_tag> <image_tag_amd64> <image_tag_arm64>"
@example "Copy an image to another tag or registry without pulling it" "docker buildx imagetools create -t <registry_example_com_image_tag> <image_tag>"
@example "Show the resulting manifest without pushing it" "docker buildx imagetools create --dry-run -t <image_tag> <source_image1_tag> <source_image2_tag>"
@example "Append new sources to an existing multi-platform image" "docker buildx imagetools create --append -t <image_tag> <source_image_tag>"
@example "Create an image with only specific platforms of a multi-platform source image" "docker buildx imagetools create -p <linux_amd64_linux_arm64> -t <image_tag> <source_image_tag>"
export extern "docker buildx imagetools create" [
    ...sources: docker-image-ref  # Source image references or descriptors
    --annotation*: docker-kv  # Add annotation to the image
    --append  # Append to an existing manifest
    --dry-run  # Show final image manifest instead of pushing
    --file(-f)*: path  # Read source descriptor from file
    --metadata-file: path  # Write result metadata to file
    --platform(-p)*: list<docker-platform>  # Filter specified platforms of target image
    --prefer-index  # Output an image index even when only a single source is given
    --progress: string@[auto none plain rawjson tty]  # Type of progress output
    --tag(-t)*: string  # Set reference for new image
    --help  # Print usage
]

# Show details of an image in a registry
@example "Show details of an image in a registry, including its platforms" "docker buildx imagetools inspect <image_tag>"
@example "Show the raw JSON manifest of an image" "docker buildx imagetools inspect --raw <image_tag>"
@example "Show the manifest of an image as JSON using a Go template" 'docker buildx imagetools inspect --format "\{\{json .Manifest\}\}" <image_tag>'
export extern "docker buildx imagetools inspect" [
    name: docker-image-ref  # Image reference to inspect
    --format: docker-format  # Format output using a Go template
    --raw  # Show original unformatted JSON manifest
    --help  # Print usage
]

# Commands to work on build records
export extern "docker buildx history" [--help]

# List build records
@example "List only failed builds" "docker buildx history ls --filter status=error"
export extern "docker buildx history ls" [
    --filter*: docker-kv  # Filter build records (e.g. status=error)
    --format: docker-format  # Format output
    --local  # List records for current repository only
    --no-trunc  # Do not truncate output
    --help  # Print usage
]

# Inspect a build record
@example "Show details of a build in a specific format" "docker buildx history inspect <build_id> --format <pretty_json>"
export extern "docker buildx history inspect" [
    ref?: string  # Build record ref
    --format: docker-format  # Format output
    --help  # Print usage
]

# Inspect a build record attachment
export extern "docker buildx history inspect attachment" [
    ref?: string  # Build record ref
    digest?: string  # Attachment digest
    --platform: docker-platform  # Platform of attachment
    --type: string  # Type of attachment
    --help  # Print usage
]

# Print the logs of a build record
@example "Print the logs of the build before the most recent one" "docker buildx history logs ^1"
export extern "docker buildx history logs" [
    ref?: string  # Build record ref
    --progress: string@[plain rawjson tty]  # Type of progress output
    --help  # Print usage
]

# Open a build record in Docker Desktop
export extern "docker buildx history open" [
    ref?: string  # Build record ref
    --help  # Print usage
]

# Remove build records
@example "Remove specific build records" "docker buildx history rm <build_id1> <build_id2>"
@example "Remove all build records of the current builder" "docker buildx history rm --all"
export extern "docker buildx history rm" [
    ...refs: string  # Build record refs
    --all  # Remove all build records
    --help  # Print usage
]

# Show the OpenTelemetry trace of a build record
export extern "docker buildx history trace" [
    ref?: string  # Build record ref
    --addr: string  # Address to bind the trace UI server
    --compare: string  # Compare with another build record
    --help  # Print usage
]

# Export build records into a bundle
@example "Export a build record to a file" "docker buildx history export <build_id> -o <path_to_file_dockerbuild>"
export extern "docker buildx history export" [
    ...refs: string  # Build record refs
    --all  # Export all build records for the builder
    --finalize  # Ensure build records are finalized before exporting
    --output(-o): path  # Output bundle file path
    --help  # Print usage
]

# Import build records into Docker Desktop
export extern "docker buildx history import" [
    input?: path  # Input file or - for STDIN
    --file(-f)*: path  # Import from file path(s)
    --help  # Print usage
]

# Commands for working with build policies
export extern "docker buildx policy" [--help]

# Evaluate policy for a build source
export extern "docker buildx policy eval" [
    source: string  # Source path or URL
    --fields*: string  # Fields to evaluate
    --file(-f): path  # Policy filename to evaluate
    --platform: docker-platform  # Target platform for policy evaluation
    --print  # Print policy output
    --help  # Print usage
]

# Run build policy tests
export extern "docker buildx policy test" [
    path: path  # Policy path to test
    --filename: string  # Name of the Dockerfile to validate
    --run: string  # Run only tests matching this substring
    --help  # Print usage
]

# Replay a build from its provenance
@global [--secret --ssh --platform --progress]
export extern "docker buildx replay" [
    --platform*: list<docker-platform>  # Platform of the subject to replay
    --progress: string@[auto plain tty quiet rawjson]  # Type of progress output
    --secret*: string  # Secret to expose to the replayed build
    --ssh*: string  # SSH agent socket or keys to expose
    --help  # Print usage
]

# Rebuild an image from provenance and pinned materials
export extern "docker buildx replay build" [
    subject: string  # Subject artifact or image to replay
    --dry-run  # Print replay plan without solving or exporting
    --format: string@[pretty json]  # Format dry-run output
    --load  # Shorthand for --output=type=docker
    --output(-o)*: string  # Output destination (type=local,dest=path)
    --push  # Shorthand for --output=type=registry,unpack=false
    --replay-mode: string@[materials frontend]  # Replay mode
    --tag(-t)*: string  # Image identifier for replayed image
    --help  # Print usage
]

# Export replay inputs for a subject as a reusable materials store
export extern "docker buildx replay snapshot" [
    subject: string  # Subject to snapshot
    --dry-run  # Print JSON snapshot plan without writing output
    --include-materials  # Include material content in the snapshot
    --help  # Print usage
]

# Replay a subject and compare the result against the original artifact
export extern "docker buildx replay verify" [
    subject: string  # Subject to verify
    --compare: string@[digest artifact]  # Comparison mode
    --output(-o)*: string  # Output destination for verification result (VSA)
    --help  # Print usage
]

# --- Compose --------------------------------------------------------------------------------------

# Define and run multi-container applications
@global [--dry-run]
@example "Stop and remove containers using an alternate compose file" "docker compose -f <path_to_config> down"
@example "Stop services defined in a specific compose file" "docker compose -f <path_to_compose_file> stop"
@example "Start services with custom compose file" "docker compose -f <path_to_config> up"
@example "Start all containers by specifying a project name and using an alternate compose file" "docker compose -p <project_name> -f <path_to_file> up"
export extern "docker compose" [
    --all-resources  # Include all resources, even those not used by services
    --ansi: string@[never always auto]  # Control when to print ANSI control characters
    --compatibility  # Run compose in backward compatibility mode
    --dry-run  # Execute command in dry run mode
    --env-file*: path  # Specify alternate environment file(s)
    --file(-f)*: path  # Compose configuration file(s)
    --parallel: int  # Max parallelism (-1 for unlimited)
    --profile*: string@docker-compose-profiles.profile  # Enable a compose profile
    --progress: string@[auto tty plain json quiet]  # Type of progress output
    --project-directory: directory  # Alternate working directory for the project
    --project-name(-p): string  # Compose project name
    --help  # Print usage
]

# Attach local standard input, output, and error streams to a service's running container
export extern "docker compose attach" [
    service: string@docker-compose-services.service  # Target service
    --detach-keys: string  # Override the key sequence for detaching
    --index: int  # Container index if the service has multiple replicas
    --no-stdin  # Do not attach STDIN
    --sig-proxy  # Proxy all received signals to the process
    --help  # Print usage
]

# Experimental commands
export extern "docker compose alpha" [--help]

# Convert compose files into another model
export extern "docker compose bridge" [--help]

# Convert compose files to Kubernetes manifests, Helm charts, or another model
export extern "docker compose bridge convert" [
    --output(-o): directory  # Output directory for converted resources
    --templates: directory  # Directory containing transformation templates
    --transformation(-t)*: string  # Transformation image(s) to apply
    --yes(-y)  # Assume yes to overwrite prompts
    --help  # Print usage
]

# Manage Compose bridge transformation images
export extern "docker compose bridge transformations" [--help]

# List available transformation images
@at-most-one [--quiet --format]
export extern "docker compose bridge transformations list" [
    --format: string@[table json]  # Output format
    --quiet(-q)  # Only display transformer names
    --help  # Print usage
]

# Create a new transformation
export extern "docker compose bridge transformations create" [
    path: directory  # Destination directory for transformation
    --from(-f): string  # Existing transformation image to copy from
    --help  # Print usage
]

# Build or rebuild services
export extern "docker compose build" [
    ...services: string@docker-compose-services.service  # Services to build
    --build-arg*: docker-kv  # Set build-time variables for services
    --builder: string@docker-builder-list.name  # Builder instance to use
    --check  # Check build configuration without building
    --memory(-m): docker-bytes  # Memory limit for the build container
    --no-cache  # Do not use cache when building
    --print  # Print equivalent Buildx bake file
    --provenance: string  # Add a provenance attestation
    --pull  # Always attempt to pull a newer version of the image
    --push  # Push service images after building
    --quiet(-q)  # Suppress build output
    --sbom: string  # Add an SBOM attestation
    --ssh: string  # SSH authentications used when building service images
    --with-dependencies  # Also build dependencies transitively
    --help  # Print usage
]

# Create a new image from a service container's changes
export extern "docker compose commit" [
    service: string@docker-compose-services.service  # Target service
    repository?: string  # REPOSITORY[:TAG] for the new image
    --author(-a): string  # Author string
    --change(-c)*: string  # Apply Dockerfile instruction to the created image
    --index: int  # Container index if the service has multiple replicas
    --message(-m): string  # Commit message
    --pause(-p)  # Pause container during commit
    --help  # Print usage
]

# Parse, resolve, and render compose file in canonical format
export extern "docker compose config(convert)" [
    ...services: string@docker-compose-services.service  # Restrict rendered config to these services
    --environment  # Print environment used for interpolation
    --format: string@[yaml json]  # Output format
    --hash: string  # Print service config hash, one per line
    --images  # Print image names, one per line
    --lock-image-digests  # Produce an override file pinning image digests
    --models  # Print model names, one per line
    --networks  # Print network names, one per line
    --no-consistency  # Do not check model consistency
    --no-env-resolution  # Do not resolve service env files
    --no-interpolate  # Do not interpolate environment variables
    --no-normalize  # Do not normalize compose model
    --no-path-resolution  # Do not resolve file paths
    --output(-o): path  # Save rendered output to file
    --profiles  # Print profile names, one per line
    --quiet(-q)  # Only validate configuration without printing
    --resolve-image-digests  # Pin image tags to digests
    --services  # Print service names, one per line
    --variables  # Print model variables and default values
    --volumes  # Print volume names, one per line
    --help  # Print usage
]

# Copy files/folders between a service container and the local filesystem
export extern "docker compose cp" [
    source: docker-compose-cp-path  # SERVICE:SRC_PATH or local path
    dest: docker-compose-cp-path  # SERVICE:DEST_PATH or local path
    --all  # Include containers created by `compose run`
    --archive(-a)  # Archive mode (copy all uid/gid information)
    --follow-link(-L)  # Always follow symlinks in SRC_PATH
    --index: int  # Container index if the service has multiple replicas
    --help  # Print usage
]

# Create containers for services without starting them
@at-most-one [--build --no-build]
@at-most-one [--force-recreate --no-recreate]
export extern "docker compose create" [
    ...services: string@docker-compose-services.service  # Services to create
    --build  # Build images before creating containers
    --force-recreate  # Recreate containers even if config and image haven't changed
    --no-build  # Do not build an image, even if missing
    --no-recreate  # Do not recreate existing containers
    --pull: string@[always missing never build]  # Pull image policy
    --quiet-pull  # Pull without printing progress information
    --remove-orphans  # Remove containers for services not defined in the Compose file
    --scale*: docker-compose-scale  # Scale SERVICE to NUM instances (SERVICE=NUM)
    --yes(-y)  # Assume yes to all prompts
    --help  # Print usage
]

# Stop and remove containers and networks
@example "Stop and remove containers, networks, and all images used by services" "docker compose down --rmi all"
@example "Stop and remove containers, networks, and only images without a custom tag" "docker compose down --rmi local"
@example "Stop and remove containers, networks, and all volumes" "docker compose down -v"
@example "Stop and remove everything including orphaned containers" "docker compose down --remove-orphans"
@example "Stop and remove containers with a custom timeout in seconds" "docker compose down -t <timeout>"
@example "Remove containers for services not defined in the Compose file" "docker compose down --remove-orphans -v"
@example "Stop and remove all containers, networks, images, and volumes" "docker compose down --rmi all -v"
export extern "docker compose down" [
    ...services: string@docker-compose-services.service  # Services to stop and remove
    --remove-orphans  # Remove containers for services not defined in the Compose file
    --rmi: string@[all local]  # Remove images used by services
    --timeout(-t): int  # Shutdown timeout in seconds
    --volumes(-v)  # Remove named and anonymous volumes
    --help  # Print usage
]

# Receive real-time events from service containers
export extern "docker compose events" [
    ...services: string@docker-compose-services.service  # Services to stream events for
    --json  # Output events as a stream of JSON objects
    --since: string  # Show all events created since timestamp
    --until: string  # Stream events until this timestamp
    --help  # Print usage
]

# Execute a command in a running service container
export extern "docker compose exec" [
    service: string@docker-compose-services.service  # Target service
    ...command: string@(remote service)  # Command and arguments to execute
    --detach(-d)  # Run command in the background
    --env(-e)*: docker-env  # Set environment variables
    --index: int  # Container index if the service has multiple replicas
    --no-tty(-T)  # Disable pseudo-TTY allocation
    --privileged  # Give extended privileges to the process
    --user(-u): docker-user  # Run command as this user
    --workdir(-w): string  # Working directory inside the container
    --help  # Print usage
]

# Export a service container's filesystem as a tar archive
export extern "docker compose export" [
    service: string@docker-compose-services.service  # Target service
    --index: int  # Container index if the service has multiple replicas
    --output(-o): path  # Write to a file instead of STDOUT
    --help  # Print usage
]

# Generate a Compose file from existing containers (experimental)
export extern "docker compose alpha generate" [
    ...containers: string@docker-container-list.name  # Containers to include
    --format: string@[yaml json]  # Output format
    --name: string  # Project name to set in the Compose file
    --project-dir: directory  # Directory to use for the project
    --help  # Print usage
]

# List images used by the created containers
@at-most-one [--quiet --format]
export extern "docker compose images" [
    ...services: string@docker-compose-services.service  # Services whose images to list
    --format: string@[table json]  # Output format
    --quiet(-q)  # Only display image IDs
    --help  # Print usage
]

# Force stop service containers
export extern "docker compose kill" [
    ...services: string@docker-compose-services.service  # Services to kill
    --remove-orphans  # Remove containers for services not defined in the Compose file
    --signal(-s): string@signals  # Signal to send to the container
    --help  # Print usage
]

# View output from service containers
@example "View logs for a specific service" "docker compose logs <service_name>"
@example "View logs and follow new output (like `tail --follow`)" "docker compose logs -f"
@example "View logs with timestamps" "docker compose logs -t"
@example "View only the last `n` lines of logs for each container" "docker compose logs -n <n>"
@example "View logs from a specific time onwards" "docker compose logs --since <timestamp>"
@example "View logs until a specific time" "docker compose logs --until <timestamp>"
@example "View logs for multiple specific services" "docker compose logs <service1> <service2>"
@example "Follow logs for a specific container" "docker compose logs -f <container_name>"
export extern "docker compose logs" [
    ...services: string@docker-compose-services.service  # Services whose logs to show
    --follow(-f)  # Follow log output
    --index: int  # Container index if the service has multiple replicas
    --no-color  # Produce monochrome output
    --no-log-prefix  # Do not print service prefix in logs
    --since: string  # Show logs since timestamp or relative duration
    --tail(-n): string  # Number of lines to show from the end of the logs
    --timestamps(-t)  # Show timestamps
    --until: string  # Show logs before a timestamp or relative time
    --help  # Print usage
]

# List running compose projects
@at-most-one [--quiet --format]
export extern "docker compose ls" [
    --all(-a)  # Show all stopped Compose projects too
    --filter*: docker-kv  # Filter projects
    --format: string@[table json]  # Output format
    --quiet(-q)  # Only display project names
    --help  # Print usage
]

# Pause services
export extern "docker compose pause" [
    ...services: string@docker-compose-services.service  # Services to pause
    --help  # Print usage
]

# Unpause services
export extern "docker compose unpause" [
    ...services: string@docker-compose-services.service  # Services to unpause
    --help  # Print usage
]

# Print the public port for a port binding
export extern "docker compose port" [
    service: string@docker-compose-services.service  # Target service
    private_port?: int  # Container private port
    --index: int  # Container index if the service has multiple replicas
    --protocol: string@[tcp udp]  # Port protocol
    --help  # Print usage
]

# List service containers
@at-most-one [--quiet --format]
export extern "docker compose ps" [
    ...services: string@docker-compose-services.service  # Services to list
    --all(-a)  # Show all stopped containers (including one-off `run` containers)
    --filter*: ["status=" status: string@[paused restarting removing running dead created exited]]  # Filter services by property
    --format: docker-format  # Format output ('table', 'json', or Go template)
    --no-trunc  # Do not truncate output
    --orphans  # Include orphaned services not declared by project
    --quiet(-q)  # Only display container IDs
    --services  # Display service names only
    --status*: string@[paused restarting removing running dead created exited]  # Filter services by status
    --help  # Print usage
]

# Publish compose application to an OCI registry
export extern "docker compose publish" [
    repository: string  # Target REPOSITORY[:TAG]
    --app  # Publish full compose application including referenced images
    --oci-version: string  # OCI image/artifact specification version
    --resolve-image-digests  # Pin image tags to digests
    --with-env  # Include environment variables in the published OCI artifact
    --yes(-y)  # Assume yes to all prompts
    --help  # Print usage
]

# Pull service images
export extern "docker compose pull" [
    ...services: string@docker-compose-services.service  # Services to pull
    --ignore-buildable  # Ignore images that can be built locally
    --ignore-pull-failures  # Pull what is available and ignore images with pull failures
    --include-deps  # Also pull services declared as dependencies
    --policy: string@[missing always]  # Apply pull policy
    --quiet(-q)  # Pull without printing progress information
    --help  # Print usage
]

# Push service images
export extern "docker compose push" [
    ...services: string@docker-compose-services.service  # Services to push
    --ignore-missing  # Skip images not available locally instead of failing
    --ignore-push-failures  # Push what succeeds and ignore push failures
    --include-deps  # Also push images of declared dependencies
    --quiet(-q)  # Push without printing progress information
    --help  # Print usage
]

# Restart service containers
export extern "docker compose restart" [
    ...services: string@docker-compose-services.service  # Services to restart
    --no-deps  # Do not restart dependent services
    --timeout(-t): int  # Shutdown timeout in seconds
    --help  # Print usage
]

# Remove stopped service containers
export extern "docker compose rm" [
    ...services: string@docker-compose-services.service  # Services whose stopped containers to remove
    --force(-f)  # Do not ask to confirm removal
    --stop(-s)  # Stop running containers before removing
    --volumes(-v)  # Remove anonymous volumes attached to containers
    --help  # Print usage
]

# Run a one-off command on a service
export extern "docker compose run" [
    service: string@docker-compose-services.service  # Target service
    ...command: string@(remote service)  # Command and arguments to run
    --build  # Build image before starting container
    --cap-add*: list<string@$DOCKER_CAPABILITIES>  # Add Linux capabilities
    --cap-drop*: list<string@$DOCKER_CAPABILITIES>  # Drop Linux capabilities
    --detach(-d)  # Run container in background and print container ID
    --entrypoint: string  # Override the entrypoint of the image
    --env(-e)*: docker-env  # Set environment variables
    --env-from-file*: path  # Set environment variables from file(s)
    --interactive(-i)  # Keep STDIN open even if not attached
    --label(-l)*: docker-kv  # Add or override a container label
    --name: string  # Assign a name to the container
    --no-deps  # Do not start linked services
    --no-recreate  # Do not recreate existing dependent containers
    --no-tty(-T)  # Disable pseudo-TTY allocation
    --publish(-p)*: docker-port  # Publish container port(s) to the host
    --pull: string@[always missing never]  # Pull image policy
    --quiet(-q)  # Suppress non-command output to STDOUT
    --quiet-build  # Suppress progress output from the build process
    --quiet-pull  # Pull without printing progress information
    --remove-orphans  # Remove containers for services not defined in the Compose file
    --rm  # Automatically remove the container when it exits
    --service-ports(-P)  # Enable and map all service ports to the host
    --use-aliases  # Use the service's network aliases in connected networks
    --user(-u): docker-user  # Run as specified username or UID
    --volume(-v)*: docker-volume  # Bind mount a volume
    --workdir(-w): string  # Working directory inside the container
    --help  # Print usage
]

# Scale services
export extern "docker compose scale" [
    ...services: docker-compose-scale  # SERVICE=REPLICAS targets
    --no-deps  # Do not start linked services
    --help  # Print usage
]

# Start existing service containers
@example "Start existing containers for one or more services" "docker compose start <service1> <service2>"
@example "Simulate starting existing containers" "docker compose start --dry-run"
@example "Start existing containers and wait for services to be running or healthy" "docker compose start --wait"
@example "Start existing containers and wait up to a specified number of seconds" "docker compose start --wait --wait-timeout <seconds>"
export extern "docker compose start" [
    ...services: string@docker-compose-services.service  # Services to start
    --wait  # Wait for services to be running or healthy
    --wait-timeout: int  # Max seconds to wait for project to be running or healthy
    --help  # Print usage
]

# Display a live stream of service container resource usage statistics
export extern "docker compose stats" [
    service?: string@docker-compose-services.service  # Optional service to filter
    --aggregate  # Show one line per project summing container resource usage
    --all(-a)  # Show all containers (default shows only running)
    --all-projects  # Show containers of all Compose projects
    --format: docker-format  # Format output using a custom template
    --no-stream  # Disable streaming stats and only pull the first result
    --no-trunc  # Do not truncate output
    --help  # Print usage
]

# Stop services
@example "Stop specific services" "docker compose stop <service_1> <service_2>"
@example "Stop with a custom shutdown timeout in seconds" "docker compose stop -t <seconds>"
@example "Simulate running the operations without executing" "docker compose stop --dry-run"
@example "Stop specific services with a custom timeout" "docker compose stop -t <seconds> <service_1> <service_2>"
export extern "docker compose stop" [
    ...services: string@docker-compose-services.service  # Services to stop
    --timeout(-t): int  # Shutdown timeout in seconds
    --help  # Print usage
]

# Display the running processes of service containers
export extern "docker compose top" [
    ...services: string@docker-compose-services.service  # Services to inspect
    --help  # Print usage
]

# Create and start containers
@at-most-one [--detach --abort-on-container-exit --abort-on-container-failure]
@at-most-one [--no-build --build]
@at-most-one [--force-recreate --no-recreate]
@at-most-one [--no-recreate --always-recreate-deps]
@example "Start services in the background (detached mode)" "docker compose up -d"
@example "Start services and rebuild images before starting" "docker compose up --build"
@example "Start specific services only" "docker compose up <service1> <service2>"
@example "Start services and remove orphaned containers" "docker compose up --remove-orphans"
@example "Start services with scaled instances" "docker compose up --scale <service>=<count>"
@example "Start services and show logs with timestamps" "docker compose up --timestamps"
export extern "docker compose up" [
    ...services: string@docker-compose-services.service  # Services to start
    --abort-on-container-exit  # Stop all containers if any container stops
    --abort-on-container-failure  # Stop all containers if any container exits non-zero
    --always-recreate-deps  # Recreate dependent containers
    --attach*: string@docker-compose-services.service  # Restrict attaching logs to specified services
    --attach-dependencies  # Automatically attach to log output of dependent services
    --build  # Build images before starting containers
    --detach(-d)  # Run containers in the background
    --exit-code-from: string@docker-compose-services.service  # Return the exit code of the selected service container
    --force-recreate  # Recreate containers even if config and image haven't changed
    --menu  # Enable interactive shortcuts when running attached
    --no-attach*: string@docker-compose-services.service  # Do not attach log stream to specified services
    --no-build  # Do not build an image, even if missing
    --no-color  # Produce monochrome output
    --no-deps  # Do not start linked services
    --no-log-prefix  # Do not print service prefix in logs
    --no-recreate  # Do not recreate existing containers
    --no-start  # Do not start services after creating them
    --pull: string@[always missing never]  # Pull image policy before running
    --quiet-build  # Suppress build progress output
    --quiet-pull  # Pull without printing progress information
    --remove-orphans  # Remove containers for services not defined in the Compose file
    --renew-anon-volumes(-V)  # Recreate anonymous volumes instead of reusing data
    --scale*: docker-compose-scale  # Scale SERVICE to NUM instances (SERVICE=NUM)
    --timeout(-t): int  # Shutdown timeout in seconds
    --timestamps  # Show timestamps in log output
    --wait  # Wait for services to be running or healthy (implies --detach)
    --wait-timeout: int  # Max seconds to wait for project to be running or healthy
    --watch(-w)  # Watch source code and rebuild/refresh containers on file changes
    --yes(-y)  # Assume yes to all prompts
    --help  # Print usage
]

# Show the Docker Compose version information
export extern "docker compose version" [
    --format(-f): string@[pretty json]  # Output format
    --short  # Show only Compose's version number
    --help  # Print usage
]

# Generate a Graphviz graph from the compose file (experimental)
export extern "docker compose alpha viz" [
    --image  # Include service image name in output graph
    --indentation-size: int  # Number of tabs or spaces for indentation
    --networks  # Include service attached networks in output graph
    --ports  # Include service exposed ports in output graph
    --spaces  # Indent with spaces instead of tabs
    --help  # Print usage
]

# List volumes used by the Compose project
@at-most-one [--quiet --format]
export extern "docker compose volumes" [
    ...services: string@docker-compose-services.service  # Restrict volumes to those used by these services
    --format: docker-format  # Format output ('table', 'json', or Go template)
    --quiet(-q)  # Only display volume names
    --help  # Print usage
]

# Block until containers of all or specified services stop
export extern "docker compose wait" [
    ...services: string@docker-compose-services.service  # Services to wait for
    --down-project  # Tear down project when the first container stops
    --help  # Print usage
]

# Watch build context for services and rebuild/refresh containers on file updates
export extern "docker compose watch" [
    ...services: string@docker-compose-services.service  # Services to watch
    --no-up  # Do not build and start services before watching
    --prune  # Prune dangling images on rebuild
    --quiet  # Hide build output
    --help  # Print usage
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
