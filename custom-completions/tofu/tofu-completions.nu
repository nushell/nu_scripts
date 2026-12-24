# Completions for OpenTofu CLI (open-source IaC provisioning, state encryption, testing, and workspaces)

const TOFU_LOCKFILE_MODES = {
    readonly: "Verify .terraform.lock.hcl without modifying it"
}

const TOFU_DEPRECATION_LEVELS = {
    all: "Show all deprecation warnings including child modules"
    local: "Show deprecation warnings only for the root module"
    none: "Suppress all deprecation warnings"
}

const TOFU_GRAPH_TYPES = {
    plan: "Execution plan dependency graph"
    plan-refresh-only: "Refresh-only plan dependency graph"
    plan-destroy: "Destroy plan dependency graph"
    apply: "Apply phase dependency graph"
}

const TOFU_OS = {
    darwin: "macOS operating system"
    freebsd: "FreeBSD operating system"
    linux: "Linux operating system"
    openbsd: "OpenBSD operating system"
    solaris: "Solaris operating system"
    windows: "Windows operating system"
}

const TOFU_ARCH = {
    386: "32-bit x86 architecture"
    amd64: "64-bit x86_64 architecture"
    arm: "32-bit ARM architecture"
    arm64: "64-bit ARM architecture"
}

# Parse .tofu, .tf, and terraform.tfstate for OpenTofu resource, data, module, check, and ephemeral addresses
def tofu-addresses []: nothing -> table<addr: string, entry_kind: string, description: string> {
    let tofu_files = (try { glob *.tofu } catch { [] })
    let tf_files = (try { glob *.tf } catch { [] })
    let files = ($tofu_files | append $tf_files)
    let hcl_rows = ($files | each {|f|
        let base = ($f | path basename)
        let raw = (try { open --raw $f } catch { "" })
        let lines = ($raw | lines)
        let typed = ($lines
            | parse --regex '^\s*(?<block>resource|data|ephemeral)\s+"(?<btype>[A-Za-z0-9_-]+)"\s+"(?<bname>[A-Za-z0-9_-]+)"'
            | each {|r|
                if $r.block == "resource" {
                    {addr: $"($r.btype).($r.bname)", entry_kind: "resource", description: $"Resource [($base)]"}
                } else {
                    {addr: $"($r.block).($r.btype).($r.bname)", entry_kind: $r.block, description: $"($r.block | str capitalize) block [($base)]"}
                }
            })
        let named = ($lines
            | parse --regex '^\s*(?<block>module|check)\s+"(?<bname>[A-Za-z0-9_-]+)"'
            | each {|r|
                {addr: $"($r.block).($r.bname)", entry_kind: $r.block, description: $"($r.block | str capitalize) block [($base)]"}
            })
        $typed | append $named
    } | flatten)

    let state_rows = (if ("terraform.tfstate" | path exists) {
        try {
            let st = (open --raw "terraform.tfstate" | from json)
            $st.resources? | default [] | each {|res|
                let prefix = (if ($res.module? | default "") != "" { $"($res.module)." } else { "" })
                let mode_prefix = (if ($res.mode? | default "managed") == "data" { "data." } else { "" })
                {
                    addr: $"($prefix)($mode_prefix)($res.type).($res.name)"
                    entry_kind: (if ($res.mode? | default "managed") == "data" { "data" } else { "resource" })
                    description: "Tracked in terraform.tfstate"
                }
            }
        } catch { [] }
    } else { [] })

    $hcl_rows | append $state_rows | uniq-by addr
}

# Parse input variable names from *.tofu, *.tf, *.tofuvars, and *.tfvars files
def tofu-variables []: nothing -> table<var_name: string, description: string> {
    let hcl_files = ((try { glob *.tofu } catch { [] }) | append (try { glob *.tf } catch { [] }))
    let from_hcl = ($hcl_files | each {|f|
        let base = ($f | path basename)
        try {
            open --raw $f
            | lines
            | parse --regex '^\s*variable\s+"(?<vname>[A-Za-z0-9_-]+)"'
            | each {|r| {var_name: $r.vname, description: $"Input variable [($base)]"} }
        } catch { [] }
    } | flatten)

    let var_files = ((try { glob *.tofuvars } catch { [] }) | append (try { glob *.tfvars } catch { [] }))
    let from_vars = ($var_files | each {|f|
        let base = ($f | path basename)
        try {
            open --raw $f
            | lines
            | parse --regex '^\s*(?<vname>[A-Za-z_][A-Za-z0-9_-]*)\s*='
            | each {|r| {var_name: $r.vname, description: $"Assigned in ($base)"} }
        } catch { [] }
    } | flatten)

    $from_hcl | append $from_vars | uniq-by var_name
}

