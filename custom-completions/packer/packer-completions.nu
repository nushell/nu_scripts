# Completions for HashiCorp Packer CLI (automated machine and container image builds from HCL2 templates)

const PKR_ON_ERROR = {
    cleanup: "Clean up provisioned temporary artifacts on build failure (default)"
    abort: "Exit immediately leaving temporary build resources intact for inspection"
    ask: "Prompt interactively whether to clean up, abort, or retry the failed step"
    run-cleanup-provisioner: "Abort keeping artifacts while still running error-cleanup-provisioner"
}

const PKR_CONFIG_TYPES = {
    hcl2: "Evaluate expressions using modern HCL2 template syntax"
    json: "Evaluate expressions using legacy JSON template engine"
}

# Parse input variable names from *.pkr.hcl and *.pkrvars.hcl files
def pkr-variables []: nothing -> table<var_name: string, description: string> {
    let tpl_files = (try { glob *.pkr.hcl } catch { [] })
    let from_tpl = ($tpl_files | each {|f|
        let base = ($f | path basename)
        try {
            open --raw $f
            | lines
            | parse --regex '^\s*variable\s+"(?<vname>[A-Za-z0-9_-]+)"'
            | each {|r| {var_name: $r.vname, description: $"Packer variable [($base)]"} }
        } catch { [] }
    } | flatten)

    let var_files = (try { glob *.pkrvars.hcl } catch { [] })
    let from_vars = ($var_files | each {|f|
        let base = ($f | path basename)
        try {
            open --raw $f
            | lines
            | parse --regex '^\s*(?<vname>[A-Za-z_][A-Za-z0-9_-]*)\s*='
            | each {|r| {var_name: $r.vname, description: $"Assigned in ($base)"} }
        } catch { [] }
    } | flatten)

    $from_tpl | append $from_vars | uniq-by var_name
}

# Discover *.pkrvars.hcl and *.pkrvars.json variable definition files
def pkr-var-files []: nothing -> table<file: string, description: string> {
    let hcl = (try { glob *.pkrvars.hcl } catch { [] })
    let jsn = (try { glob *.pkrvars.json } catch { [] })
    $hcl | append $jsn | each {|f|
        {file: ($f | path basename), description: "Packer variable definitions file"}
    } | uniq-by file
}

# Parse source "<builder>" "<name>" blocks and named build targets from *.pkr.hcl files
def pkr-targets []: nothing -> table<target: string, description: string> {
    let tpl_files = (try { glob *.pkr.hcl } catch { [] })
    $tpl_files | each {|f|
        let base = ($f | path basename)
        let lines = (try { open --raw $f | lines } catch { [] })
        let sources = ($lines
            | parse --regex '^\s*source\s+"(?<btype>[A-Za-z0-9_-]+)"\s+"(?<bname>[A-Za-z0-9_-]+)"'
            | each {|r|
                [
                    {target: $"($r.btype).($r.bname)", description: $"Source ($r.btype) [($base)]"}
                    {target: $"source.($r.btype).($r.bname)", description: $"HCL2 source ref [($base)]"}
                ]
            } | flatten)
        let named_refs = ($lines
            | parse --regex '"(?<sref>source\.[A-Za-z0-9_-]+\.[A-Za-z0-9_-]+)"'
            | each {|r| {target: $r.sref, description: $"Build source target [($base)]"} })
        $sources | append $named_refs
    } | flatten | uniq-by target
}

# Discover Packer template files (*.pkr.hcl, *.pkr.json) and current directory
@refresh 10sec
def pkr-templates []: nothing -> table<tpl: string, description: string> {
    let hcl = (try { glob *.pkr.hcl } catch { [] })
    let jsn = (try { glob *.pkr.json } catch { [] })
    let files = ($hcl | append $jsn | each {|f|
        {tpl: ($f | path basename), description: "Packer template file"}
    })
    [{tpl: ".", description: "Current Packer template directory"}] | append $files | uniq-by tpl
}

# Parse required_plugins source addresses from *.pkr.hcl files
def pkr-plugins []: nothing -> table<plugin_src: string, description: string> {
    let tpl_files = (try { glob *.pkr.hcl } catch { [] })
    $tpl_files | each {|f|
        let base = ($f | path basename)
        try {
            open --raw $f
            | lines
            | parse --regex '^\s*source\s*=\s*"(?<psrc>github\.com/[^"]+)"'
            | each {|r| {plugin_src: $r.psrc, description: $"Required plugin [($base)]"} }
        } catch { [] }
    } | flatten | uniq-by plugin_src
}

type pkr-var-assign = [var_name: string@pkr-variables.var_name | string "=" value: text]
type pkr-target-list = list<string@pkr-targets.target | string>
type pkr-template-arg = string@pkr-templates.tpl | path

# Shared variable and target filtering flags across Packer commands
type pkr-common-eval-flags = (
    -var(--var)*: pkr-var-assign               # Set a template input variable (key=value)
    -var-file(--var-file)*: string@pkr-var-files.file | path # Load template variables from .pkrvars.hcl or JSON
    -only(--only): pkr-target-list             # Comma-separated list of build/source targets to include
    -except(--except): pkr-target-list         # Comma-separated list of build/source targets to skip
    -machine-readable(--machine-readable)      # Produce comma-delimited machine-readable output
    -use-sequential-evaluation(--use-sequential-evaluation) # Use sequential HCL2 evaluation engine
)

