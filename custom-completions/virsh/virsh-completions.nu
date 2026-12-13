# Completions for virsh, written in the completion language.
#
# virsh manages libvirt guests. Domains, networks, pools, volumes, snapshots and host interfaces
# come from virsh itself, on the connection `--connect` names; volumes narrow by the `--pool`
# written on the line, snapshots by the domain before them. Every provider yields nothing when
# virsh is missing or the hypervisor cannot be reached.

# virsh's lines for `args` on the connection, or nothing on any failure.
def --wrapped virsh-lines [connect: any, ...args: string]: nothing -> list<string> {
    let uri = if $connect != null { [--connect $connect] } else { [] }
    try {
        let out = ^virsh ...$uri ...$args | complete
        if $out.exit_code == 0 { $out.stdout | lines } else { [] }
    } catch { [] }
}

# The rows of a virsh table (`virsh list`, `vol-list` …): its lines after the header and rule.
def table-lines []: list<string> -> list<string> {
    skip 2 | where $it !~ '^\s*$'
}

# Every domain, running or not, described by its state.
@refresh 5sec
export def virsh-domains [--connect(-c): string]: nothing -> table<value: string, description: string> {
    virsh-lines $connect list --all | table-lines
    | parse --regex '^\s*(?<id>\S+)\s+(?<name>\S+)\s+(?<state>.+?)\s*$'
    | each {|d| {value: $d.name, description: $d.state} }
}

# Every virtual network, active or not.
@refresh 10sec
export def virsh-networks [--connect(-c): string]: nothing -> list<string> {
    virsh-lines $connect net-list --all --name | str trim | where $it != ''
}

# Every storage pool, active or not.
@refresh 10sec
export def virsh-pools [--connect(-c): string]: nothing -> list<string> {
    virsh-lines $connect pool-list --all --name | str trim | where $it != ''
}

# The volumes of every active pool, with the `pool` that holds them and their path.
@refresh 10sec
export def virsh-volumes [--connect(-c): string]: nothing -> table<value: string, pool: string, description: string> {
    virsh-lines $connect pool-list --name | str trim | where $it != '' | each {|pool|
        virsh-lines $connect vol-list --pool $pool | table-lines
        | parse --regex '^\s*(?<name>\S+)\s+(?<path>.*?)\s*$'
        | each {|v| {value: $v.name, pool: $pool, description: $v.path} }
    } | flatten
}

# The snapshots of every domain, with the `domain` that owns them.
@refresh 10sec
export def virsh-snapshots [--connect(-c): string]: nothing -> table<value: string, domain: string, description: string> {
    virsh-lines $connect list --all --name | str trim | where $it != '' | each {|domain|
        virsh-lines $connect snapshot-list $domain --name | str trim | where $it != ''
        | each {|snapshot| {value: $snapshot, domain: $domain, description: $"snapshot of ($domain)"} }
    } | flatten
}

# Every host network interface, active or not, described by its state.
@refresh 10sec
export def virsh-interfaces [--connect(-c): string]: nothing -> table<value: string, description: string> {
    virsh-lines $connect iface-list --all | table-lines
    | parse --regex '^\s*(?<name>\S+)\s+(?<state>\S+)\s*(?<mac>.*?)\s*$'
    | each {|i| {value: $i.name, description: $i.state} }
}

# Every secret, by UUID, described by what uses it.
@refresh 10sec
export def virsh-secrets [--connect(-c): string]: nothing -> table<value: string, description: string> {
    virsh-lines $connect secret-list | table-lines
    | parse --regex '^\s*(?<uuid>\S+)\s+(?<usage>.+?)\s*$'
    | each {|s| {value: $s.uuid, description: $s.usage} }
}

# Every network filter.
@refresh 10sec
export def virsh-nwfilters [--connect(-c): string]: nothing -> list<string> {
    virsh-lines $connect nwfilter-list | table-lines
    | parse --regex '^\s*(?<uuid>\S+)\s+(?<name>\S+)'
    | get name
}

# Every host device.
@refresh 10sec
export def virsh-nodedevs [--connect(-c): string]: nothing -> list<string> {
    virsh-lines $connect nodedev-list | str trim | where $it != ''
}

# Virsh shared options
type virsh-flags-1 = (
    --persistent  # Make the live change persistent
    --config  # Affect next boot
    --live  # Affect running domain
    --current  # Affect current domain
)

# Manage libvirt guests and the hypervisor.
@example "Connect to the default hypervisor" "virsh connect"
@example "Connect as root to the local QEMU/KVM hypervisor" "virsh connect qemu:///system"
@example "Launch a new instance of the hypervisor and connect to it as the local user" "virsh connect qemu:///session"
@example "Connect as root to a remote hypervisor using SSH" "virsh connect qemu+ssh://<user_name_host_name>/system"
@example "Display help" "virsh domblkinfo --help"
@example "List the `virsh` commands grouped into related categories" "virsh help"
@example "List the command categories" 'virsh help | grep "keyword"'
@example "List the commands in a category" "virsh help <category_keyword>"
@example "Display help for a command" "virsh help <command>"
@example "Create the configuration file for a storage pool called pool_name using `/var/vms` as the underlying storage system" "virsh pool-define-as --name <pool_name> --type <dir> --target <var_vms>"
@example "Connect to a hypervisor session interactively" "virsh -c <qemu_system_qemu_session_xen_system_lxc_system>"
@example "List all domains" "virsh -c <uri> list --all"
export extern virsh [
    --connect(-c): string       # Hypervisor connection URI
    --debug(-d): string@[0 1 2 3 4]  # Debug level
    --escape(-e): string        # Escape sequence for the console
    --keepalive-interval(-k): int    # Keepalive interval in seconds (0 disables)
    --keepalive-count(-K): int       # Number of missed keepalive responses before disconnecting
    --log(-l): path                  # Write the log to this file
    --quiet(-q)                      # Quiet mode
    --readonly(-r)                   # Connect read-only
    --timing(-t)                     # Print timing information
]

