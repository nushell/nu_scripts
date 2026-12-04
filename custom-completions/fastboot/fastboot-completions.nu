# Completions for fastboot, the Android bootloader flashing tool, in the completion language.
#
# The device-side providers (partitions, variables) take the `-s SERIAL` of the line. They only
# ask a device that `fastboot devices` lists: fastboot would otherwise wait for one to appear.
#
# Load with `use fastboot-completions.nu *`.

# --- Sources --------------------------------------------------------------------------------------

# Run fastboot quietly: its stdout and stderr (fastboot reports on stderr), or "" on failure.
def fastboot-run [args: list<string>]: nothing -> string {
    try {
        let r = ^fastboot ...$args | complete
        if $r.exit_code == 0 { $r.stdout + $r.stderr } else { "" }
    } catch { "" }
}

# Devices in bootloader / fastbootd mode, from `fastboot devices -l`.
@refresh 2sec
export def fastboot-devices []: nothing -> table<serial: string, description: string, state: string> {
    fastboot-run [devices -l] | lines | where {|l| ($l | str trim) != "" }
    | parse --regex '^(?<serial>\S+)\s+(?<state>\S+)\s*(?<rest>.*)$'
    | each {|d| {serial: $d.serial, description: ($"($d.state) ($d.rest)" | str trim), state: $d.state} }
}

# The `(bootloader) name:value` variables of a listed device, or nothing.
def fastboot-getvar-all [s: any]: nothing -> table<name: string, value: string> {
    let devices = fastboot-devices
    let known = if $s == null { ($devices | length) == 1 } else { $s in $devices.serial }
    if not $known { return [] }
    fastboot-run [...(if $s != null { [-s $s] } else { [] }) getvar all] | lines
    | parse --regex '^\(bootloader\)\s+(?<name>.+?):\s*(?<value>[^:]*)$'
}

# Partitions common to Android devices, when no device can be asked.
const FASTBOOT_COMMON_PARTITIONS = [
    boot init_boot vendor_boot dtbo vbmeta vbmeta_system vbmeta_vendor system system_ext vendor
    product odm super userdata cache recovery radio bootloader
]

# Partitions of the selected device (`getvar all`): slotted ones also by their base name, which
# fastboot resolves to the current slot. Falls back to the common partitions.
@refresh 30sec
export def fastboot-partitions [
    -s: string  # Device serial (bound from the line)
]: nothing -> table<partition: string, description: string> {
    let vars = fastboot-getvar-all $s
    let types = $vars | where name starts-with "partition-type:"
        | each {|v| {partition: ($v.name | str replace "partition-type:" ""), type: $v.value} }
    if ($types | is-empty) {
        return ($FASTBOOT_COMMON_PARTITIONS | each {|p| {partition: $p, description: "common partition"} })
    }
    let sizes = $vars | where name starts-with "partition-size:"
        | each {|v| {partition: ($v.name | str replace "partition-size:" ""), size: (try { $v.value | str replace "0x" "" | into int --radix 16 | into filesize | into string } catch { $v.value })} }
    let rows = $types | join --left $sizes partition
        | each {|p| {partition: $p.partition, description: ([$p.type ($p.size? | default "")] | where $it != "" | str join ", ")} }
    let bases = $rows | where partition =~ '_[ab]$'
        | each {|p| {partition: ($p.partition | str replace --regex '_[ab]$' ''), description: $"($p.description) \(current slot\)"} }
        | uniq-by partition
    $bases ++ $rows | uniq-by partition
}

# Well-known bootloader variables.
const FASTBOOT_VARS = [[name description];
    [all "Every variable"]
    [current-slot "The active slot"]
    [slot-count "Number of slots"]
    [product "Product name"]
    [serialno "Serial number"]
    [unlocked "Bootloader unlock state"]
    [secure "Secure boot state"]
    [is-userspace "Running fastbootd"]
    [max-download-size "Largest image accepted"]
    [version-bootloader "Bootloader version"]
    [version-baseband "Baseband version"]
    [hw-revision "Hardware revision"]
    [battery-voltage "Battery voltage"]
    [off-mode-charge "Off-mode charging"]
    [snapshot-update-status "Snapshot update state"]
]

# Variables for `fastboot getvar`: the well-known ones, and those the selected device reports
# (with their current value).
@refresh 30sec
export def fastboot-vars [
    -s: string  # Device serial (bound from the line)
]: nothing -> table<name: string, description: string> {
    let live = fastboot-getvar-all $s | where not ($it.name starts-with "partition-")
        | each {|v| {name: $v.name, description: $"= ($v.value)"} }
    $FASTBOOT_VARS | join --outer $live name
    | each {|v| {name: $v.name, description: ([($v.description? | default "") ($v.description_? | default "")] | where $it != "" | str join " ")} }
}

# A partition to format, with an optional file system and size: `userdata:ext4:0x10000000`.
type fastboot-format-spec = [
    partition: string@fastboot-partitions
    (":" fs: string@[ext4 f2fs] (":" size: string@none)?)?
]

const FASTBOOT_SLOTS = [[value description]; [a "Slot a"] [b "Slot b"] [all "Both slots"] [other "The slot that is not active"]]

# --- fastboot -------------------------------------------------------------------------------------

# Print help or the version instead of running a command.
export extern fastboot [
    (
        --help(-h)  # Show help
        | --version  # Show the version
    )
]

