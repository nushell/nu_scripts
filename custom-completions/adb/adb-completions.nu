# Completions for adb, the Android Debug Bridge, in the completion language.
#
# The device-side providers (packages, processes, paths, programs) take the transport options of
# the line (`-s SERIAL`, `-t ID`, `-d`, `-e`, `-H`, `-P`), so `adb -s emulator-5554 uninstall ⌶`
# lists the packages of that emulator. With several devices attached and none selected, adb
# refuses and they offer nothing.
#
# Load with `use adb-completions.nu *`.

# --- Sources --------------------------------------------------------------------------------------

# The adb options that pick the server and the device, from a provider's bound parameters.
def adb-transport [s: any, t: any, d: bool, e: bool, H: any, P: any]: nothing -> list<string> {
    [
        ...(if $H != null { [-H $H] } else { [] })
        ...(if $P != null { [-P $P] } else { [] })
        ...(if $s != null { [-s $s] } else if $t != null { [-t $t] } else if $d { [-d] } else if $e { [-e] } else { [] })
    ]
}

# Run adb quietly: its stdout, or "" when adb is missing or fails (no device, several devices).
def adb-run [args: list<string>]: nothing -> string {
    try {
        let r = ^adb ...$args | complete
        if $r.exit_code == 0 { $r.stdout } else { "" }
    } catch { "" }
}

# Attached devices and emulators, from `adb devices -l`.
@refresh 2sec
export def adb-devices []: nothing -> table<serial: string, description: string, state: string, model: string, product: string, transport: string, transport_id: string> {
    adb-run [devices -l] | lines | skip 1 | where {|l| ($l | str trim) != "" and not ($l starts-with "*") }
    | parse --regex '^(?<serial>\S+)\s+(?<state>\S+)\s*(?<rest>.*)$'
    | each {|d|
        let attr = {|key| $d.rest | parse --regex ('(?:^|\s)' + $key + ':(?<v>\S+)') | get -o 0.v | default "" }
        let model = do $attr model
        let transport = if ($d.serial | str starts-with "emulator-") {
            "emulator"
        } else if ($d.serial =~ ':\d+$' or ($d.serial | str contains "._adb-tls-connect.")) {
            "tcp"
        } else {
            "usb"
        }
        {
            serial: $d.serial
            description: ([$d.state ($model | str replace --all "_" " ") $"\(($transport)\)"] | where $it != "" | str join " ")
            state: $d.state
            model: $model
            product: (do $attr product)
            transport: $transport
            transport_id: (do $attr transport_id)
        }
    }
}

# Packages installed on the selected device: third-party ones first, then the system's.
@refresh 30sec
export def adb-packages [
    -s: string  # Device serial (bound from the line)
    -t: string  # Transport id
    -d  # The USB device
    -e  # The TCP/IP device
    -H: string  # Server host
    -P: string  # Server port
]: nothing -> table<package: string, description: string> {
    adb-run [...(adb-transport $s $t $d $e $H $P) shell pm list packages -f]
    | lines | parse --regex '^package:(?<apk>.+)=(?<package>[^=]+)$'
    | each {|p|
        let third = ($p.apk | str starts-with "/data/")
        {package: ($p.package | str trim), description: (if $third { "third-party" } else { "system" }), third: $third}
    }
    | sort-by --reverse third | reject third
}

# Processes running on the selected device.
# A remote call per refresh, so a short ttl rather than live.
@refresh 2sec
export def adb-processes [
    -s: string  # Device serial (bound from the line)
    -t: string  # Transport id
    -d  # The USB device
    -e  # The TCP/IP device
    -H: string  # Server host
    -P: string  # Server port
]: nothing -> table<pid: string, description: string> {
    adb-run [...(adb-transport $s $t $d $e $H $P) shell ps -A -o PID,NAME]
    | lines | skip 1 | parse --regex '^\s*(?<pid>\d+)\s+(?<description>.+)$'
}

# Paths on the selected device under the directory typed so far (`/sdcard/` and `/` to start).
@refresh 10sec
export def adb-device-paths [
    token?: record  # The word being completed (supplied by the engine)
    -s: string  # Device serial (bound from the line)
    -t: string  # Transport id
    -d  # The USB device
    -e  # The TCP/IP device
    -H: string  # Server host
    -P: string  # Server port
]: nothing -> list<string> {
    let typed = $token.text? | default ""
    let dirs = if ($typed | str contains "/") { [($typed | str replace --regex '[^/]*$' '')] } else { ["/sdcard/" "/"] }
    let globs = $dirs | each {|d| $"'($d | str replace --all "'" "'\\''")'*" } | str join " "
    adb-run [...(adb-transport $s $t $d $e $H $P) shell $"ls -dp ($globs) 2>/dev/null"]
    | lines | str trim | where $it != ""
}