# Print help or the version.
export extern virsh [
    (
        --help(-h)                               # Show the help
        | --version(-v)[=]: string@[short long]  # Show the version
        | -V                                     # Show the long version
    )
]


# List the domains.
@example "List information about virtual machines regardless of state" "virsh list --all"
@example "List information about virtual machines with autostart either enabled or disabled" "virsh list --all --<autostart_no-autostart>"
@example "List information about virtual machines either with or without snapshots" "virsh list --all --<with-snapshot_without-snapshot>"
export extern "virsh list" [
    (
        --inactive                # List inactive domains
        | --all                   # List inactive and active domains
    )?
    (
        --transient               # List transient domains
        | --persistent            # List persistent domains
    )?
    (
        --with-snapshot           # List domains with existing snapshots
        | --without-snapshot      # List domains without snapshots
    )?
    (
        --with-checkpoint         # List domains with existing checkpoints
        | --without-checkpoint    # List domains without checkpoints
    )?
    --state-running               # List domains in running state
    --state-paused                # List domains in paused state
    --state-shutoff               # List domains in shutoff state
    --state-other                 # List domains in other states
    (
        --autostart               # List domains with autostart enabled
        | --no-autostart          # List domains with autostart disabled
    )?
    (
        --with-managed-save       # List domains with managed save state
        | --without-managed-save  # List domains without managed save
    )?
    (
        --uuid                    # List UUIDs only
        | --name                  # List domain names only
        | --table                 # List as a table
    )?
    --id                          # List domain IDs only
    --managed-save                # Mark inactive domains with managed save state
    --title                       # Show the domain title
]

# Start a defined domain.
export extern "virsh start" [
    domain: string@virsh-domains  # Name of the inactive domain
    --console                     # Attach to the console after creation
    --paused                      # Leave the guest paused after creation
    --autodestroy                 # Destroy the guest when virsh disconnects
    --bypass-cache                # Avoid the file system cache when loading
    --force-boot                  # Force a fresh boot by discarding any managed save
    --pass-fds: string       # Pass these comma separated file descriptors to the guest
    --reset-nvram                 # Reset the guest's NVRAM to a pristine state
]

# Shut a domain down gracefully.
export extern "virsh shutdown" [
    domain: string@virsh-domains                         # Domain name, ID or UUID
    --mode: string@[acpi agent initctl signal paravirt]  # Shutdown mode(s), comma separated
]

# Reboot a domain.
export extern "virsh reboot" [
    domain: string@virsh-domains                         # Domain name, ID or UUID
    --mode: string@[acpi agent initctl signal paravirt]  # Reboot mode(s), comma separated
]

# Reset a domain, as with a reset button.
export extern "virsh reset" [
    domain: string@virsh-domains  # Domain name, ID or UUID
]

# Stop a domain at once (pull the plug).
export extern "virsh destroy" [
    domain: string@virsh-domains  # Domain name, ID or UUID
    --graceful                    # Terminate gracefully
    --remove-logs                 # Remove the domain's log files
]

# Suspend a running domain.
export extern "virsh suspend" [
    domain: string@virsh-domains  # Domain name, ID or UUID
]

# Resume a suspended domain.
export extern "virsh resume" [
    domain: string@virsh-domains  # Domain name, ID or UUID
]

# Define a domain from an XML file, without starting it.
export extern "virsh define" [
    file: path  # File containing an XML domain description
    --validate  # Validate the XML against the schema
]

# Remove a domain's definition.
@example "Delete only the virtual machine configuration file" "virsh undefine --domain <vm_name>"
@example "Delete the configuration file and all associated storage volumes" "virsh undefine --domain <vm_name> --remove-all-storage"
@example "Delete the configuration file and the specified storage volumes using the target name or the source name (as obtained from the `virsh domblklist` command)" "virsh undefine --domain <vm_name> --storage <sda_sdb_path_to_source>"
export extern "virsh undefine" [
    domain: string@virsh-domains       # Domain name or UUID
    --managed-save                     # Remove the domain's managed save image
    (
        --storage: string         # Comma separated storage volumes (targets or sources) to remove
        | --remove-all-storage         # Remove all associated storage volumes
    )?
    --delete-storage-volume-snapshots  # Delete snapshots of removed storage volumes
    --wipe-storage                     # Wipe data on the removed volumes
    --snapshots-metadata               # Remove all snapshot metadata
    --checkpoints-metadata             # Remove all checkpoint metadata
    (
        --nvram                        # Remove NVRAM
        | --keep-nvram                 # Keep NVRAM
    )?
    (
        --tpm                          # Remove TPM state
        | --keep-tpm                   # Keep TPM state
    )?
]

# Create and start a domain from an XML file.
export extern "virsh create" [
    file: path               # File containing an XML domain description
    --console                # Attach to the console after creation
    --paused                 # Leave the guest paused after creation
    --autodestroy            # Destroy the guest when virsh disconnects
    --pass-fds: string  # Pass these comma separated file descriptors to the guest
    --validate               # Validate the XML against the schema
    --reset-nvram            # Reset the guest's NVRAM to a pristine state
]

# Edit a domain's XML definition.
export extern "virsh edit" [
    domain: string@virsh-domains  # Domain name, ID or UUID
    --skip-validate               # Skip validation of the XML against the schema
]

