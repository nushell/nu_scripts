# Completions for fastboot, the Android bootloader flashing tool, in the completion language.
#
# The device-side providers (partitions, variables) take the `-s SERIAL` of the line. They only
# ask a device that `fastboot devices` lists: fastboot would otherwise wait for one to appear.

# --- Sources --------------------------------------------------------------------------------------

# Run fastboot quietly: its stdout and stderr (fastboot reports on stderr), or "" on failure.
def fastboot-run [args: list<string>]: nothing -> string {
    if (which fastboot | is-empty) { return "" }
    try {
        let r = ^fastboot ...$args | complete
        if $r.exit_code == 0 { $r.stdout + $r.stderr } else { "" }
    } catch { "" }
}

# Connected devices in bootloader or fastbootd mode (`fastboot devices -l`).
@refresh 2sec
export def fastboot-devices []: nothing -> table<serial: string, description: string, state: string> {
    fastboot-run [devices -l] | lines | where {|l| ($l | str trim) != "" }
    | parse --regex '^(?<serial>\S+)\s+(?<state>\S+)\s*(?<rest>.*)$'
    | each {|d| {serial: $d.serial, description: ($"($d.state) ($d.rest)" | str trim), state: $d.state} }
}

# Read `(bootloader) name: value` lines from `fastboot getvar all` only if the target is present.
def fastboot-getvar-all [s: any]: nothing -> table<name: string, value: string> {
    let devices = fastboot-devices
    let target = if $s == null { null } else { $s | into string }
    let known = if $target == null { ($devices | length) == 1 } else { $target in $devices.serial }
    if not $known { return [] }
    fastboot-run [...(if $target != null { [-s $target] } else { [] }) getvar all] | lines
    | parse --regex '^\(bootloader\)\s+(?<name>.+?):\s*(?<value>[^:]*)$'
}

const FASTBOOT_COMMON_PARTITIONS = [
    boot init_boot vendor_boot vendor_kernel_boot recovery dtbo pvmfw
    vbmeta vbmeta_system vbmeta_vendor super system system_dlkm system_ext
    vendor vendor_dlkm product odm userdata metadata cache radio modem bootloader
]

# Partitions on the target device (`getvar all`), falling back to standard Android partitions.
@refresh 30sec
export def fastboot-partitions [
    -s: string  # Target device (`-s`)
]: nothing -> table<partition: string, description: string> {
    let vars = fastboot-getvar-all $s
    let types = $vars | where name starts-with "partition-type:"
        | each {|v| {partition: ($v.name | str replace "partition-type:" ""), type: $v.value} }
    if ($types | is-empty) {
        return ($FASTBOOT_COMMON_PARTITIONS | each {|p| {partition: $p, description: "Android partition"} })
    }
    let sizes = $vars | where name starts-with "partition-size:"
        | each {|v| {partition: ($v.name | str replace "partition-size:" ""), size: (try { $v.value | str replace "0x" "" | into int --radix 16 | into filesize | into string } catch { $v.value })} }
    let rows = $types | join --left $sizes partition
        | each {|p| {partition: $p.partition, description: ([$p.type ($p.size? | default "")] | where $it != "" | str join ", ")} }
    let bases = $rows | where partition =~ '_[ab]$'
        | each {|p| {partition: ($p.partition | str replace --regex '_[ab]$' ''), description: $"($p.description) \(active slot\)"} }
        | uniq-by partition
    $bases ++ $rows | uniq-by partition
}

const FASTBOOT_VARS = [[name description];
    [all "Every bootloader variable"]
    [current-slot "Active A/B boot slot"]
    [slot-count "Number of A/B boot slots"]
    [product "Hardware product codename"]
    [variant "Hardware variant"]
    [serialno "Device serial number"]
    [unlocked "Whether bootloader is unlocked"]
    [secure "Whether secure boot is enforced"]
    [is-userspace "Whether running userspace fastbootd"]
    [is-logical "Whether partition is logical (is-logical:<part>)"]
    [super-partition-name "Name of super dynamic partition container"]
    [max-download-size "Maximum single payload transfer size"]
    [max-fetch-size "Maximum partition fetch chunk size"]
    [version-bootloader "Bootloader firmware version"]
    [version-baseband "Modem baseband firmware version"]
    [version-os "Android OS release version"]
    [version-vndk "Vendor NDK version"]
    [hw-revision "Board hardware revision"]
    [battery-voltage "Battery voltage (mV)"]
    [battery-soc-ok "Whether battery charge is sufficient for flashing"]
    [off-mode-charge "Off-mode charging enabled"]
    [snapshot-update-status "Virtual A/B snapshot merge state"]
]

