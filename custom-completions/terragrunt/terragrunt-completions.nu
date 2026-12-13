# Completions for Terragrunt CLI (orchestration wrapper for OpenTofu/Terraform units, stacks, and DAGs)

const TG_LOG_LEVELS = {
    options: {case_sensitive: false}
    completions: {
        trace: "Verbose trace diagnostics including internal HCL evaluation"
        debug: "Detailed debugging messages"
        info: "Standard informational progress output"
        warn: "Warning messages only"
        error: "Error messages only"
        stdout: "Forward raw stdout without Terragrunt log chrome"
    }
}

const TG_LOG_FORMATS = {
    pretty: "Human-friendly colored log output with unit prefixes"
    bare: "Minimal plain log output without timestamps"
    json: "Structured JSON log lines"
    key-value: "Structured key=value logfmt output"
}

const TG_LIST_FORMATS = {
    text: "Compact plain-text list of discovered units"
    tree: "Hierarchical directory and dependency tree"
    long: "Detailed columns with path, kind, and dependencies"
    dot: "Graphviz DOT dependency representation"
}

const TG_STRICT_CONTROLS = {
    all: "Enable every Terragrunt strict-mode deprecation control"
    cli-redesign: "Disallow deprecated pre-redesign CLI commands"
    deprecated-flags: "Disallow legacy --terragrunt-* flag aliases"
    root-terragrunt-hcl: "Disallow root terragrunt.hcl named terragrunt.hcl"
    default-command: "Require explicit run subcommand for forwarded commands"
}

# Parse feature blocks from terragrunt.hcl and root.hcl
def tg-features []: nothing -> table<feat_name: string, description: string> {
    let files = ((try { glob *.hcl } catch { [] }))
    $files | each {|f|
        let base = ($f | path basename)
        try {
            open --raw $f
            | lines
            | parse --regex '^\s*feature\s+"(?<fname>[A-Za-z0-9_-]+)"'
            | each {|r| {feat_name: $r.fname, description: $"Feature flag [($base)]"} }
        } catch { [] }
    } | flatten | uniq-by feat_name
}

# Parse unit and stack blocks from terragrunt.stack.hcl and discover child unit directories
def tg-units []: nothing -> table<unit_name: string, description: string> {
    let stack_blocks = (if ("terragrunt.stack.hcl" | path exists) {
        try {
            open --raw "terragrunt.stack.hcl"
            | lines
            | parse --regex '^\s*(?<kind>unit|stack)\s+"(?<uname>[A-Za-z0-9_-]+)"'
            | each {|r| {unit_name: $r.uname, description: $"Declared ($r.kind) [terragrunt.stack.hcl]"} }
        } catch { [] }
    } else { [] })

    let child_hcl = (try { glob */terragrunt.hcl } catch { [] })
    let child_dirs = ($child_hcl | each {|p|
        let d = ($p | path dirname | path basename)
        {unit_name: $d, description: $"Unit directory [($d)/terragrunt.hcl]"}
    })

    $stack_blocks | append $child_dirs | uniq-by unit_name
}

# Parse dependency names from terragrunt.hcl
@refresh --watch [terragrunt.hcl]
def tg-dependencies []: nothing -> table<dep_name: string, description: string> {
    if ("terragrunt.hcl" | path exists) {
        try {
            open --raw "terragrunt.hcl"
            | lines
            | parse --regex '^\s*dependency\s+"(?<dname>[A-Za-z0-9_-]+)"'
            | each {|r| {dep_name: $r.dname, description: "Dependency block (terragrunt.hcl)"} }
            | uniq-by dep_name
        } catch { [] }
    } else { [] }
}

# Parse input variables from terragrunt.hcl inputs block and *.tf / *.tofu variable declarations
def tg-variables []: nothing -> table<var_name: string, description: string> {
    let hcl_files = ((try { glob *.tf } catch { [] }) | append (try { glob *.tofu } catch { [] }))
    let tf_vars = ($hcl_files | each {|f|
        let base = ($f | path basename)
        try {
            open --raw $f
            | lines
            | parse --regex '^\s*variable\s+"(?<vname>[A-Za-z0-9_-]+)"'
            | each {|r| {var_name: $r.vname, description: $"Input variable [($base)]"} }
        } catch { [] }
    } | flatten)

    let tg_vars = (if ("terragrunt.hcl" | path exists) {
        try {
            open --raw "terragrunt.hcl"
            | lines
            | parse --regex '^\s*(?<vname>[A-Za-z_][A-Za-z0-9_-]*)\s*='
            | where {|r| $r.vname not-in ["source", "config_path", "include", "path", "expose", "merge_strategy", "skip"] }
            | each {|r| {var_name: $r.vname, description: "Input key (terragrunt.hcl)"} }
        } catch { [] }
    } else { [] })

    $tf_vars | append $tg_vars | uniq-by var_name
}