# Parse declared output names from *.tofu and *.tf files
def tofu-outputs []: nothing -> table<out_name: string, description: string> {
    let files = ((try { glob *.tofu } catch { [] }) | append (try { glob *.tf } catch { [] }))
    $files | each {|f|
        let base = ($f | path basename)
        try {
            open --raw $f
            | lines
            | parse --regex '^\s*output\s+"(?<oname>[A-Za-z0-9_-]+)"'
            | each {|r| {out_name: $r.oname, description: $"Output value [($base)]"} }
        } catch { [] }
    } | flatten | uniq-by out_name
}

# Discover local OpenTofu workspaces from .terraform/environment and terraform.tfstate.d
@refresh --watch [.terraform/environment terraform.tfstate.d]
def tofu-workspaces []: nothing -> table<ws_name: string, description: string> {
    let base = [{ws_name: "default", description: "Default workspace"}]
    let active = (if (".terraform/environment" | path exists) {
        let cur = (try { open --raw ".terraform/environment" | str trim } catch { "" })
        if $cur != "" { [{ws_name: $cur, description: "Active workspace (.terraform/environment)"}] } else { [] }
    } else { [] })
    let dirs = (if ("terraform.tfstate.d" | path exists) {
        try {
            %ls terraform.tfstate.d
            | where type == dir
            | each {|d| {ws_name: ($d.name | path basename), description: "Local state workspace"} }
        } catch { [] }
    } else { [] })
    $active | append $dirs | append $base | uniq-by ws_name
}

# Discover provider addresses from .terraform.lock.hcl and *.tofu / *.tf required_providers
def tofu-providers []: nothing -> table<prov_addr: string, description: string> {
    let from_lock = (if (".terraform.lock.hcl" | path exists) {
        try {
            open --raw ".terraform.lock.hcl"
            | lines
            | parse --regex '^\s*provider\s+"(?<paddr>[^"]+)"'
            | each {|r| {prov_addr: $r.paddr, description: "Locked provider (.terraform.lock.hcl)"} }
        } catch { [] }
    } else { [] })

    let files = ((try { glob *.tofu } catch { [] }) | append (try { glob *.tf } catch { [] }))
    let from_hcl = ($files | each {|f|
        let base = ($f | path basename)
        try {
            open --raw $f
            | lines
            | parse --regex '^\s*source\s*=\s*"(?<paddr>[A-Za-z0-9._-]+/[A-Za-z0-9._-]+(?:/[A-Za-z0-9._-]+)?)"'
            | each {|r| {prov_addr: $r.paddr, description: $"Provider source [($base)]"} }
        } catch { [] }
    } | flatten)

    $from_lock | append $from_hcl | uniq-by prov_addr
}

# Discover *.tofuvars, *.tfvars, and JSON variable definition files
def tofu-var-files []: nothing -> table<file: string, description: string> {
    let tv = (try { glob *.tofuvars } catch { [] })
    let tvj = (try { glob *.tofuvars.json } catch { [] })
    let tfv = (try { glob *.tfvars } catch { [] })
    let tfvj = (try { glob *.tfvars.json } catch { [] })
    $tv | append $tvj | append $tfv | append $tfvj | each {|f|
        {file: ($f | path basename), description: "OpenTofu variable definitions file"}
    } | uniq-by file
}

type tofu-addr = string@tofu-addresses.addr | string
type tofu-resource-addr = string@tofu-addresses.addr(entry_kind: resource) | string@tofu-addresses.addr(entry_kind: module) | string
type tofu-var-assign = [var_name: string@tofu-variables.var_name | string "=" value: text]
type tofu-backend-cfg = path | [key: string "=" value: text]
type tofu-lock-platform = [os: string@$TOFU_OS "_" arch: string@$TOFU_ARCH]