# Programs on the selected device's PATH, for `adb shell`.
@refresh once
export def adb-programs [
    -s: string  # Device serial (bound from the line)
    -t: string  # Transport id
    -d  # The USB device
    -e  # The TCP/IP device
    -H: string  # Server host
    -P: string  # Server port
]: nothing -> table<program: string, description: string> {
    adb-run [...(adb-transport $s $t $d $e $H $P) shell 'for d in $(echo $PATH | tr : " "); do ls $d 2>/dev/null | sed "s|$| $d|"; done']
    | lines | parse '{program} {description}' | uniq-by program
}

# The protocols of a socket spec, for `adb forward` and `adb reverse`.
const ADB_SOCKET_PROTOCOLS = [[value description];
    [tcp "TCP port (tcp:8080)"]
    [localabstract "Unix abstract socket name"]
    [localreserved "Unix reserved socket name"]
    [localfilesystem "Unix filesystem socket name"]
    [dev "Character device name"]
    [jdwp "Process id of a JDWP debuggee (remote side only)"]
    [vsock "VM socket CID:port"]
    [acceptfd "Listening socket fd (forward only)"]
]

# A socket spec of `adb forward` / `adb reverse`: `tcp:8080`, `localabstract:name`, `jdwp:1234`, ...
type adb-socket = [proto: string@$ADB_SOCKET_PROTOCOLS ":" addr: string@none]

# A remote command line for `adb shell`: a program on the device, then its arguments (device paths).
type adb-shell-command = [program: string@adb-programs.program (arg: string@adb-device-paths)*]

# The priorities of a logcat filter spec.
const ADB_LOGCAT_PRIORITIES = [[value description];
    [V Verbose] [D Debug] [I Info] [W Warning] [E Error] [F Fatal] [S "Silent (suppress all output)"]
]

# Logcat filter specs `TAG:PRIORITY` for the word being typed: the priorities once a tag and `:`
# are written. (A `type` would say this as `[tag: string@none ":" priority: ...]`, but a rest slot
# reads a type's sequence by words, not by the characters of each word.)
@refresh once
def adb-logcat-filters [token?: record]: nothing -> table<value: string, description: string> {
    let typed = $token.text? | default ""
    if ($typed | str contains ":") {
        let tag = $typed | split row ":" | first
        $ADB_LOGCAT_PRIORITIES | update value {|p| $"($tag):($p.value)" } | where value starts-with $typed
    } else {
        [{value: "*:S", description: "Silence every tag not named"}]
    }
}

const ADB_COMPRESSION = [any none brotli lz4 zstd]
const ADB_ABIS = [arm64-v8a armeabi-v7a x86 x86_64]

# --- adb ------------------------------------------------------------------------------------------

# Print help or the version instead of running a command.
export extern adb [
    (
        --help(-h)  # Show help
        | --version  # Show the version
    )
]

# Android Debug Bridge
export extern adb [
    (
        -d  # Use the USB device (error if several are attached)
        | -e  # Use the TCP/IP device (error if several are available)
        | -s: string@adb-devices.serial  # Use the device with this serial (overrides $ANDROID_SERIAL)
        | -t: string@adb-devices.transport_id  # Use the device with this transport id
    )?
    -a  # Listen on all network interfaces, not just localhost
    -H: string@hosts  # Host of the adb server [default: localhost]
    -P: int@none  # Port of the adb server [default: 5037]
    -L: string@none  # Socket the adb server listens on [default: tcp:localhost:5037]
    --one-device: string@adb-devices.serial(transport: usb)  # Have the server connect only to this USB device
    --exit-on-write-error  # Exit if stdout is closed
]

# Show help
export extern "adb help" []

# Show the version
export extern "adb version" []

# List the connected devices
export extern "adb devices" [
    -l  # Long output: product, model, device and transport id
]

# Connect to a device over TCP/IP [default PORT=5555]
export extern "adb connect" [
    host: string@hosts  # HOST[:PORT]
]