# Build automated machine and container images for multiple platforms from a single HCL2 configuration
export extern packer [
    -help(--help -h)                           # Show Packer CLI usage help
    -version(--version -v)                     # Print Packer version
    -machine-readable(--machine-readable)      # Emit machine-readable version or command output
]

# Install missing or upgraded Packer plugins declared in required_plugins blocks
export extern "packer init" [
    -upgrade(--upgrade)                        # Upgrade already-installed plugins to latest matching constraints
    -force(--force)                            # Force reinstallation of plugins even if already present
    -machine-readable(--machine-readable)      # Produce machine-readable output
    target: pkr-template-arg                   # Packer HCL2 template file or directory
]

# Execute parallel image builds defined in a Packer template file or directory
@example "Build an image" "packer build <path_to_config_json>"
export extern "packer build" [
    ...pkr-common-eval-flags
    -color(--color)[=]: bool                   # Enable or disable ANSI colored build output
    -debug(--debug)                            # Enable debug mode: sequential builds pausing between each step
    -force(--force)                            # Force build to overwrite existing output artifacts
    -on-error(--on-error): string@$PKR_ON_ERROR # Action on build failure
    -parallel-builds(--parallel-builds): int   # Limit maximum number of builds executing in parallel
    -timestamp-ui(--timestamp-ui)              # Prefix every UI output line with an RFC3339 timestamp
    -warn-on-undeclared-var(--warn-on-undeclared-var) # Warn when -var or -var-file defines undeclared variables
    target: pkr-template-arg                   # Packer template file or directory to build
]

# Validate syntax, variables, builders, and provisioners of a Packer template
@example "Check the syntax of a Packer image config" "packer validate <path_to_config_json>"
export extern "packer validate" [
    ...pkr-common-eval-flags
    -syntax-only(--syntax-only)                # Check HCL2/JSON grammar only without verifying builder configuration
    -evaluate-datasources(--evaluate-datasources) # Evaluate data source blocks during HCL2 validation
    -no-warn-undeclared-vars(--no-warn-undeclared-vars) # Suppress warnings for undeclared input variables
    target: pkr-template-arg                   # Packer template file or directory to validate
]

# Rewrite Packer HCL2 configuration files to canonical format
@example "Format a Packer image config" "packer fmt <path_to_config_pkr_hcl>"
export extern "packer fmt" [
    -check(--check)                            # Check if files are formatted and return non-zero exit code if not
    -diff(--diff)                              # Display diffs of formatting changes
    -write(--write)[=]: bool                   # Overwrite HCL2 files in place with formatted output
    -recursive(--recursive)                    # Also format .pkr.hcl and .pkrvars.hcl files in subdirectories
    target?: pkr-template-arg                  # Template file or directory to format (defaults to .)
]

# Inspect variables, locals, sources, builders, and provisioners declared in a Packer template
export extern "packer inspect" [
    -machine-readable(--machine-readable)      # Output template components in machine-readable format
    -use-sequential-evaluation(--use-sequential-evaluation) # Use sequential evaluation order for locals/datasources
    target: pkr-template-arg                   # Packer template file or directory to inspect
]

# Open an interactive REPL console to test Packer HCL2 interpolations and variables
export extern "packer console" [
    -var(--var)*: pkr-var-assign               # Set a template input variable (key=value)
    -var-file(--var-file)*: string@pkr-var-files.file | path # Load template variables from file
    -config-type(--config-type): string@$PKR_CONFIG_TYPES # Template engine mode (hcl2 or json)
    -use-sequential-evaluation(--use-sequential-evaluation) # Evaluate HCL2 blocks sequentially
    target?: pkr-template-arg                  # Optional template file or directory providing context
]

# Transform a legacy JSON Packer template into an HCL2 .pkr.hcl configuration file
export extern "packer hcl2_upgrade" [
    -output-file(--output-file): path          # Destination path for upgraded .pkr.hcl file
    -with-annotations(--with-annotations)      # Include explanatory migration comments in generated HCL2
    template: path                             # Legacy JSON Packer template file to upgrade
]

# Upgrade legacy JSON templates to account for backwards-incompatible Packer changes
export extern "packer fix" [
    -validate(--validate)[=]: bool             # Validate the fixed JSON template before outputting (default: true)
    template: path                             # Legacy JSON Packer template file to fix
]

# Manage external Packer builder, provisioner, post-processor, and datasource plugins
export extern "packer plugins" []

# Download and install a Packer plugin binary matching the given source address and version constraint
export extern "packer plugins install" [
    -path(--path): path                        # Install a locally compiled plugin binary instead of downloading
    -force(--force)                            # Overwrite plugin binary even if requested version is installed
    plugin: string@pkr-plugins.plugin_src | string # Plugin source address (e.g. github.com/hashicorp/amazon)
    version_constraint?: string                # Optional SemVer constraint (e.g. ">= 1.2.0")
]

# List all Packer plugin binaries currently installed in PACKER_PLUGIN_PATH
export extern "packer plugins installed" [
]

# Remove installed Packer plugin binaries matching a source address
export extern "packer plugins remove" [
    plugin: string@pkr-plugins.plugin_src | string # Plugin source address to remove
    version?: string                           # Optional specific version string to remove
]

# List plugins required by a Packer HCL2 template or directory
export extern "packer plugins required" [
    target: pkr-template-arg                   # Packer template file or directory to scan
]

# Print the current Packer version
export extern "packer version" [
    -machine-readable(--machine-readable)      # Output version information in machine-readable format
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