# Print a domain's XML definition.
@example "Display help" "virsh dumpxml --help"
export extern "virsh dumpxml" [
    domain: string@virsh-domains  # Domain name, ID or UUID
    --inactive                    # Show the inactive defined XML
    --security-info               # Include security sensitive information
    --update-cpu                  # Update guest CPU according to host CPU
    --migratable                  # Provide XML suitable for migrations
    --xpath: string          # Print only nodes matching this XPath expression
    --wrap                        # Wrap XPath results in a common root element
]

# Show information about a domain.
export extern "virsh dominfo" [
    domain: string@virsh-domains  # Domain name, ID or UUID
]

# Show a domain's state.
export extern "virsh domstate" [
    domain: string@virsh-domains  # Domain name, ID or UUID
    --reason                      # Also print the reason for the state
]

# Print a domain's id.
export extern "virsh domid" [
    domain: string@virsh-domains  # Domain name or UUID
]

# Print a domain's UUID.
export extern "virsh domuuid" [
    domain: string@virsh-domains  # Domain name or ID
]

# Print a domain's name from its id or UUID.
export extern "virsh domname" [
    domain: string  # Domain ID or UUID
]

# Start a domain when the host boots, or stop doing so.
export extern "virsh autostart" [
    domain: string@virsh-domains  # Domain name, ID or UUID
    --disable                     # Disable autostarting
]

# Connect to a domain's serial console.
export extern "virsh console" [
    domain: string@virsh-domains  # Domain name, ID or UUID
    devname?: string         # Character device name
    --safe                        # Only connect if safe console handling is supported
    --force                       # Force the console connection, disconnecting existing sessions
    --resume                      # Resume a paused guest after connecting
]

# Save a running domain's state to a file.
export extern "virsh save" [
    domain: string@virsh-domains                          # Domain name, ID or UUID
    file: path                                            # Where to save the state
    --bypass-cache                                        # Avoid the file system cache when saving
    --xml: path                                           # File containing an updated XML for the target
    (
        --running                                         # Set the domain to be running on restore
        | --paused                                        # Set the domain to be paused on restore
    )?
    --verbose                                             # Display the progress of save
    --image-format: string@[raw gzip bzip2 xz lzop zstd]  # Format of the save image
    --parallel-channels: string                      # Number of extra I/O channels for parallel save
]

# Restore a domain from a saved state file.
export extern "virsh restore" [
    file: path                        # The state file to restore
    --bypass-cache                    # Avoid the file system cache when restoring
    --xml: path                       # File containing an updated XML for the target
    (
        --running                     # Restore the domain into the running state
        | --paused                    # Restore the domain into the paused state
    )?
    --reset-nvram                     # Reset the guest's NVRAM to a pristine state
    --parallel-channels: string  # Number of extra I/O channels for parallel restore
]

# Save a domain's state for libvirt to restore on its next start.
export extern "virsh managedsave" [
    domain: string@virsh-domains  # Domain name, ID or UUID
    --bypass-cache                # Avoid the file system cache when saving
    (
        --running                 # Set the domain to be running on next start
        | --paused                # Set the domain to be paused on next start
    )?
    --verbose                     # Display the progress of save
]

# Migrate a domain to another host.
export extern "virsh migrate" [
    domain: string@virsh-domains         # Domain name, ID or UUID
    desturi: string                 # Connection URI of the destination host
    migrateuri?: string             # Migration URI, usually can be omitted
    (
        --live                           # Live migration
        | --offline                      # Offline migration
    )?
    --p2p                                # Peer-to-peer migration
    --direct                             # Direct migration
    --tunnelled                          # Tunnelled migration
    --persistent                         # Persist the VM on the destination
    --undefinesource                     # Undefine the VM on the source
    --suspend                            # Do not restart the domain on the destination host
    (
        --copy-storage-all               # Migration with non-shared storage, full disk copy
        | --copy-storage-inc             # Migration with non-shared storage, incremental copy
    )?
    --copy-storage-synchronous-writes    # Force guest disk writes to be synchronously written to the destination
    --change-protection                  # Prevent incompatible configuration changes during migration
    --unsafe                             # Force migration even if it may be unsafe
    --verbose                            # Display the progress of migration
    --compressed                         # Compress repeated pages during live migration
    --auto-converge                      # Force convergence during live migration
    --rdma-pin-all                       # Pin all memory before starting RDMA live migration
    --abort-on-error                     # Abort on soft errors during migration
    --postcopy                           # Enable post-copy migration
    --postcopy-after-precopy             # Switch to post-copy after the first pass of pre-copy
    --zerocopy                           # Use zero-copy mechanism for migrating memory pages
    --parallel                           # Enable parallel migration
    --parallel-connections: string  # Number of connections for parallel migration
    --migrate-disks: string         # Comma separated list of disks to be migrated
    --disks-port: string            # Port to use by the target server for incoming disk migration
    --disks-uri: string             # URI to use for disk migration
    --dname: string                 # Rename the domain to this name during migration
    --timeout: string               # Run an action after this many seconds of live migration
    --timeout-suspend                    # Suspend the guest after the timeout
    --timeout-postcopy                   # Switch to post-copy after the timeout
    --xml: path                          # File containing an updated XML for the target
    --persistent-xml: path               # File containing an updated persistent XML for the target
    --listen-address: string        # Listen address the destination should bind to for incoming migration
    --graphicsuri: string           # Graphics URI to be used for seamless graphics migration
    --comp-methods: string          # Comma separated list of compression methods
    --comp-mt-level: string         # Compress level for multithread compression
    --comp-mt-threads: string       # Number of compression threads for multithread compression
    --comp-mt-dthreads: string      # Number of decompression threads for multithread compression
    --comp-xbzrle-cache: string     # Page cache size for xbzrle compression
    --comp-zlib-level: string       # Compression level for zlib
    --comp-zstd-level: string       # Compression level for zstd
    --bandwidth: string             # Migration bandwidth limit in MiB/s
    --postcopy-bandwidth: string    # Post-copy migration bandwidth limit in MiB/s
    --tls                                # Use TLS for migration
    --tls-destination: string       # Override the destination host name used for TLS verification
]