# Disconnect from a TCP/IP device, or from all of them
export extern "adb disconnect" [
    host?: string@adb-devices.serial(transport: tcp)  # HOST[:PORT] (all devices if omitted)
]

# Pair with a device for secure TCP/IP communication
export extern "adb pair" [
    host: string@hosts  # HOST[:PORT] shown by the device's wireless debugging screen
    code?: string@none  # Pairing code
]

# Forward socket connections from the host to the device
export extern "adb forward" [
    local?: adb-socket  # Host side, e.g. tcp:8080
    remote?: adb-socket  # Device side, e.g. tcp:8080 or jdwp:PID
    (
        --list  # List all forward socket connections
        | --remove: adb-socket  # Remove the forward of this local socket
        | --remove-all  # Remove all forward socket connections
        | --no-rebind  # Fail if the local socket is already forwarded
    )?
]

# Reverse socket connections from the device to the host
export extern "adb reverse" [
    remote?: adb-socket  # Device side, e.g. tcp:8080
    local?: adb-socket  # Host side, e.g. tcp:8080
    (
        --list  # List all reverse socket connections
        | --remove: adb-socket  # Remove the reverse of this device socket
        | --remove-all  # Remove all reverse socket connections
        | --no-rebind  # Fail if the device socket is already reversed
    )?
]

# mDNS discovery of devices
export extern "adb mdns" [
    command?: string@[[value description]; [check "Check whether mDNS discovery is available"] [services "List the discovered services"]]  # What to do
]

# Push a single package to the device and install it
export extern "adb install" [
    package: path  # The APK to install
    -r  # Replace the existing application
    -t  # Allow test packages
    -d  # Allow a version code downgrade (debuggable packages only)
    -g  # Grant all runtime permissions
    --abi: string@$ADB_ABIS  # Override the platform's default ABI
    --instant  # Install as an ephemeral instant app
    --[no-]streaming  # Stream the APK directly into the package manager
    --[no-]fastdeploy  # Use fast deploy
    (
        --force-agent  # Always update the fast deploy agent
        | --date-check-agent  # Update the agent when the local one is newer
        | --version-check-agent  # Update the agent when its version code differs
    )?
    --local-agent  # Use the agent built from a local source tree
]

# Push one or more packages to the device and install them atomically
export extern "adb install-multiple" [
    ...packages: path  # The APK and its splits
    -r  # Replace the existing application
    -t  # Allow test packages
    -d  # Allow a version code downgrade (debuggable packages only)
    -p  # Partial application install
    -g  # Grant all runtime permissions
    --abi: string@$ADB_ABIS  # Override the platform's default ABI
    --instant  # Install as an ephemeral instant app
    --[no-]streaming  # Stream the APKs directly into the package manager
]

# Push several packages to the device and install them atomically, as separate apps
export extern "adb install-multi-package" [
    ...packages: path  # The APKs or APEXes to install
    -r  # Replace the existing application
    -t  # Allow test packages
    -d  # Allow a version code downgrade (debuggable packages only)
    -p  # Partial application install
    -g  # Grant all runtime permissions
    --abi: string@$ADB_ABIS  # Override the platform's default ABI
    --instant  # Install as an ephemeral instant app
]

# Remove an application from the device
export extern "adb uninstall" [
    package: string@adb-packages  # The application id to remove
    -k  # Keep the data and cache directories
]

# Run a remote shell command (an interactive shell if none is given)
export extern "adb shell" [
    ...command: adb-shell-command  # The program to run on the device and its arguments
    -e: string@none  # Escape character, or "none" [default: ~]
    -n  # Don't read from stdin
    (
        -T  # Disable pty allocation
        | -t*  # Allocate a pty if on a tty (-tt forces it)
    )?
    -x  # Disable remote exit codes and stdout/stderr separation
]

# Run a command on the device without a shell (via exec), with binary-safe output
export extern "adb exec-out" [
    ...command: adb-shell-command  # The program to run on the device and its arguments
]

# Copy local files or directories to the device
export extern "adb push" [
    ...paths: path  # LOCAL... REMOTE
    --sync  # Only push files that are newer on the host than on the device
    -n  # Dry run: push to the device without storing to the filesystem
    (
        -z: string@$ADB_COMPRESSION  # Compression algorithm
        | -Z  # Disable compression
    )?
]

# Copy files or directories from the device
export extern "adb pull" [
    ...paths: string@adb-device-paths  # REMOTE... [LOCAL]
    -a  # Preserve the file timestamp and mode
    (
        -z: string@$ADB_COMPRESSION  # Compression algorithm
        | -Z  # Disable compression
    )?
]