# Bootloader variables (`getvar`), combining standard variables and live device values.
@refresh 30sec
export def fastboot-vars [
    -s: string  # Target device (`-s`)
]: nothing -> table<name: string, description: string> {
    let live = fastboot-getvar-all $s | where not ($it.name starts-with "partition-")
        | each {|v| {name: $v.name, description: $"= ($v.value)"} }
    $FASTBOOT_VARS | join --outer $live name
    | each {|v| {name: $v.name, description: ([($v.description? | default "") ($v.description_? | default "")] | where $it != "" | str join " ")} }
}

const FASTBOOT_SLOTS = {
    a: "Slot A"
    b: "Slot B"
    all: "Both A and B slots"
    other: "Inactive A/B slot"
}

const FASTBOOT_ACTIVE_SLOTS = {
    a: "Activate slot A"
    b: "Activate slot B"
    other: "Switch to the inactive slot"
}

const FASTBOOT_NET_PROTOCOLS = {
    tcp: "Fastboot over TCP (tcp:HOST[:PORT])"
    udp: "Fastboot over UDP (udp:HOST[:PORT])"
}

const FASTBOOT_FS_TYPES = {
    ext4: "Linux ext4 filesystem"
    f2fs: "Flash-Friendly File System"
}

const FASTBOOT_FLASHING_ACTIONS = {
    lock: "Lock partitions against flashing"
    unlock: "Unlock partitions for flashing"
    lock_critical: "Lock critical bootloader partitions"
    unlock_critical: "Unlock critical bootloader partitions"
    get_unlock_ability: "Query whether OEM unlocking is allowed (1 or 0)"
}

const FASTBOOT_GSI_ACTIONS = {
    wipe: "Wipe active DSU / GSI installation"
    disable: "Disable active GSI installation"
    status: "Query current GSI status"
}

const FASTBOOT_SNAPSHOT_ACTIONS = {
    cancel: "Cancel in-progress Virtual A/B update (may require reflash)"
    merge: "Complete Virtual A/B snapshot merge"
}

const FASTBOOT_REBOOT_TARGETS = {
    bootloader: "Reboot into hardware bootloader"
    fastboot: "Reboot into userspace fastbootd"
    recovery: "Reboot into recovery image"
}

# `-s` device selector: connected serial, `tcp:HOST[:PORT]`, `udp:HOST[:PORT]`, or `usb:PATH`.
type fastboot-target = [
    proto: string@$FASTBOOT_NET_PROTOCOLS ":" host: string@hosts (":" port: [int@[5554] | int])?
    | "usb:" bus_path: string
    | serial: string@fastboot-devices.serial
    | raw_serial: text
]

# `-S` sparse chunk limit (`SIZE[K|M|G]`, or `0` to disable).
type fastboot-sparse-size = [size: int (unit: string@[K M G])?]

# `fastboot flash` target: `PARTITION` or `vendor_boot:RAMDISK` (`default`, `dlkm`, `recovery`).
type fastboot-flash-target = [
    partition: string@fastboot-partitions (":" ramdisk: [string@[default dlkm recovery] | text])?
]

# The command `format[:[FS_TYPE][:[SIZE]]]`, with the file system and size in the same word.
type fastboot-format-cmd = [
    "format" (":" (fs: string@$FASTBOOT_FS_TYPES)? (":" size: string)?)?
]

# --- fastboot -------------------------------------------------------------------------------------