# Parse resource, data, and module addresses in the active unit directory
def tg-addresses []: nothing -> table<addr: string, description: string> {
    let files = ((try { glob *.tf } catch { [] }) | append (try { glob *.tofu } catch { [] }))
    $files | each {|f|
        let base = ($f | path basename)
        let lines = (try { open --raw $f | lines } catch { [] })
        let res = ($lines
            | parse --regex '^\s*(?<block>resource|data)\s+"(?<btype>[A-Za-z0-9_-]+)"\s+"(?<bname>[A-Za-z0-9_-]+)"'
            | each {|r|
                if $r.block == "resource" {
                    {addr: $"($r.btype).($r.bname)", description: $"Resource [($base)]"}
                } else {
                    {addr: $"data.($r.btype).($r.bname)", description: $"Data source [($base)]"}
                }
            })
        let mods = ($lines
            | parse --regex '^\s*module\s+"(?<mname>[A-Za-z0-9_-]+)"'
            | each {|r| {addr: $"module.($r.mname)", description: $"Module [($base)]"} })
        $res | append $mods
    } | flatten | uniq-by addr
}

type tg-feature-assign = [feat_name: string@tg-features.feat_name | string "=" value: text]
type tg-source-map = [source_url: string "=" local_path: text]
type tg-var-assign = [var_name: string@tg-variables.var_name | string "=" value: text]
type tg-addr = string@tg-addresses.addr | string

# DAG queue and unit filtering flags
type tg-queue-flags = (
    --queue-exclude-dir(--terragrunt-exclude-dir)*: directory # Unix glob of unit directories to exclude from queue
    --queue-include-dir(--terragrunt-include-dir)*: directory # Unix glob of unit directories to include in queue
    --queue-strict-include(--terragrunt-strict-include)       # Only process units matched by --queue-include-dir
    --queue-ignore-dag-order(--terragrunt-ignore-dependency-order) # Execute units without waiting on DAG dependencies
    --queue-ignore-errors(--terragrunt-ignore-dependency-errors)   # Continue running queue even if dependency units fail
    --queue-exclude-external(--terragrunt-ignore-external-dependencies) # Ignore dependencies outside working directory
    --queue-include-external(--terragrunt-include-external-dependencies) # Include external dependencies in run queue
    --queue-include-units-reading*: path                      # Include any units reading the specified HCL/var file
    --queue-construct-as: string                              # Build execution queue as if running given command
    --parallelism(--terragrunt-parallelism): int              # Maximum number of units to execute concurrently
)

# Terragrunt local provider cache server flags
type tg-provider-cache-flags = (
    --provider-cache(--terragrunt-provider-cache)             # Enable Terragrunt provider cache server
    --provider-cache-dir(--terragrunt-provider-cache-dir): directory # Directory storing cached provider binaries
    --provider-cache-hostname(--terragrunt-provider-cache-hostname): string # Bind hostname for local provider cache
    --provider-cache-port(--terragrunt-provider-cache-port): int # Bind port for local provider cache
    --provider-cache-token(--terragrunt-provider-cache-token): string # Authentication token for provider cache server
    --provider-cache-registry-names(--terragrunt-provider-cache-registry-names)*: string # Registry hostnames to proxy
)

# Forwarded OpenTofu/Terraform planning and variable flags
type tg-tf-plan-flags = (
    -var(--var)*: tg-var-assign                               # Set an input variable (key=value)
    -var-file(--var-file)*: path                              # Load variable values from a file
    -target(--target)*: tg-addr                               # Limit operation to specific resource or module address
    -replace(--replace)*: tg-addr                             # Force replacement of specific resource address
    -exclude(--exclude)*: tg-addr                             # Exclude resource or module address (OpenTofu)
    -lock(--lock)[=]: bool                                    # Hold state lock during operation
    -lock-timeout(--lock-timeout): string                     # Duration to retry state lock
    -input(--input)[=]: bool                                  # Ask for interactive input if unset
    -parallelism: int                                         # Concurrent resource operations inside OpenTofu/Terraform
    -refresh(--refresh)[=]: bool                              # Refresh state prior to diffing
    -refresh-only(--refresh-only)                             # Update state only without modifying infrastructure
    -compact-warnings(--compact-warnings)                     # Compact warning display
    -json(--json)                                             # Machine-readable JSON output
    -no-color                                                 # Disable color in underlying IaC binary
)