# Sync a local build from $ANDROID_PRODUCT_OUT to the device [default: all]
export extern "adb sync" [
    partition?: string@[all data odm oem product system system_ext vendor]  # Partition to sync
    -n  # Dry run
    -l  # List the files that would be copied, without copying them
    (
        -z: string@$ADB_COMPRESSION  # Compression algorithm
        | -Z  # Disable compression
    )?
]

# Show the device log
export extern "adb logcat" [
    ...filters: string@adb-logcat-filters  # TAG:PRIORITY filter specs, e.g. ActivityManager:I *:S
    (
        --clear(-c)  # Clear the log and exit
        | --dump(-d)  # Dump the log and exit
        | -g  # Print the size of the log buffers and exit
    )?
    --buffer(-b)*: list<string@[main system radio events crash default all kernel security stats]>  # Buffers to show
    --regex(-e): string@none  # Only print lines matching this regex
    --file(-f): path  # Log to this file instead of stdout
    -s  # Set the default filter to silent
    -t: string@none  # Print only the most recent lines (a count or a time), then exit
    -T: string@none  # Print the most recent lines (a count or a time) and keep going
    --format(-v)*: string@[brief long process raw tag thread threadtime time color epoch monotonic uid usec UTC year zone]  # Output format and modifiers
    --pid: int@adb-processes.pid  # Only print the logs of this process
    --uid: list<string@none>  # Only print the logs of these uids
    --max-count(-m): int@none  # Quit after printing this many lines
]

# Ensure that there is a server running
export extern "adb start-server" []

# Kill the server if it is running
export extern "adb kill-server" []

# Close the connection to force a reconnect
export extern "adb reconnect" [
    side?: string@[[value description]; [device "Close from the device side"] [offline "Reset offline/unauthorized devices"]]  # Which side to reconnect
]

# Attach a detached USB device
export extern "adb attach" []

# Detach from a USB device to allow use by other processes
export extern "adb detach" []

# List the features supported by the adb server
export extern "adb host-features" []

# List the features supported by both the adb server and the device
export extern "adb features" []

# Write a bugreport
export extern "adb bugreport" [
    path?: path  # Where to write the report [default: bugreport.zip]
]

# List the pids of processes hosting a JDWP transport
export extern "adb jdwp" []

# Disable dm-verity checking on userdebug builds
export extern "adb disable-verity" []

# Re-enable dm-verity checking on userdebug builds
export extern "adb enable-verity" []

# Generate an adb public/private key pair
export extern "adb keygen" [
    file: path  # Where to store the private key
]

# Wait for a device to be in the given state (wait-for[-TRANSPORT]-STATE)
export extern "adb wait-for-device" []
export extern "adb wait-for-recovery" []
export extern "adb wait-for-rescue" []
export extern "adb wait-for-sideload" []
export extern "adb wait-for-bootloader" []
export extern "adb wait-for-disconnect" []
export extern "adb wait-for-usb-device" []
export extern "adb wait-for-usb-recovery" []
export extern "adb wait-for-local-device" []
export extern "adb wait-for-any-device" []

# Print the device state: offline, bootloader or device
export extern "adb get-state" []

# Print the serial number
export extern "adb get-serialno" []

# Print the device path
export extern "adb get-devpath" []

# Remount partitions read-write
export extern "adb remount" [
    -R  # Reboot the device automatically if needed
]

# Reboot the device [default: system]
export extern "adb reboot" [
    target?: string@[[value description]; [bootloader "Boot into the bootloader"] [recovery "Boot into recovery"] [sideload "Recovery, then start sideload mode"] [sideload-auto-reboot "Sideload, then reboot"] [fastboot "Boot into fastbootd"] [edl "Emergency download mode"]]  # What to boot into
]

# Sideload the given full OTA package
export extern "adb sideload" [
    package: path  # The full OTA package
]

# Restart adbd with root permissions
export extern "adb root" []

# Restart adbd without root permissions
export extern "adb unroot" []

# Restart adbd listening on USB
export extern "adb usb" []

# Restart adbd listening on TCP on PORT
export extern "adb tcpip" [
    port: int@[5555]  # Port to listen on (usually 5555)
]

# Run an emulator console command
export extern "adb emu" [
    ...command: string@none  # The emulator console command
]