# Change a domain's memory allocation.
@at-most-one [--current --live]
@at-most-one [--current --config]
export extern "virsh setmem" [
    domain: string@virsh-domains  # Domain name, ID or UUID
    size: string             # New memory size, as scaled integer (default KiB)
    --config                      # Affect next boot
    --live                        # Affect running domain
    --current                     # Affect current domain
]

# Change a domain's maximum memory.
@at-most-one [--current --live]
@at-most-one [--current --config]
export extern "virsh setmaxmem" [
    domain: string@virsh-domains  # Domain name, ID or UUID
    size: string             # New maximum memory size, as scaled integer (default KiB)
    --config                      # Affect next boot
    --live                        # Affect running domain
    --current                     # Affect current domain
]

# Change a domain's number of virtual CPUs.
@at-most-one [--current --live]
@at-most-one [--current --config]
@at-most-one [--maximum --live]
@at-most-one [--guest --config]
export extern "virsh setvcpus" [
    domain: string@virsh-domains  # Domain name, ID or UUID
    count: string            # Number of virtual CPUs
    --maximum                     # Set the maximum limit on virtual CPUs
    --config                      # Affect next boot
    --live                        # Affect running domain
    --current                     # Affect current domain
    --guest                       # Modify CPU state in the guest
    --hotpluggable                # Make added vCPUs hot(un)pluggable
]

# Show a domain's virtual CPU counts.
export extern "virsh vcpucount" [
    domain: string@virsh-domains  # Domain name, ID or UUID
    (
        --maximum                 # Get the maximum count of vCPUs
        | --active                # Get the number of currently active vCPUs
    )?
    (
        --live                    # Get the value from the running guest
        | --config                # Get the value to be used on next boot
        | --current               # Get the value according to the current domain state
    )?
    --guest                       # Count vCPUs from the guest's point of view
]


# Attach a device to a domain from an XML file.
@at-most-one [--current --live]
@at-most-one [--current --config]
@at-most-one [--current --persistent]
export extern "virsh attach-device" [
    domain: string@virsh-domains  # Domain name, ID or UUID
    file: path                    # XML file describing the device
    ...virsh-flags-1
]

# Detach a device from a domain using an XML file.
@at-most-one [--current --live]
@at-most-one [--current --config]
@at-most-one [--current --persistent]
export extern "virsh detach-device" [
    domain: string@virsh-domains  # Domain name, ID or UUID
    file: path                    # XML file describing the device
    ...virsh-flags-1
]

# Update a domain's device from an XML file.
@at-most-one [--current --live]
@at-most-one [--current --config]
@at-most-one [--current --persistent]
export extern "virsh update-device" [
    domain: string@virsh-domains  # Domain name, ID or UUID
    file: path                    # XML file describing the device
    ...virsh-flags-1
    --force                       # Force the device change
]

# Attach a disk to a domain.
@at-most-one [--current --live]
@at-most-one [--current --config]
@at-most-one [--current --persistent]
export extern "virsh attach-disk" [
    domain: string@virsh-domains                          # Domain name, ID or UUID
    source: path                                          # Source of the disk device
    target: string                                   # Target of the disk device (e.g. vdb)
    --targetbus: string@[virtio ide scsi sata usb sd fdc xen]  # Target bus of the disk device
    --driver: string                                 # Driver of the disk device
    --subdriver: string@[raw qcow2 qed vmdk vdi vhd vpc]  # Subdriver of the disk device
    --iothread: string                               # IOThread to be used by the device
    --cache: string@[default none writethrough writeback directsync unsafe]  # Cache mode
    --io: string@[threads native io_uring]                # IO policy
    --type: string@[disk cdrom floppy lun]                # Target device type
    --sourcetype: string@[file block network]             # Type of the source
    --mode: string@[readonly shareable]                   # Mode of device reading and writing
    --serial: string                                 # Serial of the disk device
    --wwn: string                                    # WWN of the disk device
    --alias: string                                  # Custom alias name of the disk device
    --rawio                                               # Needs rawio capability
    --address: string                                # Address of the disk device
    --multifunction                                       # Use multifunction PCI under the specified address
    --print-xml                                           # Print the XML document rather than attaching the disk
    --source-protocol: string                        # Protocol used by the disk device source
    --source-host-name: string                       # Host name of the disk device source
    --source-host-transport: string                  # Host transport of the disk device source
    --source-host-socket: path                            # Host socket of the disk device source
    ...virsh-flags-1
]

# Detach a disk from a domain.
@at-most-one [--current --live]
@at-most-one [--current --config]
@at-most-one [--current --persistent]
export extern "virsh detach-disk" [
    domain: string@virsh-domains  # Domain name, ID or UUID
    target: string           # Target of the disk device (e.g. vdb)
    --print-xml                   # Print the XML that would be used instead of detaching
    ...virsh-flags-1
]

# Attach a network interface to a domain.
@at-most-one [--current --live]
@at-most-one [--current --config]
@at-most-one [--current --persistent]
export extern "virsh attach-interface" [
    domain: string@virsh-domains           # Domain name, ID or UUID
    type: string@[network bridge direct user ethernet hostdev vhostuser]  # Network interface type
    source: string                    # Source of the network interface (network or bridge name)
    --target: string                  # Target network name
    --mac: string                     # MAC address
    --script: path                         # Script used to bridge the network interface
    --model: string@[virtio e1000 e1000e rtl8139 ne2k_pci pcnet]  # Model type
    --alias: string                   # Custom alias name of the interface device
    --inbound: string                 # Control the domain's incoming traffic (average,peak,burst,floor)
    --outbound: string                # Control the domain's outgoing traffic (average,peak,burst)
    --managed                              # Libvirt manages the hostdev
    --print-xml                            # Print the XML document rather than attaching the interface
    --source-mode: string@[server client]  # Mode attribute of the vhostuser source
    ...virsh-flags-1
]