# Orchestrate OpenTofu and Terraform units, stacks, backends, and dependency DAGs
@global
export extern terragrunt [
    --working-dir(--terragrunt-working-dir): directory@cwd    # Directory where Terragrunt executes commands
    --config(--terragrunt-config): path                       # Path to the Terragrunt config file (default: terragrunt.hcl)
    --log-level(--terragrunt-log-level): string@$TG_LOG_LEVELS # Logging verbosity level
    --log-format(--terragrunt-log-format): string@$TG_LOG_FORMATS # Log output formatting style
    --log-disable(--terragrunt-disable-log-formatting)        # Disable Terragrunt log formatting
    --log-show-abs-paths                                      # Render absolute file paths in log output
    --no-color(--terragrunt-no-color)                         # Disable ANSI color output
    --non-interactive(--terragrunt-non-interactive)           # Assume yes on interactive Terragrunt prompts
    --tf-path(--terragrunt-tfpath): path                      # Path to OpenTofu or Terraform executable
    --tf-forward-stdout(--terragrunt-forward-tf-stdout)       # Forward OpenTofu/Terraform stdout directly
    --feature(--terragrunt-feature)*: tg-feature-assign       # Set feature flag override (name=value)
    --download-dir(--terragrunt-download-dir): directory      # Directory where remote Terraform modules are downloaded
    --source(--terragrunt-source): string                     # Override module source URL or local directory path
    --source-map(--terragrunt-source-map)*: tg-source-map     # Replace module source URL prefix with local path
    --source-update(--terragrunt-source-update)               # Clean download cache and re-fetch module sources
    --auth-provider-cmd(--terragrunt-auth-provider-cmd): string # Command returning dynamic cloud credentials JSON
    --iam-assume-role(--terragrunt-iam-role): string          # AWS IAM role ARN to assume prior to execution
    --iam-assume-role-duration(--terragrunt-iam-assume-role-duration): int # STS session duration in seconds
    --iam-assume-role-session-name(--terragrunt-iam-assume-role-session-name): string # STS role session name
    --iam-assume-role-web-identity-token(--terragrunt-iam-web-identity-token): string # OIDC web identity token or file
    --inputs-debug(--terragrunt-debug)                        # Write terragrunt-debug.tfvars.json for debugging inputs
    --use-partial-parse-config-cache(--terragrunt-use-partial-parse-config-cache) # Cache partially parsed HCL configs
    --backend-bootstrap(--terragrunt-backend-bootstrap)       # Automatically provision remote state backend resources
    --disable-bucket-update(--terragrunt-disable-bucket-update) # Skip updating remote state S3/GCS bucket settings
    --strict-mode                                             # Enable strict mode turning deprecations into errors
    --strict-control*: string@$TG_STRICT_CONTROLS | string   # Enable specific strict-mode deprecation controls
    --help(-h)                                                # Show Terragrunt help
    --version(-v)                                             # Show Terragrunt version
]

# Execute an OpenTofu/Terraform command against a single unit or across the DAG (--all / --graph)
@example "Build or change infrastructure from a tree of Terragrunt modules (stack)" "terragrunt run --all apply"
export extern "terragrunt run" [
    ...tg-queue-flags
    ...tg-provider-cache-flags
    --all(-a)                                                 # Run command across all discovered units in DAG order
    --graph(-g)                                               # Run command across dependency graph of target unit
    --report-file: path                                       # Write execution summary report to file
    --report-format: string@[json csv]                        # Format for execution summary report
    ...tf_args: string@(argv-of terraform)                    # OpenTofu or Terraform command and flags to run
]

# Classic command to run an OpenTofu/Terraform command across all units in the DAG
export extern "terragrunt run-all" [
    ...tg-queue-flags
    ...tg-provider-cache-flags
    ...tf_args: string@(argv-of terraform)                    # OpenTofu or Terraform command and flags to run
]