# UI, deprecation, and warning flags
type tofu-ui-flags = (
    -no-color(--no-color)                  # Disable ANSI color escape sequences in output
    -compact-warnings(--compact-warnings)  # Show warnings in compact form when no errors occur
    -consolidated-warnings(--consolidated-warnings)[=]: bool # Consolidate warnings with identical messages
    -deprecation(--deprecation): string@$TOFU_DEPRECATION_LEVELS # Control module deprecation warning visibility
)

# State locking flags
type tofu-lock-flags = (
    -lock(--lock)[=]: bool                 # Hold a state lock during state-modifying operations
    -lock-timeout(--lock-timeout): string  # Duration to retry acquiring a state lock (e.g. 30s)
)

# Input variable flags
type tofu-var-flags = (
    -var(--var)*: tofu-var-assign          # Set an input variable value (key=value)
    -var-file(--var-file)*: string@tofu-var-files.file | path # Load variable values from .tofuvars or .tfvars
)

# Shared OpenTofu planning, targeting, exclusion, and sensitivity flags
type tofu-plan-common-flags = (
    ...tofu-ui-flags
    ...tofu-lock-flags
    ...tofu-var-flags
    -concise(--concise)                    # Omit refresh log lines and keep plan output concise
    -show-sensitive(--show-sensitive)      # Display sensitive variable and attribute values unredacted
    -input(--input)[=]: bool               # Ask for interactive input for unset variables
    -parallelism(--parallelism): int       # Limit number of concurrent resource operations
    -refresh(--refresh)[=]: bool           # Update state prior to checking for differences
    -refresh-only(--refresh-only)          # Only update state to match remote objects
    -replace(--replace)*: tofu-resource-addr # Force replacement of a particular resource instance
    -target(--target)*: tofu-addr          # Limit operation to given resource or module address
    -exclude(--exclude)*: tofu-addr        # Exclude specific resource or module addresses from operation
    -json(--json)                          # Produce output in machine-readable JSON stream format
    -json-into(--json-into): path          # Stream machine-readable JSON events to a file while showing UI
)

# OpenTofu CLI for declarative infrastructure provisioning and encrypted state management
export extern tofu [
    -chdir=: directory@cwd          # Switch to a different working directory before executing subcommand
    -help(--help -h)                       # Show OpenTofu CLI help
    -version(--version -v)                 # Show current OpenTofu version
]

# Prepare working directory by initializing backend, encryption, modules, and providers
export extern "tofu init" [
    ...tofu-ui-flags
    ...tofu-lock-flags
    ...tofu-var-flags
    -backend(--backend)[=]: bool           # Configure backend storage for state
    -backend-config(--backend-config)*: tofu-backend-cfg # Backend configuration file or key=value pair
    -force-copy(--force-copy)              # Suppress prompts about copying state data to new backend
    -from-module(--from-module): string    # Copy contents of given module into target directory before init
    -get(--get)[=]: bool                   # Download child modules for this configuration
    -input(--input)[=]: bool               # Ask for interactive input if necessary
    -json(--json)                          # Produce machine-readable JSON init event stream
    -json-into(--json-into): path          # Stream JSON init events into file alongside terminal UI
    -lockfile(--lockfile): string@$TOFU_LOCKFILE_MODES # Set dependency lockfile mode (readonly)
    -migrate-state(--migrate-state)        # Reconfigure backend and migrate existing state
    -plugin-dir(--plugin-dir)*: directory  # Directory containing pre-installed provider plugin binaries
    -reconfigure(--reconfigure)            # Reconfigure backend ignoring any saved configuration
    -test-directory(--test-directory): directory # Directory containing .tofutest.hcl or .tftest.hcl files
    -upgrade(--upgrade)[=]: bool           # Upgrade modules and provider plugins to newest allowed versions
    -ignore-remote-version(--ignore-remote-version) # Ignore local/remote version mismatch on remote backend
]