# Detach a network interface from a domain.
@at-most-one [--current --live]
@at-most-one [--current --config]
@at-most-one [--current --persistent]
export extern "virsh detach-interface" [
    domain: string@virsh-domains  # Domain name, ID or UUID
    type: string@[network bridge direct user ethernet hostdev vhostuser]  # Network interface type
    --mac: string            # MAC address of the interface to detach
    ...virsh-flags-1
]

# List a domain's block devices.
@example "List the target name and source path of the block devices" "virsh domblklist <vm_name>"
@example "List the disk type and device value as well as the target name and source path" "virsh domblklist <vm_name> --details"
@example "Display help" "virsh domblklist --help"
export extern "virsh domblklist" [
    domain: string@virsh-domains  # Domain name, ID or UUID
    --inactive                    # Get the inactive rather than the running configuration
    --details                     # Additionally display the type and device value
]

# List a domain's network interfaces.
export extern "virsh domiflist" [
    domain: string@virsh-domains  # Domain name, ID or UUID
    --inactive                    # Get the inactive rather than the running configuration
]

# Show the addresses of a domain's network interfaces.
export extern "virsh domifaddr" [
    domain: string@virsh-domains        # Domain name, ID or UUID
    --interface: string            # Network interface name
    --full                              # Always display the names and MACs of interfaces
    --source: string@[lease agent arp]  # Address source
]

# Print a domain's VNC display.
export extern "virsh vncdisplay" [
    domain: string@virsh-domains  # Domain name, ID or UUID
]

# Print the statistics of domains, or of every domain.
export extern "virsh domstats" [
    --state                        # Report the state
    --cpu-total                    # Report the total CPU time
    --balloon                      # Report the memory balloon
    --vcpu                         # Report each virtual CPU
    --interface                    # Report each network interface
    --block                        # Report each block device
    --perf                         # Report perf events
    --iothread                     # Report IOThreads
    --memory                       # Report memory bandwidth
    --dirtyrate                    # Report the memory dirty rate
    --vm                           # Report the hypervisor's own statistics
    --list-active                  # Only active domains
    --list-inactive                # Only inactive domains
    --list-persistent              # Only persistent domains
    --list-transient               # Only transient domains
    --list-running                 # Only running domains
    --list-paused                  # Only paused domains
    --list-shutoff                 # Only shut off domains
    --list-other                   # Only domains in another state
    --raw                          # Print the values as they are
    --enforce                      # Fail on statistics the hypervisor lacks
    --backing                      # Include the backing chains of block devices
    --nowait                       # Don't wait for a running job to report
    ...domains: string@virsh-domains  # Domain name, ID or UUID (default: every domain)
]

# List the filesystems mounted in a running domain, through its guest agent.
export extern "virsh domfsinfo" [
    domain: string@virsh-domains  # Domain name, ID or UUID
]

# Discard the unused blocks of a running domain's filesystems, through its guest agent.
export extern "virsh domfstrim" [
    domain: string@virsh-domains  # Domain name, ID or UUID
    --minimum: int                # Smallest free range to discard, in bytes
    --mountpoint: string          # Trim only this mount point
]

# Show the progress of a domain's job.
export extern "virsh domjobinfo" [
    domain: string@virsh-domains  # Domain name, ID or UUID
    --completed                   # Show the job that completed last
    --keep-completed              # Keep the completed job's statistics
    --anystats                    # Show the running job, or the one that completed last
    --rawstats                    # Show the statistics as they are
]

# Abort a domain's running job.
export extern "virsh domjobabort" [
    domain: string@virsh-domains  # Domain name, ID or UUID
    --postcopy                    # Switch a running migration to post-copy instead
]

# Run a command of a domain's QEMU guest agent.
export extern "virsh qemu-agent-command" [
    domain: string@virsh-domains  # Domain name, ID or UUID
    (
        --timeout: int            # Seconds to wait for the agent
        | --async                 # Don't wait for the agent
        | --block                 # Wait for the agent without a timeout
    )?
    --pretty                      # Pretty-print the JSON reply
    ...command: string            # The agent command, as JSON
]


# List the virtual networks.
export extern "virsh net-list" [
    (
        --inactive        # List inactive networks
        | --all           # List inactive and active networks
    )?
    (
        --persistent      # List persistent networks
        | --transient     # List transient networks
    )?
    (
        --autostart       # List networks with autostart enabled
        | --no-autostart  # List networks with autostart disabled
    )?
    (
        --uuid            # List UUIDs only
        | --name          # List network names only
        | --table         # List as a table
    )?
    --title               # Show the network title
]

# Start a defined network.
export extern "virsh net-start" [
    network: string@virsh-networks  # Network name or UUID
]

# Stop a network.
export extern "virsh net-destroy" [
    network: string@virsh-networks  # Network name or UUID
]

# Define a network from an XML file.
export extern "virsh net-define" [
    file: path  # File containing an XML network description
    --validate  # Validate the XML against the schema
]

# Remove a network's definition.
export extern "virsh net-undefine" [
    network: string@virsh-networks  # Network name or UUID
]

# Print a network's XML definition.
export extern "virsh net-dumpxml" [
    network: string@virsh-networks  # Network name or UUID
    --inactive                      # Show the inactive defined XML
    --xpath: string            # Print only nodes matching this XPath expression
    --wrap                          # Wrap XPath results in a common root element
]

