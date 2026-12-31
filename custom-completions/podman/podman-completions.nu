# Completions for podman, written in the completion language.
#
# Containers, images, pods, networks, volumes, secrets, artifacts, machines, farms, quadlets,
# connections and compose services come from `podman ... --format json`, run against the line's
# `--connection`, `--url` and `--remote`, described by image, status, size or driver; commands
# that act on a running container are offered only the running ones. Nothing is offered, and
# nothing printed, when podman is missing or its service is unreachable. Each command is declared
# once, under its management command (`podman container run`); the shorthands (`podman run`,
# `podman ps`, `podman rmi`, ...) expand to it with `@expand podman-shorthands`.
# `podman-containers`, `podman-images`, `podman-pods`, `podman-volumes`, `podman-networks` and
# `podman-connections` are also user-facing commands that return tables.
#
# Load with `use podman-completions.nu *`.

# --- Sources --------------------------------------------------------------------------------------

# podman's JSON output for `args`, against the line's connection or URL; nothing on any failure.
def podman-json [args: list<string>, connection?: string, url?: string, remote?: bool]: nothing -> list<any> {
    let globals = (
        (if ($remote | default false) { [--remote] } else { [] })
        | append (if $connection != null { [--connection $connection] } else { [] })
        | append (if $url != null { [--url $url] } else { [] })
    )
    try {
        let out = '' | ^podman ...$globals ...$args --format json | complete
        if $out.exit_code != 0 { return [] }
        $out.stdout | from json | if ($in | describe) =~ '^(list|table)' { $in } else { [] }
    } catch { [] }
}

# A container's first name (podman reports `Names` as a list), or its short id.
def first-name [id: string]: any -> string {
    let names = $in
    let name = if ($names | describe | str starts-with 'list') { $names | get -o 0 } else { $names }
    $name | default '' | into string | if $in == '' { $id } else { $in }
}

# The containers, running or not: `name`, `id`, `image`, `state` (running, exited …) and the
# readable `status` ("Up 2 hours").
@refresh 2sec
@example "Names of the containers that are running" { podman-containers | where state == running | get name }
@example "Containers started from an image" { podman-containers | where image =~ nginx }
export def podman-containers []: nothing -> table<name: string, id: string, image: string, state: string, status: string, description: string> {
    podman-json [ps --all] | each {|c|
        let id = $c.Id? | default '' | str substring 0..<12
        let state = $c.State? | default '' | str lowercase
        let image = $c.Image? | default ''
        let status = $c.Status? | default $state
        {name: ($c.Names? | first-name $id), id: $id, image: $image, state: $state, status: $status, description: $"($image) — ($status)"}
    }
}

# The images: `image` as people name them (`repository:tag`, or the id of an untagged one),
# `repository`, `tag`, `id` and `size`.
@refresh 15sec
@example "The images over a gigabyte" { podman-images | where size > 1gb | get image }
@example "Every tag of one repository" { podman-images | where repository =~ alpine | get tag }
export def podman-images []: nothing -> table<image: string, repository: string, tag: string, id: string, size: filesize, description: string> {
    podman-json [images] | each {|i|
        let names = $i.Names? | default []
        let id = $i.Id? | default '' | str substring 0..<12
        let size = try { $i.Size? | default 0 | into filesize } catch { 0b }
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
    podman-json [pod ps] | each {|p|
        {name: $p.Name, status: ($p.Status? | default '' | str lowercase), description: $"($p.Status? | default ''), ($p.Containers? | default [] | length) containers"}
    }
}

# The networks: `name`, `id` and `driver`.
@refresh 15sec
@example "Names of the bridge networks" { podman-networks | where driver == bridge | get name }
export def podman-networks []: nothing -> table<name: string, id: string, driver: string, description: string> {
    podman-json [network ls] | each {|n|
        let driver = $n.driver? | default ($n.Driver? | default '')
        {name: ($n.name? | default ($n.Name? | default '')), id: ($n.id? | default ($n.ID? | default '') | str substring 0..<12), driver: $driver, description: $driver}
    }
}

# The volumes: `name` and `driver`.
@refresh 15sec
@example "Names of the local volumes" { podman-volumes | where driver == local | get name }
export def podman-volumes []: nothing -> table<name: string, driver: string, description: string> {
    podman-json [volume ls] | each {|v|
        let driver = $v.Driver? | default local
        {name: $v.Name, driver: $driver, description: $"($driver) volume"}
    }
}

# The system connections, by name, with their URI.
@refresh 30sec
export def podman-connections []: nothing -> table<name: string, description: string> {
    podman-json [system connection ls] | each {|c|
        let uri = $c.URI? | default ''
        {name: $c.Name, description: (if ($c.Default? | default false) { $"default, ($uri)" } else { $uri })}
    }
}

# Containers by name, with `state` and `phase` (running, paused or stopped), from the line's
# connection.
@refresh 2sec
def podman-container-list [--connection: string, --url: string, --remote]: nothing -> table<name: string, state: string, phase: string, description: string> {
    podman-json [ps --all] $connection $url $remote | each {|c|
        let id = $c.Id? | default '' | str substring 0..<12
        let state = $c.State? | default '' | str lowercase
        let phase = if $state in [running paused] { $state } else { 'stopped' }
        {name: ($c.Names? | first-name $id), state: $state, phase: $phase, description: $"($c.Image? | default '') — ($c.Status? | default $state)"}
    }
}

# Images as `image` (`repository:tag`, or the id), with the `repository` and `tag` parts for
# `podman-image-ref`, from the line's connection.
@refresh 15sec
def podman-image-list [--connection: string, --url: string, --remote]: nothing -> table<image: string, repository: string, tag: string, description: string> {
    podman-json [images] $connection $url $remote | each {|i|
        let names = $i.Names? | default []
        let id = $i.Id? | default '' | str substring 0..<12
        let size = try { $i.Size? | default 0 | into filesize } catch { 0b }
        if ($names | is-empty) {
            [{image: $id, repository: '<none>', tag: '<none>', description: $"untagged, ($size)"}]
        } else {
            $names | each {|n|
                let parts = $n | parse --regex '^(?<repository>.+):(?<tag>[^:/]+)$'
                {image: $n, repository: ($parts.0?.repository? | default $n), tag: ($parts.0?.tag? | default latest), description: $"($id), ($size)"}
            }
        }
    } | flatten
}

# Pods by name, with `status`, from the line's connection.
@refresh 2sec
def podman-pod-list [--connection: string, --url: string, --remote]: nothing -> table<name: string, status: string, description: string> {
    podman-json [pod ps] $connection $url $remote | each {|p|
        {name: $p.Name, status: ($p.Status? | default '' | str lowercase), description: $"($p.Status? | default ''), ($p.Containers? | default [] | length) containers"}
    }
}

# Networks by name, described by driver, from the line's connection.
@refresh 15sec
def podman-network-list [--connection: string, --url: string, --remote]: nothing -> table<name: string, description: string> {
    podman-json [network ls] $connection $url $remote | each {|n|
        {name: ($n.name? | default ($n.Name? | default '')), description: ($n.driver? | default ($n.Driver? | default ''))}
    }
}

# Volumes by name, described by driver, from the line's connection.
@refresh 15sec
def podman-volume-list [--connection: string, --url: string, --remote]: nothing -> table<name: string, description: string> {
    podman-json [volume ls] $connection $url $remote | each {|v| {name: $v.Name, description: $"($v.Driver? | default local) volume"} }
}

# Secrets by name, described by driver and age, from the line's connection.
@refresh 15sec
def podman-secret-list [--connection: string, --url: string, --remote]: nothing -> table<name: string, description: string> {
    podman-json [secret ls] $connection $url $remote | each {|s|
        {name: $s.Name, description: $"($s.Driver? | default file) · ($s.CreatedAt? | default '')"}
    }
}

# OCI artifacts as `repository:tag`, described by digest, from the line's connection.
@refresh 15sec
def podman-artifact-list [--connection: string, --url: string, --remote]: nothing -> table<name: string, description: string> {
    podman-json [artifact ls] $connection $url $remote | each {|a|
        let repository = $a.Repository? | default ($a.Name? | default '')
        let tag = $a.Tag? | default ''
        let name = if $tag not-in ['' '<none>'] { $"($repository):($tag)" } else { $repository }
        {name: $name, description: ($a.Digest? | default '' | str substring 0..<19)}
    } | where name != ''
}

# Virtual machines by name, with `running` (true or false), described by state and type.
@refresh 10sec
def podman-machine-list []: nothing -> table<name: string, running: bool, description: string> {
    podman-json [machine list] | each {|m|
        let running = $m.Running? | default false
        {name: ($m.Name? | default '' | str trim --char '*'), running: $running, description: $"(if $running { 'running' } else { 'stopped' }), ($m.VMType? | default '')"}
    } | where name != ''
}

# Build farms by name, described by their connections (the default one is marked).
@refresh 30sec
def podman-farm-list []: nothing -> table<name: string, description: string> {
    podman-json [farm list] | each {|f|
        let default = if ($f.Default? | default false) { 'default, ' } else { '' }
        {name: $f.Name, description: $"($default)($f.Connections? | default [] | str join ', ')"}
    }
}

# Installed quadlets by name, described by their application, from the line's connection.
@refresh 15sec
def podman-quadlet-list [--connection: string, --url: string, --remote]: nothing -> table<name: string, description: string> {
    podman-json [quadlet list] $connection $url $remote | each {|q|
        {name: ($q.Name? | default ($q.UnitName? | default '')), description: ($q.App? | default ($q.Status? | default ''))}
    } | where name != ''
}

# The services of the compose project in the working directory (or the line's `--file` and
# `--project-directory`).
@refresh --watch [compose.yaml compose.yml docker-compose.yaml docker-compose.yml podman-compose.yaml]
export def podman-compose-services [--file: string, --project-directory: string]: nothing -> table<service: string> {
    let args = (
        (if $file != null { [--file $file] } else { [] })
        | append (if $project_directory != null { [--project-directory $project_directory] } else { [] })
    )
    let out = try { '' | ^podman compose ...$args config --services | complete } catch { return [] }
    if $out.exit_code != 0 { return [] }
    $out.stdout | lines | where $it != '' | wrap service
}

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
        [export "container export" "Export a container's file system as a tar archive"]
        [commit "container commit" "Create an image from a container's changes"]
        [wait "container wait" "Wait for containers to stop and print their exit codes"]
        [update "container update" "Update the resource limits of a container"]
        [init "container init" "Initialize containers without starting them"]
        [mount "container mount" "Mount a container's root file system"]
        [unmount "container unmount" "Unmount a container's root file system"]
        [umount "container unmount" "Unmount a container's root file system"]
        [build "image build" "Build an image from a Containerfile"]
        [images "image list" "List the images"]
        [rmi "image rm" "Remove images"]
        [pull "image pull" "Pull an image from a registry"]
        [push "image push" "Push an image to a registry"]
        [tag "image tag" "Add a name to an image"]
        [untag "image untag" "Remove a name from an image"]
        [save "image save" "Save images to an archive"]
        [load "image load" "Load images from an archive"]
        [import "image import" "Create an image from a tarball"]
        [history "image history" "Show the history of an image"]
        [search "image search" "Search a registry for images"]
        [info "system info" "Show information about the host and podman"]
        [events "system events" "Print the events of the podman service"]
    ]
}

# --- Values ---------------------------------------------------------------------------------------

const PODMAN_PROTOCOLS = {
    tcp: "TCP (default)"
    udp: "UDP"
    sctp: "SCTP"
}

const PODMAN_BYTE_UNITS = {
    b: "Bytes"
    k: "KiB (1024 bytes)"
    m: "MiB (1024 KiB)"
    g: "GiB (1024 MiB)"
    kb: "KiB"
    mb: "MiB"
    gb: "GiB"
}

const PODMAN_DURATION_UNITS = {
    ns: "Nanoseconds"
    us: "Microseconds"
    ms: "Milliseconds"
    s: "Seconds"
    m: "Minutes"
    h: "Hours"
}

const PODMAN_RESTART_POLICIES = {
    no: "Never restart (default)"
    never: "Never restart (same as no)"
    always: "Always restart; also when the system boots, with the podman-restart service"
    on-failure: "Restart when the container exits non-zero (on-failure:N retries N times)"
    unless-stopped: "Like always, unless it was stopped by hand"
}

const PODMAN_CAPABILITIES = {
    ALL: "All Linux capabilities"
    AUDIT_CONTROL: "Enable and disable kernel auditing"
    AUDIT_READ: "Read audit log via multicast netlink socket"
    AUDIT_WRITE: "Write records to kernel auditing log"
    BLOCK_SUSPEND: "Employ features that can block system suspend"
    BPF: "Employ privileged BPF operations"
    CHECKPOINT_RESTORE: "Update ns_last_pid and checkpoint/restore"
    CHOWN: "Make arbitrary changes to file UIDs and GIDs"
    DAC_OVERRIDE: "Bypass file read, write, and execute permission checks"
    DAC_READ_SEARCH: "Bypass file read and directory read/execute permission checks"
    FOWNER: "Bypass permission checks requiring file owner UID"
    FSETID: "Do not clear set-user-ID and set-group-ID mode bits"
    IPC_LOCK: "Lock memory (mlock, mlockall, mmap, shmctl)"
    IPC_OWNER: "Bypass permission checks for System V IPC objects"
    KILL: "Bypass permission checks for sending signals"
    LEASE: "Establish leases on arbitrary files"
    LINUX_IMMUTABLE: "Set FS_APPEND_FL and FS_IMMUTABLE_FL inode flags"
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
    SYS_ADMIN: "Perform system administration operations"
    SYS_BOOT: "Use reboot(2) and kexec_load(2)"
    SYS_CHROOT: "Use chroot(2) and change mount namespaces"
    SYS_MODULE: "Load and unload kernel modules"
    SYS_NICE: "Raise process nice value and change scheduling"
    SYS_PACCT: "Use acct(2)"
    SYS_PTRACE: "Trace arbitrary processes using ptrace(2)"
    SYS_RAWIO: "Perform I/O port operations"
    SYS_RESOURCE: "Override resource limits"
    SYS_TIME: "Set system clock and real-time hardware clock"
    SYS_TTY_CONFIG: "Use vhangup(2) and privileged tty ioctl(2)"
    WAKE_ALARM: "Trigger something that will wake up the system"
}

