# Completions for Terraform CLI (IaC provisioning, state, workspaces, modules, and stacks)

const TF_LOCKFILE_MODES = {
    readonly: "Verify .terraform.lock.hcl without modifying it"
}

const TF_GRAPH_TYPES = {
    plan: "Execution plan dependency graph"
    plan-refresh-only: "Refresh-only plan dependency graph"
    plan-destroy: "Destroy plan dependency graph"
    apply: "Apply phase dependency graph"
}

const TF_OS = {
    darwin: "macOS operating system"
    freebsd: "FreeBSD operating system"
    linux: "Linux operating system"
    openbsd: "OpenBSD operating system"
    solaris: "Solaris operating system"
    windows: "Windows operating system"
}

const TF_ARCH = {
    386: "32-bit x86 architecture"
    amd64: "64-bit x86_64 architecture"
    arm: "32-bit ARM architecture"
    arm64: "64-bit ARM architecture"
}

# Parse HCL and state files for Terraform resource, data, module, check, and ephemeral addresses
def tf-addresses []: nothing -> table<addr: string, entry_kind: string, description: string> {
    let tf_files = (try { glob *.tf } catch { [] })
    let hcl_rows = ($tf_files | each {|f|
        let raw = (try { open --raw $f } catch { "" })
        let lines = ($raw | lines)
        let typed = ($lines
            | parse --regex '^\s*(?<block>resource|data|ephemeral)\s+"(?<btype>[A-Za-z0-9_-]+)"\s+"(?<bname>[A-Za-z0-9_-]+)"'
            | each {|r|
                if $r.block == "resource" {
                    {addr: $"($r.btype).($r.bname)", entry_kind: "resource", description: $"Resource [($f | path basename)]"}
                } else {
                    {addr: $"($r.block).($r.btype).($r.bname)", entry_kind: $r.block, description: $"($r.block | str capitalize) block [($f | path basename)]"}
                }
            })
        let named = ($lines
            | parse --regex '^\s*(?<block>module|check)\s+"(?<bname>[A-Za-z0-9_-]+)"'
            | each {|r|
                {addr: $"($r.block).($r.bname)", entry_kind: $r.block, description: $"($r.block | str capitalize) block [($f | path basename)]"}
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

# Parse input variable names from *.tf and *.tfvars files
def tf-variables []: nothing -> table<var_name: string, description: string> {
    let tf_files = (try { glob *.tf } catch { [] })
    let from_tf = ($tf_files | each {|f|
        let base = ($f | path basename)
        try {
            open --raw $f
            | lines
            | parse --regex '^\s*variable\s+"(?<vname>[A-Za-z0-9_-]+)"'
            | each {|r| {var_name: $r.vname, description: $"Input variable [($base)]"} }
        } catch { [] }
    } | flatten)

    let tfvars_files = (try { glob *.tfvars } catch { [] })
    let from_tfvars = ($tfvars_files | each {|f|
        let base = ($f | path basename)
        try {
            open --raw $f
            | lines
            | parse --regex '^\s*(?<vname>[A-Za-z_][A-Za-z0-9_-]*)\s*='
            | each {|r| {var_name: $r.vname, description: $"Assigned in ($base)"} }
        } catch { [] }
    } | flatten)

    $from_tf | append $from_tfvars | uniq-by var_name
}

# Parse declared output names from *.tf files
def tf-outputs []: nothing -> table<out_name: string, description: string> {
    let tf_files = (try { glob *.tf } catch { [] })
    $tf_files | each {|f|
        let base = ($f | path basename)
        try {
            open --raw $f
            | lines
            | parse --regex '^\s*output\s+"(?<oname>[A-Za-z0-9_-]+)"'
            | each {|r| {out_name: $r.oname, description: $"Output value [($base)]"} }
        } catch { [] }
    } | flatten | uniq-by out_name
}

# Discover local Terraform workspaces from .terraform/environment and terraform.tfstate.d
@refresh --watch [.terraform/environment terraform.tfstate.d]
def tf-workspaces []: nothing -> table<ws_name: string, description: string> {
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

# Discover provider source addresses from .terraform.lock.hcl and *.tf required_providers
def tf-providers []: nothing -> table<prov_addr: string, description: string> {
    let from_lock = (if (".terraform.lock.hcl" | path exists) {
        try {
            open --raw ".terraform.lock.hcl"
            | lines
            | parse --regex '^\s*provider\s+"(?<paddr>[^"]+)"'
            | each {|r| {prov_addr: $r.paddr, description: "Locked provider (.terraform.lock.hcl)"} }
        } catch { [] }
    } else { [] })

    let tf_files = (try { glob *.tf } catch { [] })
    let from_tf = ($tf_files | each {|f|
        try {
            open --raw $f
            | lines
            | parse --regex '^\s*source\s*=\s*"(?<paddr>[A-Za-z0-9._-]+/[A-Za-z0-9._-]+(?:/[A-Za-z0-9._-]+)?)"'
            | each {|r| {prov_addr: $r.paddr, description: $"Provider source [($f | path basename)]"} }
        } catch { [] }
    } | flatten)

    $from_lock | append $from_tf | uniq-by prov_addr
}

# Discover *.tfvars and *.tfvars.json variable definition files
def tf-var-files []: nothing -> table<file: string, description: string> {
    let hcl = (try { glob *.tfvars } catch { [] })
    let jsn = (try { glob *.tfvars.json } catch { [] })
    $hcl | append $jsn | each {|f|
        let name = ($f | path basename)
        {file: $name, description: "Terraform variable definitions file"}
    } | uniq-by file
}

type tf-addr = string@tf-addresses.addr | string
type tf-resource-addr = string@tf-addresses.addr(entry_kind: resource) | string@tf-addresses.addr(entry_kind: module) | string
type tf-var-assign = [var_name: string@tf-variables.var_name | string "=" value: text]
type tf-backend-cfg = path | [key: string "=" value: text]
type tf-lock-platform = [os: string@$TF_OS "_" arch: string@$TF_ARCH]

# UI and warning flags
type tf-ui-flags = (
    -no-color(--no-color)                  # Disable ANSI color escape sequences in output
    -compact-warnings(--compact-warnings)  # Show warnings in compact form when no errors occur
    -consolidated-warnings(--consolidated-warnings)[=]: bool # Consolidate warnings with identical messages
)

# State locking flags
type tf-lock-flags = (
    -lock(--lock)[=]: bool                 # Hold a state lock during state-modifying operations
    -lock-timeout(--lock-timeout): string  # Duration to retry acquiring a state lock (e.g. 30s)
)

# Input variable flags
type tf-var-flags = (
    -var(--var)*: tf-var-assign            # Set an input variable value (key=value)
    -var-file(--var-file)*: string@tf-var-files.file | path # Load variable values from a .tfvars file
)

# Resource targeting and planning flags
type tf-plan-common-flags = (
    ...tf-ui-flags
    ...tf-lock-flags
    ...tf-var-flags
    -input(--input)[=]: bool               # Ask for interactive input for unset variables
    -parallelism(--parallelism): int       # Limit number of concurrent resource operations
    -refresh(--refresh)[=]: bool           # Update state prior to checking for differences
    -refresh-only(--refresh-only)          # Only update state to match remote objects without changing infrastructure
    -replace(--replace)*: tf-resource-addr # Force replacement of a particular resource instance
    -target(--target)*: tf-addr            # Limit planning/applying to given resource or module address
    -json(--json)                          # Produce output in machine-readable JSON stream format
)

# Provision and manage infrastructure across cloud providers using HCL configurations
@example "List all modules declared in the current configuration" "terraform modules"
@example "Output the modules in JSON format" "terraform modules -json"
@example "Specify values for input variables of the root module" "terraform modules -var '<name1>=<value1>' -var '<name2>=<value2>'"
@example "Specify values for input variables from a file" "terraform modules -var-file <path_to_file_tfvars>"
export extern terraform [
    -chdir=: directory@cwd          # Switch to a different working directory before executing subcommand
    -help(--help -h)                       # Show Terraform CLI help
    -version(--version -v)                 # Show current Terraform version
]

# Prepare working directory by initializing backend, modules, and provider plugins
@example "Initialize and upgrade modules and providers to the latest allowed versions" "terraform init -upgrade"
@example "Initialize and reconfigure the backend, ignoring any saved configuration" "terraform init -reconfigure"
@example "Initialize and reconfigure the backend, attempting to migrate any existing state" "terraform init -migrate-state"
@example "Initialize with additional backend configuration" "terraform init -backend-config '<key>=<value>'"
@example "Initialize without backend or HCP Terraform initialization" "terraform init -backend=false"
@example "Initialize without interactive prompts (useful for automation)" "terraform init -input=false"
@example "Initialize with the dependency lockfile mode set to readonly" "terraform init -lockfile readonly"
export extern "terraform init" [
    ...tf-ui-flags
    ...tf-lock-flags
    -backend(--backend)[=]: bool           # Configure backend or Terraform Cloud integration
    -backend-config(--backend-config)*: tf-backend-cfg # Backend configuration file or key=value pair
    -force-copy(--force-copy)              # Suppress prompts about copying state data to new backend
    -from-module(--from-module): string    # Copy contents of given module into target directory before init
    -get(--get)[=]: bool                   # Download child modules for this configuration
    -input(--input)[=]: bool               # Ask for interactive input if necessary
    -json(--json)                          # Produce machine-readable JSON init event stream
    -lockfile(--lockfile): string@$TF_LOCKFILE_MODES # Set dependency lockfile mode (readonly)
    -migrate-state(--migrate-state)        # Reconfigure backend and attempt to migrate existing state
    -plugin-dir(--plugin-dir)*: directory  # Directory containing pre-installed provider plugin binaries
    -reconfigure(--reconfigure)            # Reconfigure backend ignoring any saved configuration
    -test-directory(--test-directory): directory # Set directory containing .tftest.hcl files
    -upgrade(--upgrade)[=]: bool           # Upgrade modules and provider plugins to newest allowed versions
    -ignore-remote-version(--ignore-remote-version) # Ignore local/remote Terraform version mismatch on HCP Terraform
]

# Check whether the configuration is syntactically valid and internally consistent
@example "Output the validation result in JSON format" "terraform validate -json"
@example "Validate the configuration without validating test files" "terraform validate -no-tests"
@example "Validate the configuration in a specific directory" "terraform validate <path_to_directory>"
@example "Validate the configuration using a custom test directory" "terraform validate -test-directory <path_to_test_directory>"
export extern "terraform validate" [
    ...tf-ui-flags
    -json(--json)                          # Produce validation diagnostics in JSON format
    -no-tests(--no-tests)                  # Skip validation of .tftest.hcl test files
    -test-directory(--test-directory): directory # Set directory containing .tftest.hcl files
]

# Generate an speculative execution plan showing infrastructure changes
@example "Show a plan to destroy all remote objects that currently exist" "terraform plan -destroy"
@example "Show a plan to update the Terraform state and output values" "terraform plan -refresh-only"
@example "Specify values for input variables" "terraform plan -var '<name1>=<value1>' -var '<name2>=<value2>'"
@example "Focus Terraform's attention on only a subset of resources" "terraform plan -target <resource_type_resource_name_instance_index>"
@example "Output a plan as JSON" "terraform plan -json"
@example "Write a plan to a specific file" "terraform plan -no-color o> <path_to_file>"
export extern "terraform plan" [
    ...tf-plan-common-flags
    -destroy(--destroy)                    # Create a plan to destroy all managed remote objects
    -detailed-exitcode(--detailed-exitcode) # Return exit code 0 (no diff), 1 (error), or 2 (changes present)
    -generate-config-out(--generate-config-out): path # Write generated HCL for import blocks to file
    -out(--out): path                      # Save generated execution plan to the given file path
    -state(--state): path                  # Path to legacy local state file to read
]

# Create, update, or destroy infrastructure according to configuration or saved plan
@example "Create or update infrastructure, skipping interactive approval" "terraform apply -auto-approve"
@example "Apply a plan file" "terraform apply <path_to_file_tfplan>"
@example "Specify values for input variables" "terraform apply -var '<name1>=<value1>' -var '<name2>=<value2>'"
@example "Specify values for input variables from a file" "terraform apply -var-file <path_to_file_tfvars>"
@example "Apply changes to a specific resource" "terraform apply -target <resource_type_resource_name_instance_index>"
@example "Replace a specific resource" "terraform apply -replace <resource_type_resource_name_instance_index>"
@example "Destroy Terraform-managed infrastructure" "terraform apply -destroy"
export extern "terraform apply" [
    ...tf-plan-common-flags
    -auto-approve(--auto-approve)          # Skip interactive approval of plan before applying
    -backup(--backup): path                # Path to backup the existing state file before modifying
    -destroy(--destroy)                    # Destroy all Terraform-managed infrastructure
    -state(--state): path                  # Path to read and save state
    -state-out(--state-out): path          # Path to write updated state file
    plan_file?: path                       # Saved plan file generated by terraform plan -out
]

# Destroy all remote objects managed by the current Terraform configuration
@example "Destroy infrastructure, skipping interactive approval" "terraform destroy -auto-approve"
@example "Destroy a specific resource" "terraform destroy -target <resource_type_resource_name_instance_index>"
@example "Specify values for input variables" "terraform destroy -var '<name1>=<value1>' -var '<name2>=<value2>'"
@example "Specify values for input variables from a file" "terraform destroy -var-file <path_to_file_tfvars>"
@example "Destroy infrastructure with compact warnings" "terraform destroy -compact-warnings"
export extern "terraform destroy" [
    ...tf-plan-common-flags
    -auto-approve(--auto-approve)          # Skip interactive confirmation before destroying infrastructure
    -backup(--backup): path                # Path to backup the existing state file
    -state(--state): path                  # Path to read and save state
    -state-out(--state-out): path          # Path to write updated state file
]

# Open an interactive console for evaluating Terraform expressions and functions
@example "Evaluate expressions against the planned state instead of current state" "terraform console -plan"
@example "Specify values for input variables" "terraform console -var '<name1>=<value1>' -var '<name2>=<value2>'"
@example "Specify values for input variables from a file" "terraform console -var-file <path_to_file_tfvars>"
export extern "terraform console" [
    ...tf-var-flags
    -no-color(--no-color)                  # Disable color output
    -plan(--plan)                          # Evaluate expressions against a planned state instead of current state
    -state(--state): path                  # Path to local state file to read
]

# Rewrite Terraform configuration files to canonical HCL format and style
@example "Format the configuration in the current directory and subdirectories" "terraform fmt -recursive"
@example "Display diffs of formatting changes" "terraform fmt -diff"
@example "Do not list files that were formatted to `stdout`" "terraform fmt -list=false"
export extern "terraform fmt" [
    -list(--list)[=]: bool                 # List files containing formatting inconsistencies
    -write(--write)[=]: bool               # Overwrite source configuration files in place
    -diff(--diff)                          # Display diffs of formatting changes
    -check(--check)                        # Check if input is formatted and exit non-zero if not
    -no-color(--no-color)                  # Disable color in diff output
    -recursive(--recursive)                # Also process files in subdirectories
    ...target: path                        # Target files or directories to format
]

# Manually release a stuck lock on the state for the current configuration
@example "Unlock a state using the lock ID shown in the lock error message" "terraform force-unlock <lock_id>"
@example "Unlock a state without prompting for confirmation" "terraform force-unlock -force <lock_id>"
export extern "terraform force-unlock" [
    -force(--force)                        # Do not ask for interactive confirmation before unlocking
    -no-color(--no-color)                  # Disable color output
    lock_id: string                        # Lock identifier output by failed lock acquisition
]

# Download and update child modules mentioned in the root module
@example "Update already-downloaded modules to the latest allowed versions" "terraform get -update"
@example "Disable color output" "terraform get -no-color"
export extern "terraform get" [
    -update(--update)[=]: bool             # Check already-downloaded modules for newer versions and update
    -no-color(--no-color)                  # Disable color output
    -json(--json)                          # Emit machine-readable JSON event stream
    -test-directory(--test-directory): directory # Set directory containing .tftest.hcl files
]

# Produce a DOT representation of dependencies between Terraform resources
@example "Generate a graph and render it to a PNG file using GraphViz" "terraform graph | dot -Tpng o> <path_to_graph_png>"
@example "Generate a graph from a saved plan file" "terraform graph -plan=<path_to_tfplan>"
@example "Generate a graph highlighting dependency cycles" "terraform graph -draw-cycles"
@example "Generate a graph of a specific type (plan, apply, etc.)" "terraform graph -type=<plan_plan-refresh-only_plan-destroy_apply>"
export extern "terraform graph" [
    -plan(--plan): path                    # Render graph using specified saved plan file
    -draw-cycles(--draw-cycles)            # Highlight dependency cycles with colored edges
    -type(--type): string@$TF_GRAPH_TYPES  # Graph kind to output
    -module-depth(--module-depth): int     # Deprecated module depth limit
]

# Associate an existing remote infrastructure object with a Terraform resource address
@example "Import an existing resource into Terraform state" "terraform import <resource_type_resource_name> <resource_id>"
@example "Import a resource into a module" "terraform import module.<module_name>.<resource_type_resource_name> <resource_id>"
@example "Import without interactive input prompts (useful for automation)" "terraform import -input=false <resource_type_resource_name> <resource_id>"
@example "Import with variable values" "terraform import -var '<name>=<value>' <resource_type_resource_name> <resource_id>"
@example "Import with a variable file" "terraform import -var-file=<path_to_variables_tfvars> <resource_type_resource_name> <resource_id>"
@example "Import without state locking (use with caution)" "terraform import -lock=false <resource_type_resource_name> <resource_id>"
export extern "terraform import" [
    ...tf-ui-flags
    ...tf-lock-flags
    ...tf-var-flags
    -allow-missing-config(--allow-missing-config) # Allow import even when no resource block exists yet
    -config(--config): directory           # Path to directory of Terraform configuration files
    -input(--input)[=]: bool               # Prompt for input for unset variables
    -parallelism(--parallelism): int       # Limit concurrent operations
    -provider(--provider): string@tf-providers.prov_addr | string # Provider configuration alias or FQN
    -state(--state): path                  # Path to read state from
    -state-out(--state-out): path          # Path to write updated state
    -backup(--backup): path                # Path to backup existing state
    address: tf-resource-addr              # Target Terraform resource address (e.g. aws_instance.web)
    id: string                             # Provider-specific remote resource ID
]

# Obtain and save an API token for HCP Terraform, Terraform Enterprise, or a registry host
@example "Log in to a specific hostname" "terraform login <hostname>"
@example "Log in to HCP Terraform Europe" "terraform login app.terraform.io/eu"
export extern "terraform login" [
    -no-color(--no-color)                  # Disable color output
    hostname?: string                      # Registry or cloud hostname (defaults to app.terraform.io)
]

# Remove locally stored credentials for HCP Terraform or a remote registry host
@example "Log out from a specific hostname" "terraform logout <hostname>"
export extern "terraform logout" [
    -no-color(--no-color)                  # Disable color output
    hostname?: string                      # Registry or cloud hostname (defaults to app.terraform.io)
]

# Metadata inspection commands for Terraform internals and language functions
export extern "terraform metadata" []

# Print machine-readable JSON signatures and descriptions for built-in functions
@example "Output the signatures and descriptions of all available functions in JSON format" "terraform metadata functions -json"
@example "List the names of all available functions" "terraform metadata functions -json | jq '.function_signatures | keys'"
@example "Show the signature and description of a specific function" "terraform metadata functions -json | jq '.function_signatures.<function_name>'"
export extern "terraform metadata functions" [
    -json(--json)                          # Output function metadata as JSON (required)
]

# Read output variables from the Terraform state file
@example "Output only a value with specific name" "terraform output <name>"
@example "Convert the output value to a raw string (useful for shell scripts)" "terraform output -raw"
@example "Format the outputs as a JSON object, with a key per output (useful with jq)" "terraform output -json"
export extern "terraform output" [
    -state(--state): path                  # Path to state file to read
    -no-color(--no-color)                  # Disable color output
    (-json(--json) | -raw(--raw))?         # Format output as JSON or raw unquoted string
    name?: string@tf-outputs.out_name | string # Specific output variable name to query
]

# Show the tree of providers required by modules in the configuration
export extern "terraform providers" [
    -no-color(--no-color)                  # Disable color output
    -test-directory(--test-directory): directory # Set directory containing .tftest.hcl files
    config_dir?: directory                 # Optional configuration directory path
]

# Write out dependency locks for configured providers across target platforms
@example "Update the lock file for multiple target platforms" "terraform providers lock -platform=<linux_amd64> -platform=<darwin_arm64>"
@example "Generate lock file entries using a filesystem mirror" "terraform providers lock -fs-mirror=<path_to_mirror>"
@example "Generate lock file entries using a network mirror" "terraform providers lock -net-mirror=<https_mirror_example_com_providers>"
export extern "terraform providers lock" [
    -fs-mirror(--fs-mirror): directory     # Consult local filesystem mirror directory instead of origin registries
    -net-mirror(--net-mirror): string      # Consult network mirror base URL instead of origin registries
    -platform(--platform)*: tf-lock-platform # Target OS_ARCH platform (e.g. linux_amd64, darwin_arm64)
    -enable-plugin-cache(--enable-plugin-cache) # Allow reading hashes from configured global plugin cache
    -no-color(--no-color)                  # Disable color output
    ...providers: string@tf-providers.prov_addr | string # Provider source addresses to update in lockfile
]

# Save local copies of all required provider plugins to a filesystem mirror directory
@example "Mirror all required providers to a local directory" "terraform providers mirror <path_to_mirror_directory>"
@example "Mirror providers for a specific platform" "terraform providers mirror -platform=<linux_amd64> <path_to_mirror_directory>"
export extern "terraform providers mirror" [
    -platform(--platform)*: tf-lock-platform # Target OS_ARCH platform to mirror
    -lock-file(--lock-file)[=]: bool       # Respect .terraform.lock.hcl version selections
    -no-color(--no-color)                  # Disable color output
    target_dir: directory                  # Destination directory for mirrored provider packages
]

# Print detailed schemas for all providers used in the current configuration
@example "Print provider schemas in JSON format" "terraform providers schema -json"
export extern "terraform providers schema" [
    -json(--json)                          # Print provider schemas as machine-readable JSON
    -no-color(--no-color)                  # Disable color output
]

# Update the state file of your infrastructure to match remote objects
export extern "terraform refresh" [
    ...tf-ui-flags
    ...tf-lock-flags
    ...tf-var-flags
    -backup(--backup): path                # Path to backup existing state file
    -input(--input)[=]: bool               # Ask for input if necessary
    -parallelism(--parallelism): int       # Limit concurrent resource refresh calls
    -state(--state): path                  # Path to read and save state
    -state-out(--state-out): path          # Path to write updated state
    -target(--target)*: tf-addr            # Resource or module address to target
    -json(--json)                          # Emit JSON refresh event stream
]

# Show human-readable or JSON representation of a state file or saved plan
@example "Show a specific state file" "terraform show <path_to_terraform_tfstate>"
@example "Show a specific plan file" "terraform show <path_to_file_tfplan>"
@example "Output in JSON format" "terraform show -json"
@example "Output a plan file in JSON format" "terraform show -json <path_to_file_tfplan>"
@example "Write to a file without color codes" "terraform show -no-color o> <path_to_file>"
export extern "terraform show" [
    -no-color(--no-color)                  # Disable color output
    -json(--json)                          # Render plan or state in machine-readable JSON format
    path?: path                            # Optional path to saved plan file or state file
]

# Advanced state inspection and manipulation subcommands
export extern "terraform state" []

# List resource instances tracked in the Terraform state
export extern "terraform state list" [
    -state(--state): path                  # Path to local state file to read
    -id(--id): string                      # Filter results to resource instance with given ID
    ...addresses: tf-addr                  # Filter results by resource or module addresses
]

# Move an item in Terraform state to a new resource or module address
@example "Move a resource to a new address" "terraform state mv <source_resource> <destination_resource>"
export extern "terraform state mv" [
    ...tf-lock-flags
    -dry-run(--dry-run)                    # Print what would be moved without modifying state
    -backup(--backup): path                # Path where Terraform should write backup of original state
    -backup-out(--backup-out): path        # Path where Terraform should write backup of destination state
    -state(--state): path                  # Path to source state file
    -state-out(--state-out): path          # Path to destination state file
    -ignore-remote-version(--ignore-remote-version) # Continue even if remote and local Terraform versions differ
    -no-color(--no-color)                  # Disable color output
    source: tf-addr                        # Source resource or module address in state
    destination: tf-addr                   # Destination resource or module address
]

# Pull current state from remote backend and output raw JSON to stdout
export extern "terraform state pull" [
    -no-color(--no-color)                  # Disable color output
]

# Upload a local state file to overwrite remote backend state
@example "Upload a local state file to the configured backend" "terraform state push <path_to_terraform_tfstate>"
export extern "terraform state push" [
    ...tf-lock-flags
    -force(--force)                        # Write state even if lineages do not match or serial is older
    -ignore-remote-version(--ignore-remote-version) # Continue even if remote and local Terraform versions differ
    -no-color(--no-color)                  # Disable color output
    path: path                             # Local state file path (or - for stdin)
]

# Replace provider FQN for resources tracked in the Terraform state
export extern "terraform state replace-provider" [
    ...tf-lock-flags
    -auto-approve(--auto-approve)          # Skip interactive approval prompt
    -backup(--backup): path                # Path where Terraform should write state backup
    -state(--state): path                  # Path to read source state
    -state-out(--state-out): path          # Path to write updated state
    -ignore-remote-version(--ignore-remote-version) # Continue even if remote and local Terraform versions differ
    -no-color(--no-color)                  # Disable color output
    from_provider_fqn: string@tf-providers.prov_addr | string # Existing provider FQN to replace
    to_provider_fqn: string@tf-providers.prov_addr | string   # Replacement provider FQN
]

# Remove one or more items from the Terraform state without destroying remote objects
@example "Remove a resource from the state without destroying the real infrastructure" "terraform state rm <resource_type_resource_name>"
export extern "terraform state rm" [
    ...tf-lock-flags
    -dry-run(--dry-run)                    # Print items that would be removed without modifying state
    -backup(--backup): path                # Path where Terraform should write state backup
    -state(--state): path                  # Path to state file to update
    -ignore-remote-version(--ignore-remote-version) # Continue even if remote and local Terraform versions differ
    -no-color(--no-color)                  # Disable color output
    ...addresses: tf-addr                  # Resource or module addresses to forget from state
]

# Show the attributes of a single resource instance in the Terraform state
@example "Show the attributes of a single resource in the state" "terraform state show <resource_type_resource_name>"
export extern "terraform state show" [
    -state(--state): path                  # Path to state file to inspect
    -no-color(--no-color)                  # Disable color output
    address: tf-addr                       # Resource instance address to inspect
]

# Mark a resource instance as tainted to force recreation on next apply
@example "Mark a resource as tainted" "terraform taint <resource_type_resource_name_instance_index>"
@example "Mark a resource as tainted, even if the resource is missing" "terraform taint -allow-missing <resource_type_resource_name_instance_index>"
@example "Mark a resource as tainted without acquiring a state lock" "terraform taint -lock=false <resource_type_resource_name_instance_index>"
@example "Mark a resource as tainted with a custom lock timeout" "terraform taint -lock-timeout=<duration> <resource_type_resource_name_instance_index>"
export extern "terraform taint" [
    ...tf-lock-flags
    -allow-missing(--allow-missing)        # Succeed even if the resource is missing from state
    -backup(--backup): path                # Path to backup existing state file
    -state(--state): path                  # Path to read and save state
    -state-out(--state-out): path          # Path to write updated state
    -ignore-remote-version(--ignore-remote-version) # Continue even if remote and local Terraform versions differ
    -no-color(--no-color)                  # Disable color output
    address: tf-resource-addr              # Resource instance address to mark tainted
]

# Remove the tainted mark from a resource instance in state
@example "Remove tainted status from a resource" "terraform untaint <resource_type_resource_name_instance_index>"
@example "Remove tainted status, even if the resource is missing" "terraform untaint -allow-missing <resource_type_resource_name_instance_index>"
@example "Remove tainted status without acquiring a state lock" "terraform untaint -lock=false <resource_type_resource_name_instance_index>"
@example "Remove tainted status with a custom lock timeout" "terraform untaint -lock-timeout=<duration> <resource_type_resource_name_instance_index>"
export extern "terraform untaint" [
    ...tf-lock-flags
    -allow-missing(--allow-missing)        # Succeed even if the resource is missing from state
    -backup(--backup): path                # Path to backup existing state file
    -state(--state): path                  # Path to read and save state
    -state-out(--state-out): path          # Path to write updated state
    -ignore-remote-version(--ignore-remote-version) # Continue even if remote and local Terraform versions differ
    -no-color(--no-color)                  # Disable color output
    address: tf-resource-addr              # Resource instance address to unmark
]

# Execute automated integration and unit tests defined in .tftest.hcl files
@example "Run tests from a specific directory" "terraform test -test-directory <path_to_directory>"
@example "Run only tests in a specific test file" "terraform test -filter <path_to_test_file_tftest_hcl>"
@example "Output test results in JSON format" "terraform test -json"
@example "Generate a test report in JUnit XML format" "terraform test -junit-xml <path_to_results_xml>"
@example "Display the plan or state for each test run" "terraform test -verbose"
export extern "terraform test" [
    ...tf-ui-flags
    ...tf-var-flags
    -cloud-run(--cloud-run): string        # Execute tests remotely using HCP Terraform private module source
    -filter(--filter)*: path               # Run only specified .tftest.hcl test files
    -json(--json)                          # Output test run events in JSON format
    -junit-xml(--junit-xml): path          # Write JUnit XML test report to file
    -parallelism(--parallelism): int       # Limit concurrent operations within each test run block
    -test-directory(--test-directory): directory # Directory containing .tftest.hcl files (default: tests)
    -verbose(--verbose)                    # Print plan or state for each test run block
]

# Display current Terraform version, platform, and installed provider versions
@example "Output version information in JSON format" "terraform version -json"
export extern "terraform version" [
    -json(--json)                          # Output version information as JSON
    -no-color(--no-color)                  # Disable color output
]

# Manage isolated state workspaces for the current configuration
export extern "terraform workspace" []

# List all existing Terraform workspaces
export extern "terraform workspace list" [
    -no-color(--no-color)                  # Disable color output
]

# Switch to another existing Terraform workspace
@example "Select an existing workspace" "terraform workspace select <workspace_name>"
@example "Select a workspace, creating it if it doesn't exist" "terraform workspace select -or-create <workspace_name>"
export extern "terraform workspace select" [
    ...tf-lock-flags
    -or-create(--or-create)[=]: bool       # Create workspace automatically if it does not exist
    -no-color(--no-color)                  # Disable color output
    workspace: string@tf-workspaces.ws_name | string # Target workspace name
]

# Create and switch to a new Terraform workspace
@example "Create a new workspace" "terraform workspace new <workspace_name>"
export extern "terraform workspace new" [
    ...tf-lock-flags
    -state(--state): path                  # Copy an existing state file into the new workspace
    -no-color(--no-color)                  # Disable color output
    workspace: string                      # Name for the newly created workspace
]

# Delete an existing non-active Terraform workspace
@example "Delete a workspace" "terraform workspace delete <workspace_name>"
@example "Delete a workspace, even if it is tracking resources" "terraform workspace delete -force <workspace_name>"
export extern "terraform workspace delete" [
    ...tf-lock-flags
    -force(--force)                        # Delete workspace even if its state is non-empty
    -no-color(--no-color)                  # Disable color output
    workspace: string@tf-workspaces.ws_name | string # Workspace name to delete
]

# Print the name of the currently selected workspace
export extern "terraform workspace show" [
    -no-color(--no-color)                  # Disable color output
]

# Manage Terraform Stacks configurations (.tfcomponent.hcl / .tfdeploy.hcl)
export extern "terraform stacks" []

# Initialize a Terraform Stack directory and download component providers
export extern "terraform stacks init" [
    -upgrade(--upgrade)                    # Upgrade component modules and providers
    -json(--json)                          # Output initialization results in JSON
    -no-color(--no-color)                  # Disable color output
]

# Validate Terraform Stack component and deployment files
export extern "terraform stacks validate" [
    -json(--json)                          # Output validation diagnostics as JSON
    -no-color(--no-color)                  # Disable color output
]

# Format Terraform Stack .tfcomponent.hcl and .tfdeploy.hcl files
export extern "terraform stacks fmt" [
    -list(--list)[=]: bool                 # List unformatted stack files
    -write(--write)[=]: bool               # Write formatted stack files in place
    -diff(--diff)                          # Print formatting diffs
    -check(--check)                        # Exit non-zero if stack files need formatting
    -recursive(--recursive)                # Process subdirectories recursively
    ...target: path                        # Stack files or directories to format
]

# Lock provider hashes for a Terraform Stack configuration
export extern "terraform stacks providers-lock" [
    -platform(--platform)*: tf-lock-platform # Target OS_ARCH platform to lock
    -fs-mirror(--fs-mirror): directory     # Consult local filesystem provider mirror
    -net-mirror(--net-mirror): string      # Consult network provider mirror URL
    -no-color(--no-color)                  # Disable color output
]

# Show Terraform Stacks CLI plugin version
export extern "terraform stacks version" [
    -json(--json)                          # Output version as JSON
]

# Query remote cloud infrastructure using .tfquery.hcl list blocks
@example "Query and generate import blocks and resource configuration" "terraform query -generate-config-out <path_to_generated_tf>"
@example "Specify values for input variables defined in the query file" "terraform query -var '<name1>=<value1>' -var '<name2>=<value2>'"
@example "Specify values for input variables from a file" "terraform query -var-file <path_to_file_tfvars>"
@example "Output results in JSON format" "terraform query -json"
export extern "terraform query" [
    ...tf-ui-flags
    ...tf-var-flags
    -generate-config-out(--generate-config-out): path # Generate HCL import and resource blocks from query matches
    -json(--json)                          # Output query results as machine-readable JSON
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