# Start a network when the host boots, or stop doing so.
export extern "virsh net-autostart" [
    network: string@virsh-networks  # Network name or UUID
    --disable                       # Disable autostarting
]

# Show information about a network.
export extern "virsh net-info" [
    network: string@virsh-networks  # Network name or UUID
]

# Edit a network's XML definition.
export extern "virsh net-edit" [
    network: string@virsh-networks  # Network name or UUID
]

# List a network's DHCP leases.
export extern "virsh net-dhcp-leases" [
    network: string@virsh-networks  # Network name or UUID
    --mac: string              # Only show leases for this MAC address
]


# List the storage pools.
@example "List information for active and inactive or just inactive storage pools" "virsh pool-list --<all_inactive>"
@example "List extended information about persistence, capacity, allocation, and available space for active storage pools" "virsh pool-list --details"
@example "List information for active storage pools with either autostart enabled or disabled" "virsh pool-list --<autostart_no-autostart>"
@example "List information for active storage pools that are either persistent or transient" "virsh pool-list --<persistent_transient>"
@example "List the name and UUID of active storage pools" "virsh pool-list --name --uuid"
export extern "virsh pool-list" [
    (
        --inactive        # List inactive pools
        | --all           # List inactive and active pools
    )?
    (
        --transient       # List transient pools
        | --persistent    # List persistent pools
    )?
    (
        --autostart       # List pools with autostart enabled
        | --no-autostart  # List pools with autostart disabled
    )?
    --type: string   # Only list pools of these comma separated types
    (
        --details         # Display extended details
        | --uuid          # List UUIDs only
        | --name          # List pool names only
    )?
]

# Start a defined pool.
@example "Start the storage pool specified by name or UUID (determine using `virsh pool-list`) and create the underlying storage system if it doesn't exist" "virsh pool-start --pool <name_uuid> --build"
export extern "virsh pool-start" [
    pool: string@virsh-pools  # Pool name or UUID
    --build                   # Build the pool before starting
    (
        --overwrite           # Overwrite any existing data when building
        | --no-overwrite      # Do not overwrite existing data when building
    )?
]

# Stop a pool.
@example "Stop a storage pool specified by name or UUID (determine using `virsh pool-list`)" "virsh pool-destroy --pool <name_uuid>"
export extern "virsh pool-destroy" [
    pool: string@virsh-pools  # Pool name or UUID
]

# Define a pool from an XML file.
export extern "virsh pool-define" [
    file: path  # File containing an XML pool description
    --validate  # Validate the XML against the schema
]

# Remove a pool's definition.
@example "Delete the configuration for the storage pool specified name or UUID (determine using `virsh pool-list`)" "virsh pool-undefine --pool <name_uuid>"
export extern "virsh pool-undefine" [
    pool: string@virsh-pools  # Pool name or UUID
]

# Refresh a pool's list of volumes.
export extern "virsh pool-refresh" [
    pool: string@virsh-pools  # Pool name or UUID
]

# Show information about a pool.
@example "List the name, UUID, state, persistence type, autostart status, capacity, space allocated, and space available for the storage pool specified by name or UUID (determine using `virsh pool-list`)" "virsh pool-info --pool <name_uuid>"
export extern "virsh pool-info" [
    pool: string@virsh-pools  # Pool name or UUID
    --bytes                   # Show pool information in bytes
]

# Print a pool's XML definition.
export extern "virsh pool-dumpxml" [
    pool: string@virsh-pools  # Pool name or UUID
    --inactive                # Show the inactive defined XML
    --xpath: string      # Print only nodes matching this XPath expression
    --wrap                    # Wrap XPath results in a common root element
]

# Start a pool when the host boots, or stop doing so.
@example "Enable autostart for the storage pool specified by name or UUID (determine using `virsh pool-list`)" "virsh pool-autostart --pool <name_uuid>"
@example "Disable autostart for the storage pool specified by name or UUID" "virsh pool-autostart --pool <name_uuid> --disable"
export extern "virsh pool-autostart" [
    pool: string@virsh-pools  # Pool name or UUID
    --disable                 # Disable autostarting
]

# Build a pool's underlying storage.
@example "Build the storage pool specified by name or UUID (determine using `virsh pool-list`)" "virsh pool-build --pool <name_uuid>"
export extern "virsh pool-build" [
    pool: string@virsh-pools  # Pool name or UUID
    (
        --overwrite           # Overwrite any existing data
        | --no-overwrite      # Do not overwrite existing data
    )?
]

# Delete a pool's underlying storage.
@example "Delete the underlying storage system for the storage pool specified by name or UUID (determine using `virsh pool-list`)" "virsh pool-delete --pool <name_uuid>"
export extern "virsh pool-delete" [
    pool: string@virsh-pools  # Pool name or UUID
]


# List the volumes of a pool.
export extern "virsh vol-list" [
    pool: string@virsh-pools  # Pool name or UUID
    --details                 # Display extended details
]

# Create a volume from a set of arguments.
export extern "virsh vol-create-as" [
    pool: string@virsh-pools                           # Pool name
    name: string                                  # Name of the volume
    capacity: string                              # Size of the volume, as scaled integer (default bytes)
    --allocation: string                          # Initial allocation size, as scaled integer
    --format: string@[raw bochs qcow qcow2 qed vmdk]   # File format type
    --backing-vol: string@virsh-volumes                # Backing volume for a copy-on-write image
    --backing-vol-format: string@[raw qcow2 qed vmdk]  # Format of the backing volume
    --prealloc-metadata                                # Preallocate metadata (qcow2 only)
    --print-xml                                        # Print the XML document rather than creating the volume
    --validate                                         # Validate the XML against the schema
]

