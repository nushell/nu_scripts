# Completions for HashiCorp Vagrant CLI (reproducible development environments, boxes, snapshots, and plugins)

const VAGRANT_BUILTIN_PROVIDERS = [
    virtualbox
    vmware_desktop
    vmware_workstation
    vmware_fusion
    libvirt
    docker
    hyperv
    parallels
    qemu
]

const VAGRANT_BUILTIN_PROVISIONERS = [
    shell
    file
    ansible
    ansible_local
    docker
    podman
    puppet
    puppet_server
    chef_solo
    chef_zero
    salt
]

# Discover VM machine names from Vagrantfile config.vm.define declarations and .vagrant/machines
@refresh --watch [Vagrantfile .vagrant/machines]
def vagrant-machines []: nothing -> table<machine: string, description: string> {
    let from_vf = (if ("Vagrantfile" | path exists) {
        try {
            open --raw "Vagrantfile"
            | lines
            | parse --regex '\.vm\.define\s+(?:["''](?<qname>[A-Za-z0-9._-]+)["'']|:(?<sname>[A-Za-z0-9._-]+))'
            | each {|r|
                let m = (if ($r.qname | is-not-empty) { $r.qname } else { $r.sname })
                {machine: $m, description: "Defined VM (Vagrantfile)"}
            }
        } catch { [] }
    } else { [] })

    let from_state = (if (".vagrant/machines" | path exists) {
        try {
            %ls .vagrant/machines
            | where type == dir
            | each {|d| {machine: ($d.name | path basename), description: "Provisioned VM (.vagrant/machines)"} }
        } catch { [] }
    } else { [] })

    let combined = ($from_vf | append $from_state | uniq-by machine)
    if ($combined | is-empty) and ("Vagrantfile" | path exists) {
        [{machine: "default", description: "Default single-VM environment (Vagrantfile)"}]
    } else {
        $combined
    }
}