# Options of fastboot itself
type fastboot-options = (
    -w                                     # Wipe userdata (and cache)
    -s: fastboot-target                    # Target device: SERIAL, tcp:HOST[:PORT], udp:HOST[:PORT], or usb:...
    -S: fastboot-sparse-size               # Resparse images into chunks <= SIZE[K|M|G]
    --slot: string@$FASTBOOT_SLOTS         # Target slot
    (
        --set-active(-a)[=]: string@$FASTBOOT_ACTIVE_SLOTS  # Set active slot before rebooting
        | --skip-reboot                    # Do not reboot device after flashall/update
    )?
    --skip-secondary                       # Skip secondary slot images during flashall/update
    --force                                # Force potentially unsafe flash operation (e.g. dynamic partition in bootloader)
    --disable-verity                       # Set disable-verity flag when flashing vbmeta
    --disable-verification                 # Set disable-verification flag when flashing vbmeta
    --disable-super-optimization           # Do not optimize super dynamic partition flashing
    --exclude-dynamic-partitions           # Skip dynamic partitions during flashall/update
    --disable-fastboot-info                # Ignore fastboot-info.txt task list
    --fs-options: list<string@[casefold projid compress]>  # Filesystem features for `format`
    --dtb: path                            # DTB image for boot header v2 or vendor_boot:RAMDISK
    --cmdline: string                 # Override kernel command line
    --base: string                    # Kernel base address (default: 0x10000000)
    --kernel-offset: string           # Kernel offset (default: 0x00008000)
    --ramdisk-offset: string          # Ramdisk offset (default: 0x01000000)
    --tags-offset: string             # Kernel tags offset (default: 0x00000100)
    --dtb-offset: string              # DTB offset (default: 0x01100000)
    --page-size: int@[2048 4096 8192 16384]  # Flash page size in bytes (default: 2048)
    --header-version: int@[0 1 2 3 4]      # Boot image header version
    --os-version: string              # Boot image OS version `MAJOR[.MINOR[.PATCH]]`
    --os-patch-level: string          # Boot image security patch level `YYYY-MM-DD`
    --unbuffered                           # Do not buffer stdout/stderr
    --verbose(-v)*                         # Verbose diagnostic output
)

# Flash, boot and manage Android devices in bootloader or fastbootd mode.
@global [-w -s -S --slot --set-active --skip-reboot --skip-secondary --force --disable-verity --disable-verification --disable-super-optimization --exclude-dynamic-partitions --disable-fastboot-info --fs-options --dtb --cmdline --base --kernel-offset --ramdisk-offset --tags-offset --dtb-offset --page-size --header-version --os-version --os-patch-level --unbuffered --verbose]
export extern fastboot [
    ...fastboot-options
]

# Print help or version.
export extern fastboot [
    (
        --help(-h)  # Show help message
        | --version  # Display fastboot version
    )
]

# Show help message.
export extern "fastboot help" []

# List connected devices in bootloader or fastbootd mode.
export extern "fastboot devices" [
    -l  # Include OS device paths
]

# Flash all partitions from `$ANDROID_PRODUCT_OUT`.
export extern "fastboot flashall" []

# Flash all partitions from an `update.zip` archive.
export extern "fastboot update" [
    zip?: path  # Update zip package (default: update.zip)
]

# Flash an image onto a partition (or repackage `vendor_boot:RAMDISK`).
@example "Flash a given image" "fastboot flash <path_to_file_img>"
@example "Flash a custom recovery image" "fastboot flash recovery <path_to_file_img>"
export extern "fastboot flash" [
    partition: fastboot-flash-target  # Partition name (or `vendor_boot:RAMDISK`)
    file?: path                       # Image file (defaults to `$ANDROID_PRODUCT_OUT/<partition>.img`)
]

# Build a boot image in memory from raw components and flash it.
export extern "fastboot flash:raw" [
    partition: [string@fastboot-partitions.partition | text]  # Boot partition to flash
    kernel: path       # Kernel image
    ramdisk?: path     # Ramdisk image
    second?: path      # Second-stage bootloader image
]