# Validate syntax, types, and state encryption configuration of OpenTofu files
export extern "tofu validate" [
    ...tofu-ui-flags
    ...tofu-var-flags
    -json(--json)                          # Produce validation diagnostics in JSON format
    -no-tests(--no-tests)                  # Skip validation of test files
    -test-directory(--test-directory): directory # Set directory containing test files
]

# Generate an execution plan showing changes OpenTofu will apply to infrastructure
@at-most-one [-target -exclude]
@example "Show a plan to destroy all remote objects that currently exist" "tofu plan -destroy"
@example "Show a plan to update the Tofu state and output values" "tofu plan -refresh-only"
@example "Specify values for input variables" "tofu plan -var '<name1>=<value1>' -var '<name2>=<value2>'"
@example "Focus Tofu's attention on only a subset of resources" "tofu plan -target <resource_type_resource_name>"
@example "Output a plan as JSON" "tofu plan -json"
@example "Write a plan to a specific file" "tofu plan -no-color o> <path_to_file>"
export extern "tofu plan" [
    ...tofu-plan-common-flags
    -destroy(--destroy)                    # Create a plan to destroy all managed remote objects
    -detailed-exitcode(--detailed-exitcode) # Return exit code 0 (no diff), 1 (error), or 2 (changes present)
    -generate-config-out(--generate-config-out): path # Write generated HCL for import blocks to file
    -out(--out): path                      # Save generated execution plan (encrypted if configured) to file
    -state(--state): path                  # Path to legacy local state file to read
]

# Apply changes required to reach the desired state of OpenTofu configuration
@at-most-one [-target -exclude]
export extern "tofu apply" [
    ...tofu-plan-common-flags
    -auto-approve(--auto-approve)          # Skip interactive approval of plan before applying
    -backup(--backup): path                # Path to backup the existing state file before modifying
    -destroy(--destroy)                    # Destroy all OpenTofu-managed infrastructure
    -state(--state): path                  # Path to read and save state
    -state-out(--state-out): path          # Path to write updated state file
    plan_file?: path                       # Saved plan file generated by tofu plan -out
]

# Destroy all remote infrastructure managed by the current OpenTofu configuration
@at-most-one [-target -exclude]
export extern "tofu destroy" [
    ...tofu-plan-common-flags
    -auto-approve(--auto-approve)          # Skip interactive confirmation before destroying infrastructure
    -backup(--backup): path                # Path to backup the existing state file
    -state(--state): path                  # Path to read and save state
    -state-out(--state-out): path          # Path to write updated state file
]

# Interactive console for evaluating OpenTofu expressions and encryption/state inspection
export extern "tofu console" [
    ...tofu-var-flags
    -no-color(--no-color)                  # Disable color output
    -plan(--plan)                          # Evaluate expressions against a planned state
    -show-sensitive(--show-sensitive)      # Display sensitive values unredacted
    -state(--state): path                  # Path to local state file to read
]

# Format .tofu, .tf, .tofuvars, and .tfvars files to canonical HCL style
@example "Format the configuration in the current directory and subdirectories" "tofu fmt -recursive"
@example "Display diffs of formatting changes" "tofu fmt -diff"
@example "Do not list files that were formatted to `stdout`" "tofu fmt -list=false"
export extern "tofu fmt" [
    -list(--list)[=]: bool                 # List files containing formatting inconsistencies
    -write(--write)[=]: bool               # Overwrite source configuration files in place
    -diff(--diff)                          # Display diffs of formatting changes
    -check(--check)                        # Check if input is formatted and exit non-zero if not
    -no-color(--no-color)                  # Disable color in diff output
    -recursive(--recursive)                # Also process files in subdirectories
    ...target: path                        # Target files or directories to format
]

# Manually unlock the state for the defined OpenTofu configuration
export extern "tofu force-unlock" [
    -force(--force)                        # Do not ask for interactive confirmation before unlocking
    -no-color(--no-color)                  # Disable color output
    lock_id: string                        # Lock identifier output by failed lock acquisition
]