# Discover Vagrant providers from Vagrantfile, .vagrant/machines, and standard providers
@refresh --watch [Vagrantfile .vagrant/machines]
def vagrant-providers []: nothing -> table<prov_name: string, description: string> {
    let from_vf = (if ("Vagrantfile" | path exists) {
        try {
            open --raw "Vagrantfile"
            | lines
            | parse --regex '\.vm\.provider\s+(?:["''](?<qname>[A-Za-z0-9._-]+)["'']|:(?<sname>[A-Za-z0-9._-]+))'
            | each {|r|
                let p = (if ($r.qname | is-not-empty) { $r.qname } else { $r.sname })
                {prov_name: $p, description: "Configured provider (Vagrantfile)"}
            }
        } catch { [] }
    } else { [] })

    let from_state = (try {
        glob .vagrant/machines/*/*
        | each {|p| {prov_name: ($p | path basename), description: "Active machine provider (.vagrant)"} }
    } catch { [] })

    let builtins = ($VAGRANT_BUILTIN_PROVIDERS | each {|p| {prov_name: $p, description: "Vagrant provider"} })
    $from_vf | append $from_state | append $builtins | uniq-by prov_name
}

# Discover provisioner names and types from Vagrantfile and built-in provisioners
@refresh --watch [Vagrantfile]
def vagrant-provisioners []: nothing -> table<provisioner: string, description: string> {
    let from_vf = (if ("Vagrantfile" | path exists) {
        try {
            open --raw "Vagrantfile"
            | lines
            | parse --regex '\.vm\.provision\s+(?:["''](?<qname>[A-Za-z0-9._-]+)["'']|:(?<sname>[A-Za-z0-9._-]+))'
            | each {|r|
                let p = (if ($r.qname | is-not-empty) { $r.qname } else { $r.sname })
                {provisioner: $p, description: "Configured provisioner (Vagrantfile)"}
            }
        } catch { [] }
    } else { [] })

    let builtins = ($VAGRANT_BUILTIN_PROVISIONERS | each {|p| {provisioner: $p, description: "Built-in provisioner type"} })
    $from_vf | append $builtins | uniq-by provisioner
}

# Discover installed Vagrant boxes from ~/.vagrant.d/boxes and Vagrantfile config.vm.box
@refresh 30sec --watch [Vagrantfile]
def vagrant-boxes []: nothing -> table<box_name: string, description: string> {
    let from_vf = (if ("Vagrantfile" | path exists) {
        try {
            open --raw "Vagrantfile"
            | lines
            | parse --regex '\.vm\.box\s*=\s*["''](?<bname>[^"'']+)["'']'
            | each {|r| {box_name: $r.bname, description: "Referenced box (Vagrantfile)"} }
        } catch { [] }
    } else { [] })

    let boxes_dir = (($env.VAGRANT_HOME? | default "~/.vagrant.d") | path expand | path join "boxes")
    let from_home = (if ($boxes_dir | path exists) {
        try {
            %ls $boxes_dir
            | where type == dir
            | each {|d|
                let decoded = (($d.name | path basename) | str replace --all "-VAGRANTSLASH-" "/")
                {box_name: $decoded, description: "Installed local Vagrant box"}
            }
        } catch { [] }
    } else { [] })

    $from_vf | append $from_home | uniq-by box_name
}

type vagrant-machine = string@vagrant-machines.machine | string
type vagrant-provider = string@vagrant-providers.prov_name | string
type vagrant-box = string@vagrant-boxes.box_name | string
type vagrant-provision-list = list<string@vagrant-provisioners.provisioner | string>

# Shared provisioning control flags
type vagrant-provision-flags = (
    --[no-]provision                                # Enable or skip running provisioners
    --provision-with: vagrant-provision-list        # Run only the given comma-separated provisioners
)

# Manage reproducible virtualized and containerized development environments
@global
@example "Display version" "vagrant --version"
export extern vagrant [
    --[no-]color                                    # Enable or disable ANSI colored output
    --machine-readable                              # Emit comma-delimited machine-readable output
    --version(-v)                                   # Print the current Vagrant version
    --debug                                         # Enable verbose debug log output
    --timestamp                                     # Include timestamps on every log line
    --debug-timestamp                               # Enable debug logs with timestamps
    --no-tty                                        # Disable interactive TTY prompts and progress bars
    --help(-h)                                      # Print Vagrant command help
]

# Initialize a new Vagrant environment by creating a Vagrantfile
@example "Create a `Vagrantfile` without instructional comments" "vagrant init -m"
@example "Specify the box name and URL" "vagrant init <box_name> <box_url>"
@example "Create a `Vagrantfile` with a specific box version" "vagrant init --box-version <version> <box_name>"
@example "Send the `Vagrantfile` to `stdout`" "vagrant init -o -"
@example "Overwrite an existing `Vagrantfile`" "vagrant init -f"
@example "Provide a custom ERB template for generating the `Vagrantfile`" "vagrant init --template <path_to_file_erb>"
@example "Create a `Vagrantfile` with a box from the Vagrant Public Registry" "vagrant init <ubuntu_focal64>"
export extern "vagrant init" [
    --box-version: string                           # Constrain box version added to Vagrantfile
    --force(-f)                                     # Overwrite existing Vagrantfile if present
    --minimal(-m)                                   # Create minimal Vagrantfile without comments
    --output: path                                  # Output path for Vagrantfile (- for stdout)
    --template: path                                # Custom ERB template file for generating Vagrantfile
    name?: vagrant-box                              # Box name (e.g. hashicorp/bionic64)
    url?: string                                    # Optional direct box URL
]

# Start and provision Vagrant guest machines according to Vagrantfile
export extern "vagrant up" [
    ...vagrant-provision-flags
    --[no-]destroy-on-error                         # Destroy newly created machine if a fatal error happens
    --[no-]parallel                                 # Bring up multiple machines in parallel if supported
    --provider: vagrant-provider                    # Back the machine with a specific virtualization provider
    --[no-]install-provider                         # Automatically install the requested provider plugin if possible
    ...machines: vagrant-machine                    # Target guest machine names or IDs
]

# Gracefully shut down running Vagrant guest machines
@example "Halt a specific machine by its ID or name gracefully" "vagrant halt <id_or_name>"
@example "Forcefully halt the current running machine(s) (This can affect multiple running machines if they are part of the same Vagrant environment)" "vagrant halt -f"
@example "Forcefully halt a specific machine by its ID or name" "vagrant halt -f <id_or_name>"
export extern "vagrant halt" [
    --force(-f)                                     # Force immediate power-off without graceful guest shutdown
    ...machines: vagrant-machine                    # Target guest machine names or IDs
]

# Restart Vagrant machines and apply updated Vagrantfile configuration
@example "Target a machine by name or ID" "vagrant reload <name_id>"
@example "Force the provisioners to run" "vagrant reload --provision"
export extern "vagrant reload" [
    ...vagrant-provision-flags
    --force(-f)                                     # Force power-off before restarting guest machine
    ...machines: vagrant-machine                    # Target guest machine names or IDs
]

# Stop and delete all traces of the Vagrant guest machines
@example "Target a machine by name or ID" "vagrant destroy <name_id>"
@example "Do not ask for confirmation before destroying" "vagrant destroy -f"
@example "Shut down the machine gracefully" "vagrant destroy -g"
export extern "vagrant destroy" [
    --force(-f)                                     # Destroy without asking for interactive confirmation
    --[no-]parallel                                 # Destroy multiple machines concurrently
    --graceful(-g)                                  # Attempt graceful guest OS shutdown before deleting resources
    ...machines: vagrant-machine                    # Target guest machine names or IDs
]

# Suspend execution state of running guest machines instead of shutting down
@example "Target a machine by name or ID" "vagrant suspend <name_id>"
export extern "vagrant suspend" [
    --all-global(-a)                                # Suspend all running Vagrant machines across the entire system
    ...machines: vagrant-machine                    # Target guest machine names or IDs
]

# Resume previously suspended Vagrant guest machines
@example "Resume machine specified by name or id" "vagrant resume <name_id>"
@example "Resume and run all configured provisioners" "vagrant resume <name_id> --provision"
@example "Resume and specify which provisioners to re-run" "vagrant resume <name_id> --provision-with <provisioner>"
export extern "vagrant resume" [
    ...vagrant-provision-flags
    ...machines: vagrant-machine                    # Target guest machine names or IDs
]

# Show current state of guest machines managed by this Vagrantfile
@example "Target a machine by name or ID" "vagrant status <name_id>"
export extern "vagrant status" [
    ...machines: vagrant-machine                    # Target guest machine names or IDs
]

# Report status of all active Vagrant environments across the current user account
@example "Prune any stale entries from the output" "vagrant global-status --prune"
export extern "vagrant global-status" [
    --prune                                         # Prune invalid or deleted entries from global machine index
]

# Connect to a running Vagrant guest machine via SSH
@example "Target a running machine by name or ID" "vagrant ssh <name_id>"
@example "Execute an SSH command and exit" "vagrant ssh -c <ssh_command>"
@example "SSH without authentication, leaving authentication up to the user" "vagrant ssh -p"
export extern "vagrant ssh" [
    --command(-c): string@(script sh)               # Execute a single shell command over SSH and exit
    --plain(-p)                                     # Connect without Vagrant authentication defaults (let SSH prompt)
    --extra-ssh-args(-e): string                    # Additional raw arguments passed directly to ssh
    machine?: vagrant-machine                       # Target guest machine name or ID
    --                                              # Separator before raw ssh flags
    ...extra_ssh_args: string                       # Raw arguments forwarded directly to the ssh binary
]

# Output OpenSSH configuration stanza for connecting to guest machines directly
@example "Target a machine by name or ID" "vagrant ssh-config <name_id>"
export extern "vagrant ssh-config" [
    --host: string                                  # Name the Host entry in generated OpenSSH config output
    ...machines: vagrant-machine                    # Target guest machine names or IDs
]

# Run configured provisioners against already-running Vagrant guest machines
export extern "vagrant provision" [
    --provision-with: vagrant-provision-list        # Run only specified provisioner names or types
    ...machines: vagrant-machine                    # Target guest machine names or IDs
]

# Display mapped host-to-guest forwarded network ports
@example "List mappings for a specific machine (if `Vagrantfile` is multi-machine)" "vagrant port <machine_name>"
@example "Display info for a specific guest port" "vagrant port --guest <port_number>"
@example "Display machine-readable output" "vagrant port --machine-readable"
export extern "vagrant port" [
    --guest: int                                    # Output only the host port mapped to the specified guest port
    machine?: vagrant-machine                       # Target guest machine name or ID
]

# Package a running or halted Vagrant environment into a reusable .box archive
export extern "vagrant package" [
    --base: string                                  # Name of a VirtualBox VM to package directly instead of Vagrantfile VM
    --output: path                                  # Output file path for the generated .box package
    --include: list<path>                           # Comma-separated list of additional files to bundle into box
    --info: path                                    # Path to custom info.json metadata file to include
    --vagrantfile: path                             # Include a Vagrantfile directly inside the packaged box
    machine?: vagrant-machine                       # Target guest machine name to package
]

# Validate syntax and schema of the current Vagrantfile
@example "Ensure that the Vagrantfile is correctly structured while ignoring provider-specific configuration options" "vagrant validate -p <docker_hypervlibvirt_parallels_qemu_virtualbox_vmware_desktop>"
export extern "vagrant validate" [
    --ignore-provider(-p)                           # Validate common configuration ignoring provider-specific blocks
]

# Print installed and latest available Vagrant version
export extern "vagrant version" [
]

# Authenticate with Vagrant Cloud / HCP Vagrant Registry (alias for cloud auth login)
export extern "vagrant login" [
    --check(-c)                                     # Check whether currently logged in
    --description(-d): string                       # Set description for generated Vagrant Cloud token
    --logout(-k)                                    # Remove stored Vagrant Cloud authentication token
    --token(-t): string                             # Set Vagrant Cloud authentication token directly
    --username(-u): string                          # Vagrant Cloud username or email address
]

# Share your Vagrant environment via ngrok / Vagrant Share
export extern "vagrant share" [
    --disable-http                                  # Disable publicly accessible HTTP endpoint
    --domain: string                                # Domain name to request for share endpoint
    --driver: string                                # Sharing driver plugin to use
    --full                                          # Share the entire machine network rather than HTTP/SSH ports
    --http: int                                     # Local HTTP port inside guest to forward
    --https: int                                    # Local HTTPS port inside guest to forward
    --name: string                                  # Specific share session name to request
    --ssh                                           # Allow remote SSH access to the shared Vagrant machine
    --ssh-no-password                               # Skip encrypting generated SSH key during share
    --ssh-port: int                                 # Guest port for SSH sharing
    --ssh-once                                      # Permit only a single remote SSH session before revoking
    machine?: vagrant-machine                       # Target guest machine name
]

# Launch a Remote Desktop Protocol (RDP) client connected to a guest machine
export extern "vagrant rdp" [
    machine?: vagrant-machine                       # Target guest machine name or ID
    --                                              # Separator before RDP client arguments
    ...extra_rdp_args: string                       # Additional arguments forwarded to the platform RDP client
]

# Open a remote PowerShell session or execute a command on a Windows guest
export extern "vagrant powershell" [
    --command(-c): string                           # Execute a single PowerShell command on the guest
    --elevated(-e)                                  # Execute command with elevated Administrator privileges
    machine?: vagrant-machine                       # Target Windows guest machine name
    --                                              # Separator before extra PowerShell arguments
    ...extra_args: string                           # Extra arguments passed to PowerShell
]

# Upload a file or directory from the host to a guest machine
@example "Upload file or directory from the host to the guest machine" "vagrant upload <path_to_source_file_or_directory> <path_to_destination_file_or_directory> <name_id>"
@example "Compress the file or directory before uploading to guest machine" "vagrant upload --compress <path_to_source_file_or_directory> <path_to_destination_file_or_directory> <name_id>"
@example "Specify which type of compression to use" "vagrant upload --compression-type <tgz_zip> <path_to_source_file_or_directory> <path_to_destination_file_or_directory> <name_id>"
@example "Create a temporary location on the guest machine and upload files to that location" "vagrant upload --temporary <path_to_source_file_or_directory> <path_to_destination_file_or_directory> <name_id>"
export extern "vagrant upload" [
    --temporary(-t)                                 # Upload into a temporary guest directory and print its path
    --compress(-c)                                  # Compress archive prior to upload and extract on guest
    --compression-type(-C): string@[tgz zip]        # Archive format when --compress is active
    source: path                                    # Host file or directory path to upload
    destination?: string                            # Destination path on the guest filesystem
    machine?: vagrant-machine                       # Target guest machine name
]

# Execute a remote WinRM command on a Windows guest machine
export extern "vagrant winrm" [
    --command(-c): string                           # Execute a single command via WinRM
    --elevated(-e)                                  # Run with elevated Administrator privileges
    --shell(-s): string@[powershell cmd]            # Remote Windows command shell to invoke
    machine?: vagrant-machine                       # Target Windows guest machine name
]

# Output WinRM connection parameters for a running Windows guest
export extern "vagrant winrm-config" [
    --host: string                                  # Override host label in configuration output
    ...machines: vagrant-machine                    # Target Windows guest machine names
]

# Manage local Vagrant boxes (installation, updates, pruning, and removal)
export extern "vagrant box" []

# Download and add a Vagrant box from Vagrant Cloud, URL, or local .box file
@example "Add a new box" "vagrant box add <hashicorp_bionic64>"
@example "Add a box from a custom URL" "vagrant box add <my-box> <https_example_com_my-box_box>"
@example "Add a box to a vagrant repo" "vagrant box add hashicorp/precise32"
export extern "vagrant box add" [
    --box-version: string                           # Constrain version of box to download
    --cacert: path                                  # CA certificate bundle to verify TLS peer
    --capath: directory                             # Directory of CA certificates for TLS verification
    --cert: path                                    # Client TLS certificate file for box download
    --clean(-c)                                     # Clean any temporary download files from prior runs
    --force(-f)                                     # Overwrite existing box if already present
    --insecure                                      # Skip verifying server TLS certificates
    --location-trusted                              # Forward HTTP auth credentials across redirects
    --provider: vagrant-provider                    # Download box backing a specific provider
    --checksum: string                              # Expected checksum digest for downloaded box file
    --checksum-type: string@[md5 sha1 sha256 sha384 sha512] # Hash algorithm for --checksum
    --name: string                                  # Logical name to assign when adding a direct .box file or URL
    address: vagrant-box | path                     # Box slug, metadata JSON URL, or local .box file
]

# List all boxes currently installed in the local Vagrant home directory
export extern "vagrant box list" [
    --box-info(-i)                                  # Display additional metadata for each installed box
]

# Check whether installed boxes have newer versions available upstream
export extern "vagrant box outdated" [
    --global                                        # Check every installed box rather than just current Vagrantfile's
    --insecure                                      # Do not validate TLS certificates
    --cacert: path                                  # CA bundle file
    --capath: directory                             # CA certificate directory
    --cert: path                                    # Client certificate path
    --force(-f)                                     # Refresh outdated status ignoring local check cache
]

# Delete older versions of installed boxes while keeping in-use versions
export extern "vagrant box prune" [
    --provider(-p): vagrant-provider                # Only prune boxes matching a specific provider
    --dry-run(-n)                                   # Print boxes that would be removed without deleting
    --name: vagrant-box                             # Only prune older versions of the named box
    --force(-f)                                     # Destroy older versions even if currently in use without prompting
    --keep-active-boxes(-k)                         # Always retain boxes referenced by known active machines
]

# Remove an installed box from local storage
@example "Remove an installed box" "vagrant box remove <hashicorp_bionic64>"
export extern "vagrant box remove" [
    --force(-f)                                     # Remove even when active guests use this box
    --provider: vagrant-provider                    # Specific provider implementation to remove
    --box-version: string                           # Specific box version to remove (or --all)
    --architecture: string                          # Specific CPU architecture to remove
    --all                                           # Remove all available versions of the box
    name: vagrant-box                               # Name of the installed box to delete
]

# Repackage an installed box back into a standalone .box archive file
export extern "vagrant box repackage" [
    name: vagrant-box                               # Installed box name to repackage
    provider: vagrant-provider                      # Provider backing the installed box
    version: string                                 # Installed version string of the box
    architecture?: string                           # Optional architecture of the installed box
]

# Update the box for the current Vagrant environment or a named box
@example "Update a specific box" "vagrant box update --box <bento_debian-12>"
export extern "vagrant box update" [
    --box: vagrant-box                              # Update a specific named box instead of current Vagrantfile's
    --provider: vagrant-provider                    # Update box only for a specific provider
    --insecure                                      # Do not validate TLS certificates
    --cacert: path                                  # CA bundle path
    --capath: directory                             # CA directory path
    --cert: path                                    # Client certificate path
    --force(-f)                                     # Force box update check
]

# Manage point-in-time VM snapshots for rapid rollback and testing
export extern "vagrant snapshot" []

# Push a quick temporary VM state snapshot onto the snapshot stack
export extern "vagrant snapshot push" [
    machine?: vagrant-machine                       # Target guest machine name
]

# Pop and restore the most recently pushed VM state snapshot from the stack
export extern "vagrant snapshot pop" [
    ...vagrant-provision-flags
    --no-delete                                     # Keep the snapshot after restoring it
    --no-start                                      # Do not boot the guest machine after restoring snapshot
    machine?: vagrant-machine                       # Target guest machine name
]

# Save a named point-in-time snapshot of a Vagrant guest machine
@example "Take a snapshot of the machine (running or stopped)" "vagrant snapshot save <snapshot_name>"
export extern "vagrant snapshot save" [
    --force(-f)                                     # Replace existing snapshot of the same name without prompting
    machine_or_name: vagrant-machine                # Target machine name (when two args given) or snapshot name
    name?: string                                   # Snapshot name when target machine was specified first
]

# Restore a previously saved named VM snapshot
@example "Restore a snapshot and start the machine" "vagrant snapshot restore <snapshot_name>"
@example "Restore a snapshot without starting the machine" "vagrant snapshot restore --no-start <snapshot_name>"
export extern "vagrant snapshot restore" [
    ...vagrant-provision-flags
    --no-start                                      # Restore snapshot state without booting the guest
    machine_or_name: vagrant-machine                # Target machine name (when two args given) or snapshot name
    name?: string                                   # Snapshot name when target machine was specified first
]

# List all snapshots taken for a Vagrant guest machine
export extern "vagrant snapshot list" [
    machine?: vagrant-machine                       # Target guest machine name
]

# Delete a named snapshot from a Vagrant guest machine
@example "Delete a snapshot" "vagrant snapshot delete <snapshot_name>"
export extern "vagrant snapshot delete" [
    machine_or_name: vagrant-machine                # Target machine name (when two args given) or snapshot name
    name?: string                                   # Snapshot name when target machine was specified first
]

# Manage third-party Vagrant RubyGem plugins
export extern "vagrant plugin" []

# Remove all user-installed plugins and local plugin state
export extern "vagrant plugin expunge" [
    --force                                         # Do not prompt for confirmation before expunging
    --local                                         # Also include project-local plugins for expunging
    --global-only                                   # Only expunge globally installed plugins
    --reinstall                                     # Automatically reinstall currently installed plugins afterward
]

# Install a Vagrant plugin from RubyGems or a local .gem file
@example "Install a plugin from remote repositories, usually RubyGems" "vagrant plugin install <vagrant_vbguest>"
@example "Install a plugin from a local file source" "vagrant plugin install <path_to_my_plugin_gem>"
export extern "vagrant plugin install" [
    --entry-point: string                           # Name of custom entry point file inside the plugin gem
    --plugin-clean-sources                          # Remove all configured gem sources other than --plugin-source
    --plugin-source*: string                        # RubyGems repository URL to fetch plugin from
    --plugin-version: string                        # Specific version constraint of plugin to install
    --local                                         # Install plugin for the local project only (.vagrant/plugins)
    --verbose                                       # Enable verbose gem installation logs
    ...names: string | path                         # Plugin gem names or local .gem files
]

# Install a proprietary license file for a commercial Vagrant plugin
export extern "vagrant plugin license" [
    name: string                                    # Installed plugin name (e.g. vagrant-vmware-desktop)
    license_file: path                              # Path to license.lic file
]

# List all installed Vagrant plugins and their versions
export extern "vagrant plugin list" [
    --local                                         # Include project-local plugins
]

# Attempt to repair broken installed plugins that prevent Vagrant from starting
export extern "vagrant plugin repair" [
    --local                                         # Repair project-local plugins
]

# Uninstall one or more Vagrant plugins
@example "Uninstall a specific plugin" "vagrant plugin uninstall <vagrant_vbguest>"
export extern "vagrant plugin uninstall" [
    --local                                         # Uninstall from project-local plugins
    ...names: string                                # Plugin names to remove
]

# Update installed Vagrant plugins to their newest compatible versions
@example "Update a plugin to the latest version" "vagrant plugin update <vagrant_vbguest>"
export extern "vagrant plugin update" [
    --local                                         # Update project-local plugins
    ...names: string                                # Optional specific plugin names to update
]

# Interact with Vagrant Cloud / HCP Vagrant Box Registry
export extern "vagrant cloud" []

# Manage Vagrant Cloud authentication tokens and login state
export extern "vagrant cloud auth" []

# Authenticate with Vagrant Cloud and store an access token
export extern "vagrant cloud auth login" [
    --check(-c)                                     # Check whether currently logged in
    --description(-d): string                       # Set description for generated token
    --token(-t): string                             # Authenticate directly with an existing token
    --username(-u): string                          # Vagrant Cloud username or email
]

# Log out and delete locally stored Vagrant Cloud access token
export extern "vagrant cloud auth logout" [
]

# Display the currently authenticated Vagrant Cloud user account
export extern "vagrant cloud auth whoami" [
    token?: string                                  # Optional explicit token to inspect
]

# Create, inspect, update, and delete boxes on Vagrant Cloud
export extern "vagrant cloud box" []

# Create a new box entry on Vagrant Cloud
export extern "vagrant cloud box create" [
    --description(-d): string                       # Full description of the box
    --short-description(-s): string                 # Short summary description
    --[no-]private(-p)                              # Make the box private or public
    box_tag: string                                 # Organization/box-name slug
]

# Delete a box entry permanently from Vagrant Cloud
export extern "vagrant cloud box delete" [
    --force(-f)                                     # Delete without interactive confirmation
    box_tag: string                                 # Organization/box-name slug
]

# Display detailed metadata for a box on Vagrant Cloud
export extern "vagrant cloud box show" [
    --versions: string                              # Filter displayed versions by constraint
    --auth                                          # Authenticate request with stored token
    box_tag: string                                 # Organization/box-name slug
]

# Update metadata of an existing box on Vagrant Cloud
export extern "vagrant cloud box update" [
    --description(-d): string                       # Updated full description
    --short-description(-s): string                 # Updated short summary
    --[no-]private(-p)                              # Set box visibility to private or public
    box_tag: string                                 # Organization/box-name slug
]

# Manage provider artifacts for a Vagrant Cloud box version
export extern "vagrant cloud provider" []

# Create a provider record under a Vagrant Cloud box version
export extern "vagrant cloud provider create" [
    --checksum(-c): string                          # Checksum value of external box artifact
    --checksum-type(-C): string@[md5 sha1 sha256 sha384 sha512] # Checksum algorithm
    --architecture: string                          # Target CPU architecture (e.g. amd64, arm64)
    --default-architecture                          # Mark this architecture as default for the provider
    box_tag: string                                 # Organization/box-name slug
    provider_name: vagrant-provider                 # Virtualization provider name
    version: string                                 # Box version string
    url?: string                                    # Optional external download URL
]

# Delete a provider record from a Vagrant Cloud box version
export extern "vagrant cloud provider delete" [
    --force(-f)                                     # Delete without interactive confirmation
    --architecture: string                          # Specific architecture to delete
    box_tag: string                                 # Organization/box-name slug
    provider_name: vagrant-provider                 # Virtualization provider name
    version: string                                 # Box version string
]

# Update a provider record under a Vagrant Cloud box version
export extern "vagrant cloud provider update" [
    --checksum(-c): string                          # Updated checksum value
    --checksum-type(-C): string@[md5 sha1 sha256 sha384 sha512] # Updated checksum algorithm
    --architecture: string                          # Architecture of provider record
    --default-architecture                          # Mark architecture as default
    box_tag: string                                 # Organization/box-name slug
    provider_name: vagrant-provider                 # Virtualization provider name
    version: string                                 # Box version string
    url?: string                                    # Updated external download URL
]

# Upload a local .box file to Vagrant Cloud for a provider version
export extern "vagrant cloud provider upload" [
    --direct(-D)                                    # Upload directly to backend storage bucket
    --architecture: string                          # Target CPU architecture
    box_tag: string                                 # Organization/box-name slug
    provider_name: vagrant-provider                 # Virtualization provider name
    version: string                                 # Box version string
    box_file: path                                  # Local .box archive file to upload
]

# Create, upload, and release a box version on Vagrant Cloud in one step
export extern "vagrant cloud publish" [
    --box-version: string                           # Box version description
    --url: string                                   # Remote URL instead of uploading local file
    --description(-d): string                       # Box catalog description
    --version-description: string                   # Release notes for this specific version
    --force(-f)                                     # Disregard confirmation prompts and overwrite existing assets
    --[no-]private(-p)                              # Set private or public box visibility
    --release(-r)                                   # Immediately mark published version as released
    --short-description(-s): string                 # Short catalog summary
    --checksum(-c): string                          # Artifact checksum digest
    --checksum-type(-C): string@[md5 sha1 sha256 sha384 sha512] # Checksum digest type
    --direct-upload                                 # Upload artifact directly to object storage
    --architecture: string                          # CPU architecture (e.g. amd64, arm64)
    --default-architecture                          # Mark as default architecture
    box_tag: string                                 # Organization/box-name slug
    version: string                                 # SemVer version number
    provider_name: vagrant-provider                 # Provider name
    box_file?: path                                 # Optional local .box archive file
]

# Search Vagrant Cloud for matching public or private boxes
export extern "vagrant cloud search" [
    --json(-j)                                      # Format search results as JSON
    --page: int                                     # Page number of results to display
    --short(-s)                                     # Output compact list of box names only
    --order(-o): string@[desc asc]                  # Sort direction
    --limit(-l): int                                # Maximum number of results to display
    --provider(-p): vagrant-provider                # Filter results by virtualization provider
    --architecture: string                          # Filter results by CPU architecture
    --sort-by: string@[downloads created updated]   # Attribute to sort results by
    --auth                                          # Search using stored authentication token
    query: string                                   # Search terms
]

# Create, release, revoke, and delete box versions on Vagrant Cloud
export extern "vagrant cloud version" []

# Create a new version entry for a box on Vagrant Cloud
export extern "vagrant cloud version create" [
    --description(-d): string                       # Markdown release notes for the version
    box_tag: string                                 # Organization/box-name slug
    version: string                                 # SemVer version string
]

# Delete a version entry from a Vagrant Cloud box
export extern "vagrant cloud version delete" [
    --force(-f)                                     # Delete without interactive confirmation
    box_tag: string                                 # Organization/box-name slug
    version: string                                 # SemVer version string
]

# Mark an unreleased Vagrant Cloud box version as publicly released
export extern "vagrant cloud version release" [
    --force(-f)                                     # Release without interactive confirmation
    box_tag: string                                 # Organization/box-name slug
    version: string                                 # SemVer version string
]

# Revoke a previously released Vagrant Cloud box version
export extern "vagrant cloud version revoke" [
    --force(-f)                                     # Revoke without interactive confirmation
    box_tag: string                                 # Organization/box-name slug
    version: string                                 # SemVer version string
]

# Update release description for an existing Vagrant Cloud box version
export extern "vagrant cloud version update" [
    --description(-d): string                       # Updated Markdown release notes
    box_tag: string                                 # Organization/box-name slug
    version: string                                 # SemVer version string
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