# Erase a flash partition.
export extern "fastboot erase" [
    partition: [string@fastboot-partitions.partition | text]  # Partition to erase
]

# Format a flash partition (`fastboot format[:FS_TYPE[:SIZE]] PARTITION`).
export extern "fastboot format" [
    partition: [string@fastboot-partitions.partition | text]  # Partition to format
]

# Format a flash partition with a file system and size (`fastboot format:ext4:1G userdata`).
export extern fastboot [
    ...fastboot-options
    format_cmd: fastboot-format-cmd  # `format:FS_TYPE[:SIZE]`
    partition: [string@fastboot-partitions.partition | text]  # Partition to format
]

# Query a bootloader variable (`all` lists every variable).
export extern "fastboot getvar" [
    name: [string@fastboot-vars.name | text]  # Variable name
]

# Download and boot a kernel or `boot.img` directly in RAM without flashing.
export extern "fastboot boot" [
    kernel: path    # boot.img or raw kernel image
    ramdisk?: path  # Optional ramdisk image (when booting raw kernel)
    second?: path   # Optional second-stage image
]

# Lock or unlock bootloader partitions for flashing.
export extern "fastboot flashing" [
    action: string@$FASTBOOT_FLASHING_ACTIONS  # Lock/unlock action
]

# Set the active A/B boot slot.
export extern "fastboot set_active" [
    slot: string@$FASTBOOT_ACTIVE_SLOTS  # Slot (`a`, `b`, `other`)
]

# Run an OEM-specific bootloader command.
@example "Unlock the bootloader" "fastboot oem unlock"
@example "Relock the bootloader" "fastboot oem lock"
export extern "fastboot oem" [
    ...command: string  # OEM command words (e.g. `unlock`, `device-info`, `off-mode-charge 0`)
]

# Manage a Generic System Image (GSI) installation in fastbootd.
export extern "fastboot gsi" [
    action: string@$FASTBOOT_GSI_ACTIONS  # GSI operation
]

# Reset the `super` dynamic partition table to factory defaults.
export extern "fastboot wipe-super" [
    super_empty?: path  # Optional `super_empty.img` metadata image
]

# Create a new dynamic logical partition inside `super` (fastbootd).
export extern "fastboot create-logical-partition" [
    name: string  # Logical partition name
    size: int     # Size in bytes
]

# Resize an existing dynamic logical partition inside `super` (fastbootd).
export extern "fastboot resize-logical-partition" [
    partition: [string@fastboot-partitions.partition | text]  # Logical partition name
    size: int     # New size in bytes
]

# Delete a dynamic logical partition from `super` (fastbootd).
export extern "fastboot delete-logical-partition" [
    partition: [string@fastboot-partitions.partition | text]  # Logical partition name
]

# Cancel or finish merging a Virtual A/B snapshot update.
export extern "fastboot snapshot-update" [
    action: string@$FASTBOOT_SNAPSHOT_ACTIONS  # Snapshot action (`cancel` or `merge`)
]

# Fetch a partition image from the device to a local file.
export extern "fastboot fetch" [
    partition: [string@fastboot-partitions.partition | text]  # Partition to read (e.g. `vendor_boot`)
    out: path  # Destination file path
]

# Upload a file to device RAM staging buffer for a subsequent command.
export extern "fastboot stage" [
    file: path  # Local file to stage
]

# Save data staged by the previous bootloader command to a local file.
export extern "fastboot get_staged" [
    out: path  # Destination file path
]

# Verify or flash a cryptographic signature file.
export extern "fastboot signature" [
    file: path  # Signature `.sig` file
]

# Reboot the device into system, bootloader, fastbootd, or recovery.
@example "Reboot the device from fastboot mode into fastboot mode again" "fastboot reboot bootloader"
export extern "fastboot reboot" [
    target?: string@$FASTBOOT_REBOOT_TARGETS  # Reboot destination (default: system)
]
export extern "fastboot reboot-bootloader" []
export extern "fastboot reboot-fastboot" []
export extern "fastboot reboot-recovery" []

# Resume normal Android boot sequence.
export extern "fastboot continue" []

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