# Flash, boot and manage Android devices in bootloader / fastbootd mode
export extern fastboot [
    -w  # Wipe userdata
    -s: string@fastboot-devices.serial  # Device: SERIAL or tcp|udp:HOST[:PORT]
    -S: string@none  # Break into sparse files no larger than SIZE[K|M|G]
    --force  # Force a flash operation that may be unsafe
    --slot: string@$FASTBOOT_SLOTS  # Slot to use [default: the active slot]
    (
        --set-active[=]: string@[a b other]  # Set the active slot before rebooting
        | --skip-reboot  # Don't reboot the device after flashing
    )?
    --skip-secondary  # Don't flash secondary slots in flashall/update
    --disable-verity  # Set disable-verity when flashing vbmeta
    --disable-verification  # Set disable-verification when flashing vbmeta
    --disable-super-optimization  # Disable optimizations when flashing super
    --disable-fastboot-info  # Collect tasks from the image list instead of fastboot-info.txt
    --fs-options: list<string@[casefold projid compress]>  # Enable file system features
    --unbuffered  # Don't buffer input or output
    --verbose(-v)  # Verbose output
]

# Show help
export extern "fastboot help" []

# List the devices in bootloader / fastbootd mode
export extern "fastboot devices" [
    -l  # Show device paths
]

# Flash all partitions from $ANDROID_PRODUCT_OUT
export extern "fastboot flashall" []

# Flash a partition, using the image from $ANDROID_PRODUCT_OUT if no file is given
export extern "fastboot flash" [
    partition: string@fastboot-partitions  # Partition to flash
    file?: path  # Image file [default: from $ANDROID_PRODUCT_OUT]
]

# Create a boot image and flash it
export extern "fastboot flash:raw" [
    partition: string@fastboot-partitions  # Partition to flash
    kernel: path  # Kernel image
    ramdisk?: path  # Ramdisk image
    second?: path  # Second-stage image
    --dtb: path  # DTB for boot image header version 2
    --cmdline: string@none  # Override the kernel command line
    --base: string@none  # Base address [default: 0x10000000]
    --kernel-offset: string@none  # Kernel offset [default: 0x00008000]
    --ramdisk-offset: string@none  # Ramdisk offset [default: 0x01000000]
    --tags-offset: string@none  # Tags offset [default: 0x00000100]
    --dtb-offset: string@none  # DTB offset [default: 0x01100000]
    --page-size: int@none  # Flash page size [default: 2048]
    --header-version: int@[0 1 2 3 4]  # Boot image header version
    --os-version: string@none  # OS version MAJOR[.MINOR[.PATCH]]
    --os-patch-level: string@none  # OS security patch level YYYY-MM-DD
]

# Flash all partitions from an update.zip package
export extern "fastboot update" [
    zip: path  # The update package
]

# Lock or unlock partitions for flashing
export extern "fastboot flashing" [
    action: string@[[value description]; [lock "Lock partitions for flashing"] [unlock "Unlock partitions for flashing"] [lock_critical "Lock critical bootloader partitions"] [unlock_critical "Unlock critical bootloader partitions"] [get_unlock_ability "Whether unlocking is allowed"]]  # What to do
]

# Erase a flash partition
export extern "fastboot erase" [
    partition: string@fastboot-partitions  # Partition to erase
]

# Format a flash partition
export extern "fastboot format" [
    partition: fastboot-format-spec  # PARTITION[:FS_TYPE[:SIZE]]
]

# Display a bootloader variable
export extern "fastboot getvar" [
    name: string@fastboot-vars  # Variable name
]

# Set the active slot
export extern "fastboot set_active" [
    slot: string@[a b]  # Slot to make active
]

# Execute an OEM-specific command
export extern "fastboot oem" [
    ...command: string@none  # OEM command and arguments (e.g. unlock, device-info)
]

# Manage a GSI installation (fastbootd only)
export extern "fastboot gsi" [
    action: string@[[value description]; [wipe "Wipe the GSI installation"] [disable "Disable the GSI installation"] [status "Show the GSI status"]]  # What to do
]

# Wipe the super partition, resetting it to the default dynamic partitions
export extern "fastboot wipe-super" [
    super_empty?: path  # super_empty.img
]

# Create a logical partition in super
export extern "fastboot create-logical-partition" [
    name: string@none  # Partition name
    size: int@none  # Size in bytes
]

# Change the size of a logical partition
export extern "fastboot resize-logical-partition" [
    partition: string@fastboot-partitions  # Partition name
    size: int@none  # New size in bytes
]

# Delete a logical partition
export extern "fastboot delete-logical-partition" [
    partition: string@fastboot-partitions  # Partition name
]

# Manage an in-progress snapshot-based update
export extern "fastboot snapshot-update" [
    action?: string@[[value description]; [cancel "Cancel the update (may make the device unbootable)"] [merge "Finish an update in the merging phase"]]  # What to do
]

# Fetch a partition image from the device
export extern "fastboot fetch" [
    partition: string@fastboot-partitions  # Partition to fetch
    out: path  # Output file
]

# Download and boot a kernel from RAM
export extern "fastboot boot" [
    kernel: path  # Kernel or boot image
    ramdisk?: path  # Ramdisk image
    second?: path  # Second-stage image
]

# Send a file to stage for the next command
export extern "fastboot stage" [
    file: path  # File to stage
]

# Write data staged by the last command to a file
export extern "fastboot get_staged" [
    out: path  # Output file
]

# Reboot the device
export extern "fastboot reboot" [
    target?: string@[[value description]; [bootloader "Reboot into the bootloader"] [recovery "Reboot into recovery"] [fastboot "Reboot into fastbootd"]]  # Where to reboot [default: system]
]

# Reboot into the bootloader
export extern "fastboot reboot-bootloader" []

# Continue booting
export extern "fastboot continue" []