# Classic shorthand to run plan across all Terragrunt units in the DAG
export extern "terragrunt plan-all" [
    ...tg-queue-flags
    ...tg-provider-cache-flags
    ...tg-tf-plan-flags
    -destroy(--destroy)                                       # Plan destruction across all units
    -detailed-exitcode(--detailed-exitcode)                   # Return exit code 2 when diffs exist
    -out(--out): path                                         # Save unit plan files
]

# Classic shorthand to run apply across all Terragrunt units in the DAG
export extern "terragrunt apply-all" [
    ...tg-queue-flags
    ...tg-provider-cache-flags
    ...tg-tf-plan-flags
    -auto-approve(--auto-approve)                             # Skip interactive approval prompts
]

# Classic shorthand to run destroy across all Terragrunt units in reverse DAG order
export extern "terragrunt destroy-all" [
    ...tg-queue-flags
    ...tg-provider-cache-flags
    ...tg-tf-plan-flags
    -auto-approve(--auto-approve)                             # Skip interactive approval prompts
]

# Classic shorthand to read outputs across all Terragrunt units
export extern "terragrunt output-all" [
    ...tg-queue-flags
    (-json(--json) | -raw(--raw))?                            # Output format
    name?: string                                             # Optional output variable name
]

# Classic shorthand to validate all Terragrunt units in the DAG
export extern "terragrunt validate-all" [
    ...tg-queue-flags
    ...tg-provider-cache-flags
    -json(--json)                                             # Emit validation results in JSON
]

# Manage explicit multi-unit stacks defined in terragrunt.stack.hcl
export extern "terragrunt stack" []

# Generate unit directories from terragrunt.stack.hcl into .terragrunt-stack
export extern "terragrunt stack generate" [
    --no-stack-clean                                          # Keep stale generated directories in .terragrunt-stack
    --source-update                                           # Re-fetch remote unit templates before generating
]

# Generate and run an OpenTofu/Terraform command across units in terragrunt.stack.hcl
export extern "terragrunt stack run" [
    ...tg-queue-flags
    ...tg-provider-cache-flags
    --no-stack-generate                                       # Skip regenerating .terragrunt-stack prior to run
    ...tf_args: string@(argv-of terraform)                    # OpenTofu or Terraform command and arguments
]

# Aggregate outputs from generated units in a Terragrunt stack
export extern "terragrunt stack output" [
    --format: string@[raw json hcl]                           # Output rendering format
    unit?: string@tg-units.unit_name | string                 # Optional stack unit name to query
]

# Remove the generated .terragrunt-stack directory
export extern "terragrunt stack clean" [
]

# Format and validate Terragrunt HCL configuration files
export extern "terragrunt hcl" []

# Recursively format Terragrunt .hcl files to canonical style
export extern "terragrunt hcl fmt" [
    --check                                                   # Check formatting without modifying files (exit non-zero)
    --diff                                                    # Display unified diff of formatting changes
    --stdin                                                   # Format HCL read from standard input to stdout
    --file*: path                                             # Specific .hcl files to format
    --exclude-dir*: directory                                 # Directories to skip when scanning for .hcl files
]

# Validate syntax and input alignment across Terragrunt .hcl files
export extern "terragrunt hcl validate" [
    ...tg-queue-flags
    --inputs                                                  # Check unit inputs against OpenTofu/Terraform variables
    --strict-inputs                                           # Fail when unused inputs are passed to a unit
    --show-config-path                                        # Print only file paths of invalid HCL configs
    --json                                                    # Output validation diagnostics as JSON
]

# Legacy command alias for terragrunt hcl fmt
export extern "terragrunt hclfmt" [
    --check(--terragrunt-check)                               # Check formatting without writing changes
    --diff(--terragrunt-diff)                                 # Show formatting diff
    --stdin(--terragrunt-hclfmt-stdin)                        # Read HCL from stdin
    --file(--terragrunt-hclfmt-file)*: path                   # Format specific .hcl file
    --exclude-dir(--terragrunt-hclfmt-exclude-dir)*: directory # Exclude directory from recursive formatting
]

# Legacy command alias for terragrunt hcl validate
export extern "terragrunt hclvalidate" [
    --show-config-path(--terragrunt-hclvalidate-show-config-path) # Print invalid config paths only
    --json(--terragrunt-hclvalidate-json)                     # Output JSON diagnostics
]

# Inspect and visualize the Terragrunt Directed Acyclic Graph (DAG)
export extern "terragrunt dag" []