# Delete a volume.
export extern "virsh vol-delete" [
    vol: string@virsh-volumes   # Volume name, key or path
    --pool: string@virsh-pools  # Pool name or UUID
    --delete-snapshots          # Delete snapshots associated with the volume
]

# Show information about a volume.
export extern "virsh vol-info" [
    vol: string@virsh-volumes   # Volume name, key or path
    --pool: string@virsh-pools  # Pool name or UUID
    --bytes                     # Show volume information in bytes
    --physical                  # Return the physical size of the volume in allocation
]

# Print a volume's XML definition.
export extern "virsh vol-dumpxml" [
    vol: string@virsh-volumes   # Volume name, key or path
    --pool: string@virsh-pools  # Pool name or UUID
    --xpath: string        # Print only nodes matching this XPath expression
    --wrap                      # Wrap XPath results in a common root element
]

# Resize a volume.
export extern "virsh vol-resize" [
    vol: string@virsh-volumes   # Volume name, key or path
    capacity: string       # New capacity, as scaled integer (default bytes)
    --pool: string@virsh-pools  # Pool name or UUID
    --allocate                  # Allocate the new capacity
    --delta                     # Use the capacity as a delta to the current size
    --shrink                    # Allow the resize to shrink the volume
]

# Clone a volume.
export extern "virsh vol-clone" [
    vol: string@virsh-volumes   # Original volume name, key or path
    newname: string        # Name of the clone
    --pool: string@virsh-pools  # Pool name or UUID
    --prealloc-metadata         # Preallocate metadata (qcow2 only)
    --reflink                   # Use btrfs COW lightweight copy
    --print-xml                 # Print the XML document rather than cloning the volume
]

# Upload a file into a volume.
export extern "virsh vol-upload" [
    vol: string@virsh-volumes   # Volume name, key or path
    file: path                  # Local file to upload
    --pool: string@virsh-pools  # Pool name or UUID
    --offset: string       # Volume offset to upload to
    --length: string       # Amount of data to upload
    --sparse                    # Preserve sparseness of the volume
]

# Download a volume's contents to a file.
export extern "virsh vol-download" [
    vol: string@virsh-volumes   # Volume name, key or path
    file: path                  # Local file to download into
    --pool: string@virsh-pools  # Pool name or UUID
    --offset: string       # Volume offset to download from
    --length: string       # Amount of data to download
    --sparse                    # Preserve sparseness of the volume
]

# Print a volume's path.
export extern "virsh vol-path" [
    vol: string@virsh-volumes   # Volume name or key
    --pool: string@virsh-pools  # Pool name or UUID
]


# Create a snapshot from an XML file.
export extern "virsh snapshot-create" [
    domain: string@virsh-domains  # Domain name, ID or UUID
    xmlfile?: path                # Domain snapshot XML
    --redefine                    # Redefine metadata for an existing snapshot
    --current                     # With --redefine, set the current snapshot
    --no-metadata                 # Take the snapshot but create no metadata
    --halt                        # Halt the domain after the snapshot is created
    --disk-only                   # Capture disk state but not VM state
    --reuse-external              # Reuse any existing external files
    --quiesce                     # Quiesce the guest's file systems
    --atomic                      # Require atomic operation
    --live                        # Take a live snapshot
    --validate                    # Validate the XML against the schema
]

# Create a snapshot from a set of arguments.
export extern "virsh snapshot-create-as" [
    domain: string@virsh-domains  # Domain name, ID or UUID
    --name: string           # Name of the snapshot
    --description: string    # Description of the snapshot
    --print-xml                   # Print XML rather than creating the snapshot
    --no-metadata                 # Take the snapshot but create no metadata
    --halt                        # Halt the domain after the snapshot is created
    --disk-only                   # Capture disk state but not VM state
    --reuse-external              # Reuse any existing external files
    --quiesce                     # Quiesce the guest's file systems
    --atomic                      # Require atomic operation
    --live                        # Take a live snapshot
    --memspec: string        # Memory attributes: [file=]name[,snapshot=type]
    --diskspec: string       # Disk attributes: disk[,snapshot=type][,driver=type][,file=name]
]

# List a domain's snapshots.
@example "Display help" "virsh snapshot-list --help"
export extern "virsh snapshot-list" [
    domain: string@virsh-domains        # Domain name, ID or UUID
    (
        --parent                        # Add a column showing the parent snapshot
        | --roots                       # List only snapshots without parents
        | --tree                        # List snapshots in a tree
    )?
    (
        --leaves                        # List only snapshots without children
        | --no-leaves                   # List only snapshots that are not leaves
    )?
    (
        --metadata                      # List only snapshots that have metadata
        | --no-metadata                 # List only snapshots without metadata
    )?
    --inactive                          # Filter by snapshots taken while inactive
    --active                            # Filter by snapshots taken while active
    --disk-only                         # Filter by disk-only snapshots
    --internal                          # Filter by internal snapshots
    --external                          # Filter by external snapshots
    (
        --from: string@virsh-snapshots  # Limit the list to children of this snapshot
        | --current                     # Limit the list to children of the current snapshot
    )?
    --descendants                       # With --from, list all descendants
    --name                              # List snapshot names only
    --topological                       # Sort the list topologically
]

# Revert a domain to a snapshot.
export extern "virsh snapshot-revert" [
    domain: string@virsh-domains           # Domain name, ID or UUID
    snapshotname?: string@virsh-snapshots  # Snapshot name
    --current                              # Revert to the current snapshot
    (
        --running                          # After reverting, change state to running
        | --paused                         # After reverting, change state to paused
    )?
    --force                                # Try harder on risky reverts
    --reset-nvram                          # Re-initialize NVRAM from its pristine template
]