# Download and update child modules mentioned in the root module
export extern "tofu get" [
    ...tofu-var-flags
    -update(--update)[=]: bool             # Check already-downloaded modules for newer versions
    -no-color(--no-color)                  # Disable color output
    -json(--json)                          # Emit machine-readable JSON event stream
    -test-directory(--test-directory): directory # Set directory containing test files
]

# Output a visual DOT dependency graph of OpenTofu resources
export extern "tofu graph" [
    -plan(--plan): path                    # Render graph using specified saved plan file
    -draw-cycles(--draw-cycles)            # Highlight dependency cycles with colored edges
    -type(--type): string@$TOFU_GRAPH_TYPES # Graph kind to output
    -module-depth(--module-depth): int     # Module depth limit
]

# Import existing infrastructure into OpenTofu state
export extern "tofu import" [
    ...tofu-ui-flags
    ...tofu-lock-flags
    ...tofu-var-flags
    -allow-missing-config(--allow-missing-config) # Allow import when no resource block exists yet
    -config(--config): directory           # Path to directory of OpenTofu configuration files
    -input(--input)[=]: bool               # Prompt for input for unset variables
    -parallelism(--parallelism): int       # Limit concurrent operations
    -provider(--provider): string@tofu-providers.prov_addr | string # Provider configuration alias or FQN
    -state(--state): path                  # Path to read state from
    -state-out(--state-out): path          # Path to write updated state
    -backup(--backup): path                # Path to backup existing state
    address: tofu-resource-addr            # Target resource address (e.g. aws_instance.web)
    id: string                             # Provider-specific remote resource ID
]

# Obtain and save credentials for a remote OpenTofu/Terraform registry or cloud host
export extern "tofu login" [
    -no-color(--no-color)                  # Disable color output
    hostname?: string                      # Registry or cloud hostname
]

# Remove locally stored credentials for a remote registry or cloud host
export extern "tofu logout" [
    -no-color(--no-color)                  # Disable color output
    hostname?: string                      # Registry or cloud hostname
]

# Metadata inspection commands for OpenTofu internals and built-in functions
export extern "tofu metadata" []

# Dump JSON signatures and descriptions for built-in OpenTofu functions
export extern "tofu metadata functions" [
    -json(--json)                          # Output function metadata as JSON
]

# Read output variables from OpenTofu state (decrypting state automatically when configured)
@example "Output only a value with specific name" "tofu output <name>"
@example "Convert the output value to a raw string (useful for shell scripts)" "tofu output -raw"
@example "Format the outputs as a JSON object, with a key per output (useful with `jq`)" "tofu output -json"
export extern "tofu output" [
    -state(--state): path                  # Path to state file to read
    -no-color(--no-color)                  # Disable color output
    -show-sensitive(--show-sensitive)      # Display sensitive output values unredacted
    (-json(--json) | -raw(--raw))?         # Format output as JSON or raw unquoted string
    name?: string@tofu-outputs.out_name | string # Specific output variable name to query
]

# Show the tree of providers required by modules in the configuration
export extern "tofu providers" [
    ...tofu-var-flags
    -no-color(--no-color)                  # Disable color output
    -test-directory(--test-directory): directory # Set directory containing test files
    config_dir?: directory                 # Optional configuration directory path
]

# Write out dependency locks for configured providers across target platforms
export extern "tofu providers lock" [
    ...tofu-var-flags
    -fs-mirror(--fs-mirror): directory     # Consult local filesystem mirror directory
    -net-mirror(--net-mirror): string      # Consult network mirror base URL
    -platform(--platform)*: tofu-lock-platform # Target OS_ARCH platform (e.g. linux_amd64, darwin_arm64)
    -enable-plugin-cache(--enable-plugin-cache) # Allow reading hashes from configured global plugin cache
    -no-color(--no-color)                  # Disable color output
    ...providers: string@tofu-providers.prov_addr | string # Provider source addresses to lock
]

# Save local copies of all required provider plugins to a filesystem mirror directory
export extern "tofu providers mirror" [
    ...tofu-var-flags
    -platform(--platform)*: tofu-lock-platform # Target OS_ARCH platform to mirror
    -lock-file(--lock-file)[=]: bool       # Respect .terraform.lock.hcl version selections
    -no-color(--no-color)                  # Disable color output
    target_dir: directory                  # Destination directory for mirrored provider packages
]