# Output a Graphviz DOT graph of dependencies between Terragrunt units
export extern "terragrunt dag graph" [
    ...tg-queue-flags
]

# Legacy command alias for terragrunt dag graph
export extern "terragrunt graph-dependencies" [
    ...tg-queue-flags
]

# Manage remote state backend storage resources (S3, DynamoDB, GCS)
export extern "terragrunt backend" []

# Provision remote state storage bucket and lock table declared in remote_state
export extern "terragrunt backend bootstrap" [
    ...tg-queue-flags
    --all(-a)                                                 # Bootstrap remote backends across all discovered units
]

# Delete remote state object for a unit from backend storage
export extern "terragrunt backend delete" [
    ...tg-queue-flags
    --all(-a)                                                 # Delete remote state across all matched units
    --force                                                   # Delete non-empty or unversioned remote state bucket/object
]

# Migrate remote state safely from one Terragrunt unit path to another
export extern "terragrunt backend migrate" [
    --force                                                   # Overwrite destination state even if non-empty
    src_unit: directory                                       # Source Terragrunt unit directory
    dst_unit: directory                                       # Destination Terragrunt unit directory
]

# Launch interactive TUI catalog browser for scaffolding modules
export extern "terragrunt catalog" [
    repo_url?: string                                         # Git repository URL of module catalog
]

# Generate a new terragrunt.hcl file from an OpenTofu/Terraform module URL
export extern "terragrunt scaffold" [
    --var*: [key: string "=" value: text]            # Template variable for boilerplate generation
    --var-file*: path                                         # YAML variable file for boilerplate generation
    --no-include-root                                         # Omit root include block from generated terragrunt.hcl
    --root-file-name: string                                  # Name of root HCL file to include (e.g. root.hcl)
    --output-folder: directory                                # Destination folder for generated terragrunt.hcl
    module_url?: string                                       # Source module URL or catalog identifier
    ...template_url: string                                   # Optional custom boilerplate template URL
]

# Inspect resolved Terragrunt runtime configuration and strict mode controls
export extern "terragrunt info" []

# Print JSON metadata describing resolved paths, IAM role, and binary settings
export extern "terragrunt info print" [
]

# List available Terragrunt strict-mode controls and their current activation state
export extern "terragrunt info strict" [
]

# Legacy command alias for terragrunt info print
export extern "terragrunt terragrunt-info" [
]

# Render a fully evaluated terragrunt.hcl configuration as HCL or JSON
export extern "terragrunt render" [
    ...tg-queue-flags
    --all(-a)                                                 # Render evaluated configuration across all units
    (--json | --hcl)?                                         # Output format (JSON or evaluated HCL)
    --write(-w)                                               # Write rendered output to disk in each unit directory
    --out: path                                               # Path for rendered output file
    --with-metadata                                           # Include provenance metadata for every rendered attribute
    --disable-dependent-modules                               # Skip resolving dependent modules map
]

# Legacy command alias for terragrunt render --json --write
export extern "terragrunt render-json" [
    ...tg-queue-flags
    --out(--terragrunt-json-out): path                        # Output path for rendered terragrunt_rendered.json
    --with-metadata                                           # Include attribute metadata in JSON output
    --disable-dependent-modules(--terragrunt-json-disable-dependent-modules) # Skip dependent modules resolution
]

# Discover Terragrunt units and stacks under the working directory
export extern "terragrunt find" [
    --json                                                    # Output discovered configurations as JSON array
    --dag                                                     # Sort discovered units in topological DAG order
    --hidden                                                  # Include units inside hidden dot-directories
    --dependencies                                            # Include resolved dependency paths for each item
    --external                                                # Include external dependencies outside working directory
    --exclude                                                 # Include resolved exclude block rules in output
    --include                                                 # Include resolved include block paths in output
    --reading*: path                                          # Filter to units that read the given file path
    --queue-construct-as: string                              # Filter units as constructed for given command
]

# List discovered Terragrunt units and stacks as text, table, tree, or DOT
export extern "terragrunt list" [
    --format: string@$TG_LIST_FORMATS                         # Output presentation format
    --dag                                                     # Sort units in topological DAG execution order
    --hidden                                                  # Include units inside hidden dot-directories
    --dependencies                                            # Display unit dependencies
    --external                                                # Include external dependencies
    --long(-l)                                                # Use detailed multi-column table format
    --tree(-T)                                                # Render units in a visual tree layout
    --queue-construct-as: string                              # Filter units as constructed for given command
]