const PODMAN_ULIMIT_TYPES = {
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

const PODMAN_VOLUME_OPTS = {
    ro: "Mount read-only"
    rw: "Mount read-write (default)"
    z: "Shared SELinux relabeling"
    Z: "Private unshared SELinux relabeling"
    O: "Mount as a temporary overlayfs"
    U: "Chown source volume to match container UID/GID"
    copy: "Copy container content into named volume"
    nocopy: "Do not copy container content into named volume"
    idmap: "Create an ID-mapped mount for the target user namespace"
    rshared: "Recursively shared mount propagation"
    shared: "Shared mount propagation"
    rslave: "Recursively slave mount propagation"
    slave: "Slave mount propagation"
    rprivate: "Recursively private mount propagation"
    private: "Private mount propagation"
    runbindable: "Recursively unbindable mount propagation"
    unbindable: "Unbindable mount propagation"
    exec: "Allow execution of binaries"
    noexec: "Disallow execution of binaries"
    suid: "Honor set-user-ID and set-group-ID bits"
    nosuid: "Ignore set-user-ID and set-group-ID bits"
    dev: "Interpret character or block special devices"
    nodev: "Do not interpret character or block special devices"
}

const PODMAN_FORMATS = {
    json: "JSON output"
    table: "Table with column headers"
    "{{json .}}": "Go template: full object as JSON"
}

const PODMAN_TEMPLATE_FIELDS = {
    ID: "Unique identifier"
    Id: "Full identifier"
    Name: "Object name"
    Names: "Container names"
    Image: "Image reference"
    ImageID: "Image ID"
    Command: "Container command"
    Created: "Creation time"
    CreatedAt: "Human-readable creation time"
    State: "Execution state"
    Status: "Human-readable status"
    Ports: "Published and exposed ports"
    Size: "Size on disk"
    Pod: "Associated pod ID"
    PodName: "Associated pod name"
    Labels: "Metadata labels"
    Mounts: "Mounted volumes"
    Networks: "Attached networks"
    Repository: "Image repository"
    Tag: "Image tag"
    Digest: "Content digest"
    Driver: "Driver name"
}

# Byte count with optional k/m/g suffix (`512m`, `2g`).
type podman-bytes = [size: int (unit: string@$PODMAN_BYTE_UNITS)?]

# Memory + swap count (`-1` for unlimited, or a byte size).
type podman-swap-bytes = ["-1"] | [size: int (unit: string@$PODMAN_BYTE_UNITS)?]

# Go `time.Duration` (`30s`, `1m30s`, `500ms`, or `0`).
type podman-duration = ["0"] | [(n: int unit: string@$PODMAN_DURATION_UNITS)+]

# Format specification (`json`, `table`, or Go `{{.Field}}` template).
type podman-format = string@$PODMAN_FORMATS | [(text | "{{" "." field: string@$PODMAN_TEMPLATE_FIELDS "}}")+]

# Target OS/Arch[/Variant] platform (`linux/amd64`, `linux/arm64/v8`).
type podman-platform = [os: string@[linux windows darwin freebsd netbsd openbsd wasi] ("/" arch: string@[amd64 arm64 arm 386 ppc64le s390x riscv64 loong64 mips64le wasm] ("/" variant: string@[v8 v7 v6 v5])?)?]

# Port or port range (`80`, `8000-8010`).
type podman-port-range = [start: int ("-" end: int)?]

# Published port mapping: `[[ip:][host_port:]]container_port[/protocol]`.
type podman-port = [((ip: string ":")? (host_port: podman-port-range)? ":")? container_port: podman-port-range ("/" protocol: string@$PODMAN_PROTOCOLS)?]

# Image reference `repository[:tag|@digest]` with `tag` joined to `repository`.
type podman-image-ref = [repository: string@podman-image-list.repository (":" tag: string@podman-image-list.tag | "@" digest: string)?]

# Environment assignment `NAME[=value]`, completing variable names from the current shell.
type podman-env = [name: string@env ("=" (text)?)?]

# Generic `key[=value]` pair.
type podman-kv = [key: string ("=" (text)?)?]

# Mandatory `key=value` assignment.
type podman-assign = [key: string "=" (text)?]

# Host-to-IP mapping (`host:ip` or `host.containers.internal:host-gateway`).
type podman-host-ip = [host: string@hosts ":" ip: string@[host-gateway 127.0.0.1 "::1"]] | [host: string ":" ip: string]

# Ulimit specification (`host` or `type=soft[:hard]`).
type podman-ulimit = ["host"] | [type: string@$PODMAN_ULIMIT_TYPES "=" soft: [("-1" | ["unlimited"] | int)] (":" hard: [("-1" | ["unlimited"] | int)])?]

# User and optional group `user[:group]`.
type podman-user = [user: string@users (":" group: string@groups)?]

# Restart policy (`no`, `never`, `always`, `unless-stopped`, or `on-failure[:retries]`).
type podman-restart = [policy: string@$PODMAN_RESTART_POLICIES (":" retries: int)?]

# Bind or named volume mount (`[source:]destination[:options]`).
type podman-volume = [(source: string@podman-volume-list.name | host: path) ":" destination: string (":" options: list<string@$PODMAN_VOLUME_OPTS>)?] | [destination: path]

# `--mount` comma-separated `key=value` and bare option items.
type podman-mount = list<["type=" type: string@[bind volume tmpfs image ramfs devpts glob] | "source=" source: [(string@podman-volume-list.name | path)] | "src=" src: [(string@podman-volume-list.name | path)] | "target=" target: string | "destination=" destination: string | "dst=" dst: string | "readonly=" readonly: bool | "ro=" ro: bool | "rw=" rw: bool | "relabel=" relabel: string@[shared private] | "bind-propagation=" bind-propagation: string@[rprivate private rshared shared rslave slave runbindable unbindable] | "bind-nonrecursive=" bind-nonrecursive: bool | "tmpfs-size=" tmpfs-size: podman-bytes | "tmpfs-mode=" tmpfs-mode: string | "chown=" chown: bool | "U=" U: bool | "idmap=" idmap: string | "subpath=" subpath: string]>

# `--network`: a network (with `:ip=...,alias=...` options), a mode such as `pasta` or `host`,
# `container:<name>`, or `ns:<path>`.
type podman-network-mode = string@podman-network-list.name | string@[bridge host none private pasta slirp4netns] | ["container:" container: string@podman-container-list.name] | ["ns:" netns_path: path] | [network: string@podman-network-list.name ":" opts: list<["ip=" ip: string | "ip6=" ip6: string | "mac=" mac: string | "alias=" alias: string | "interface_name=" interface_name: string]>]

# `--userns` mode (`auto`, `keep-id`, `host`, `nomap`, `private`, `container:<id>`, `ns:<path>`).
type podman-userns-mode = string@[auto host keep-id nomap private] | [("keep-id:" | "auto:") opts: list<["uid=" uid: int | "gid=" gid: int | "size=" size: int]>] | ["container:" container: string@podman-container-list.name] | ["ns:" userns_path: path]

# `--ipc`, `--pid`, and `--uts` namespace modes.
type podman-ipc-mode = string@[none private shareable host container] | ["container:" container: string@podman-container-list.name] | ["ns:" ipc_path: path]
type podman-pid-mode = string@[private host] | ["container:" container: string@podman-container-list.name] | ["ns:" pid_path: path]
type podman-uts-mode = string@[private host] | ["container:" container: string@podman-container-list.name] | ["ns:" uts_path: path]

# `--secret` specification: secret name or comma-separated `source=...,type=mount|env,...`.
type podman-secret-spec = string@podman-secret-list.name | list<["source=" source: string@podman-secret-list.name | "type=" type: string@[mount env] | "target=" target: string | "uid=" uid: int | "gid=" gid: int | "mode=" mode: string]>

# Device mapping and IO rate types.
type podman-device = [device: path (":" target: string (":" permissions: string@[r w m rw rm wm rwm])?)?]
type podman-device-rate = [device: path ":" rate: podman-bytes]
type podman-device-iops = [device: path ":" iops: int]
type podman-device-weight = [device: path ":" weight: int]

# `[CONTAINER:]PATH` endpoint or local path (`-` for tar stream) for `podman cp`.
type podman-cp-path = ["-"] | [container: string@podman-container-list.name ":" (path: text)?] | path

# `[MACHINE:]PATH` endpoint or local path for `podman machine cp`.
type podman-machine-cp-path = [machine: string@podman-machine-list.name ":" (path: text)?] | path

# `SERVICE:PATH` endpoint or local path for `podman compose cp`.
type podman-compose-cp-path = ["-"] | [service: string@podman-compose-services.service ":" (path: text)?] | path

# `SERVICE=REPLICAS` pair for `podman compose up --scale`.
type podman-compose-scale = [service: string@podman-compose-services.service "=" replicas: int]

# Typed `--filter(-f)` records per Podman object family.
type podman-container-filter = ["id=" id: string | "name=" name: string@podman-container-list.name | "label=" label: string | "exited=" exited: int | "status=" status: string@[created initialized running paused stopping exited removing dead unknown] | "ancestor=" ancestor: podman-image-ref | "before=" before: string@podman-container-list.name | "since=" since: string@podman-container-list.name | "volume=" volume: string@podman-volume-list.name | "network=" network: string@podman-network-list.name | "pod=" pod: string@podman-pod-list.name | "health=" health: string@[starting healthy unhealthy none] | "until=" until: string | "restart-policy=" restart-policy: string@[no never always on-failure unless-stopped] | "command=" command: string]
type podman-image-filter = ["id=" id: string | "dangling=" dangling: bool | "label=" label: string | "before=" before: podman-image-ref | "since=" since: podman-image-ref | "reference=" reference: string | "until=" until: string | "after=" after: podman-image-ref | "intermediate=" intermediate: bool | "manifest=" manifest: bool | "readonly=" readonly: bool]
type podman-pod-filter = ["id=" id: string | "name=" name: string@podman-pod-list.name | "label=" label: string | "status=" status: string@[created running paused exited dead degraded stopped] | "network=" network: string@podman-network-list.name | "ctr-ids=" ctr-ids: string | "ctr-names=" ctr-names: string@podman-container-list.name | "ctr-number=" ctr-number: int | "ctr-status=" ctr-status: string@[created running paused stopped exited unknown] | "until=" until: string]
type podman-volume-filter = ["name=" name: string@podman-volume-list.name | "driver=" driver: string | "label=" label: string | "opt=" opt: string | "until=" until: string | "dangling=" dangling: bool | "anonymous=" anonymous: bool]
type podman-network-filter = ["name=" name: string@podman-network-list.name | "id=" id: string | "driver=" driver: string@[bridge macvlan ipvlan] | "label=" label: string | "until=" until: string | "dangling=" dangling: bool]
type podman-secret-filter = ["name=" name: string@podman-secret-list.name | "id=" id: string | "driver=" driver: string@[file pass shell]]
type podman-event-filter = ["container=" container: string@podman-container-list.name | "event=" event: string@[attach checkpoint cleanup commit connect create died disconnect exec exec_died export health_status history import init kill load mount network-connect network-disconnect pause pod-create pod-kill pod-pause pod-remove pod-restart pod-start pod-stop pod-unpause prune pull push remove rename restart restore save start stop sync tag unmount unpause untag volume-create volume-remove] | "image=" image: podman-image-ref | "label=" label: string | "network=" network: string@podman-network-list.name | "pod=" pod: string@podman-pod-list.name | "type=" type: string@[container image pod volume network system] | "volume=" volume: string@podman-volume-list.name]
type podman-prune-filter = ["until=" until: string | "label=" label: string]
type podman-search-filter = ["stars=" stars: int | "is-official=" is-official: bool | "is-automated=" is-automated: bool]

# --- Shared options -------------------------------------------------------------------------------

# Container creation and runtime options
type podman-container-create-flags = (
    --add-host*: podman-host-ip  # Add a custom host-to-IP mapping (host:ip)
    --annotation*: podman-kv  # Add an OCI annotation to the container (key=value)
    --arch: string@[amd64 arm64 arm 386 ppc64le s390x riscv64]  # Architecture for choosing images
    --attach(-a)*: string@[stdin stdout stderr]  # Attach to STDIN, STDOUT, or STDERR
    --authfile: path  # Path of the registry authentication file
    --blkio-weight: int  # Block IO relative weight (10..1000, or 0 to disable)
    --blkio-weight-device*: podman-device-weight  # Per-device Block IO weight (DEVICE:WEIGHT)
    --cap-add*: list<string@$PODMAN_CAPABILITIES>  # Add Linux capabilities
    --cap-drop*: list<string@$PODMAN_CAPABILITIES>  # Drop Linux capabilities
    --cert-dir: directory  # Directory containing TLS certificates and keys
    --cgroup-conf*: podman-assign  # Configure cgroup v2 key=value settings
    --cgroup-parent: string  # Optional parent cgroup for the container
    --cgroupns: string@[host private]  # Cgroup namespace mode
    --cgroups: string@[enabled disabled no-conmon split]  # Container cgroup configuration mode
    --chrootdirs*: path  # Chroot directories inside the container
    --cidfile: path  # Write the container ID to this file
    --conmon-pidfile: path  # File to receive the PID of conmon
    --cpu-period: int  # Limit CPU CFS period in microseconds
    --cpu-quota: int  # Limit CPU CFS quota in microseconds
    --cpu-rt-period: int  # Limit CPU real-time period in microseconds
    --cpu-rt-runtime: int  # Limit CPU real-time runtime in microseconds
    --cpu-shares(-c): int  # CPU shares (relative weight)
    --cpus: string  # Number of CPUs
    --cpuset-cpus: string  # CPUs in which to allow execution (0-3, 0,1)
    --cpuset-mems: string  # MEMs in which to allow execution (0-3, 0,1)
    --creds: string  # Registry credentials (USERNAME[:PASSWORD])
    --decryption-key*: string  # Key needed to decrypt the image
    --device*: podman-device  # Add a host device to the container
    --device-cgroup-rule*: string  # Add a rule to the cgroup allowed devices list
    --device-read-bps*: podman-device-rate  # Limit read rate (bytes/sec) from a device
    --device-read-iops*: podman-device-iops  # Limit read rate (IO/sec) from a device
    --device-write-bps*: podman-device-rate  # Limit write rate (bytes/sec) to a device
    --device-write-iops*: podman-device-iops  # Limit write rate (IO/sec) to a device
    --disable-content-trust  # Docker-compatible NOOP option
    --dns*: string  # Custom DNS servers (or 'none')
    --dns-option*: string  # Custom DNS options
    --dns-search*: string  # Custom DNS search domains
    --domainname: string  # Container NIS domain name
    --entrypoint: string  # Overwrite the default ENTRYPOINT of the image
    --env(-e)*: podman-env  # Set environment variables (NAME[=value])
    --env-file*: path  # Read environment variables from a file
    --env-host  # Use all current host environment variables in container
    --env-merge*: podman-assign  # Preprocess image environment variables before injection
    --expose*: podman-port-range  # Expose a port or range of ports
    --gidmap*: string  # GID map for the user namespace
    --gpus*: string  # GPU devices to add ('all' or device specs)
    --group-add*: [(string@groups | "keep-groups")]  # Additional groups to join (or 'keep-groups')
    --group-entry: string  # Entry to write to /etc/group
    --health-cmd: string  # Command to run to check container health ('none' disables)
    --health-interval: podman-duration  # Time between health checks ('disable' or duration)
    --health-log-destination: string  # Destination of HealthCheck log ('local', 'events_logger', or dir)
    --health-max-log-count: int  # Maximum number of attempts kept in HealthCheck log
    --health-max-log-size: int  # Maximum length in characters of stored HealthCheck log
    --health-on-failure: string@[none kill restart stop]  # Action when container turns unhealthy
    --health-retries: int  # Consecutive failures needed to report unhealthy
    --health-start-interval: podman-duration  # Time between checks during start period
    --health-start-period: podman-duration  # Initialization grace period for health checks
    --health-startup-cmd: string  # Startup healthcheck command
    --health-startup-interval: podman-duration  # Interval for startup healthcheck
    --health-startup-retries: int  # Max retries before startup healthcheck restarts container
    --health-startup-success: int  # Consecutive successes needed to mark startup complete
    --health-startup-timeout: podman-duration  # Max time a startup healthcheck may take
    --health-timeout: podman-duration  # Maximum time allowed for one health check
    --hostname(-h): string  # Container host name
    --hosts-file: [(string@[image none] | path)]  # Base file for /etc/hosts ('image', 'none', or path)
    --hostuser*: string@users  # Host user account to add to /etc/passwd inside container
    --http-proxy  # Pass host HTTP proxy environment variables into container
    --image-volume: string@[anonymous bind tmpfs ignore]  # How to handle built-in image volumes
    --infra-conmon-pidfile: path  # File to write the infra container's conmon PID
    --init  # Run an init binary inside the container
    --init-path: path  # Path to the container-init binary
    --interactive(-i)  # Keep STDIN open even if not attached
    --ip: string  # Static IPv4 address
    --ip6: string  # Static IPv6 address
    --ipc: podman-ipc-mode  # IPC namespace mode
    --label(-l)*: podman-kv  # Set metadata labels on the container
    --label-file*: path  # Read line-delimited labels from a file
    --log-driver: string@[k8s-file journald none passthrough passthrough-tty]  # Container logging driver
    --log-opt*: podman-kv  # Logging driver options (path=..., max-size=..., tag=...)
    --mac-address: string  # Container MAC address
    --memory(-m): podman-bytes  # Memory limit
    --memory-reservation: podman-bytes  # Memory soft limit
    --memory-swap: podman-swap-bytes  # Total memory + swap limit (-1 for unlimited)
    --memory-swappiness: int  # Tune container memory swappiness (0..100, -1 for default)
    --mount*: podman-mount  # Attach a filesystem mount to the container
    --name: string  # Assign a name to the container
    --network*: podman-network-mode  # Connect container to network(s) or network mode
    --network-alias*: string  # Network-scoped alias for the container
    --no-healthcheck  # Disable any container-specified HEALTHCHECK
    --no-hostname  # Do not create /etc/hostname inside the container
    --no-hosts  # Do not create /etc/hosts inside the container
    --oom-kill-disable  # Disable the OOM killer
    --oom-score-adj: int  # Tune host OOM preferences (-1000..1000)
    --os: string@[linux windows darwin freebsd]  # OS instead of running OS for choosing images
    --passwd  # Add entries to /etc/passwd and /etc/group
    --passwd-entry: string  # Entry to write to /etc/passwd
    --personality: string@[LINUX LINUX32]  # Execution domain via personality(2)
    --pid: podman-pid-mode  # PID namespace mode
    --pidfile: path  # Write the container process ID to this file
    --pids-limit: int  # Tune container pids limit (-1 for unlimited)
    --platform: podman-platform  # Target platform OS/ARCH[/VARIANT]
    --pod: string@podman-pod-list.name  # Run container in an existing pod (or 'new:<name>')
    --pod-id-file: path  # Read the pod ID from this file
    --preserve-fd*: int  # Pass specific host file descriptors into the container
    --preserve-fds: int  # Pass N additional file descriptors (starting at 3)
    --privileged  # Give extended privileges to this container
    --publish(-p)*: podman-port  # Publish container port(s) to the host
    --publish-all(-P)  # Publish all exposed ports to random host ports
    --pull: string@[always missing never newer]  # Image pull policy
    --quiet(-q)  # Suppress image pull progress output
    --rdt-class: string  # Intel RDT Class of Service (COS)
    --read-only  # Mount the container root filesystem as read-only
    --read-only-tmpfs  # Mount read-write tmpfs on /dev, /dev/shm, /run, /tmp, /var/tmp when read-only
    --replace  # Replace an existing container with the same name
    --requires*: string@podman-container-list.name  # Containers that must start before this container
    --restart: podman-restart  # Restart policy when the container exits
    --retry: int  # Number of retries on image pull failure
    --retry-delay: podman-duration  # Delay between image pull retries
    --rm  # Automatically remove the container when it exits
    --rootfs  # First positional argument is an exploded rootfs path rather than an image
    --sdnotify: string@[container conmon healthy ignore]  # Control systemd sd-notify behavior
    --seccomp-policy: string@[default image]  # Policy for selecting a seccomp profile
    --secret*: podman-secret-spec  # Add secret to container
    --security-opt*: string  # Security options (label=..., seccomp=..., apparmor=..., no-new-privileges)
    --shm-size: podman-bytes  # Size of /dev/shm
    --shm-size-systemd: podman-bytes  # Size of systemd-specific tmpfs mounts (/run, /run/lock)
    --stop-signal: string@signals  # Signal to stop the container
    --stop-timeout: int  # Timeout in seconds to stop the container
    --storage-opt*: podman-kv  # Storage driver options for the container
    --subgidname: string  # Name of range listed in /etc/subgid for user namespace
    --subuidname: string  # Name of range listed in /etc/subuid for user namespace
    --sysctl*: podman-assign  # Namespaced kernel parameters (key=value)
    --systemd: string@["true" "false" always]  # Run container in systemd mode
    --timeout: int  # Max seconds container is allowed to run before being killed
    --tls-verify  # Require HTTPS and verify certificates when contacting registries
    --tmpfs*: string  # Mount a tmpfs directory
    --tty(-t)  # Allocate a pseudo-TTY
    --tz: string  # Timezone inside container ('local' or IANA zone)
    --uidmap*: string  # UID map for the user namespace
    --ulimit*: podman-ulimit  # Ulimit options ('host' or type=soft[:hard])
    --umask: string  # Set umask inside the container (e.g. 0022)
    --unsetenv*: string  # Unset default image environment variables
    --unsetenv-all  # Unset all default image environment variables
    --user(-u): podman-user  # Username or UID (name|uid[:group|gid])
    --userns: podman-userns-mode  # User namespace mode
    --uts: podman-uts-mode  # UTS namespace mode
    --variant: string@[v8 v7 v6 v5]  # Architecture variant for choosing images
    --volume(-v)*: podman-volume  # Bind mount a volume
    --volume-driver: string  # Optional volume driver for the container
    --volumes-from*: [container: string@podman-container-list.name (":" opts: list<string@[ro rw z]>)?]  # Mount volumes from another container
    --workdir(-w): string  # Working directory inside the container
    --help(-h)  # Print usage
)

# Image build options
# (of `podman image build`, `podman buildx build` and `podman farm build`)
type podman-build-flags = (
    --add-host*: podman-host-ip  # Add a custom host-to-IP mapping (host:ip)
    --all-platforms  # Attempt to build for all base image platforms
    --annotation*: podman-kv  # Set OCI manifest annotations on the built image
    --arch: string@[amd64 arm64 arm 386 ppc64le s390x riscv64]  # Target architecture
    --authfile: path  # Path of the authentication file
    --build-arg*: podman-kv  # Build-time variable assignment (arg=value)
    --build-arg-file: path  # File of arg=value lines to supply to the builder
    --build-context*: podman-kv  # Additional named build context (name=path|url)
    --cache-from*: string  # Remote repositories used as cache sources
    --cache-to*: string  # Remote repositories used as cache destinations
    --cache-ttl: podman-duration  # Only consider cache images under this duration
    --cap-add*: list<string@$PODMAN_CAPABILITIES>  # Add Linux capabilities during RUN
    --cap-drop*: list<string@$PODMAN_CAPABILITIES>  # Drop Linux capabilities during RUN
    --cert-dir: directory  # Certificates directory for registry access
    --cgroup-parent: string  # Optional parent cgroup for RUN containers
    --cgroupns: string@[private host]  # Cgroup namespace mode during RUN
    --compat-volumes  # Trigger VOLUME instruction semantics more like Docker
    --compress  # Legacy option (no effect)
    --cpp-flag*: string  # Additional flags passed to C preprocessor on Containerfile.in
    --cpu-period: int  # Limit CPU CFS period
    --cpu-quota: int  # Limit CPU CFS quota
    --cpu-shares(-c): int  # CPU shares (relative weight)
    --cpuset-cpus: string  # CPUs allowed to execute (0-3, 0,1)
    --cpuset-mems: string  # NUMA memory nodes allowed to execute
    --created-annotation  # Set org.opencontainers.image.created annotation
    --creds: string  # Registry credentials (USERNAME[:PASSWORD])
    --cw: string  # Confidential workload options
    --decryption-key*: string  # Key needed to decrypt base images
    --device*: podman-device  # Additional devices to provide during RUN
    --disable-compression(-D)  # Do not compress layers by default
    --disable-content-trust  # Docker-compatible NOOP option
    --dns*: string  # Custom DNS servers or 'none'
    --dns-option*: string  # Custom DNS options
    --dns-search*: string  # Custom DNS search domains
    --env*: podman-env  # Set environment variables in the built image
    --file(-f)*: path  # Pathname or URL of a Containerfile/Dockerfile
    --force-rm  # Always remove intermediate containers after a build
    --format: string@[oci docker]  # Image manifest format (oci or docker)
    --from: podman-image-ref  # Override the first FROM image
    --group-add*: [(string@groups | "keep-groups")]  # Additional groups for RUN processes
    --hooks-dir*: directory  # OCI hooks directory
    --http-proxy  # Pass through HTTP proxy env vars
    --identity-label  # Add default io.buildah.version identity label
    --ignorefile: path  # Alternate .containerignore / .dockerignore file path
    --iidfile: path  # Write the built image ID to this file
    --inherit-annotations  # Inherit annotations from base image
    --inherit-labels  # Inherit labels from base image
    --ipc: podman-ipc-mode  # IPC namespace mode
    --isolation: string@[oci rootless chroot]  # Process isolation technology
    --jobs: int  # Number of stages to run in parallel
    --label*: podman-kv  # Set metadata labels on the built image
    --layer-label*: podman-kv  # Set metadata labels on intermediate layers
    --layers  # Cache intermediate layers during build
    --logfile: path  # Log build output to file instead of stdout/stderr
    --logsplit  # Split logfile into separate files per platform
    --manifest: string  # Add built image to the specified manifest list
    --memory(-m): podman-bytes  # Memory limit
    --memory-swap: podman-swap-bytes  # Memory + swap limit
    --network*: podman-network-mode  # Network mode or network names during RUN
    --no-cache  # Do not use cached intermediate images
    --no-hostname  # Do not create /etc/hostname during RUN
    --no-hosts  # Do not create /etc/hosts during RUN
    --omit-history  # Omit build history information from built image
    --os: string@[linux windows darwin freebsd]  # Override target OS
    --os-feature*: string  # Required OS feature
    --os-version: string  # Required OS version
    --output(-o): string  # Custom build output destination (type=local,dest=path)
    --pid: podman-pid-mode  # PID namespace mode
    --platform*: list<podman-platform>  # Target platform(s) OS/ARCH[/VARIANT]
    --pull: string@[always missing never newer "true" "false"]  # Base image pull policy
    --quiet(-q)  # Suppress build output
    --retry: int  # Number of retries on pull/push failure
    --retry-delay: podman-duration  # Delay between retries
    --rewrite-timestamp  # Rewrite timestamps in layer tarballs to --timestamp
    --rm  # Remove intermediate containers after a successful build
    --runtime-flag*: string  # Extra flags for the OCI runtime
    --save-stages  # Tag all intermediate stages during multi-stage build
    --sbom: string  # SBOM preset configuration
    --sbom-image-output: string  # Path inside built image to write SBOM
    --sbom-image-purl-output: string  # Path inside built image to write PURL list
    --sbom-merge-strategy: string  # Strategy to merge SBOM results
    --sbom-output: path  # Local file path to write SBOM
    --sbom-purl-output: path  # Local file path to write PURL list
    --sbom-scanner-command*: string  # Scanner command inside scanner image
    --sbom-scanner-image: string  # Scanner image to use
    --secret*: string  # Secret exposed to RUNmounts (id=mysecret,src=path)
    --security-opt*: string  # Security options
    --shm-size: podman-bytes  # Size of /dev/shm
    --sign-by: string  # Sign image with GPG key fingerprint
    --skip-unused-stages  # Skip stages in multi-stage builds that do not affect target
    --source-date-epoch: int  # Set image/layer timestamps from SOURCE_DATE_EPOCH
    (
        --squash  # Squash newly built layers into one
        | --squash-all  # Squash all layers (including base image) into one
    )?
    --ssh*: string  # SSH agent socket or keys exposed to build
    --Stage-labels  # Legacy stage labels compatibility
    --stdin  # Pass STDIN into RUN containers
    --tag(-t)*: string  # Tag name(s) to apply to the built image
    --target: string  # Target build stage
    --timestamp: int  # Set created timestamp to seconds since epoch
    --tls-verify  # Require HTTPS and verify certificates
    --ulimit*: podman-ulimit  # Ulimit options
    --unsetannotation*: string  # Unset inherited annotations
    --unsetenv*: string  # Unset environment variables from final image
    --unsetlabel*: string  # Unset inherited labels
    --userns: podman-userns-mode  # User namespace mode
    --userns-gid-map: string  # GID mapping for user namespace
    --userns-gid-map-group: string  # Subgid group name
    --userns-uid-map: string  # UID mapping for user namespace
    --userns-uid-map-user: string  # Subuid user name
    --uts: podman-uts-mode  # UTS namespace mode
    --variant: string@[v8 v7 v6 v5]  # Override target architecture variant
    --volume(-v)*: podman-volume  # Bind mount host directory into RUN containers
    --help(-h)  # Print usage
)

# Signing options
# (of `podman image push`, `podman manifest push` and `podman artifact push`)
type podman-signing-flags = (
    --sign-by: string  # Add a signature using the specified GPG key
    --sign-by-sigstore: path  # Sign using a sigstore parameter file
    --sign-by-sigstore-private-key: path  # Sign using a sigstore private key file
    --sign-by-sq-fingerprint: string  # Sign using a Sequoia-PGP key fingerprint
    --sign-passphrase-file: path  # Read signing passphrase from file
)

# Pod options
# (of `podman pod create` and `podman pod clone`)
type podman-pod-create-flags = (
    --add-host*: podman-host-ip  # Add a custom host-to-IP mapping (host:ip)
    --blkio-weight: int  # Block IO relative weight (10..1000)
    --blkio-weight-device*: podman-device-weight  # Per-device Block IO weight
    --cgroup-parent: string  # Parent cgroup for the pod
    --cpu-shares(-c): int  # CPU shares (relative weight)
    --cpus: string  # Number of CPUs
    --cpuset-cpus: string  # CPUs in which to allow execution
    --cpuset-mems: string  # MEMs in which to allow execution
    --device*: podman-device  # Add a host device to the pod
    --device-read-bps*: podman-device-rate  # Limit read rate from a device
    --device-write-bps*: podman-device-rate  # Limit write rate to a device
    --dns*: string  # Custom DNS servers
    --dns-option*: string  # Custom DNS options
    --dns-search*: string  # Custom DNS search domains
    --exit-policy: string@[continue stop]  # Behavior when the last container exits
    --gidmap*: string  # GID map for the user namespace
    --gpus*: string  # GPU devices to add to the pod
    --hostname(-h): string  # Set the pod's hostname
    --hosts-file: [(string@[image none] | path)]  # Base file for /etc/hosts
    --infra  # Create an infra container to share namespaces
    --infra-command: string  # Command to run on the infra container
    --infra-conmon-pidfile: path  # File to write the infra container's conmon PID
    --infra-image: podman-image-ref  # Image to use for the infra container
    --infra-name: string  # Name used for the pod's infra container
    --ip: string  # Static IPv4 address for the pod
    --ip6: string  # Static IPv6 address for the pod
    --label(-l)*: podman-kv  # Set metadata labels on the pod
    --label-file*: path  # Read line-delimited labels from a file
    --mac-address: string  # Static MAC address for the pod
    --memory(-m): podman-bytes  # Memory limit for the pod
    --memory-swap: podman-swap-bytes  # Memory + swap limit for the pod
    --name(-n): string  # Assign a name to the pod
    --network*: podman-network-mode  # Connect the pod to network(s)
    --network-alias*: string  # Network-scoped alias for the pod
    --no-hosts  # Do not create /etc/hosts in the pod
    --pid: podman-pid-mode  # PID namespace mode for the pod
    --pod-id-file: path  # Write the pod ID to this file
    --publish(-p)*: podman-port  # Publish pod port(s) to the host
    --replace  # Replace an existing pod with the same name
    --restart: podman-restart  # Restart policy for containers in the pod
    --security-opt*: string  # Security options for the pod
    --share: list<string@[cgroup ipc net pid uts user none]>  # Kernel namespaces shared by the pod
    --share-parent  # Use the pod cgroup as cgroup parent for all containers
    --shm-size: podman-bytes  # Size of /dev/shm in the pod
    --shm-size-systemd: podman-bytes  # Size of systemd-specific tmpfs mounts
    --subgidname: string  # Subgid range name
    --subuidname: string  # Subuid range name
    --sysctl*: podman-assign  # Sysctl options for the pod
    --uidmap*: string  # UID map for the user namespace
    --userns: podman-userns-mode  # User namespace mode
    --uts: podman-uts-mode  # UTS namespace mode
    --volume(-v)*: podman-volume  # Bind mount a volume into the pod
    --volumes-from*: string@podman-container-list.name  # Mount volumes from container(s)
    --help(-h)  # Print usage
)

# --- podman ---------------------------------------------------------------------------------------

# Manage pods, containers and images. The options in `@global` may also follow a subcommand;
# `--connection`, `--url`, `--remote` and `--identity` only come before it.
@expand podman-shorthands
@global [--cdi-spec-dir --cgroup-manager --conmon --cpu-profile --default-mounts-file --events-backend --help --hooks-dir --imagestore --log-level --max-workers --memory-profile --network-config-dir --pull-option --registries-conf --root --runroot --runtime --runtime-flag --storage-driver --storage-opt --syslog --tmpdir --trace --transient-store --volumepath]
@at-most-one [--help --version]
@example "Create an image using a `Dockerfile` or `Containerfile` in the specified directory" "podman build <path_to_directory>"
@example "Create an image with a specified tag" "podman build -t <image_name_version> <path_to_directory>"
@example "Create an image from a non-standard file" "podman build -f <Containerfile_different> ."
@example "Create an image without using any previously cached images" "podman build --no-cache <path_to_directory>"
@example "Create an image suppressing all output" "podman build -q <path_to_directory>"
@example "Create an image from a specific container" "podman commit <container> <image>:<tag>"
@example "Apply an `ENV` instruction to the created image" 'podman commit -c "ENV <name>=<value>" <container> <image>:<tag>'
@example "Apply `LABEL`, `ENTRYPOINT`, and `CMD` instruction to the created image" 'podman commit -c CMD=<command> -c ENTRYPOINT=<command> -c "LABEL <key>=<value>" <container> <image>:<tag>'
@example "Create an image with a specific author and comment in the metadata" 'podman commit -a "<author>" -m "<comment>" <container> <image>:<tag>'
@example "Create an image without pausing the container during commit" "podman commit -p false <container> <image>:<tag>"
@example "Display help" "podman commit --help"
@example "Open an interactive shell inside a running container" "podman exec -it <container_name> <sh>"
@example "Run a command in the background (detached) inside a running container" "podman exec -d <container_name> <command>"
@example "Run a command in a specific working directory" "podman exec -it -w <path_to_directory> <container_name> <command>"
@example "Run a command as a specific user" "podman exec -u <user> <container_name> <command>"
@example "Run a command with an environment variable set" "podman exec -e <variable_name>=<value> <container_name> <command>"
@example "Run a command in the latest created container (not available on macOS and Windows)" "podman exec -l <command>"
@example "Export a container's filesystem to a `.tar` file" "podman export -o <path_to_file_tar> <container_name_or_id>"
@example "Export a container's filesystem to `stdout`" "podman export <container_name_or_id> o> <path_to_file_tar>"
@example "List all container images" "podman images"
@example "List all container images including intermediates" "podman images -a"
@example "List the output in quiet mode (only numeric IDs)" "podman images -q"
@example "List all images not used by any container" "podman images -f dangling=true"
@example "List images that contain a substring in their name" 'podman images "<image_image>"'
@example "Import a tarball from a local file and create an image" "podman import <path_to_tarball_tar> <image_tag>"
@example "Import a tarball from a URL" "podman import <https_example_com_image_tar> <image_tag>"
@example "Import a tarball and add a commit message" 'podman import -m "<commit_message>" <path_to_tarball_tar> <image_tag>'
@example "Import a tarball and set a default command (required for running the container)" "podman import -c CMD=<bin_bash> <path_to_tarball_tar> <image_tag>"
@example "Load an image from a `.tar` file" "podman load -i <path_to_file_tar>"
@example "Load an image from a compressed `.tar` file" "podman load -i <path_to_file_tar_ext>"
@example "Load an image and display quiet output (only show the image ID)" "podman load -q -i <path_to_file_tar>"
@example "Load an image from `stdin`" "open --raw <path_to_file_tar> | podman load"
@example "Display the logs of a container" "podman logs <container_name>"
@example "Display the logs of a container and follow log output" "podman logs -f <container_name>"
@example "Display the last 10 lines of logs" "podman logs --tail 10 <container_name>"
@example "Display the logs with timestamps" "podman logs -t <container_name>"
@example "Display the logs generated in the last 10 minutes" "podman logs --since 10m <container_name>"
@example "Display the logs of multiple containers, prefixed with the container name" "podman logs -n <container_name1> <container_name2>"
@example "Display the logs of the latest created container" "podman logs -l"
@example "List all Podman containers (running and stopped)" "podman ps -a"
@example "Show the latest created container (includes all states)" "podman ps -l"
@example "Filter containers that contain a substring in their name" 'podman ps -f "name=<name>"'
@example "Filter containers that share a given image as an ancestor" 'podman ps -f "ancestor=<image>:<tag>"'
@example "Filter containers by exit status code" 'podman ps -a -f "exited=<code>"'
@example "Filter containers by status" 'podman ps -f "status=<created_running_removing_paused_exited_dead>"'
@example "Filter containers that mount a specific volume or have a volume mounted in a specific path" 'podman ps -f "volume=<path_to_directory>" --format "table \{\{.ID\}\}\t\{\{.Image\}\}\t\{\{.Names\}\}\t\{\{.Mounts\}\}"'
@example "Pull a specific container image" "podman pull <image>:<tag>"
@example "Pull a container image in quiet mode" "podman pull -q <image>:<tag>"
@example "Pull all tags of a container image" "podman pull -a <image>"
@example "Pull a container image for a specific platform" "podman pull --platform <linux_arm64> <image>:<tag>"
@example "Pull a container image without TLS verification" "podman pull --tls-verify=false <image>:<tag>"
@example "Display help" "podman pull -h"
@example "Remove one or more stopped containers" "podman rm <container_name1> <container_name2>"
@example "Force remove a running or paused container" "podman rm -f <container_name>"
@example "Remove a container and its anonymous volumes" "podman rm -v <container_name>"
@example "Remove a container and all containers that depend on it" "podman rm --depend <container_name>"
@example "Remove all exited containers" "podman rm --filter status=exited"
@example "Force remove all containers, regardless of their state" "podman rm -f -a"
@example "Remove containers without failing if they do not exist" "podman rm -i <container_name1> <container_name2>"
@example "Remove one or more images given their names" "podman rmi <image1_tag> <image2_tag>"
@example "Force remove an image" "podman rmi -f <image>"
@example "Remove an image without deleting untagged parents" "podman rmi --no-prune <image>"
@example "Display help" "podman rmi -h"
@example "Run command in a new container from a tagged image" "podman run <image_tag> <command>"
@example "Run command in a new container in background and display its ID" "podman run -d <image_tag> <command>"
@example "Run command in a one-off container in interactive mode and pseudo-TTY" "podman run --rm -it <image_tag> <command>"
@example "Run command in a new container with passed environment variables" "podman run -e '<variable>=<value>' -e <variable> <image_tag> <command>"
@example "Run command in a new container with bind mounted volumes" "podman run -v /<path_to_host_directory>:/<path_to_container_directory> <image_tag> <command>"
@example "Run command in a new container with published ports" "podman run -p <host_port>:<container_port> <image_tag> <command>"
@example "Run command in a new container overwriting the entrypoint of the image" "podman run --entrypoint <command> <image_tag>"
@example "Run command in a new container connecting it to a network" "podman run --network <network> <image_tag>"
@example "Save an image to a `.tar` file" "podman save -o <path_to_file_tar> <image_tag>"
@example "Save an image to `stdout`" "podman save <image_tag> o> <path_to_file_tar>"
@example "Save an image with compression" "podman save <image_tag> | <gzip_bzip2_xz_zstd_zstdchunked> o> <path_to_file_tar_ext>"
@example "Transfer an image to remote system with on-the-fly compression and progress bar" "podman save <image_tag> | zstd -T 0 --ultra | pv | ssh <username>@<remote_host> podman load"
@example "Create a container from an image, with a custom name" "podman run --name <container_name> <image>"
@example "Start or stop an existing container" "podman <start_stop> <container_name>"
@example "Pull an image from a registry (defaults to Docker Hub)" "podman pull <image>"
@example "Remove a stopped container" "podman rm <container_name>"
@example "Display the logs of one or more containers and follow log output" "podman logs -f <container_name_or_id1> <container_name_or_id2>"
@example "Pull an image" "podman pull vaultwarden/server:latest"
@example "Delete a container" "podman rm <container-name>"
export extern podman [
    shorthand?: string@podman-shorthands.name  # Shorthand of a container, image or system command
    --version(-v)  # Print version information and quit
    --cdi-spec-dir*: directory  # CDI spec directory path
    --cgroup-manager: string@[cgroupfs systemd]  # Cgroup manager to use
    --config: directory  # Directory containing authentication config file
    --conmon: path  # Path of the conmon binary
    --connection(-c): string@podman-connections.name  # Remote service connection to use
    --cpu-profile: path  # Path for CPU-profiling results
    --debug(-D)  # Enable debug log level
    --default-mounts-file: path  # Path to default mounts file
    --events-backend: string@[file journald none]  # Events logger backend
    --help  # Print usage
    --hooks-dir*: directory  # OCI hooks directory path
    --identity: path  # SSH identity file for remote connection
    --imagestore: directory  # Separate image store directory
    --log-level: string@[trace debug info warn warning error fatal panic]  # Log messages above specified level
    --max-workers: int  # Max workers for parallel operations
    --memory-profile: path  # Path for memory-profiling results
    --module*: string  # Load containers.conf(5) module
    --network-cmd-path: path  # Path to slirp4netns/pasta helper binary
    --network-config-dir: directory  # Configuration directory for networks
    --out: path  # Send podman stdout output to a file
    --pull-option*: podman-kv  # Options controlling how images are pulled
    --registries-conf: path  # Path to registries.conf
    --remote(-r)  # Access remote Podman service
    --root: directory  # Graph root storage directory
    --runroot: directory  # Runtime state storage directory
    --runtime: string  # OCI-compatible runtime binary name or path
    --runtime-flag*: string  # Global flags for the container runtime
    --ssh: string@[golang native]  # SSH transport mode
    --storage-driver: string@[overlay vfs btrfs zfs]  # Storage driver for images and containers
    --storage-opt*: podman-kv  # Storage driver options
    --syslog  # Output internal logs to syslog as well as console
    --tls-ca: path  # TLS CA certificate PEM file for remote service
    --tls-cert: path  # TLS client certificate PEM file for remote service
    --tls-details: path  # Path to containers-tls-details.yaml(5)
    --tls-key: path  # TLS client private key PEM file for remote service
    --tmpdir: directory  # Temporary directory for libpod state content
    --trace  # Enable OpenTracing output
    --transient-store  # Enable transient container storage
    --url: string  # URL to access Podman service (CONTAINER_HOST)
    --volumepath: directory  # Volume data storage directory
]

# --- Containers -----------------------------------------------------------------------------------

# Manage containers
export extern "podman container" [--help(-h)]

# Run a command in a new container
@at-most-one [--rm --restart]
@at-most-one [--rmi --restart]
@at-most-one [--detach --attach]
export extern "podman container run" [
    image: podman-image-ref  # Image to create the container from
    ...command: string@(remote image)  # Command and arguments to run inside the container
    --detach(-d)  # Run container in background and print container ID
    --detach-keys: string  # Key sequence for detaching a container
    --rmi  # Remove image after exit unless used by other containers (implies --rm)
    --sig-proxy  # Proxy received signals to the container process
    ...podman-container-create-flags
]

# Create a container without starting it
@at-most-one [--rm --restart]
export extern "podman container create" [
    image: podman-image-ref  # Image to create the container from
    ...command: string@(remote image)  # Command and arguments for the container
    --init-ctr: string@[always once]  # Make this a pod init container
    ...podman-container-create-flags
]

# Run a command in a running container
export extern "podman container exec" [
    container: string@podman-container-list.name(state: running)  # Running container
    ...command: string@(remote container)  # Command and arguments to execute
    --cidfile: path  # Read the container ID from this file
    --detach(-d)  # Run the exec session in the background
    --detach-keys: string  # Key sequence for detaching
    --env(-e)*: podman-env  # Set environment variables
    --env-file*: path  # Read environment variables from a file
    --interactive(-i)  # Keep STDIN open for the exec process
    --latest(-l)  # Act on the latest container podman is aware of
    --no-session  # Do not create a database session for the exec process
    --preserve-fd*: int  # Pass specific file descriptors to the container
    --preserve-fds: int  # Pass N additional file descriptors to the container
    --privileged  # Give extended privileges to the process
    --tty(-t)  # Allocate a pseudo-TTY
    --user(-u): podman-user  # Username or UID (name|uid[:group|gid])
    --workdir(-w): string  # Working directory inside the container
    --help(-h)  # Print usage
]

# List containers
export extern "podman container list(ls ps)" [
    --all(-a)  # Show all containers (default shows only running)
    --external  # Show containers in storage not controlled by Podman
    --filter(-f)*: podman-container-filter  # Filter output by conditions
    (
        --format: podman-format  # Pretty-print containers to JSON or Go template
        | --quiet(-q)  # Print numeric container IDs only
    )?
    (
        --last(-n): int  # Print the N last created containers
        | --latest(-l)  # Act on the latest container
    )?
    --no-trunc  # Display untruncated IDs and information
    --noheading  # Do not print column headers
    --ns  # Display namespace information
    --pod(-p)  # Print ID and name of the associated pod
    --size(-s)  # Display total file sizes
    --sort: string@[command created id image names runningfor size status]  # Sort output by field
    --sync  # Sync container state with OCI runtime
    --watch(-w): int  # Watch ps output on an interval in seconds
    --help(-h)  # Print usage
]

# Print the logs of one or more containers
export extern "podman container logs" [
    ...containers: string@podman-container-list.name  # Target containers
    --color  # Output multiple containers with distinct colors
    --follow(-f)  # Follow log output
    --latest(-l)  # Act on the latest container
    --names(-n)  # Output container names instead of IDs in log lines
    --since: string  # Show logs since TIMESTAMP or duration
    --tail: int  # Number of lines to show from the end of the logs
    --timestamps(-t)  # Show timestamps in log lines
    --until: string  # Show logs until TIMESTAMP or duration
    --help(-h)  # Print usage
]

# Stop one or more running containers
export extern "podman container stop" [
    ...containers: string@podman-container-list.name(state: running)  # Running containers to stop
    (
        --all(-a)  # Stop all running containers
        | --latest(-l)  # Act on the latest container
    )?
    --cidfile*: path  # Read container ID(s) from file(s)
    --filter(-f)*: podman-container-filter  # Filter containers to stop
    --ignore(-i)  # Ignore errors when a specified container is missing
    --time(-t): int  # Seconds to wait before killing the container
    --help(-h)  # Print usage
]

# Restart one or more containers
export extern "podman container restart" [
    ...containers: string@podman-container-list.name  # Containers to restart
    (
        --all(-a)  # Restart all containers regardless of state
        | --latest(-l)  # Act on the latest container
        | --running  # Restart only running containers
    )?
    --cidfile*: path  # Read container ID(s) from file(s)
    --filter(-f)*: podman-container-filter  # Filter containers to restart
    --time(-t): int  # Seconds to wait for stop before killing
    --help(-h)  # Print usage
]

# Start one or more containers
export extern "podman container start" [
    ...containers: string@podman-container-list.name(phase: stopped)  # Stopped containers to start
    (
        --all  # Start all containers regardless of state
        | --latest(-l)  # Act on the latest container
    )?
    --attach(-a)  # Attach container STDOUT and STDERR
    --detach-keys: string  # Key sequence for detaching
    --filter(-f)*: podman-container-filter  # Filter containers to start
    --interactive(-i)  # Keep STDIN open
    --pidfile: path  # Write the container process ID to this file
    --sig-proxy  # Proxy received signals to the process
    --help(-h)  # Print usage
]

# Remove one or more containers
export extern "podman container rm(remove)" [
    ...containers: string@podman-container-list.name  # Containers to remove
    (
        --all(-a)  # Remove all containers
        | --latest(-l)  # Act on the latest container
    )?
    --cidfile*: path  # Read container ID(s) from file(s)
    --depend  # Remove selected container and all containers that depend on it
    --filter*: podman-container-filter  # Filter containers to remove
    --force(-f)  # Force removal of running or unusable containers
    --ignore(-i)  # Ignore errors when a specified container is missing
    --time(-t): int  # Seconds to wait for stop before killing
    --volumes(-v)  # Remove anonymous volumes associated with the container
    --help(-h)  # Print usage
]

# Send a signal to one or more running containers
export extern "podman container kill" [
    ...containers: string@podman-container-list.name(state: running)  # Running containers to signal
    (
        --all(-a)  # Signal all running containers
        | --latest(-l)  # Act on the latest container
    )?
    --cidfile*: path  # Read container ID(s) from file(s)
    --signal(-s): string@signals  # Signal to send to the container
    --help(-h)  # Print usage
]

# Attach to a running container
export extern "podman container attach" [
    container?: string@podman-container-list.name(state: running)  # Running container
    --detach-keys: string  # Key sequence for detaching
    --latest(-l)  # Act on the latest container
    --no-stdin  # Do not attach STDIN
    --sig-proxy  # Proxy received signals to the process
    --help(-h)  # Print usage
]

# Display the running processes of a container
export extern "podman container top" [
    container?: string@podman-container-list.name(state: running)  # Running container
    ...descriptors: string  # Format descriptors or ps arguments
    --latest(-l)  # Act on the latest container
    --help(-h)  # Print usage
]

# Display a live stream of container resource usage statistics
export extern "podman container stats" [
    ...containers: string@podman-container-list.name  # Containers to watch
    --all(-a)  # Show all containers (default shows only running)
    --format: podman-format  # Pretty-print statistics to JSON or Go template
    --interval(-i): int  # Time in seconds between stats reports
    --latest(-l)  # Act on the latest container
    --no-reset  # Do not clear the screen between intervals
    --no-stream  # Disable streaming stats and only pull the first result
    --no-trunc  # Do not truncate output
    --help(-h)  # Print usage
]

# Copy files/folders between a container and the local filesystem
export extern "podman container cp" [
    source: podman-cp-path  # [CONTAINER:]SRC_PATH or - for stdin
    dest: podman-cp-path  # [CONTAINER:]DEST_PATH or - for stdout
    --archive(-a)  # Chown copied files to primary UID/GID of destination
    --overwrite  # Allow overwriting directories with non-directories and vice versa
    --help(-h)  # Print usage
]

# Pause all processes in one or more containers
export extern "podman container pause" [
    ...containers: string@podman-container-list.name(state: running)  # Running containers to pause
    (
        --all(-a)  # Act on all matching containers
        | --latest(-l)  # Act on the latest container
    )?
    --cidfile*: path  # Read container ID(s) from file(s)
    --filter(-f)*: podman-container-filter  # Filter containers
    --help(-h)  # Print usage
]

# Unpause the processes in one or more containers
export extern "podman container unpause" [
    ...containers: string@podman-container-list.name(state: paused)  # Paused containers to unpause
    (
        --all(-a)  # Act on all matching containers
        | --latest(-l)  # Act on the latest container
    )?
    --cidfile*: path  # Read container ID(s) from file(s)
    --filter(-f)*: podman-container-filter  # Filter containers
    --help(-h)  # Print usage
]

# List port mappings or a specific mapping for a container
export extern "podman container port" [
    container?: string@podman-container-list.name  # Target container
    port?: [port: int ("/" protocol: string@$PODMAN_PROTOCOLS)?]  # PRIVATE_PORT[/PROTO]
    --all(-a)  # Display port information for all containers
    --latest(-l)  # Act on the latest container
    --help(-h)  # Print usage
]

# Rename an existing container
export extern "podman container rename" [
    container: string@podman-container-list.name  # Container to rename
    new_name: string  # New name for the container
    --help(-h)  # Print usage
]

# Inspect changes to a container's filesystem
export extern "podman container diff" [
    container?: string@podman-container-list.name  # Container to inspect
    other?: string@podman-container-list.name  # Optional second container to compare against
    --format: string@[json]  # Output format
    --latest(-l)  # Act on the latest container
    --help(-h)  # Print usage
]

# Inspect changes to a container or image filesystem
export extern "podman diff" [
    object: [(string@podman-container-list.name | string@podman-image-list.image)]  # Container or image
    other?: [(string@podman-container-list.name | string@podman-image-list.image)]  # Second container or image
    --format: string@[json]  # Output format
    --latest(-l)  # Act on the latest container
    --help(-h)  # Print usage
]

# Export a container's filesystem contents as a tar archive
export extern "podman container export" [
    container: string@podman-container-list.name  # Container to export
    --output(-o): path  # Write to file instead of STDOUT
    --help(-h)  # Print usage
]

# Create new image based on the changed container
export extern "podman container commit" [
    container: string@podman-container-list.name  # Source container
    image?: string  # Target IMAGE[:TAG]
    --author(-a): string  # Author for the committed image
    --change(-c)*: string  # Apply Dockerfile instruction (CMD, ENV, EXPOSE, LABEL, ...)
    --config: path  # JSON container configuration file to merge into image
    --format(-f): string@[oci docker]  # Image manifest and metadata format
    --iidfile: path  # Write the committed image ID to this file
    --include-volumes  # Include container volumes as image volumes
    --message(-m): string  # Commit message for the new image
    --pause(-p)  # Pause container during commit
    --quiet(-q)  # Suppress output
    --squash(-s)  # Squash newly built layers into a single new layer
    --help(-h)  # Print usage
]

# Block on one or more containers until a condition is met
export extern "podman container wait" [
    ...containers: string@podman-container-list.name  # Containers to wait on
    --condition*: string@[configured created exited healthy initialized paused removing running stopped stopping unhealthy]  # Condition(s) to wait on
    --exit-first-match  # Return as soon as the first container matches
    --ignore  # Ignore non-existent containers
    --interval(-i): podman-duration  # Polling interval
    --latest(-l)  # Act on the latest container
    --help(-h)  # Print usage
]

# Update an existing container's resource limits and configuration
export extern "podman container update" [
    container?: string@podman-container-list.name  # Container to update
    --blkio-weight: int  # Block IO relative weight (10..1000)
    --blkio-weight-device*: podman-device-weight  # Per-device Block IO weight
    --cpu-period: int  # Limit CPU CFS period
    --cpu-quota: int  # Limit CPU CFS quota
    --cpu-rt-period: int  # Limit CPU real-time period in microseconds
    --cpu-rt-runtime: int  # Limit CPU real-time runtime in microseconds
    --cpu-shares(-c): int  # CPU shares (relative weight)
    --cpus: string  # Number of CPUs
    --cpuset-cpus: string  # CPUs in which to allow execution
    --cpuset-mems: string  # MEMs in which to allow execution
    --device-read-bps*: podman-device-rate  # Limit read rate from a device
    --device-read-iops*: podman-device-iops  # Limit read IOps from a device
    --device-write-bps*: podman-device-rate  # Limit write rate to a device
    --device-write-iops*: podman-device-iops  # Limit write IOps to a device
    --env(-e)*: podman-env  # Set or update environment variables
    --health-cmd: string  # Healthcheck command ('none' disables)
    --health-interval: podman-duration  # Interval for healthcheck
    --health-log-destination: string  # HealthCheck log destination
    --health-max-log-count: int  # Max attempts stored in HealthCheck log
    --health-max-log-size: int  # Max characters stored in HealthCheck log
    --health-on-failure: string@[none kill restart stop]  # Action when container turns unhealthy
    --health-retries: int  # Retries before container is marked unhealthy
    --health-start-period: podman-duration  # Bootstrap time before counting health failures
    --health-startup-cmd: string  # Startup healthcheck command
    --health-startup-interval: podman-duration  # Startup healthcheck interval
    --health-startup-retries: int  # Max startup retries
    --health-startup-success: int  # Consecutive startup successes required
    --health-startup-timeout: podman-duration  # Max time for startup healthcheck
    --health-timeout: podman-duration  # Max time to complete one healthcheck
    --latest(-l)  # Act on the latest container
    --memory(-m): podman-bytes  # Memory limit
    --memory-reservation: podman-bytes  # Memory soft limit
    --memory-swap: podman-swap-bytes  # Swap limit (-1 for unlimited)
    --memory-swappiness: int  # Memory swappiness (0..100, -1 for default)
    --no-healthcheck  # Disable container healthchecks
    --pids-limit: int  # Container pids limit (-1 for unlimited)
    --restart: podman-restart  # Restart policy when container exits
    --ulimit*: podman-ulimit  # Ulimit options
    --unsetenv*: string  # Unset environment variables in the container
    --help(-h)  # Print usage
]

# Display the configuration of one or more containers
export extern "podman container inspect" [
    ...containers: string@podman-container-list.name  # Containers to inspect
    --format(-f): podman-format  # Format output to JSON or Go template
    --latest(-l)  # Act on the latest container
    --size(-s)  # Display total file size
    --help(-h)  # Print usage
]

# Remove all non-running containers
export extern "podman container prune" [
    --filter*: podman-prune-filter  # Filter values (until=<timestamp>, label=<key>=<val>)
    --force(-f)  # Do not prompt for confirmation
    --help(-h)  # Print usage
]

# Check if a container exists in local storage
export extern "podman container exists" [
    container: string@podman-container-list.name  # Container name or ID
    --external  # Check external storage containers as well
    --help(-h)  # Print usage
]

# Initialize one or more created containers without starting them
export extern "podman container init" [
    ...containers: string@podman-container-list.name(phase: stopped)  # Containers to initialize
    (
        --all(-a)  # Initialize all containers
        | --latest(-l)  # Act on the latest container
    )?
    --help(-h)  # Print usage
]

# Mount a working container's root filesystem
export extern "podman container mount" [
    ...containers: string@podman-container-list.name  # Containers to mount
    (
        --all(-a)  # Mount all containers
        | --latest(-l)  # Act on the latest container
    )?
    --format: string@[json]  # Print mounted containers in JSON format
    --no-trunc  # Do not truncate output
    --help(-h)  # Print usage
]

# Unmount working container root filesystems
export extern "podman container unmount(umount)" [
    ...containers: string@podman-container-list.name  # Containers to unmount
    (
        --all(-a)  # Unmount all mounted containers
        | --latest(-l)  # Act on the latest container
    )?
    --force(-f)  # Force unmount even if busy
    --help(-h)  # Print usage
]

# Checkpoint one or more containers (CRIU)
export extern "podman container checkpoint" [
    ...containers: string@podman-container-list.name(state: running)  # Running containers to checkpoint
    (
        --all(-a)  # Checkpoint all running containers
        | --latest(-l)  # Act on the latest container
    )?
    --compress(-c): string@[gzip none zstd]  # Compression algorithm for exported checkpoint archive
    --create-image: string  # Create checkpoint OCI image with specified name
    --export(-e): path  # Export checkpoint to a tar.gz file
    --file-locks  # Checkpoint container with active file locks
    --ignore-rootfs  # Do not include rootfs changes when exporting
    --ignore-volumes  # Do not export associated volumes
    --keep(-k)  # Keep all temporary checkpoint files
    --leave-running(-R)  # Leave container running after writing checkpoint
    --pre-checkpoint(-P)  # Dump memory only and leave container running
    --print-stats  # Display checkpoint statistics
    --tcp-established  # Checkpoint container with established TCP connections
    --with-previous  # Checkpoint container using pre-checkpoint images
    --help(-h)  # Print usage
]

# Restore one or more containers from a checkpoint
export extern "podman container restore" [
    ...containers: [(string@podman-container-list.name | string@podman-image-list.image)]  # Containers or checkpoint images
    (
        --all(-a)  # Restore all checkpointed containers
        | --latest(-l)  # Act on the latest container
    )?
    --file-locks  # Restore container with file locks
    --ignore-rootfs  # Do not apply rootfs changes from exported archive
    --ignore-static-ip  # Ignore static IP set at creation
    --ignore-static-mac  # Ignore static MAC set at creation
    --ignore-volumes  # Do not restore volume contents from archive
    --import(-i): path  # Restore from exported checkpoint archive
    --import-previous: path  # Restore using exported pre-checkpoint archive
    --keep(-k)  # Keep all temporary checkpoint files
    --name(-n): string  # New name for container restored from archive
    --pod: string@podman-pod-list.name  # Restore container into an existing pod
    --print-stats  # Display restore statistics
    --publish(-p)*: podman-port  # Override published ports on restore
    --tcp-close  # Close established TCP connections on restore
    --tcp-established  # Restore container with established TCP connections
    --help(-h)  # Print usage
]

# Clone an existing container
export extern "podman container clone" [
    container: string@podman-container-list.name  # Source container to clone
    name?: string  # Name for the cloned container
    image?: podman-image-ref  # Optional replacement image
    --destroy  # Destroy the original container
    --force(-f)  # Force destruction of existing container
    --run  # Start the new cloned container immediately
    ...podman-container-create-flags
]

# Clean up network and mount state left by stopped containers
export extern "podman container cleanup" [
    ...containers: string@podman-container-list.name  # Containers to clean up
    (
        --all(-a)  # Clean up all containers
        | --latest(-l)  # Act on the latest container
    )?
    --exec: string  # Clean up a specific exec session ID instead
    --rm  # Remove container after cleanup
    --rmi  # Remove container's image after cleanup
    --help(-h)  # Print usage
]

# Execute the command described by an image label
export extern "podman container runlabel" [
    label: string@[RUN INSTALL UNINSTALL]  # Image label name to execute
    image: podman-image-ref  # Target image
    ...args: string  # Extra arguments appended to the label command
    --authfile: path  # Path of the authentication file
    --cert-dir: directory  # Directory containing TLS certificates and keys
    --creds: string  # Registry credentials (USERNAME[:PASSWORD])
    --display  # Preview the command that the label would run without executing it
    --name(-n): string  # Assign a name to the container
    --quiet(-q)  # Suppress progress output when pulling image
    --replace  # Replace existing container if present
    --tls-verify  # Require HTTPS and verify certificates
    --help(-h)  # Print usage
]

# --- Images ---------------------------------------------------------------------------------------

# Manage images
export extern "podman image" [--help(-h)]

# Build an image using instructions from Containerfiles
export extern "podman image build" [
    context?: path  # Build context directory or URL
    ...podman-build-flags
]

# List images in local storage
@example "List local container images" "podman image ls"
export extern "podman image list(ls)" [
    repository?: podman-image-ref  # Restrict to repository[:tag]
    --all(-a)  # Show all images (default hides intermediate images)
    --digests  # Show digests
    --filter(-f)*: podman-image-filter  # Filter output by conditions
    (
        --format: podman-format  # Format output to JSON or Go template
        | --quiet(-q)  # Display only image IDs
    )?
    --history  # Display image name history
    --no-trunc  # Do not truncate output
    --noheading(-n)  # Do not print column headings
    --sort: string@[created id repository size tag]  # Sort output by field
    --help(-h)  # Print usage
]

# Remove one or more images from local storage
export extern "podman image rm(remove)" [
    ...images: string@podman-image-list.image  # Images to remove
    --all(-a)  # Remove all images
    --force(-f)  # Force removal of images and using containers
    --ignore(-i)  # Ignore errors if a specified image does not exist
    --no-prune  # Do not remove untagged parent images
    --help(-h)  # Print usage
]

# Pull one or more images from a registry
@at-most-one [--platform --arch]
@at-most-one [--platform --os]
export extern "podman image pull" [
    ...images: podman-image-ref  # Images to pull
    --all-tags(-a)  # Pull all tagged images in the repository
    --arch: string@[amd64 arm64 arm 386 ppc64le s390x riscv64]  # Architecture override
    --authfile: path  # Path of the authentication file
    --cert-dir: directory  # Directory containing TLS certificates and keys
    --creds: string  # Registry credentials (USERNAME[:PASSWORD])
    --decryption-key*: string  # Key needed to decrypt the image
    --disable-content-trust  # Docker-compatible NOOP option
    --os: string@[linux windows darwin freebsd]  # OS override
    --platform: podman-platform  # Target platform OS/ARCH[/VARIANT]
    --policy: string@[always missing never newer]  # Pull policy
    --quiet(-q)  # Suppress progress output
    --retry: int  # Retries on pull failure
    --retry-delay: podman-duration  # Delay between retries
    --tls-verify  # Require HTTPS and verify certificates
    --variant: string@[v8 v7 v6 v5]  # Architecture variant override
    --help(-h)  # Print usage
]

# Push an image to a specified destination
export extern "podman image push" [
    image: string@podman-image-list.image  # Local image to push
    destination?: string  # Optional transport:destination
    --authfile: path  # Path of the authentication file
    --cert-dir: directory  # Directory containing TLS certificates and keys
    --compress  # Compress tarball layers when pushing to `dir:` transport
    --compression-format: string@[gzip zstd zstd:chunked]  # Compression format to use
    --compression-level: int  # Compression level
    --creds: string  # Registry credentials (USERNAME[:PASSWORD])
    --digestfile: path  # Write pushed manifest digest to file
    --disable-content-trust  # Docker-compatible NOOP option
    --encrypt-layer*: int  # 0-indexed layer indices to encrypt
    --encryption-key*: string  # Key with encryption protocol
    --force-compression  # Force specified compression even if destination differs
    --format(-f): string@[oci v2s1 v2s2]  # Manifest type to push
    --quiet(-q)  # Suppress progress output
    --remove-signatures  # Discard pre-existing signatures when pushing
    --retry: int  # Retries on push failure
    --retry-delay: podman-duration  # Delay between retries
    --tls-verify  # Require HTTPS and verify certificates
    ...podman-signing-flags
    --help(-h)  # Print usage
]

# Add one or more additional names to a local image
export extern "podman image tag" [
    image: podman-image-ref  # Source image
    ...targets: string  # New TARGET_IMAGE[:TAG] names
    --help(-h)  # Print usage
]

# Remove one or more names from a locally-stored image
export extern "podman image untag" [
    image: string@podman-image-list.image  # Target image
    ...names: string@podman-image-list.image  # Specific names/tags to remove (default: all)
    --help(-h)  # Print usage
]

# Save image(s) to an archive
export extern "podman image save" [
    ...images: string@podman-image-list.image  # Images to save
    --compress  # Compress tarball layers when saving to `dir` transport
    --format: string@[docker-archive oci-archive oci-dir docker-dir]  # Archive format
    --multi-image-archive(-m)  # Create a multi-image archive
    --output(-o): path  # Write archive to file
    --quiet(-q)  # Suppress progress output
    --uncompressed  # Accept uncompressed layers when saving OCI images
    --help(-h)  # Print usage
]

# Load image(s) from a tar archive
export extern "podman image load" [
    --input(-i): path  # Read from archive file instead of STDIN
    --quiet(-q)  # Suppress progress output
    --signature-policy: path  # Path to signature policy file
    --help(-h)  # Print usage
]

# Import a tarball to create a filesystem image
export extern "podman image import" [
    path: path  # Tarball path, URL, or - for STDIN
    reference?: string  # Target repository[:tag]
    --arch: string@[amd64 arm64 arm 386 ppc64le s390x riscv64]  # Architecture of imported image
    --change(-c)*: string  # Apply Dockerfile instruction to imported image
    --message(-m): string  # Commit message for imported image
    --os: string@[linux windows darwin freebsd]  # OS of imported image
    --quiet(-q)  # Suppress output
    --variant: string@[v8 v7 v6 v5]  # Architecture variant of imported image
    --help(-h)  # Print usage
]

# Show history of a specified image
@example "Show the history of a local container image" "podman image history <image>"
export extern "podman image history" [
    image: podman-image-ref  # Target image
    (
        --format: podman-format  # Format output to JSON or Go template
        | --quiet(-q)  # Print layer IDs only
    )?
    --human(-H)  # Display sizes and dates in human-readable format
    --no-trunc  # Do not truncate output
    --help(-h)  # Print usage
]

# Display the configuration of one or more images
export extern "podman image inspect" [
    ...images: string@podman-image-list.image  # Images to inspect
    --format(-f): podman-format  # Format output to JSON or Go template
    --help(-h)  # Print usage
]

# Check if an image exists in local storage
export extern "podman image exists" [
    image: podman-image-ref  # Image name or ID
    --help(-h)  # Print usage
]

# Inspect changes to an image's filesystem
export extern "podman image diff" [
    image: podman-image-ref  # Image to inspect
    other?: podman-image-ref  # Optional second image to compare against
    --format: string@[json]  # Output format
    --help(-h)  # Print usage
]

# Mount an image's root filesystem
export extern "podman image mount" [
    ...images: string@podman-image-list.image  # Images to mount
    --all(-a)  # Mount all images
    --format: string@[json]  # Output format
    --help(-h)  # Print usage
]

# Unmount an image's root filesystem
export extern "podman image unmount(umount)" [
    ...images: string@podman-image-list.image  # Images to unmount
    --all(-a)  # Unmount all mounted images
    --force(-f)  # Force unmount even if busy
    --help(-h)  # Print usage
]

# Remove unused images
@example "Delete all unused images (not just those without a tag)" "podman image prune -a"
export extern "podman image prune" [
    --all(-a)  # Remove all unused images, not just dangling ones
    --build-cache  # Remove persistent build cache created by --mount=type=cache
    --external  # Remove images even when used by external build containers
    --filter*: podman-prune-filter  # Filter values (until=<timestamp>, label=<key>=<val>)
    --force(-f)  # Do not prompt for confirmation
    --help(-h)  # Print usage
]

# Securely copy an image between hosts or local root/rootless stores
export extern "podman image scp" [
    source: string  # [USER@]HOST::IMAGE or local IMAGE
    dest?: string  # [USER@]HOST::[IMAGE] destination
    --compression-format: string@[gzip zstd]  # Compression algorithm for transfer archive
    --compression-level: int  # Compression level
    --format: string@[docker-archive oci-archive]  # Save format for transfer archive
    --quiet(-q)  # Suppress progress output
    --help(-h)  # Print usage
]

# Search registry for image
export extern "podman image search" [
    term: string  # Search term or registry/repository
    --authfile: path  # Path of the authentication file
    --cert-dir: directory  # Directory containing TLS certificates and keys
    --compatible  # Show stars, official, and automated columns
    --creds: string  # Registry credentials (USERNAME[:PASSWORD])
    --filter(-f)*: podman-search-filter  # Filter search results
    --format: podman-format  # Format output to JSON or Go template
    --limit: int  # Maximum number of results per registry
    --list-tags  # List available tags of the specified repository
    --no-trunc  # Do not truncate output
    --tls-verify  # Require HTTPS and verify certificates
    --help(-h)  # Print usage
]

# Create GPG signature for one or more images
export extern "podman image sign" [
    ...images: podman-image-ref  # Images to sign
    --all(-a)  # Sign all manifests of a multi-architecture image
    --authfile: path  # Path of the authentication file
    --cert-dir: directory  # Directory containing TLS certificates and keys
    --directory(-d): directory  # Alternate directory to store signatures
    --sign-by: string  # GPG key fingerprint or identity
    --help(-h)  # Print usage
]

# Print layer hierarchy of an image in a tree format
export extern "podman image tree" [
    image: podman-image-ref  # Target image
    --whatrequires  # Show all child layers and images dependent on the image
    --help(-h)  # Print usage
]

# Manage container image trust policy
export extern "podman image trust" [--help(-h)]

# Set default trust policy or add a trust policy for a registry
export extern "podman image trust set" [
    registry: string  # Registry or repository scope (or 'default')
    --pubkeysfile(-f)*: path  # Path to exported public key(s)
    --type(-t): string@[signedBy accept reject sigstoreSigned]  # Trust policy type
    --help(-h)  # Print usage
]

# Display system trust policy configuration
export extern "podman image trust show" [
    registry?: string  # Optional registry filter
    --json(-j)  # Output trust policy as JSON
    --raw  # Output raw policy.json file
    --help(-h)  # Print usage
]

# --- Registries -----------------------------------------------------------------------------------

# Log in to a container registry
@example "Log in to a registry (non-persistent on Linux; persistent on Windows/macOS)" "podman login <registry_example_org>"
@example "Log in to an insecure (HTTP) registry" "podman login --tls-verify false <registry_example_org>"
export extern "podman login" [
    registry?: string@hosts  # Registry server
    --authfile: path  # Path of the authentication file
    --cert-dir: directory  # Directory containing TLS certificates and keys
    --compat-auth-file: path  # Path of a Docker-compatible config file to update
    --get-login  # Return the current logged-in username for the registry
    (
        --password(-p): string  # Password for registry
        | --password-stdin  # Read password from STDIN
        | --secret: string@podman-secret-list.name  # Retrieve password from a Podman secret
    )?
    --tls-verify  # Require HTTPS and verify certificates
    --username(-u): string  # Username for registry
    --verbose(-v)  # Write detailed credential helper output
    --help(-h)  # Print usage
]

# Log out of a container registry
export extern "podman logout" [
    registry?: string@hosts  # Registry server
    --all(-a)  # Remove cached credentials for all registries
    --authfile: path  # Path of the authentication file
    --compat-auth-file: path  # Path of a Docker-compatible config file to update
    --help(-h)  # Print usage
]

# --- Pods -----------------------------------------------------------------------------------------

# Manage pods
export extern "podman pod" [--help(-h)]

# Create a new empty pod
export extern "podman pod create" [
    name?: string  # Name of the new pod
    ...podman-pod-create-flags
]

# Clone an existing pod
export extern "podman pod clone" [
    pod: string@podman-pod-list.name  # Source pod to clone
    name?: string  # Name of the cloned pod
    --destroy  # Destroy the original pod
    --start  # Start the newly cloned pod
    ...podman-pod-create-flags
]

# Check if a pod exists in local storage
export extern "podman pod exists" [
    pod: string@podman-pod-list.name  # Pod name or ID
    --help(-h)  # Print usage
]

# Display information describing one or more pods
export extern "podman pod inspect" [
    ...pods: string@podman-pod-list.name  # Pods to inspect
    --format(-f): podman-format  # Format output to JSON or Go template
    --latest(-l)  # Act on the latest pod
    --help(-h)  # Print usage
]

# Send the specified signal to containers in one or more pods
export extern "podman pod kill" [
    ...pods: string@podman-pod-list.name  # Target pods
    (
        --all(-a)  # Kill all containers in all pods
        | --latest(-l)  # Act on the latest pod
    )?
    --signal(-s): string@signals  # Signal to send to pod containers
    --help(-h)  # Print usage
]

# Fetch logs for a pod's containers
export extern "podman pod logs" [
    pod?: string@podman-pod-list.name  # Target pod
    --color  # Output containers within the pod in distinct colors
    --container(-c): string@podman-container-list.name  # Filter logs by a container belonging to the pod
    --follow(-f)  # Follow log output
    --latest(-l)  # Act on the latest pod
    --names(-n)  # Output container names instead of IDs
    --since: string  # Show logs since TIMESTAMP
    --tail: int  # Number of lines to show from the end of the logs
    --timestamps(-t)  # Show timestamps
    --until: string  # Show logs until TIMESTAMP
    --help(-h)  # Print usage
]

# Pause one or more pods
export extern "podman pod pause" [
    ...pods: string@podman-pod-list.name  # Pods to pause
    (
        --all(-a)  # Pause all running pods
        | --latest(-l)  # Act on the latest pod
    )?
    --help(-h)  # Print usage
]

# Unpause one or more pods
export extern "podman pod unpause" [
    ...pods: string@podman-pod-list.name  # Pods to unpause
    (
        --all(-a)  # Unpause all paused pods
        | --latest(-l)  # Act on the latest pod
    )?
    --help(-h)  # Print usage
]

# Remove all stopped pods and their containers
export extern "podman pod prune" [
    --force(-f)  # Do not prompt for confirmation
    --help(-h)  # Print usage
]

# List pods
export extern "podman pod ps(ls list)" [
    --ctr-ids  # Display container IDs
    --ctr-names  # Display container names
    --ctr-status  # Display container statuses
    --filter(-f)*: podman-pod-filter  # Filter output by conditions
    (
        --format: podman-format  # Pretty-print pods to JSON or Go template
        | --quiet(-q)  # Print pod IDs only
    )?
    --latest(-l)  # Act on the latest pod
    --no-trunc  # Do not truncate pod and container IDs
    --noheading  # Do not print column headers
    --ns  # Display namespace information of the pod
    --sort: string@[created id name status number]  # Sort output by field
    --help(-h)  # Print usage
]

# Restart one or more pods
export extern "podman pod restart" [
    ...pods: string@podman-pod-list.name  # Pods to restart
    (
        --all(-a)  # Restart all running pods
        | --latest(-l)  # Act on the latest pod
    )?
    --help(-h)  # Print usage
]

# Remove one or more pods
export extern "podman pod rm(remove)" [
    ...pods: string@podman-pod-list.name  # Pods to remove
    (
        --all(-a)  # Remove all pods
        | --latest(-l)  # Act on the latest pod
    )?
    --force(-f)  # Stop and remove running containers in the pod
    --ignore(-i)  # Ignore errors when a specified pod is missing
    --pod-id-file*: path  # Read pod ID(s) from file(s)
    --time(-t): int  # Seconds to wait for stop before killing
    --help(-h)  # Print usage
]

# Start one or more pods
export extern "podman pod start" [
    ...pods: string@podman-pod-list.name  # Pods to start
    (
        --all(-a)  # Start all pods
        | --latest(-l)  # Act on the latest pod
    )?
    --pod-id-file*: path  # Read pod ID(s) from file(s)
    --help(-h)  # Print usage
]

# Display a live stream of resource usage statistics for containers in pods
export extern "podman pod stats" [
    ...pods: string@podman-pod-list.name  # Pods to monitor
    (
        --all(-a)  # Provide stats for all pods
        | --latest(-l)  # Act on the latest pod
    )?
    --format: podman-format  # Format output to JSON or Go template
    --no-reset  # Disable resetting the screen when streaming
    --no-stream  # Disable streaming stats and only pull the first result
    --help(-h)  # Print usage
]

# Stop one or more pods
export extern "podman pod stop" [
    ...pods: string@podman-pod-list.name  # Pods to stop
    (
        --all(-a)  # Stop all running pods
        | --latest(-l)  # Act on the latest pod
    )?
    --ignore(-i)  # Ignore errors when a specified pod is missing
    --pod-id-file*: path  # Read pod ID(s) from file(s)
    --time(-t): int  # Seconds to wait for stop before killing
    --help(-h)  # Print usage
]

# Display the running processes of containers in a pod
export extern "podman pod top" [
    pod?: string@podman-pod-list.name  # Target pod
    ...descriptors: string  # Format descriptors or ps arguments
    --latest(-l)  # Act on the latest pod
    --help(-h)  # Print usage
]

# --- Networks -------------------------------------------------------------------------------------

# Manage networks
export extern "podman network" [--help(-h)]

# Connect a container to a network
@example "Connect a container to a network" "podman network connect <network_name> <container_name>"
export extern "podman network connect" [
    network: string@podman-network-list.name  # Target network
    container: string@podman-container-list.name  # Container to connect
    --alias*: string  # Network-scoped alias for container
    --ip: string  # Static IPv4 address for this network
    --ip6: string  # Static IPv6 address for this network
    --mac-address: string  # Static MAC address for this network
    --help(-h)  # Print usage
]

# Create a Podman network
@example "Create a user-defined network" "podman network create <network_name>"
export extern "podman network create" [
    name?: string  # Name of the new network
    --disable-dns  # Disable DNS plugin for this network
    --dns*: string  # DNS servers this network will use
    --driver(-d): string@[bridge macvlan ipvlan]  # Driver to manage the network
    --gateway*: string  # IPv4 or IPv6 gateway for the subnet
    --ignore  # Do not fail if the network already exists
    --interface-name: string  # Network interface name used by driver
    --internal  # Restrict external access from this network
    --ip-range*: string  # Allocate container IP from range
    --ipam-driver: string@[host-local dhcp none]  # IP Address Management driver
    --ipv6  # Enable IPv6 networking
    --label*: podman-kv  # Set metadata labels on the network
    --opt(-o)*: podman-kv  # Set driver-specific options
    --route*: string  # Static routes (<dest>,<gateway>[,<metric>])
    --subnet*: string  # Subnets in CIDR format
    --help(-h)  # Print usage
]

# Disconnect a container from a network
@example "Disconnect a container from a network" "podman network disconnect <network_name> <container_name>"
export extern "podman network disconnect" [
    network: string@podman-network-list.name  # Target network
    container: string@podman-container-list.name  # Container to disconnect
    --force(-f)  # Force removal of container from network
    --help(-h)  # Print usage
]

# Check if a network exists
@example "Check if a network exists" "podman network exists <network_name>"
export extern "podman network exists" [
    network: string@podman-network-list.name  # Network name or ID
    --help(-h)  # Print usage
]

# Display the network configuration for one or more networks
@example "Display detailed information about one or more networks" "podman network inspect <network_name1> <network_name2>"
export extern "podman network inspect" [
    ...networks: string@podman-network-list.name  # Networks to inspect
    --format(-f): podman-format  # Pretty-print network to JSON or Go template
    --help(-h)  # Print usage
]

# List networks
export extern "podman network ls(list)" [
    --filter(-f)*: podman-network-filter  # Filter networks
    (
        --format: podman-format  # Pretty-print networks to JSON or Go template
        | --quiet(-q)  # Display network names only
    )?
    --no-trunc  # Do not truncate network IDs
    --noheading(-n)  # Do not print column headers
    --help(-h)  # Print usage
]

# Remove all unused networks
export extern "podman network prune" [
    --filter*: podman-prune-filter  # Filter values (until=<timestamp>, label=<key>=<val>)
    --force(-f)  # Do not prompt for confirmation
    --help(-h)  # Print usage
]

# Reload firewall rules for one or more containers
export extern "podman network reload" [
    ...containers: string@podman-container-list.name  # Containers whose network rules to reload
    (
        --all(-a)  # Reload network configuration of all containers
        | --latest(-l)  # Act on the latest container
    )?
    --help(-h)  # Print usage
]

# Remove one or more networks
@example "Remove one or more networks" "podman network rm <network_name1> <network_name2>"
export extern "podman network rm(remove)" [
    ...networks: string@podman-network-list.name  # Networks to remove
    --force(-f)  # Remove any containers using the network
    --ignore(-i)  # Ignore errors if a specified network does not exist
    --time(-t): int  # Seconds to wait for running containers to stop
    --help(-h)  # Print usage
]

# Update an existing Podman network
export extern "podman network update" [
    network: string@podman-network-list.name  # Network to update
    --dns-add*: string  # Add network-level DNS nameservers
    --dns-drop*: string  # Remove network-level DNS nameservers
    --help(-h)  # Print usage
]

# --- Volumes --------------------------------------------------------------------------------------

# Manage volumes
export extern "podman volume" [--help(-h)]

# Create a new volume
@example "Create a named volume" "podman volume create <volume_name>"
export extern "podman volume create" [
    name?: string  # Name of the new volume
    --driver(-d): string  # Volume driver name
    --gid: int  # GID of the volume owner
    --ignore  # Do not fail if the volume already exists
    --label(-l)*: podman-kv  # Set metadata labels for the volume
    --opt(-o)*: podman-kv  # Set driver-specific options
    --uid: int  # UID of the volume owner
    --help(-h)  # Print usage
]

# Check if a volume exists
export extern "podman volume exists" [
    volume: string@podman-volume-list.name  # Volume name
    --help(-h)  # Print usage
]

# Export volume contents to a tar archive
@example "Export volume content to a `.tar` file" "podman volume export -o <path_to_file_tar> <volume_name>"
export extern "podman volume export" [
    volume: string@podman-volume-list.name  # Volume to export
    --output(-o): path  # Write archive to file instead of STDOUT
    --help(-h)  # Print usage
]

# Import tar archive contents into an existing volume
@example "Import tarball contents into an existing podman volume" "podman volume import <volume_name> <path_to_file_tar>"
export extern "podman volume import" [
    volume: string@podman-volume-list.name  # Destination volume
    source?: path  # Tarball file path (- for STDIN)
    --help(-h)  # Print usage
]

# Display detailed information on one or more volumes
export extern "podman volume inspect" [
    ...volumes: string@podman-volume-list.name  # Volumes to inspect
    --all(-a)  # Inspect all volumes
    --format(-f): podman-format  # Format output using Go template
    --help(-h)  # Print usage
]

# List volumes
export extern "podman volume ls(list)" [
    --filter(-f)*: podman-volume-filter  # Filter volumes
    (
        --format: podman-format  # Format output to JSON or Go template
        | --quiet(-q)  # Print volume names only
    )?
    --noheading(-n)  # Do not print column headers
    --help(-h)  # Print usage
]

# Mount a volume filesystem
export extern "podman volume mount" [
    ...volumes: string@podman-volume-list.name  # Volumes to mount
    --help(-h)  # Print usage
]

# Unmount a volume filesystem
export extern "podman volume unmount(umount)" [
    ...volumes: string@podman-volume-list.name  # Volumes to unmount
    --help(-h)  # Print usage
]

# Remove all unused volumes
@example "Remove all unused volumes" "podman volume prune -a"
export extern "podman volume prune" [
    --filter*: podman-volume-filter  # Filter volumes to prune
    --force(-f)  # Do not prompt for confirmation
    --help(-h)  # Print usage
]

# Reload all volumes from volume plugins
export extern "podman volume reload" [--help(-h)]

# Rename an existing volume
export extern "podman volume rename" [
    volume: string@podman-volume-list.name  # Existing volume
    new_name: string  # New volume name
    --help(-h)  # Print usage
]

# Remove one or more volumes
export extern "podman volume rm(remove)" [
    ...volumes: string@podman-volume-list.name  # Volumes to remove
    --all(-a)  # Remove all volumes
    --force(-f)  # Force removal even if used by a container
    --time(-t): int  # Seconds to wait for using containers to stop
    --help(-h)  # Print usage
]

# --- Machines -------------------------------------------------------------------------------------

# Manage Podman's virtual machine
@example "Start or stop a machine" "podman machine <start_stop> <name>"
export extern "podman machine" [--help(-h)]

# Copy files between host and the virtual machine
export extern "podman machine cp" [
    source: podman-machine-cp-path  # [MACHINE:]SRC_PATH
    dest: podman-machine-cp-path  # [MACHINE:]DEST_PATH
    --quiet(-q)  # Suppress copy status output
    --help(-h)  # Print usage
]

# Display machine host info
export extern "podman machine info" [
    --format(-f): podman-format  # Format output to JSON or Go template
    --help(-h)  # Print usage
]

# Initialize a new virtual machine
@example "Create a new machine with a specific name" "podman machine init <name>"
@example "Create a new machine with different resources" "podman machine init --cpus <4> --memory <4096> --disk-size <50>"
export extern "podman machine init" [
    name?: string  # Virtual machine name
    --cpus: int  # Number of CPUs
    --disk-size: int  # Disk size in GiB
    --ignition-path: path  # Custom Ignition config file path
    --image: string  # Bootable container or VM image URI/reference
    --image-path: path  # Legacy alias for --image
    --import-native-ca  # Import host trusted CA certificates into the VM
    --memory(-m): int  # Memory size in MiB
    --now  # Start the virtual machine immediately after initialization
    --playbook: path  # Run an Ansible playbook on first boot
    --provider: string@[qemu applehv hyperv libkrun wsl]  # Virtualization provider override
    --rootful  # Prefer rootful container execution by default
    --swap(-s): int  # Swap size in MiB
    --timezone: string  # Timezone inside the VM ('local' or IANA zone)
    --tls-verify  # Require HTTPS and verify certificates when pulling bootable image
    --update-connection(-u)  # Update default system connection to this machine
    --usb*: string  # USB host passthrough (bus=N,devnum=M or vendor=V,product=P)
    --user-mode-networking  # Route traffic via user-mode networking on host
    --username: string  # Username used inside VM image
    --volume(-v)*: string  # Host directories to mount into VM (source:target[:options])
    --help(-h)  # Print usage
]

# Inspect one or more virtual machines
@example "Inspect information about a machine" "podman machine inspect <name>"
export extern "podman machine inspect" [
    ...machines: string@podman-machine-list.name  # Virtual machines to inspect
    --format: podman-format  # Format output to JSON or Go template
    --help(-h)  # Print usage
]

# List virtual machines
@example "List existing machines" "podman machine ls"
export extern "podman machine list(ls)" [
    (
        --format: podman-format  # Format output to JSON or Go template
        | --quiet(-q)  # Show machine names only
    )?
    --all-providers  # List machines across all virtualization providers
    --noheading(-n)  # Do not print column headers
    --help(-h)  # Print usage
]

# Manage a Podman virtual machine's OS
export extern "podman machine os" [--help(-h)]

# Apply an OCI image to a Podman virtual machine's OS
export extern "podman machine os apply" [
    uri: string  # Bootable OCI image reference or URI
    machine?: string@podman-machine-list.name  # Target virtual machine
    --restart  # Restart VM now to apply changes
    --help(-h)  # Print usage
]

# Upgrade a Podman virtual machine's OS
export extern "podman machine os upgrade" [
    machine?: string@podman-machine-list.name  # Target virtual machine
    --dry-run(-n)  # Only check if an OS upgrade is available
    --format(-f): podman-format  # Format output (implies --dry-run)
    --restart  # Restart VM now to complete upgrade
    --help(-h)  # Print usage
]

# Remove all machines, configurations, data, and cached images
export extern "podman machine reset" [
    --force(-f)  # Do not prompt before reset
    --help(-h)  # Print usage
]

# Restart an existing virtual machine
export extern "podman machine restart" [
    machine?: string@podman-machine-list.name  # Virtual machine to restart
    --no-info  # Suppress informational tips
    --quiet(-q)  # Suppress machine restarting status output
    --help(-h)  # Print usage
]

# Remove an existing virtual machine
export extern "podman machine rm(remove)" [
    machine?: string@podman-machine-list.name  # Virtual machine to remove
    --force(-f)  # Stop and do not prompt before removing
    --save-ignition  # Do not delete generated Ignition file
    --save-image  # Do not delete the VM disk image
    --help(-h)  # Print usage
]

# Set a virtual machine property
export extern "podman machine set" [
    machine?: string@podman-machine-list.name  # Virtual machine to configure
    --cpus: int  # Number of CPUs
    --disk-size: int  # Disk size in GiB
    --import-native-ca  # Import host trusted CA certificates
    --memory(-m): int  # Memory size in MiB
    --rootful  # Toggle rootful container execution preference
    --usb*: string  # USB passthrough specification
    --user-mode-networking  # Toggle user-mode networking
    --help(-h)  # Print usage
]

# SSH into or run a command on a virtual machine
@example "Connect to a running machine via SSH" "podman machine ssh <name>"
export extern "podman machine ssh" [
    machine?: string@podman-machine-list.name(running: true)  # Running virtual machine
    ...command: string@(remote machine)  # Command to run inside the VM
    --username: string  # Username to use when connecting via SSH
    --help(-h)  # Print usage
]

# Start an existing virtual machine
export extern "podman machine start" [
    machine?: string@podman-machine-list.name(running: false)  # Stopped virtual machine
    --no-info  # Suppress informational tips
    --quiet(-q)  # Suppress machine starting status output
    --update-connection(-u)  # Update default system connection to this machine
    --help(-h)  # Print usage
]

# Stop an existing virtual machine
export extern "podman machine stop" [
    machine?: string@podman-machine-list.name(running: true)  # Running virtual machine
    --help(-h)  # Print usage
]

# --- Manifests ------------------------------------------------------------------------------------

# Manipulate manifest lists and image indexes
export extern "podman manifest" [--help(-h)]

# Add images or artifacts to a manifest list or image index
export extern "podman manifest add" [
    list: podman-image-ref  # Local manifest list or image index
    ...images: podman-image-ref  # Images or artifact files to add
    --all  # Add all images if the source is itself a list
    --annotation*: podman-kv  # Set annotation on the added entry
    --arch: string@[amd64 arm64 arm 386 ppc64le s390x riscv64]  # Override architecture
    --artifact  # Add arguments as artifact files rather than images
    --artifact-config: path  # Artifact configuration file
    --artifact-config-type: string  # Artifact configuration media type
    --artifact-exclude-titles  # Refrain from setting org.opencontainers.image.title on layers
    --artifact-layer-type: string  # Artifact layer media type
    --artifact-subject: string  # Artifact subject reference
    --artifact-type: string  # Override artifactType value
    --authfile: path  # Path of the authentication file
    --cert-dir: directory  # Directory containing TLS certificates and keys
    --creds: string  # Registry credentials (USERNAME[:PASSWORD])
    --features*: string  # Override CPU features
    --os: string@[linux windows darwin freebsd wasi]  # Override OS
    --os-version: string  # Override OS version
    --tls-verify  # Require HTTPS and verify certificates
    --variant: string@[v8 v7 v6 v5]  # Override architecture variant
    --help(-h)  # Print usage
]

# Add or update information about an entry in a manifest list or image index
export extern "podman manifest annotate" [
    list: podman-image-ref  # Local manifest list or image index
    image: string  # Entry digest or image reference
    --annotation*: podman-kv  # Set annotation on entry or index
    --arch: string@[amd64 arm64 arm 386 ppc64le s390x riscv64]  # Override architecture
    --features*: string  # Override CPU features
    --index  # Apply --annotation/--subject to the image index itself
    --os: string@[linux windows darwin freebsd wasi]  # Override OS
    --os-features*: string  # Override OS features
    --os-version: string  # Override OS version
    --subject: string  # Set subject reference on the image index
    --variant: string@[v8 v7 v6 v5]  # Override architecture variant
    --help(-h)  # Print usage
]

# Create a manifest list or image index
export extern "podman manifest create" [
    list: string  # Name for the new manifest list
    ...images: podman-image-ref  # Initial images to include
    --all  # Add all constituent images if given a list
    --amend(-a)  # Modify an existing list if one already exists
    --annotation*: podman-kv  # Set annotations on the new list
    --tls-verify  # Require HTTPS and verify certificates
    --help(-h)  # Print usage
]

# Check if a manifest list exists in local storage
export extern "podman manifest exists" [
    manifest: podman-image-ref  # Manifest list name or ID
    --help(-h)  # Print usage
]

# Display the contents of a manifest list or image
export extern "podman manifest inspect" [
    image: podman-image-ref  # Manifest list or image to inspect
    --authfile: path  # Path of the authentication file
    --format(-f): podman-format  # Format output to JSON or Go template
    --tls-verify  # Require HTTPS and verify certificates
    --help(-h)  # Print usage
]

# Push a manifest list or image index to a registry
export extern "podman manifest push" [
    list: podman-image-ref  # Local manifest list to push
    destination?: string  # Destination registry reference
    --add-compression*: string@[gzip zstd zstd:chunked]  # Add compressed variants while pushing
    --all  # Push constituent images as well as the list
    --authfile: path  # Path of the authentication file
    --cert-dir: directory  # Directory containing TLS certificates and keys
    --compression-format: string@[gzip zstd zstd:chunked]  # Compression format
    --compression-level: int  # Compression level
    --creds: string  # Registry credentials (USERNAME[:PASSWORD])
    --digestfile: path  # Write pushed digest to file
    --force-compression  # Force specified compression on pushed blobs
    --format(-f): string@[oci v2s2]  # Manifest list format
    --purge(-p)  # Delete local manifest list after successful push
    --quiet(-q)  # Suppress progress output
    --remove-signatures  # Do not copy existing signatures
    --rm  # Delete local manifest list if push succeeds
    --tls-verify  # Require HTTPS and verify certificates
    ...podman-signing-flags
    --help(-h)  # Print usage
]

# Remove an entry digest from a manifest list or image index
export extern "podman manifest remove" [
    list: podman-image-ref  # Local manifest list
    digest: string  # Instance SHA256 digest to remove
    --help(-h)  # Print usage
]

# Remove one or more manifest lists from local storage
export extern "podman manifest rm" [
    ...lists: podman-image-ref  # Local manifest lists to delete
    --ignore(-i)  # Ignore errors when a specified manifest list is missing
    --help(-h)  # Print usage
]

# --- Secrets --------------------------------------------------------------------------------------

# Manage secrets
export extern "podman secret" [--help(-h)]

# Create a new secret
export extern "podman secret create" [
    name: string  # Secret name
    source: string  # File path, - for STDIN, or env var name (with --env)
    --driver(-d): string@[file pass shell]  # Secret driver
    --driver-opts*: podman-kv  # Driver-specific key=value options
    --env  # Read secret data from the named environment variable
    --ignore  # Do not fail if a secret with the same name already exists
    --label(-l)*: podman-kv  # Set metadata labels on the secret
    --replace  # Replace an existing secret with the same name
    --help(-h)  # Print usage
]

# Check if a secret exists in local storage
export extern "podman secret exists" [
    secret: string@podman-secret-list.name  # Secret name or ID
    --help(-h)  # Print usage
]

# Inspect detailed information on one or more secrets
export extern "podman secret inspect" [
    ...secrets: string@podman-secret-list.name  # Secrets to inspect
    --format(-f): podman-format  # Format output using Go template
    --pretty  # Print inspect output in human-readable format
    --showsecret  # Display the secret payload
    --help(-h)  # Print usage
]

# List secrets
export extern "podman secret ls(list)" [
    --filter(-f)*: podman-secret-filter  # Filter secrets
    (
        --format: podman-format  # Format output using Go template
        | --quiet(-q)  # Print secret IDs only
    )?
    --noheading(-n)  # Do not print column headers
    --help(-h)  # Print usage
]

# Remove one or more secrets
export extern "podman secret rm(remove)" [
    ...secrets: string@podman-secret-list.name  # Secrets to remove
    --all(-a)  # Remove all secrets
    --ignore(-i)  # Ignore errors when a specified secret is missing
    --help(-h)  # Print usage
]

# --- Kubernetes -----------------------------------------------------------------------------------

# Kube generate options
# (of `podman kube generate`, also spelled `podman generate kube`)
type podman-kube-generate-flags = (
    --filename(-f): path  # Write generated YAML to file instead of STDOUT
    --podman-only  # Include Podman-only reserved annotations
    --replicas(-r): int  # Replica count when generating Deployment kind
    --service(-s)  # Also generate a Kubernetes Service YAML object
    --type(-t): string@[pod deployment daemonset job]  # Kubernetes workload kind to generate
    --help(-h)  # Print usage
)

# Kube play options
# (of `podman kube play`, also spelled `podman play kube`)
type podman-kube-play-flags = (
    --annotation*: podman-kv  # Add annotations to created pods/containers
    --authfile: path  # Path of the authentication file
    --build  # Build images when matching Containerfiles exist
    --cert-dir: directory  # Directory containing TLS certificates and keys
    --configmap*: path  # Kubernetes ConfigMap YAML file(s) to supply values
    --context-dir: directory  # Top-level build context directory for --build
    --creds: string  # Registry credentials (USERNAME[:PASSWORD])
    --down  # Tear down pods defined in the YAML file
    --force  # Remove volumes when tearing down
    --ip*: string  # Static IPv4 address(es) to assign to pods
    --label(-l)*: podman-kv  # Add metadata labels to created resources
    --log-driver: string@[k8s-file journald none passthrough passthrough-tty]  # Container logging driver
    --log-opt*: podman-kv  # Logging driver options
    --mac-address*: string  # Static MAC address(es) to assign to pods
    --multiple-pods  # Create separate pods for Deployment replicas
    --network*: podman-network-mode  # Connect pods to network(s) or network mode
    --no-hostname  # Do not create /etc/hostname inside containers
    --no-hosts  # Do not create /etc/hosts inside containers
    --no-pod-prefix  # Do not prefix container names with the pod name
    --platform: podman-platform  # Platform for selecting images
    --publish*: podman-port  # Publish or override container port mappings
    --publish-all  # Publish all containerPort entries in the YAML to host ports
    --quiet(-q)  # Suppress image pull output
    --replace  # Delete and recreate existing pods with the same name
    --seccomp-profile-root: directory  # Directory path for seccomp profiles
    --service-container  # Create a service container before all pods
    --start  # Start the pod after creating it (use --start=false to only create)
    --tls-verify  # Require HTTPS and verify certificates
    --userns: podman-userns-mode  # User namespace mode
    --validate: string@[none warn pedantic]  # Validation mode for unrecognized YAML fields
    --wait(-w)  # Run in foreground and clean up created objects on SIGTERM
    --help(-h)  # Print usage
)

# Play containers, pods, or volumes from a structured Kubernetes file
export extern "podman kube" [--help(-h)]

# Deploy Podman containers, pods, or volumes to a Kubernetes cluster
export extern "podman kube apply" [
    ...objects: [(string@podman-container-list.name | string@podman-pod-list.name | string@podman-volume-list.name)]  # Objects to deploy
    --ca-cert-file: path  # CA certificate file for the Kubernetes cluster
    --file(-f): path  # Deploy an existing Kubernetes YAML file instead
    --kubeconfig(-k): path  # Path to the kubeconfig file
    --ns: string  # Target Kubernetes namespace
    --service(-s)  # Create a Kubernetes Service object for exposed ports
    --help(-h)  # Print usage
]

# Tear down pods and volumes created from a Kubernetes YAML file
export extern "podman kube down" [
    ...kubefiles: path  # Kubernetes YAML file(s) or - for STDIN
    --force  # Also remove volumes declared in the YAML
    --help(-h)  # Print usage
]

# Generate Kubernetes YAML from containers, pods, or volumes
export extern "podman kube generate" [
    ...objects: [(string@podman-container-list.name | string@podman-pod-list.name | string@podman-volume-list.name)]  # Source objects
    ...podman-kube-generate-flags
]

# Create pods, containers, and volumes based on Kubernetes YAML
export extern "podman kube play" [
    ...kubefiles: path  # Kubernetes YAML file(s), URL, or - for STDIN
    ...podman-kube-play-flags
]

# Play Kubernetes YAML (the older spelling of `podman kube play`)
export extern "podman play" [--help(-h)]

# Create pods, containers, and volumes based on Kubernetes YAML
export extern "podman play kube" [
    ...kubefiles: path  # Kubernetes YAML file(s), URL, or - for STDIN
    ...podman-kube-play-flags
]

# Generate structured data based on containers, pods, or volumes
export extern "podman generate" [--help(-h)]

# Generate Kubernetes YAML from containers, pods, or volumes
export extern "podman generate kube" [
    ...objects: [(string@podman-container-list.name | string@podman-pod-list.name | string@podman-volume-list.name)]  # Source objects
    ...podman-kube-generate-flags
]

# Generate Specgen JSON based on containers or pods
export extern "podman generate spec" [
    object: [(string@podman-container-list.name | string@podman-pod-list.name)]  # Container or pod
    --compact(-c)  # Print JSON on a single compact line
    --filename(-f): path  # Write output to file instead of STDOUT
    --name(-n)  # Specify a new name for the generated spec
    --help(-h)  # Print usage
]

# Generate systemd unit files for a container or pod (deprecated: prefer Quadlet)
export extern "podman generate systemd" [
    object: [(string@podman-container-list.name | string@podman-pod-list.name)]  # Container or pod
    --after*: string  # Add systemd After= ordering dependencies
    --container-prefix: string  # Systemd unit name prefix for containers
    --env(-e)*: podman-env  # Set environment variables in systemd unit files
    --files(-f)  # Generate .service files in current directory instead of STDOUT
    --format: string@[json]  # Print created unit paths in JSON format
    --name(-n)  # Use container/pod names instead of IDs
    --new  # Create a new container/pod on start instead of starting existing
    --no-header  # Skip comment header generation
    --pod-prefix: string  # Systemd unit name prefix for pods
    --requires*: string  # Add systemd Requires= dependencies
    --restart-policy: string@[no on-success on-failure on-abnormal on-watchdog on-abort always]  # Systemd Restart= policy
    --restart-sec: int  # Systemd RestartSec= delay in seconds
    --separator: string  # Unit name separator between prefix and name/id
    --start-timeout: int  # Start timeout override in seconds
    --stop-timeout: int  # Stop timeout override in seconds
    --template  # Make unit a template file using %i/%I specifiers
    --wants*: string  # Add systemd Wants= dependencies
    --help(-h)  # Print usage
]

# --- Quadlets -------------------------------------------------------------------------------------

# Manage Podman Quadlet systemd units
export extern "podman quadlet" [--help(-h)]

# Check if a Quadlet exists
export extern "podman quadlet exists" [
    quadlet: string@podman-quadlet-list.name  # Quadlet unit name
    --help(-h)  # Print usage
]

# Install a Quadlet file or Quadlet application
export extern "podman quadlet install" [
    ...sources: path  # Quadlet file/directory paths or URLs
    --application: string  # Group installed files under an application directory
    --reload-systemd  # Reload systemd daemon after installing Quadlets
    --replace(-r)  # Replace existing Quadlet files if present
    --help(-h)  # Print usage
]

# List installed Quadlets
export extern "podman quadlet list(ls)" [
    --filter(-f)*: ["app=" app: string | "name=" name: string@podman-quadlet-list.name | "pod=" pod: string | "status=" status: string@[NotLoaded Inactive Active Running Failed Error]]  # Filter Quadlets
    --format: podman-format  # Pretty-print output to JSON or Go template
    --noheading(-n)  # Do not print column headers
    --help(-h)  # Print usage
]

# Print the contents of an installed Quadlet
export extern "podman quadlet print(cat)" [
    quadlet: string@podman-quadlet-list.name  # Quadlet unit name
    --help(-h)  # Print usage
]

# Remove installed Quadlets
export extern "podman quadlet rm(remove)" [
    ...quadlets: string@podman-quadlet-list.name  # Quadlets or applications to remove
    --all(-a)  # Remove all Quadlets for the current user
    --force(-f)  # Remove even if the Quadlet service is running
    --ignore(-i)  # Do not error when specified Quadlets do not exist
    --recursive  # Remove all Quadlets belonging to the specified application
    --reload-systemd  # Reload systemd daemon after removal
    --help(-h)  # Print usage
]

# --- Artifacts ------------------------------------------------------------------------------------

# Manage OCI artifacts
export extern "podman artifact" [--help(-h)]

# Add an OCI artifact to the local store
export extern "podman artifact add" [
    artifact: string  # Target artifact reference (repo:tag)
    ...paths: path  # Local file(s) to bundle into the artifact
    --annotation*: podman-kv  # Set annotation on the added artifact files
    --append(-a)  # Append files to an existing artifact
    --file-type: string  # Media type to use for the artifact layer(s)
    --replace  # Replace an existing artifact with the same name
    --type: string  # Artifact manifest artifactType MIME string
    --help(-h)  # Print usage
]

# Check if an OCI artifact exists in local storage
export extern "podman artifact exists" [
    artifact: string@podman-artifact-list.name  # Artifact reference
    --help(-h)  # Print usage
]

# Extract an OCI artifact's blobs to a local path
export extern "podman artifact extract" [
    artifact: string@podman-artifact-list.name  # Source artifact
    target: path  # Destination file or directory path
    --digest: string  # Extract only the blob with this digest
    --title: string  # Extract only the blob with this org.opencontainers.image.title
    --help(-h)  # Print usage
]

# Inspect an OCI artifact
export extern "podman artifact inspect" [
    artifact: string@podman-artifact-list.name  # Artifact to inspect
    --format(-f): podman-format  # Format output to JSON or Go template
    --remote  # Inspect artifact directly on a remote registry
    --help(-h)  # Print usage
]

# List OCI artifacts in local store
export extern "podman artifact ls(list)" [
    (
        --format: podman-format  # Format output to JSON or Go template
        | --quiet(-q)  # Display artifact digests only
    )?
    --no-trunc  # Do not truncate digests
    --noheading(-n)  # Do not print column headings
    --help(-h)  # Print usage
]

# Pull an OCI artifact from a registry
export extern "podman artifact pull" [
    artifact: string  # Remote artifact reference
    --authfile: path  # Path of the authentication file
    --cert-dir: directory  # Directory containing TLS certificates and keys
    --creds: string  # Registry credentials (USERNAME[:PASSWORD])
    --quiet(-q)  # Suppress progress output
    --retry: int  # Retries on pull failure
    --retry-delay: podman-duration  # Delay between retries
    --tls-verify  # Require HTTPS and verify certificates
    --help(-h)  # Print usage
]

# Push an OCI artifact from local store to a registry
export extern "podman artifact push" [
    artifact: string@podman-artifact-list.name  # Local artifact to push
    --authfile: path  # Path of the authentication file
    --cert-dir: directory  # Directory containing TLS certificates and keys
    --compression-format: string@[gzip zstd]  # Compression format
    --compression-level: int  # Compression level
    --creds: string  # Registry credentials (USERNAME[:PASSWORD])
    --digestfile: path  # Write pushed digest to file
    --encryption-key*: string  # Key with encryption protocol
    --quiet(-q)  # Suppress progress output
    --retry: int  # Retries on push failure
    --retry-delay: podman-duration  # Delay between retries
    --tls-verify  # Require HTTPS and verify certificates
    ...podman-signing-flags
    --help(-h)  # Print usage
]

# Remove one or more OCI artifacts from local storage
export extern "podman artifact rm(remove)" [
    ...artifacts: string@podman-artifact-list.name  # Artifacts to remove
    --all(-a)  # Remove all artifacts
    --ignore(-i)  # Ignore error if artifact does not exist
    --help(-h)  # Print usage
]

# --- Farms ----------------------------------------------------------------------------------------

# Farm out multi-architecture builds to remote machines
export extern "podman farm" [--help(-h)]

# Build images across farm nodes and bundle them into a manifest list
export extern "podman farm build" [
    context?: path  # Build context directory or URL
    --cleanup  # Remove built images from farm nodes on success
    --farm: string@podman-farm-list.name  # Farm to use for builds
    --local(-l)  # Build on local machine as well as farm nodes
    ...podman-build-flags
]

# Create a new build farm
export extern "podman farm create" [
    name: string  # Name of the new farm
    ...connections: string@podman-connections.name  # System connections to include in farm
    --help(-h)  # Print usage
]

# List existing build farms
export extern "podman farm list(ls)" [
    (
        --format: podman-format  # Format farm output using Go template
        | --quiet(-q)  # Print farm names only
    )?
    --help(-h)  # Print usage
]

# Delete one or more farms
export extern "podman farm remove(rm)" [
    ...farms: string@podman-farm-list.name  # Farms to remove
    --all(-a)  # Remove all farms
    --ignore(-i)  # Ignore non-existent farms
    --help(-h)  # Print usage
]

# Update an existing farm
export extern "podman farm update" [
    farm: string@podman-farm-list.name  # Farm to update
    --add(-a)*: string@podman-connections.name  # Add system connection(s) to farm
    --default(-d)  # Set this farm as the default farm (or unset with --default=false)
    --remove(-r)*: string@podman-connections.name  # Remove system connection(s) from farm
    --help(-h)  # Print usage
]

# --- Other commands -------------------------------------------------------------------------------

# Manage health checks on containers
export extern "podman healthcheck" [--help(-h)]

# Run the health check of a container
export extern "podman healthcheck run" [
    container: string@podman-container-list.name(state: running)  # Running container
    --ignore-result  # Exit 0 regardless of healthcheck outcome
    --help(-h)  # Print usage
]

# Auto-update containers according to their auto-update policy
export extern "podman auto-update" [
    --authfile: path  # Path of the authentication file
    --dry-run  # Check for pending image updates without restarting containers
    --filter(-f)*: podman-kv  # Filter containers to consider
    --format: podman-format  # Change output format to JSON or Go template
    --rollback  # Roll back to previous image if updated container fails healthcheck
    --tls-verify  # Require HTTPS and verify certificates
    --help(-h)  # Print usage
]

# Run a command in a modified user namespace
export extern "podman unshare" [
    ...command: string@command  # Command to run inside user namespace (default: $SHELL)
    --rootless-netns  # Join the rootless network namespace used by netavark
    --help(-h)  # Print usage
]

# Display the Podman version information
export extern "podman version" [
    --format(-f): podman-format  # Format output to JSON or Go template
    --help(-h)  # Print usage
]

# Display the configuration of object denoted by ID or name
export extern "podman inspect" [
    ...objects: [(string@podman-container-list.name | string@podman-image-list.image | string@podman-pod-list.name | string@podman-network-list.name | string@podman-volume-list.name | string@podman-artifact-list.name)]  # Objects to inspect
    --format(-f): podman-format  # Format output to JSON or Go template
    --latest(-l)  # Act on the latest container
    --size(-s)  # Display total file size for containers
    --type(-t): string@[all artifact container image network pod volume]  # Restrict inspect object type
    --help(-h)  # Print usage
]

# --- System and contexts --------------------------------------------------------------------------

# Manage Podman
export extern "podman system" [--help(-h)]

# Perform storage consistency checks
export extern "podman system check" [
    --force(-f)  # Remove damaged images, layers, and using containers
    --max: podman-duration  # Maximum allowed age of unreferenced layers
    --quick(-q)  # Skip time-consuming layer digest scans
    --repair(-r)  # Remove damaged images and layers
    --unreferenced-layer-max-age: podman-duration  # Age threshold for removing unreferenced layers
    --help(-h)  # Print usage
]

# Show podman disk usage
export extern "podman system df" [
    --format: podman-format  # Format output using a Go template
    --verbose(-v)  # Show detailed information on disk usage
    --help(-h)  # Print usage
]

# Proxy stdio to the Podman daemon socket
export extern "podman system dial-stdio" [--help(-h)]

# Monitor podman events
export extern "podman system events" [
    --filter(-f)*: podman-event-filter  # Filter events by type, event, or object
    --format: podman-format  # Format output to JSON or Go template
    --no-trunc  # Do not truncate output
    --since: string  # Show all events created since timestamp
    --stream  # Stream new events continuously
    --until: string  # Stream events until timestamp
    --help(-h)  # Print usage
]

# Display podman system information
export extern "podman system info" [
    --format(-f): podman-format  # Format output to JSON, YAML, or Go template
    --help(-h)  # Print usage
]

# Display shared-memory locks used by containers and pods
export extern "podman system locks" [--help(-h)]

# Migrate existing containers to a new podman version or runtime
export extern "podman system migrate" [
    --new-runtime: string  # Specify a new OCI runtime for all containers
    --help(-h)  # Print usage
]

# Remove unused data
export extern "podman system prune" [
    --all(-a)  # Remove all unused images, not just dangling ones
    --build  # Remove build containers
    --external  # Remove container data in storage not controlled by Podman
    --filter*: podman-prune-filter  # Filter values (until=<timestamp>, label=<key>=<val>)
    --force(-f)  # Do not prompt for confirmation
    --volumes  # Also prune unused volumes
    --help(-h)  # Print usage
]

# Migrate lock numbers to handle a change in maximum number of locks
export extern "podman system renumber" [--help(-h)]

# Reset podman storage back to initial state
export extern "podman system reset" [
    --force(-f)  # Do not prompt for confirmation
    --help(-h)  # Print usage
]

# Run REST API service
export extern "podman system service" [
    uri?: string  # Listening URI (unix:///path or tcp://host:port)
    --cors: string  # Set CORS headers
    --time(-t): int  # Seconds until idle service session expires (0 disables timeout)
    --tls-cert: path  # PEM file containing TLS serving certificate
    --tls-client-ca: path  # Trust client certificates signed by this CA
    --tls-key: path  # PEM file containing TLS serving private key
    --help(-h)  # Print usage
]

# Manage remote SSH/socket destinations for Podman service
export extern "podman system connection" [--help(-h)]

# Record destination for the Podman service
export extern "podman system connection add" [
    name: string  # Name for the new connection
    destination: string  # URI or [user@]host[:port] destination
    --default(-d)  # Make the new connection the default
    --identity: path  # Path to SSH identity file
    --port(-p): int  # SSH port number
    --socket-path: string  # Path to Podman unix socket on remote host
    --tls-ca: path  # TLS CA certificate PEM file
    --tls-cert: path  # TLS client certificate PEM file
    --tls-key: path  # TLS client private key PEM file
    --help(-h)  # Print usage
]

# Set named destination as default
export extern "podman system connection default" [
    name: string@podman-connections.name  # Connection to make default
    --help(-h)  # Print usage
]

# List destination for the Podman service
export extern "podman system connection list(ls)" [
    (
        --format(-f): podman-format  # Custom Go template or json
        | --quiet(-q)  # Print connection names only
    )?
    --help(-h)  # Print usage
]

# Delete named destination
export extern "podman system connection remove(rm)" [
    name?: string@podman-connections.name  # Connection to delete
    --all(-a)  # Remove all connections
    --help(-h)  # Print usage
]

# Rename destination for Podman service
export extern "podman system connection rename(mv)" [
    old: string@podman-connections.name  # Existing connection name
    new: string  # New connection name
    --help(-h)  # Print usage
]

# Manage contexts (Docker CLI compatibility wrapper over system connection)
export extern "podman context" [--help(-h)]

# Create a context
export extern "podman context create" [
    name: string  # Context name
    --description: string  # Description of the context
    --docker: string  # Docker-format endpoint string (host=...)
    --help(-h)  # Print usage
]

# Display detailed information on one or more contexts
export extern "podman context inspect" [
    ...contexts: string@podman-connections.name  # Contexts to inspect
    --format(-f): podman-format  # Custom Go template or json
    --help(-h)  # Print usage
]

# List contexts
export extern "podman context list(ls)" [
    (
        --format(-f): podman-format  # Custom Go template or json
        | --quiet(-q)  # Print context names only
    )?
    --help(-h)  # Print usage
]

# Remove a context
export extern "podman context remove(rm)" [
    name?: string@podman-connections.name  # Context to remove
    --all(-a)  # Remove all contexts
    --help(-h)  # Print usage
]

# Set the default context
export extern "podman context use" [
    name: string@podman-connections.name  # Context to activate
    --help(-h)  # Print usage
]

# --- Buildx ---------------------------------------------------------------------------------------

# Build images (Docker Buildx CLI compatibility)
export extern "podman buildx(builder)" [--help(-h)]

# Build an image from a Containerfile
export extern "podman buildx build" [
    context?: path  # Build context directory or URL
    ...podman-build-flags
]

# Inspect the active build environment
export extern "podman buildx inspect" [
    --bootstrap  # Compatibility flag (no-op)
    --help(-h)  # Print usage
]

# Remove unused build cache images
export extern "podman buildx prune" [
    --all(-a)  # Remove all unused images
    --build-cache  # Remove persistent --mount=type=cache directories
    --external  # Remove images used by external build containers
    --filter*: podman-prune-filter  # Filter values
    --force(-f)  # Do not prompt for confirmation
    --help(-h)  # Print usage
]

# Print buildx compatibility version
export extern "podman buildx version" [--help(-h)]

# --- Compose --------------------------------------------------------------------------------------

# Run compose workloads via an external compose provider (docker-compose or podman-compose)
@global [--dry-run]
export extern "podman compose" [
    --all-resources  # Include all resources, even those unused by services
    --ansi: string@[never always auto]  # Control when to print ANSI control characters
    --compatibility  # Run compose in backward compatibility mode
    --dry-run  # Execute command in dry run mode
    --env-file*: path  # Alternate environment file(s)
    --file(-f)*: path  # Compose configuration file(s)
    --in-pod: string  # Podman-compose: pod mode ('true', 'false', or pod name)
    --no-ansi  # Podman-compose: disable ANSI control characters
    --no-cleanup  # Podman-compose: do not stop/remove existing pod and containers
    --parallel: int  # Max parallel operations
    --pod-args: string  # Podman-compose: custom arguments passed to `podman pod`
    --podman-args: string  # Podman-compose: custom global arguments passed to `podman`
    --podman-build-args: string  # Podman-compose: custom arguments for `podman build`
    --podman-inspect-args: string  # Podman-compose: custom arguments for `podman inspect`
    --podman-path: path  # Podman-compose: alternate path to podman binary
    --podman-pull-args: string  # Podman-compose: custom arguments for `podman pull`
    --podman-push-args: string  # Podman-compose: custom arguments for `podman push`
    --podman-rm-args: string  # Podman-compose: custom arguments for `podman rm`
    --podman-run-args: string  # Podman-compose: custom arguments for `podman run`
    --podman-start-args: string  # Podman-compose: custom arguments for `podman start`
    --podman-stop-args: string  # Podman-compose: custom arguments for `podman stop`
    --podman-volume-args: string  # Podman-compose: custom arguments for `podman volume`
    --profile*: string  # Enable a compose profile
    --progress: string@[auto tty plain json quiet]  # Progress output mode
    --project-directory: directory  # Alternate project working directory
    --project-name(-p): string  # Compose project name
    --verbose  # Podman-compose: print debugging output
    --version(-v)  # Show compose provider version
    --help(-h)  # Print usage
]

# Attach local standard input, output, and error streams to a service's running container
export extern "podman compose attach" [
    service: string@podman-compose-services.service  # Target service
    --detach-keys: string  # Key sequence for detaching
    --index: int  # Container index if multiple replicas
    --no-stdin  # Do not attach STDIN
    --sig-proxy  # Proxy received signals to the process
    --help(-h)  # Print usage
]

# Build or rebuild service images
export extern "podman compose build" [
    ...services: string@podman-compose-services.service  # Services to build
    --build-arg*: podman-kv  # Set build-time variables for services
    --memory(-m): podman-bytes  # Memory limit for build container
    --no-cache  # Do not use cache when building
    --pull  # Always attempt to pull a newer base image
    --push  # Push service images after building
    --quiet(-q)  # Suppress build output
    --ssh: string  # SSH authentications used during build
    --with-dependencies  # Also build transitive service dependencies
    --help(-h)  # Print usage
]

# Create a new image from a service container's changes
export extern "podman compose commit" [
    service: string@podman-compose-services.service  # Target service
    repository?: string  # REPOSITORY[:TAG] for new image
    --author(-a): string  # Author string
    --change(-c)*: string  # Apply Dockerfile instruction
    --index: int  # Container index if multiple replicas
    --message(-m): string  # Commit message
    --pause(-p)  # Pause container during commit
    --help(-h)  # Print usage
]

# Parse, resolve, and render compose file in canonical format
export extern "podman compose config" [
    ...services: string@podman-compose-services.service  # Restrict rendered config to services
    --environment  # Print environment used for interpolation
    --format: string@[yaml json]  # Output format
    --images  # Print image names, one per line
    --networks  # Print network names, one per line
    --no-interpolate  # Do not interpolate environment variables
    --no-normalize  # Do not normalize compose model
    --output(-o): path  # Save rendered output to file
    --profiles  # Print profile names, one per line
    --quiet(-q)  # Only validate configuration without printing
    --resolve-image-digests  # Pin image tags to digests
    --services  # Print service names, one per line
    --volumes  # Print volume names, one per line
    --help(-h)  # Print usage
]

# Copy files/folders between a service container and the local filesystem
export extern "podman compose cp" [
    source: podman-compose-cp-path  # SERVICE:SRC_PATH or local path
    dest: podman-compose-cp-path  # SERVICE:DEST_PATH or local path
    --all  # Include containers created by `compose run`
    --archive(-a)  # Archive mode
    --follow-link(-L)  # Follow symlinks in SRC_PATH
    --index: int  # Container index if multiple replicas
    --help(-h)  # Print usage
]

# Create containers for services without starting them
@at-most-one [--build --no-build]
@at-most-one [--force-recreate --no-recreate]
export extern "podman compose create" [
    ...services: string@podman-compose-services.service  # Services to create
    --build  # Build images before creating containers
    --force-recreate  # Recreate containers even if unchanged
    --no-build  # Do not build images even if missing
    --no-recreate  # Do not recreate existing containers
    --pull: string@[always missing never build]  # Pull policy
    --quiet-pull  # Pull without progress output
    --remove-orphans  # Remove containers for undefined services
    --scale*: podman-compose-scale  # Scale SERVICE=NUM
    --help(-h)  # Print usage
]

# Stop and remove containers and networks
export extern "podman compose down" [
    ...services: string@podman-compose-services.service  # Services to stop and remove
    --remove-orphans  # Remove containers for services not defined in Compose file
    --rmi: string@[all local]  # Remove images used by services
    --timeout(-t): int  # Shutdown timeout in seconds
    --volumes(-v)  # Remove named and anonymous volumes
    --help(-h)  # Print usage
]

# Receive real-time events from service containers
export extern "podman compose events" [
    ...services: string@podman-compose-services.service  # Services to stream events for
    --json  # Output events as JSON objects
    --since: string  # Events since timestamp
    --until: string  # Events until timestamp
    --help(-h)  # Print usage
]

# Run a command in a running service container
export extern "podman compose exec" [
    service: string@podman-compose-services.service  # Target service
    ...command: string@(remote service)  # Command and arguments to execute
    --detach(-d)  # Run command in the background
    --env(-e)*: podman-env  # Set environment variables
    --index: int  # Container index if multiple replicas
    --no-TTY(-T)  # Disable pseudo-TTY allocation
    --privileged  # Give extended privileges to the process
    --user(-u): podman-user  # Run command as this user
    --workdir(-w): string  # Working directory inside container
    --help(-h)  # Print usage
]

# Export a service container's filesystem as a tar archive
export extern "podman compose export" [
    service: string@podman-compose-services.service  # Target service
    --index: int  # Container index if multiple replicas
    --output(-o): path  # Write archive to file
    --help(-h)  # Print usage
]

# List images used by created service containers
export extern "podman compose images" [
    ...services: string@podman-compose-services.service  # Services whose images to list
    (
        --format: string@[table json]  # Output format
        | --quiet(-q)  # Only display image IDs
    )?
    --help(-h)  # Print usage
]

# Force stop service containers
export extern "podman compose kill" [
    ...services: string@podman-compose-services.service  # Services to kill
    --remove-orphans  # Remove containers for undefined services
    --signal(-s): string@signals  # Signal to send
    --help(-h)  # Print usage
]

# Print the services' logs
export extern "podman compose logs" [
    ...services: string@podman-compose-services.service  # Services whose logs to show
    --follow(-f)  # Follow log output
    --index: int  # Container index if multiple replicas
    --no-color  # Produce monochrome output
    --no-log-prefix  # Do not print service prefix in logs
    --since: string  # Show logs since timestamp or relative duration
    --tail(-n): string  # Number of lines from end of logs
    --timestamps(-t)  # Show timestamps
    --until: string  # Show logs before timestamp or relative duration
    --help(-h)  # Print usage
]

# List running compose projects
export extern "podman compose ls" [
    --all(-a)  # Show stopped projects too
    --filter*: podman-kv  # Filter projects
    (
        --format: string@[table json]  # Output format
        | --quiet(-q)  # Only display project names
    )?
    --help(-h)  # Print usage
]

# Pause services
export extern "podman compose pause" [
    ...services: string@podman-compose-services.service  # Services to pause
    --help(-h)  # Print usage
]

# Unpause services
export extern "podman compose unpause" [
    ...services: string@podman-compose-services.service  # Services to unpause
    --help(-h)  # Print usage
]

# Print the public port for a service port binding
export extern "podman compose port" [
    service: string@podman-compose-services.service  # Target service
    private_port?: int  # Container private port
    --index: int  # Container index if multiple replicas
    --protocol: string@[tcp udp]  # Port protocol
    --help(-h)  # Print usage
]

# List the services' containers
export extern "podman compose ps" [
    ...services: string@podman-compose-services.service  # Services to list
    --all(-a)  # Show all stopped containers
    --filter*: podman-kv  # Filter services by property
    (
        --format: podman-format  # Format output using a custom template
        | --quiet(-q)  # Only display container IDs
    )?
    --no-trunc  # Do not truncate output
    --orphans  # Include orphaned services
    --services  # Display service names only
    --status*: string@[paused restarting removing running dead created exited]  # Filter by status
    --help(-h)  # Print usage
]

# Pull the services' images
export extern "podman compose pull" [
    ...services: string@podman-compose-services.service  # Services to pull
    --ignore-buildable  # Ignore images that can be built locally
    --ignore-pull-failures  # Ignore images with pull failures
    --include-deps  # Also pull declared dependencies
    --policy: string@[missing always]  # Apply pull policy
    --quiet(-q)  # Pull without progress output
    --help(-h)  # Print usage
]

# Push service images
export extern "podman compose push" [
    ...services: string@podman-compose-services.service  # Services to push
    --ignore-push-failures  # Push what succeeds and ignore failures
    --include-deps  # Also push declared dependencies
    --quiet(-q)  # Push without progress output
    --help(-h)  # Print usage
]

# Restart services
export extern "podman compose restart" [
    ...services: string@podman-compose-services.service  # Services to restart
    --no-deps  # Do not restart dependent services
    --timeout(-t): int  # Shutdown timeout in seconds
    --help(-h)  # Print usage
]

# Remove stopped service containers
export extern "podman compose rm" [
    ...services: string@podman-compose-services.service  # Services whose stopped containers to remove
    --force(-f)  # Do not prompt for confirmation
    --stop(-s)  # Stop containers if running before removing
    --volumes(-v)  # Remove anonymous volumes attached to containers
    --help(-h)  # Print usage
]

# Run a one-off command in a new service container
export extern "podman compose run" [
    service: string@podman-compose-services.service  # Target service
    ...command: string@(remote service)  # Command and arguments to run
    --build  # Build image before starting container
    --cap-add*: list<string@$PODMAN_CAPABILITIES>  # Add Linux capabilities
    --cap-drop*: list<string@$PODMAN_CAPABILITIES>  # Drop Linux capabilities
    --detach(-d)  # Run container in background and print ID
    --entrypoint: string  # Override image entrypoint
    --env(-e)*: podman-env  # Set environment variables
    --env-from-file*: path  # Set environment variables from file(s)
    --interactive(-i)  # Keep STDIN open
    --label(-l)*: podman-kv  # Add or override container label
    --name: string  # Assign a name to the container
    --no-TTY(-T)  # Disable pseudo-TTY allocation
    --no-deps  # Do not start linked services
    --publish(-p)*: podman-port  # Publish container port(s) to host
    --pull: string@[always missing never]  # Pull policy
    --quiet-pull  # Pull without progress output
    --remove-orphans  # Remove containers for undefined services
    --rm  # Automatically remove container when it exits
    --service-ports(-P)  # Enable and map all service ports to host
    --use-aliases  # Use service network aliases in connected networks
    --user(-u): podman-user  # Run as specified username or UID
    --volume(-v)*: podman-volume  # Bind mount a volume
    --workdir(-w): string  # Working directory inside container
    --help(-h)  # Print usage
]

# Start existing service containers
export extern "podman compose start" [
    ...services: string@podman-compose-services.service  # Services to start
    --wait  # Wait for services to be running or healthy
    --wait-timeout: int  # Max seconds to wait
    --help(-h)  # Print usage
]

# Display a live stream of service container resource usage statistics
export extern "podman compose stats" [
    service?: string@podman-compose-services.service  # Optional service filter
    --all(-a)  # Show all containers
    --format: podman-format  # Format output
    --no-stream  # Pull only the first result
    --no-trunc  # Do not truncate output
    --help(-h)  # Print usage
]

# Stop services
export extern "podman compose stop" [
    ...services: string@podman-compose-services.service  # Services to stop
    --timeout(-t): int  # Shutdown timeout in seconds
    --help(-h)  # Print usage
]

# Display the running processes of service containers
export extern "podman compose top" [
    ...services: string@podman-compose-services.service  # Services to inspect
    --help(-h)  # Print usage
]

# Create and start the services
export extern "podman compose up" [
    ...services: string@podman-compose-services.service  # Services to start
    (
        --abort-on-container-exit  # Stop all containers if any container stops
        | --abort-on-container-failure  # Stop all containers if any container exits non-zero
        | --detach(-d)  # Run containers in the background
    )?
    --always-recreate-deps  # Recreate dependent containers
    --attach*: string@podman-compose-services.service  # Restrict attaching logs to specified services
    --attach-dependencies  # Attach to log output of dependent services
    (
        --build  # Build images before starting containers
        | --no-build  # Do not build images even if missing
    )?
    --build-arg*: podman-kv  # Podman-compose: set build-time variables
    --exit-code-from: string@podman-compose-services.service  # Return exit code of selected service
    (
        --force-recreate  # Recreate containers even if unchanged
        | --no-recreate  # Do not recreate existing containers
    )?
    --no-attach*: string@podman-compose-services.service  # Do not attach logs to specified services
    --no-cache  # Podman-compose: do not use cache when building
    --no-color  # Produce monochrome output
    --no-deps  # Do not start linked services
    --no-log-prefix  # Do not print prefix in logs
    --no-start  # Do not start services after creating them
    --pull: string@[always missing never]  # Pull image policy
    --pull-always  # Podman-compose: always attempt to pull newer images
    --quiet-pull  # Pull without printing progress information
    --remove-orphans  # Remove containers for services not defined in Compose file
    --renew-anon-volumes(-V)  # Recreate anonymous volumes instead of reusing data
    --scale*: podman-compose-scale  # Scale SERVICE to NUM instances (SERVICE=NUM)
    --timeout(-t): int  # Shutdown timeout in seconds
    --timestamps  # Show timestamps in log output
    --wait  # Wait for services to be running or healthy (implies --detach)
    --wait-timeout: int  # Max seconds to wait
    --watch(-w)  # Watch source code and rebuild/refresh containers on updates
    --yes(-y)  # Assume yes to all prompts
    --help(-h)  # Print usage
]

# Show the Compose provider version information
export extern "podman compose version" [
    --format(-f): string@[pretty json]  # Output format
    --short  # Show only version number
    --help(-h)  # Print usage
]

# List volumes used by the Compose project
export extern "podman compose volumes" [
    ...services: string@podman-compose-services.service  # Restrict volumes to services
    (
        --format: podman-format  # Output format
        | --quiet(-q)  # Only display volume names
    )?
    --help(-h)  # Print usage
]

# Block until containers of all or specified services stop
export extern "podman compose wait" [
    ...services: string@podman-compose-services.service  # Services to wait for
    --down-project  # Tear down project when first container stops
    --help(-h)  # Print usage
]

# Watch build context for services and rebuild/refresh containers on file changes
export extern "podman compose watch" [
    ...services: string@podman-compose-services.service  # Services to watch
    --no-up  # Do not build and start services before watching
    --prune  # Prune dangling images on rebuild
    --quiet  # Hide build output
    --help(-h)  # Print usage
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