# Print detailed JSON schemas for all providers used in the current configuration
export extern "tofu providers schema" [
    ...tofu-var-flags
    -json(--json)                          # Print provider schemas as machine-readable JSON
    -no-color(--no-color)                  # Disable color output
]

# Update OpenTofu state to match remote objects
@at-most-one [-target -exclude]
export extern "tofu refresh" [
    ...tofu-ui-flags
    ...tofu-lock-flags
    ...tofu-var-flags
    -concise(--concise)                    # Omit refresh log lines
    -show-sensitive(--show-sensitive)      # Display sensitive values unredacted
    -backup(--backup): path                # Path to backup existing state file
    -input(--input)[=]: bool               # Ask for input if necessary
    -parallelism(--parallelism): int       # Limit concurrent resource refresh calls
    -state(--state): path                  # Path to read and save state
    -state-out(--state-out): path          # Path to write updated state
    -target(--target)*: tofu-addr          # Resource or module address to target
    -exclude(--exclude)*: tofu-addr        # Resource or module address to exclude
    -json(--json)                          # Emit JSON refresh event stream
]

# Show human-readable or JSON representation of a state file or saved plan
export extern "tofu show" [
    ...tofu-var-flags
    -no-color(--no-color)                  # Disable color output
    -json(--json)                          # Render plan or state in machine-readable JSON format
    -show-sensitive(--show-sensitive)      # Display sensitive values unredacted
    path?: path                            # Optional path to saved plan file or state file
]

# State inspection, migration, encryption, and manipulation subcommands
export extern "tofu state" []

# List resource instances tracked in OpenTofu state
export extern "tofu state list" [
    ...tofu-var-flags
    -state(--state): path                  # Path to local state file to read
    -id(--id): string                      # Filter results to resource instance with given ID
    ...addresses: tofu-addr                # Filter results by resource or module addresses
]

# Move an item in OpenTofu state to a new resource or module address
export extern "tofu state mv" [
    ...tofu-lock-flags
    ...tofu-var-flags
    -dry-run(--dry-run)                    # Print what would be moved without modifying state
    -backup(--backup): path                # Path where OpenTofu should write backup of original state
    -backup-out(--backup-out): path        # Path where OpenTofu should write backup of destination state
    -state(--state): path                  # Path to source state file
    -state-out(--state-out): path          # Path to destination state file
    -ignore-remote-version(--ignore-remote-version) # Continue even if remote and local versions differ
    -no-color(--no-color)                  # Disable color output
    source: tofu-addr                      # Source resource or module address in state
    destination: tofu-addr                 # Destination resource or module address
]

# Pull current decrypted state from remote backend and output JSON to stdout
export extern "tofu state pull" [
    ...tofu-var-flags
    -no-color(--no-color)                  # Disable color output
]

# Upload a local state file to overwrite remote backend state (encrypting if configured)
export extern "tofu state push" [
    ...tofu-lock-flags
    ...tofu-var-flags
    -force(--force)                        # Write state even if lineages differ or serial is older
    -ignore-remote-version(--ignore-remote-version) # Continue even if remote and local versions differ
    -no-color(--no-color)                  # Disable color output
    path: path                             # Local state file path (or - for stdin)
]

# Replace provider FQN for resources tracked in OpenTofu state
export extern "tofu state replace-provider" [
    ...tofu-lock-flags
    ...tofu-var-flags
    -auto-approve(--auto-approve)          # Skip interactive approval prompt
    -backup(--backup): path                # Path where OpenTofu should write state backup
    -state(--state): path                  # Path to read source state
    -state-out(--state-out): path          # Path to write updated state
    -ignore-remote-version(--ignore-remote-version) # Continue even if remote and local versions differ
    -no-color(--no-color)                  # Disable color output
    from_provider_fqn: string@tofu-providers.prov_addr | string # Existing provider FQN to replace
    to_provider_fqn: string@tofu-providers.prov_addr | string   # Replacement provider FQN
]