# Execute an arbitrary command with Terragrunt's resolved environment, hooks, and IAM credentials
export extern "terragrunt exec" [
    --in-download-dir                                         # Execute target command inside downloaded module cache dir
    --                                                        # Separator before external command
    ...cmd: string@command                                    # External command and arguments to run
]

# Forwarded init command to initialize the active Terragrunt unit
export extern "terragrunt init" [
    ...tg-provider-cache-flags
    -backend(--backend)[=]: bool                              # Configure backend
    -backend-config(--backend-config)*: path | [k: string "=" v: text] # Backend configuration
    -reconfigure(--reconfigure)                               # Reconfigure backend ignoring saved state
    -migrate-state(--migrate-state)                           # Migrate state to reconfigured backend
    -upgrade(--upgrade)[=]: bool                              # Upgrade modules and providers
    -no-color                                                 # Disable color output
]

# Forwarded plan command for the active Terragrunt unit
export extern "terragrunt plan" [
    ...tg-provider-cache-flags
    ...tg-tf-plan-flags
    -destroy(--destroy)                                       # Generate a destroy plan
    -detailed-exitcode(--detailed-exitcode)                   # Return exit code 2 if changes are planned
    -out(--out): path                                         # Save generated plan to file
]

# Forwarded apply command for the active Terragrunt unit
export extern "terragrunt apply" [
    ...tg-provider-cache-flags
    ...tg-tf-plan-flags
    -auto-approve(--auto-approve)                             # Skip interactive confirmation
    -destroy(--destroy)                                       # Destroy managed infrastructure
    plan_file?: path                                          # Optional saved plan file to apply
]

# Forwarded destroy command for the active Terragrunt unit
export extern "terragrunt destroy" [
    ...tg-provider-cache-flags
    ...tg-tf-plan-flags
    -auto-approve(--auto-approve)                             # Skip interactive confirmation
]

# Forwarded validate command for the active Terragrunt unit
export extern "terragrunt validate" [
    -json(--json)                                             # Output validation results in JSON
    -no-color                                                 # Disable color output
]

# Forwarded output command for the active Terragrunt unit
export extern "terragrunt output" [
    (-json(--json) | -raw(--raw))?                            # Output format
    -state(--state): path                                     # State file path
    name?: string                                             # Output variable name
]

# Forwarded state management commands for the active Terragrunt unit
export extern "terragrunt state" [
    ...args: string                                           # State subcommand and arguments
]

# Forwarded import command for the active Terragrunt unit
export extern "terragrunt import" [
    ...tg-tf-plan-flags
    address: tg-addr                                          # Target resource address
    id: string                                                # Remote cloud object ID
]

# Forwarded force-unlock command for the active Terragrunt unit
export extern "terragrunt force-unlock" [
    -force(--force)                                           # Unlock without interactive prompt
    lock_id: string                                           # Lock ID to release
]

# Forwarded refresh command for the active Terragrunt unit
export extern "terragrunt refresh" [
    ...tg-tf-plan-flags
]

# Forwarded show command for the active Terragrunt unit
export extern "terragrunt show" [
    -json(--json)                                             # Render state or plan as JSON
    -no-color                                                 # Disable color output
    path?: path                                               # Optional plan or state file
]

# Forwarded providers command for the active Terragrunt unit
export extern "terragrunt providers" [
    ...args: string                                           # Providers subcommand and flags
]

# Forwarded workspace command for the active Terragrunt unit
export extern "terragrunt workspace" [
    ...args: string                                           # Workspace subcommand and flags
]

# Forwarded fmt command for HCL/Terraform files
export extern "terragrunt fmt" [
    -check(--check)                                           # Check formatting
    -diff(--diff)                                             # Show formatting diffs
    -recursive(--recursive)                                   # Format subdirectories recursively
    ...target: path                                           # Target files or directories
]

# Forwarded console command for the active Terragrunt unit
export extern "terragrunt console" [
    -var(--var)*: tg-var-assign                               # Set variable override
    -var-file(--var-file)*: path                              # Variable definitions file
]

# Forwarded test command for the active Terragrunt unit
export extern "terragrunt test" [
    -filter(--filter)*: path                                  # Filter test files
    -verbose(--verbose)                                       # Print detailed run plans
    -json(--json)                                             # JSON test output
]

# Print Terragrunt version information
export extern "terragrunt version" [
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