# Delete a snapshot.
@example "Display help" "virsh snapshot-delete --help"
export extern "virsh snapshot-delete" [
    domain: string@virsh-domains           # Domain name, ID or UUID
    snapshotname?: string@virsh-snapshots  # Snapshot name
    --current                              # Delete the current snapshot
    (
        --children                         # Delete the snapshot and all its children
        | --children-only                  # Delete only the children
    )?
    --metadata                             # Delete only libvirt metadata, leaving the snapshot contents behind
]

# Show information about a snapshot.
export extern "virsh snapshot-info" [
    domain: string@virsh-domains           # Domain name, ID or UUID
    snapshotname?: string@virsh-snapshots  # Snapshot name
    --current                              # Show information about the current snapshot
]

# Print a snapshot's XML definition.
@example "Display help" "virsh snapshot-dumpxml --help"
export extern "virsh snapshot-dumpxml" [
    domain: string@virsh-domains          # Domain name, ID or UUID
    snapshotname: string@virsh-snapshots  # Snapshot name
    --security-info                       # Include security sensitive information
    --xpath: string                  # Print only nodes matching this XPath expression
    --wrap                                # Wrap XPath results in a common root element
]

# Print or set a domain's current snapshot.
export extern "virsh snapshot-current" [
    domain: string@virsh-domains           # Domain name, ID or UUID
    snapshotname?: string@virsh-snapshots  # Make this snapshot current
    --name                                 # List the name only
    --security-info                        # Include security sensitive information
]


# List the host's network interfaces.
export extern "virsh iface-list" [
    (
        --inactive  # List inactive interfaces
        | --all     # List inactive and active interfaces
    )?
]

# Start a host interface.
export extern "virsh iface-start" [
    interface: string@virsh-interfaces  # Interface name or MAC address
]

# Stop a host interface.
export extern "virsh iface-destroy" [
    interface: string@virsh-interfaces  # Interface name or MAC address
]

# Define a host interface from an XML file.
export extern "virsh iface-define" [
    file: path  # File containing an XML interface description
    --validate  # Validate the XML against the schema
]

# Remove a host interface's definition.
export extern "virsh iface-undefine" [
    interface: string@virsh-interfaces  # Interface name or MAC address
]

# Print a host interface's XML definition.
export extern "virsh iface-dumpxml" [
    interface: string@virsh-interfaces  # Interface name or MAC address
    --inactive                          # Show the inactive defined XML
    --xpath: string                # Print only nodes matching this XPath expression
    --wrap                              # Wrap XPath results in a common root element
]


# List the secrets.
export extern "virsh secret-list" [
    (
        --ephemeral               # Only ephemeral secrets
        | --no-ephemeral          # Only persistent secrets
    )?
    (
        --private                 # Only private secrets
        | --no-private            # Only secrets that can be read
    )?
]

# Define or change a secret from an XML file.
export extern "virsh secret-define" [
    file: path                    # The secret's XML description
    --validate                    # Validate the XML against the schema
]

# Print a secret's XML description.
export extern "virsh secret-dumpxml" [
    secret: string@virsh-secrets  # Secret UUID
]

# Set the value of a secret.
export extern "virsh secret-set-value" [
    secret: string@virsh-secrets  # Secret UUID
    (
        --file: path              # Read the value from this file
        | --interactive           # Ask for the value
    )?
    --plain                       # The file holds the value itself, not base64
    base64?: string               # The value, in base64
]

# Print the value of a secret, in base64.
export extern "virsh secret-get-value" [
    secret: string@virsh-secrets  # Secret UUID
    --plain                       # Print the value itself, not base64
]

# Delete a secret.
export extern "virsh secret-undefine" [
    secret: string@virsh-secrets  # Secret UUID
]

# List the network filters.
export extern "virsh nwfilter-list" []

# Define or change a network filter from an XML file.
export extern "virsh nwfilter-define" [
    file: path                    # The filter's XML description
    --validate                    # Validate the XML against the schema
]

# Delete a network filter.
export extern "virsh nwfilter-undefine" [
    nwfilter: string@virsh-nwfilters  # Network filter name or UUID
]

# Print a network filter's XML description.
export extern "virsh nwfilter-dumpxml" [
    nwfilter: string@virsh-nwfilters  # Network filter name or UUID
]


# Show information about the host.
export extern "virsh nodeinfo" []

# List the host's devices.
export extern "virsh nodedev-list" [
    --tree                        # Show the devices as a tree
    --cap: list<string@[system pci usb_device usb net scsi_host scsi_target scsi storage fc_host vports scsi_generic drm mdev mdev_types ccw css ap_card ap_queue ap_matrix vdpa vpd]>  # Only devices with these capabilities
    (
        --inactive                # Only inactive mediated devices
        | --all                   # Active and inactive devices
    )?
]

# Print a host device's XML description.
export extern "virsh nodedev-dumpxml" [
    device: string@virsh-nodedevs  # Device name
]

# Print the host's SMBIOS system information.
export extern "virsh sysinfo" []

# Show the free memory of the host's NUMA cells.
export extern "virsh freecell" [
    (
        --cellno: int             # Only this NUMA cell
        | --all                   # Every NUMA cell, and the total
    )?
]

# List the CPU models the hypervisor knows for an architecture.
export extern "virsh cpu-models" [
    arch: string@[x86_64 aarch64 ppc64le s390x riscv64 i686]  # CPU architecture
]

# Print the hypervisor's capabilities.
export extern "virsh capabilities" [
    --xpath: string  # Print only nodes matching this XPath expression
    --wrap                # Wrap XPath results in a common root element
]

# Print the hypervisor's hostname.
export extern "virsh hostname" []

# Print the connection URI.
export extern "virsh uri" []

# Print the versions of virsh, libvirt and the hypervisor.
export extern "virsh version" [
    --daemon  # Report the daemon version too
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