# Remove one or more items from OpenTofu state without destroying remote objects
export extern "tofu state rm" [
    ...tofu-lock-flags
    ...tofu-var-flags
    -dry-run(--dry-run)                    # Print items that would be removed without modifying state
    -backup(--backup): path                # Path where OpenTofu should write state backup
    -state(--state): path                  # Path to state file to update
    -ignore-remote-version(--ignore-remote-version) # Continue even if remote and local versions differ
    -no-color(--no-color)                  # Disable color output
    ...addresses: tofu-addr                # Resource or module addresses to remove from state
]

# Show the attributes of a single resource instance in OpenTofu state
export extern "tofu state show" [
    ...tofu-var-flags
    -state(--state): path                  # Path to state file to inspect
    -show-sensitive(--show-sensitive)      # Display sensitive attributes unredacted
    -no-color(--no-color)                  # Disable color output
    address: tofu-addr                     # Resource instance address to inspect
]

# Mark a resource instance as tainted to force recreation on next apply
export extern "tofu taint" [
    ...tofu-lock-flags
    ...tofu-var-flags
    -allow-missing(--allow-missing)        # Succeed even if resource is missing from state
    -backup(--backup): path                # Path to backup existing state file
    -state(--state): path                  # Path to read and save state
    -state-out(--state-out): path          # Path to write updated state
    -ignore-remote-version(--ignore-remote-version) # Continue even if remote and local versions differ
    -no-color(--no-color)                  # Disable color output
    address: tofu-resource-addr            # Resource instance address to mark tainted
]

# Remove the tainted mark from a resource instance in OpenTofu state
export extern "tofu untaint" [
    ...tofu-lock-flags
    ...tofu-var-flags
    -allow-missing(--allow-missing)        # Succeed even if resource is missing from state
    -backup(--backup): path                # Path to backup existing state file
    -state(--state): path                  # Path to read and save state
    -state-out(--state-out): path          # Path to write updated state
    -ignore-remote-version(--ignore-remote-version) # Continue even if remote and local versions differ
    -no-color(--no-color)                  # Disable color output
    address: tofu-resource-addr            # Resource instance address to unmark
]

# Execute automated tests defined in .tofutest.hcl and .tftest.hcl files
export extern "tofu test" [
    ...tofu-ui-flags
    ...tofu-var-flags
    -filter(--filter)*: path               # Run only specified test files
    -json(--json)                          # Output test run events in JSON format
    -json-into(--json-into): path          # Stream JSON test events to file while displaying terminal UI
    -test-directory(--test-directory): directory # Directory containing test files (default: tests)
    -verbose(--verbose)                    # Print plan or state for each test run block
]

# Display current OpenTofu version, platform, and installed provider versions
export extern "tofu version" [
    -json(--json)                          # Output version information as JSON
    -no-color(--no-color)                  # Disable color output
]

# Manage isolated state workspaces for the current OpenTofu configuration
export extern "tofu workspace" []

# List all existing OpenTofu workspaces
export extern "tofu workspace list" [
    -no-color(--no-color)                  # Disable color output
]

# Switch to another existing OpenTofu workspace
export extern "tofu workspace select" [
    ...tofu-lock-flags
    ...tofu-var-flags
    -or-create(--or-create)[=]: bool       # Create workspace automatically if it does not exist
    -no-color(--no-color)                  # Disable color output
    workspace: string@tofu-workspaces.ws_name | string # Target workspace name
]

# Create and switch to a new OpenTofu workspace
export extern "tofu workspace new" [
    ...tofu-lock-flags
    ...tofu-var-flags
    -state(--state): path                  # Copy an existing state file into the new workspace
    -no-color(--no-color)                  # Disable color output
    workspace: string                      # Name for the newly created workspace
]

# Delete an existing non-active OpenTofu workspace
export extern "tofu workspace delete" [
    ...tofu-lock-flags
    ...tofu-var-flags
    -force(--force)                        # Delete workspace even if its state is non-empty
    -no-color(--no-color)                  # Disable color output
    workspace: string@tofu-workspaces.ws_name | string # Workspace name to delete
]

# Print the name of the currently selected OpenTofu workspace
export extern "tofu workspace show" [
    -no-color(--no-color)                  # Disable color output
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
