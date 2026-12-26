# Completions for Pulumi infrastructure-as-code CLI

const PULUMI_COLORS = {
  options: {case_sensitive: false}
  completions: {
    auto: "Colorize output when attached to a terminal"
    always: "Always colorize output"
    never: "Never colorize output"
    raw: "Emit raw control characters without formatting"
  }
}

const PULUMI_TEMPLATES = {
  aws-typescript: "Minimal AWS TypeScript Pulumi program"
  aws-python: "Minimal AWS Python Pulumi program"
  aws-go: "Minimal AWS Go Pulumi program"
  aws-yaml: "Minimal AWS Pulumi YAML program"
  aws-csharp: "Minimal AWS C# Pulumi program"
  azure-typescript: "Minimal Azure Native TypeScript Pulumi program"
  azure-python: "Minimal Azure Native Python Pulumi program"
  azure-go: "Minimal Azure Native Go Pulumi program"
  gcp-typescript: "Minimal Google Cloud TypeScript Pulumi program"
  gcp-python: "Minimal Google Cloud Python Pulumi program"
  gcp-go: "Minimal Google Cloud Go Pulumi program"
  kubernetes-typescript: "Minimal Kubernetes TypeScript Pulumi program"
  kubernetes-python: "Minimal Kubernetes Python Pulumi program"
  kubernetes-go: "Minimal Kubernetes Go Pulumi program"
  kubernetes-yaml: "Minimal Kubernetes Pulumi YAML program"
  typescript: "Minimal TypeScript Pulumi program"
  python: "Minimal Python Pulumi program"
  go: "Minimal Go Pulumi program"
  yaml: "Minimal Pulumi YAML program"
  csharp: "Minimal C# Pulumi program"
  java: "Minimal Java Pulumi program"
}

const PULUMI_LANGUAGES = {
  options: {case_sensitive: false}
  completions: {
    typescript: "TypeScript / Node.js SDK"
    nodejs: "Node.js / TypeScript SDK"
    python: "Python SDK"
    go: "Go SDK"
    dotnet: ".NET / C# SDK"
    csharp: "C# SDK"
    java: "Java SDK"
    yaml: "Pulumi YAML"
    pcl: "Pulumi Configuration Language"
  }
}

const PULUMI_CONVERT_SOURCES = {
  options: {case_sensitive: false}
  completions: {
    terraform: "HashiCorp Terraform HCL configuration"
    yaml: "Pulumi YAML configuration"
    arm: "Azure Resource Manager template"
    bicep: "Azure Bicep configuration"
    cloudformation: "AWS CloudFormation template"
    kubernetes: "Kubernetes YAML manifests"
    pcl: "Pulumi Configuration Language"
  }
}

const PULUMI_PLUGIN_KINDS = {
  options: {case_sensitive: false}
  completions: {
    resource: "Resource provider plugin"
    language: "Language host plugin"
    analyzer: "Policy analyzer plugin"
    converter: "Program/schema converter plugin"
    tool: "Auxiliary tool plugin"
  }
}

const PULUMI_SECRETS_PROVIDERS = {
  default: "Default Pulumi Cloud or service secrets provider"
  passphrase: "Local passphrase-derived symmetric encryption"
  awskms: "AWS KMS key URI (awskms://...)"
  azurekeyvault: "Azure Key Vault key URI (azurekeyvault://...)"
  gcpkms: "Google Cloud KMS key URI (gcpkms://...)"
  hashivault: "HashiCorp Vault transit key URI (hashivault://...)"
}

const PULUMI_ORG_SEARCH_FORMATS = {
  options: {case_sensitive: false}
  completions: {
    table: "Human-readable tabular summary"
    json: "JSON array of matching resources"
    yaml: "YAML list of matching resources"
    csv: "Comma-separated values"
  }
}

const PULUMI_ESC_FORMATS = {
  options: {case_sensitive: false}
  completions: {
    yaml: "YAML document output"
    json: "JSON document output"
    detailed: "Detailed value provenance output"
    dotenv: "Dotenv KEY=VALUE pairs"
    shell: "POSIX shell export statements"
  }
}

const PULUMI_CONFIG_TYPES = {
  options: {case_sensitive: false}
  completions: {
    string: "String scalar config value"
    int: "Integer scalar config value"
    bool: "Boolean scalar config value"
    object: "Structured object config value"
    array: "Array config value"
  }
}

# Discover Pulumi stack names from Pulumi.<stack>.yaml files in the project directory
@refresh --watch [Pulumi.yaml Pulumi.yml]
def pulumi-stacks []: nothing -> table<value: string, description: string> {
  let proj_file = if ("Pulumi.yaml" | path exists) {
    "Pulumi.yaml"
  } else if ("Pulumi.yml" | path exists) {
    "Pulumi.yml"
  } else {
    ""
  }
  let proj_name = if ($proj_file | is-not-empty) {
    try { open $proj_file | get -o name | default "" | into string } catch { "" }
  } else {
    ""
  }
  let yaml_files = (try { %ls | where type == file | get name } catch { [] })
  $yaml_files
  | each {|f| $f | path basename }
  | where {|b| ($b =~ '^Pulumi\..+\.ya?ml$') and ($b != "Pulumi.yaml") and ($b != "Pulumi.yml") }
  | each {|b|
    let stack = ($b | str replace -r '^Pulumi\.' '' | str replace -r '\.ya?ml$' '')
    let desc = if ($proj_name | is-not-empty) {
      $"Stack for ($proj_name) \(($b)\)"
    } else {
      $"Stack defined in ($b)"
    }
    {value: $stack, description: $desc}
  }
  | uniq-by value
}

# Discover Pulumi config keys from Pulumi.yaml schema and Pulumi.<stack>.yaml files
@refresh --watch [Pulumi.yaml Pulumi.yml]
def pulumi-config-keys [--stack: string]: nothing -> table<value: string, description: string> {
  let proj_file = if ("Pulumi.yaml" | path exists) {
    "Pulumi.yaml"
  } else if ("Pulumi.yml" | path exists) {
    "Pulumi.yml"
  } else {
    ""
  }
  let proj_doc = if ($proj_file | is-not-empty) {
    try { open $proj_file } catch { {} }
  } else {
    {}
  }
  let proj_name = ($proj_doc | get -o name | default "" | into string)
  let schema_rows = (
    try {
      let cfg = ($proj_doc | get -o config | default {})
      $cfg | transpose k v | each {|row|
        let desc = (try { $row.v | get -o description | default $"Project config key \(($proj_file)\)" | into string } catch { $"Project config key \(($proj_file)\)" })
        let full_key = if ($proj_name | is-not-empty) and (not ($row.k | str contains ":")) {
          $"($proj_name):($row.k)"
        } else {
          $row.k
        }
        [
          {value: $row.k, description: $desc}
          {value: $full_key, description: $desc}
        ]
      } | flatten
    } catch { [] }
  )

  let all_files = (try { %ls | where type == file | get name | each {|f| $f | path basename } } catch { [] })
  let stack_files = (
    $all_files
    | where {|b| ($b =~ '^Pulumi\..+\.ya?ml$') and ($b != "Pulumi.yaml") and ($b != "Pulumi.yml") }
    | where {|b|
      if ($stack | default "" | is-empty) {
        true
      } else {
        let st = ($b | str replace -r '^Pulumi\.' '' | str replace -r '\.ya?ml$' '')
        $st == $stack
      }
    }
  )

  let stack_rows = (
    $stack_files | each {|b|
      let st = ($b | str replace -r '^Pulumi\.' '' | str replace -r '\.ya?ml$' '')
      try {
        let cfg = (open $b | get -o config | default {})
        $cfg | transpose k v | each {|row|
          let is_secret = (try { ($row.v | describe) =~ '^record' and (($row.v | get -o secure | default "") != "") } catch { false })
          let summary = if $is_secret {
            $"Secret config in stack ($st)"
          } else {
            let preview = ($row.v | into string | str substring 0..40)
            $"($preview) \(stack ($st)\)"
          }
          let short_rows = if ($proj_name | is-not-empty) and ($row.k | str starts-with $"($proj_name):") {
            let short_k = ($row.k | str replace $"($proj_name):" "")
            [{value: $short_k, description: $summary}]
          } else {
            []
          }
          [{value: $row.k, description: $summary}] | append $short_rows
        } | flatten
      } catch { [] }
    } | flatten
  )

  $schema_rows | append $stack_rows | uniq-by value
}

# Discover Pulumi stack outputs declared in Pulumi.yaml
@refresh --watch [Pulumi.yaml Pulumi.yml]
def pulumi-outputs []: nothing -> table<value: string, description: string> {
  let proj_file = if ("Pulumi.yaml" | path exists) {
    "Pulumi.yaml"
  } else if ("Pulumi.yml" | path exists) {
    "Pulumi.yml"
  } else {
    ""
  }
  if ($proj_file | is-empty) {
    []
  } else {
    try {
      let outs = (open $proj_file | get -o outputs | default {})
      $outs | transpose k _ | each {|row|
        {value: $row.k, description: $"Output declared in ($proj_file)"}
      }
    } catch { [] }
  }
}

type pulumi-config-kv = [key: string@pulumi-config-keys.value | string "=" value: text]

# Deployment execution and preview options
type pulumi-deploy-flags = (
  --config-file: path # Use the configuration values in the specified file rather than detecting the file name
  --debug(-d) # Print detailed debugging output during resource operations
  --diff # Display operation as a rich diff showing the overall change
  --expect-no-changes # Return an error if any changes occur during this operation
  --json(-j) # Serialize the preview, update, or destroy diffs, operations, and overall output as JSON
  --message(-m): string # Associate a message with the operation
  --parallel(-p): int # Allow P resource operations to run in parallel at once
  --refresh(-r)?: string@[true false] # Refresh the state of the stack's resources before running
  --run-program # Run the program to determine up-to-date state for providers
  --show-config # Show configuration keys and variables
  --show-replacement-steps # Show detailed resource replacement creates and deletes
  --show-sames # Show resources that don't need to be updated because they haven't changed
  --suppress-outputs # Suppress display of stack outputs
  --suppress-permalink # Suppress display of the state permalink
  --suppress-progress # Suppress display of periodic progress dots
  --target(-t)*: string # Specify a single resource URN to operate on
  --target-dependents # Allows updating of dependent targets discovered but not specified in --target
  --exclude*: string # Specify a resource URN to ignore
  --exclude-dependents # Allows ignoring of dependent targets discovered but not specified in --exclude
)

# Pulumi modern infrastructure as code CLI
@global
@example "Generate completion scripts" "pulumi gen-completion <bash_zsh_fish>"
@example "Check a package schema" "pulumi schema check <path_to_file>"
@example "Check a package schema without failing if the reference to a type is missing" "pulumi schema check --allow-dangling-references <path_to_file>"
@example "Display help" "pulumi schema check -h"
export extern pulumi [
  --cwd(-C): directory@cwd # Run pulumi as if it had been started in another directory
  --stack(-s): string@pulumi-stacks.value | string # The name of the stack to operate on
  --color: string@$PULUMI_COLORS # Colorize output
  --disable-integrity-checking # Disable integrity checking of checkpoint files
  --emoji(-e) # Enable emojis in the output
  --fully-qualify-stack-names(-Q) # Show fully-qualified stack names
  --logflow # Flow log settings to child processes (like plugins)
  --logtostderr # Log to stderr instead of to files
  --memprofilerate: int # Enable more precise (and expensive) memory allocation profiles
  --non-interactive # Disable interactive mode for all commands
  --profiling: string # Emit CPU and memory profiles and an execution trace to path prefix
  --tracing: string # Emit tracing to the specified endpoint
  --verbose(-v): int # Enable verbose logging (e.g. v=3)
  --help(-h) # Display help information
]

# Create a new Pulumi project from a template
@example "Create a project from a specific template (e.g. `azure-python`)" "pulumi new <provided_template>"
@example "Create a project from a local file" "pulumi new <path_to_templates_aws-typescript>"
@example "Create a project from a Git repository" "pulumi new <url>"
@example "Use the specified secrets provider with the <pulumi.com> backend" "pulumi new --secrets-provider <passphrase>"
export extern "pulumi new" [
  template_or_url?: string@$PULUMI_TEMPLATES | string # A template name or git/HTTPS URL
  --ai: string # Prompt to use for Pulumi AI project generation
  --config(-c)*: pulumi-config-kv # Config to save in key=value form
  --config-path # Config keys contain a path to a property in a map or list to set
  --description(-d): string # The project description
  --dir: directory # The location to place the generated project
  --force(-f) # Forces content to be generated even if it is associated with an existing project
  --generate-only(-g) # Generate the project only; do not create a stack or install dependencies
  --language: string@$PULUMI_LANGUAGES | string # Language to use for Pulumi AI project generation
  --name(-n): string # The project name
  --offline(-o) # Use locally cached templates without making any network requests
  --remote-stack-config # Store stack configuration remotely
  --runtime-options: string # Additional options for the language runtime (key=value,...)
  --secrets-provider: string@$PULUMI_SECRETS_PROVIDERS | string # The type of the provider that should be used to encrypt and decrypt secrets
  --yes(-y) # Skip prompts and proceed with default values
]

# Create or update the resources in a stack
@example "Automatically approve and perform the update after previewing it" "pulumi up -y"
@example "Preview and deploy changes in a specific stack" "pulumi up -s <stack>"
@example "Refresh the state of the stack's resources before updating" "pulumi up -r"
@example "Don't display stack outputs" "pulumi up --suppress-outputs"
@example "Continue updating the resources, even if an error is encountered" "pulumi up --continue-on-error"
@example "Display help" "pulumi up -h"
export extern "pulumi up(update)" [
  template_or_url?: string # Optional template name or URL to deploy directly
  ...pulumi-deploy-flags
  --client: string # The address of an existing language runtime host to connect to
  --config(-c)*: pulumi-config-kv # Config to use during the update
  --config-path # Config keys contain a path to a property in a map or list to set
  --continue-on-error # Continue updating resources even if an error is encountered
  --plan: path # Plan file path from a prior preview to constrain this update
  --policy-pack*: directory # Run one or more policy packs as part of this update
  --policy-pack-config*: path # Path to JSON file containing the config for the policy pack
  --replace*: string # Specify resources to replace by URN
  --secrets-provider: string@$PULUMI_SECRETS_PROVIDERS | string # Secrets provider when creating a new stack
  --show-full-output # Display full length of stack outputs
  --show-reads # Show resources that are being read in alongside those managed directly
  --show-secrets # Show secret outputs in the CLI output
  --skip-preview(-f) # Do not calculate a preview before performing the update
  --target-replace*: string # Specify a single resource URN to replace
  --yes(-y) # Automatically approve and perform the update after previewing it
]

# Show a preview of updates to a stack's resources
@example "Show a preview of updates to a stack's resources in JSON format" "pulumi preview -j"
@example "Preview updates as a rich diff showing overall changes" "pulumi preview --diff"
@example "Preview updates using a Policy Pack (without Pulumi Cloud, best on CI/CD)" "pulumi preview --policy-pack <path_to_directory>"
@example "Display help" "pulumi preview -h"
export extern "pulumi preview(pre)" [
  ...pulumi-deploy-flags
  --client: string # The address of an existing language runtime host to connect to
  --config(-c)*: pulumi-config-kv # Config to use during the preview
  --config-path # Config keys contain a path to a property in a map or list to set
  --create # Create the stack if it does not already exist
  --import-file: path # Save any creates seen during the preview into an import file
  --policy-pack*: directory # Run one or more policy packs as part of this preview
  --policy-pack-config*: path # Path to JSON file containing the config for the policy pack
  --replace*: string # Specify resources to replace by URN
  --save-plan: path # Save the operations proposed by the preview to a plan file
  --show-full-output # Display full length of stack outputs
  --show-policy-remediations # Show per-resource policy remediation details instead of summary
  --show-reads # Show resources that are being read in alongside those managed directly
  --show-secrets # Show secret outputs in the CLI output
  --target-replace*: string # Specify a single resource URN to replace
]

# Destroy all existing resources in the stack
@example "Destroy all resources in a specific stack" "pulumi destroy -s <stack>"
@example "Automatically approve and destroy resources after previewing" "pulumi destroy -y"
@example "Exclude protected resources from being destroyed" "pulumi destroy --exclude-protected"
@example "Remove the stack and its configuration file after all resources in the stack are deleted" "pulumi destroy --remove"
@example "Continue destroying the resources, even if an error is encountered" "pulumi destroy --continue-on-error"
export extern "pulumi destroy(down)" [
  ...pulumi-deploy-flags
  --continue-on-error # Continue destroying resources even if an error is encountered
  --exclude-protected # Do not destroy protected resources
  --preview-only # Only show a preview of the destroy without performing it
  --remove # Remove the stack and its config file after all resources are destroyed
  --skip-preview(-f) # Do not calculate a preview before performing the destroy
  --yes(-y) # Automatically approve and perform the destroy after previewing it
]

# Refresh the resources in a stack against actual cloud provider state
@example "Refresh resources in the current stack and show the operation as a rich diff" "pulumi refresh --diff"
@example "Refresh resources in the current stack and return an error if any changes occur during the refresh" "pulumi refresh --expect-no-changes"
@example "Only show a preview of the refresh, but don't perform the refresh itself" "pulumi refresh --preview-only"
@example "Specify the name of the stack to operate on (defaults to the current stack)" "pulumi refresh -s <stack_name>"
@example "Display help" "pulumi refresh -h"
export extern "pulumi refresh" [
  ...pulumi-deploy-flags
  --clear-pending-creates # Clear all pending creates, dropping them from the state
  --import-pending-creates*: string # Import pending creates into state
  --preview-only # Only show a preview of the refresh without performing it
  --skip-preview(-f) # Do not calculate a preview before performing the refresh
  --yes(-y) # Automatically approve and perform the refresh after previewing it
]

# Continuously update the resources in a stack on file changes
export extern "pulumi watch" [
  --config(-c)*: pulumi-config-kv # Config to use during the watch session
  --config-file: path # Use the configuration values in the specified file
  --config-path # Config keys contain a path to a property in a map or list to set
  --debug(-d) # Print detailed debugging output during resource operations
  --message(-m): string # Associate a message with the update
  --parallel(-p): int # Allow P resource operations to run in parallel at once
  --path*: path # Specify one or more relative or absolute paths to watch
  --policy-pack*: directory # Run one or more policy packs as part of each update
  --policy-pack-config*: path # Path to JSON file containing the config for the policy pack
  --refresh(-r)?: string@[true false] # Refresh stack state before each update
  --secrets-provider: string@$PULUMI_SECRETS_PROVIDERS | string # Secrets provider override
  --show-config # Show configuration keys and variables
  --show-replacement-steps # Show detailed resource replacement creates and deletes
  --show-sames # Show resources that haven't changed
  --show-secrets # Show secret outputs in the CLI output
]

# Cancel a stack's currently running update, if any
@example "Cancel a stack's currently running update, if any" "pulumi cancel <stack_name>"
@example "Skip confirmation prompts, and proceed with cancellation anyway" "pulumi cancel -y"
@example "Display help" "pulumi cancel -h"
export extern "pulumi cancel" [
  stack?: string@pulumi-stacks.value | string # Stack whose active update should be cancelled
  --yes(-y) # Skip confirmation prompts and proceed with cancellation
]

# Import resources into an existing stack
@example "Generate the resource definition with a given name for an existing provider resource" "pulumi import <type_token> <name> <resource_id>"
@example "Import an existing AWS user as a `pulumi` resource" "pulumi import aws:iam/user:User <my_user_resource> <resouce_id>"
@example "Import an existing Cloudflare worker" "pulumi import cloudflare:index/workersScript:WorkersScript <my_worker_script> <account_id_script_name>"
@example "Import from a JSON file for bulk import operations and output to a file instead of `stdout`" "pulumi import --file <path_to_file_json> --out <path_to_file>"
export extern "pulumi import" [
  type_token?: string # The Pulumi type token of the resource to import
  name?: string # The logical name to assign to the imported resource
  id?: string # The cloud provider ID of the resource to import
  --config-file: path # Use the configuration values in the specified file
  --debug(-d) # Print detailed debugging output during resource operations
  --diff # Display operation as a rich diff showing the overall change
  --file(-f): path # Path to a JSON file containing the resources to import
  --from: string # Invoke a converter to import the resources
  --generate-code # Generate resource declaration code for the imported resources
  --json(-j) # Serialize import diffs and output as JSON
  --message(-m): string # Associate a message with the import
  --out(-o): path # Path to the file that will contain the generated resource declarations
  --parallel(-p): int # Allow P resource operations to run in parallel at once
  --parent: string # The name and URN of the parent resource ('name=urn')
  --preview-only # Only show a preview of the import without performing it
  --properties*: string # Property names to use for the import in a comma-separated list
  --protect # Allow resources to be imported with protection from deletion enabled
  --provider: string # The name and URN of the provider to use ('name=urn')
  --skip-preview # Do not calculate a preview before performing the import
  --suppress-outputs # Suppress display of stack outputs
  --suppress-permalink # Suppress display of the state permalink
  --suppress-progress # Suppress display of periodic progress dots
  --yes(-y) # Automatically approve and perform the import after previewing it
]

# Opens the current stack in the Pulumi Console
@example "Open the console for a specific stack" "pulumi console -s <stack_name>"
@example "Display help" "pulumi console -h"
export extern "pulumi console" [
]

# Log in to the Pulumi Cloud or a self-managed backend
@example "Log in to a self-hosted Pulumi Cloud backend on a specified URL" "pulumi login <url>"
@example "Use Pulumi locally, independent of a cloud backend" "pulumi login -l"
@example "Display help" "pulumi login -h"
export extern "pulumi login" [
  url?: string # Backend URL (e.g. s3://bucket, azblob://container, gs://bucket, file://path)
  --cloud-url(-c): string # A cloud URL to log in to
  --default-org: string # Set a default organization to associate with the backend
  --insecure # Allow insecure server connections when using SSL
  --local(-l) # Use Pulumi in local-only mode (~/.pulumi)
  --oidc-expiration: string # Expiration duration when exchanging an OIDC token
  --oidc-org: string # Organization to use for OIDC token exchange
  --oidc-team: string # Team to use for OIDC token exchange
  --oidc-token: string # OIDC token or file:// source to exchange for Pulumi credentials
  --oidc-user: string # User to use for OIDC token exchange
]

# Log out of the Pulumi Cloud or a self-managed backend
@example "Log out of a specific cloud backend" "pulumi logout <url>"
@example "Log out of all backends simultaneously" "pulumi logout --all"
@example "Log out of using local mode" "pulumi logout -l"
@example "Display help" "pulumi logout -h"
export extern "pulumi logout" [
  url?: string # Backend URL to log out from
  --all # Logout of all backends
  --cloud-url(-c): string # A cloud URL to log out of
  --local(-l) # Log out of local mode
]

# Display the current logged-in user
@example "Print detailed information about the currently logged in user" "pulumi whoami -v"
@example "Print detailed information about the currently logged in user as JSON" "pulumi whoami -j"
@example "Display help" "pulumi whoami -h"
export extern "pulumi whoami" [
  --json(-j) # Emit output as JSON
  --verbose(-v) # Print detailed whoami information including orgs and backend URL
]

# Print information about the Pulumi environment
@example "Print information about the Pulumi environment in JSON format" "pulumi about -j"
@example "Print information about the Pulumi environment of a specific stack" "pulumi about -s <stack_name>"
@example "Display help" "pulumi about -h"
export extern "pulumi about" [
  category?: string@[env plugins] | string # Optional subsection of diagnostic information
  --json(-j) # Emit output as JSON
  --transitive(-t) # Include transitive dependencies
]

# Print Pulumi's version number
@example "Display help" "pulumi version -h"
export extern "pulumi version" [
]

# Show aggregated resource logs for a stack
export extern "pulumi logs" [
  --config-file: path # Use the configuration values in the specified file
  --follow(-f) # Follow the log stream in real time
  --json(-j) # Emit output as JSON
  --resource(-r): string # Only return logs for the requested resource ('name', 'type::name' or full URN)
  --since(-s): string # Only return logs newer than a relative duration ('5s', '2m', '3h') or timestamp
]

# Run an interactive query program against cloud resources
export extern "pulumi query" [
]

# Convert Pulumi programs or external IaC sources into a target language
export extern "pulumi convert" [
  --from: string@$PULUMI_CONVERT_SOURCES | string # Converter plugin to read source IaC from
  --generate-only # Generate the converted program(s) only; do not install dependencies
  --language: string@$PULUMI_LANGUAGES | string # Target language plugin to generate
  --mappings*: path # Mapper files to use in conversion
  --name: string # Project name to use in the generated Pulumi.yaml
  --out: directory # Output directory to write the converted project
  --strict # Fail conversion on warnings such as unsupported constructs
]

# Install packages and plugins for the current program or policy pack
@example "Install packages and plugins but skip dependencies" "pulumi install --no-dependencies"
@example "Install packages and reinstall existing plugins" "pulumi install --reinstall"
export extern "pulumi install" [
  --frozen # Error if dependency installation would modify lockfiles
  --no-dependencies # Skip installing dependencies via the language packager
  --no-plugins # Skip installing resource plugins
  --reinstall # Reinstall a plugin even if it already exists
  --use-language-version-tools # Use language version tools such as pyenv or nvm to setup runtime
]

# Manage stacks and view stack state
@example "Display history for the current stack showing full dates instead of relative dates" "pulumi stack hist --full-dates"
@example "Display history for the current stack in JSON format" "pulumi stack hist -j"
@example "Display history for a specific stack" "pulumi stack hist -s <stack_name>"
@example "Display help" "pulumi stack hist -h"
@example "Show the stack state along with resource URNs" "pulumi stack -u"
export extern "pulumi stack" [
  --show-ids(-i) # Display each resource's provider-assigned unique ID
  --show-name # Display only the current stack name
  --show-secrets # Display stack outputs which are marked as secret in plaintext
  --show-urns(-u) # Display each resource's Pulumi-assigned globally unique URN
]

# Create an empty stack with the given name, ready for updates
@example "Create a new stack" "pulumi stack init <stack_name>"
export extern "pulumi stack init" [
  stack?: string@pulumi-stacks.value | string # Name of the new stack to initialize
  --copy-config-from: string@pulumi-stacks.value | string # Name of an existing stack to copy config from
  --no-select # Do not select the newly initialized stack as current
  --secrets-provider: string@$PULUMI_SECRETS_PROVIDERS | string # Provider used to encrypt and decrypt secrets
  --teams*: string # Grant listed teams access to the created stack
]

# List stacks
@example "List stacks across all projects" "pulumi stack ls -a"
export extern "pulumi stack ls" [
  --all(-a) # List all stacks instead of just stacks for the current project
  --json(-j) # Emit output as JSON
  --organization(-o): string # Filter returned stacks to those in a specific organization
  --project(-p): string # Filter returned stacks to those with a specific project name
  --tag(-t): string # Filter returned stacks to those matching tag (tag-name or tag-name=tag-value)
]

# Switch the current workspace to the given stack
@example "Select an active stack" "pulumi stack select <stack_name>"
export extern "pulumi stack select" [
  stack?: string@pulumi-stacks.value | string # Name of the stack to select
  --create(-c) # If selected stack does not exist, create it
  --secrets-provider: string@$PULUMI_SECRETS_PROVIDERS | string # Secrets provider to use if creating the stack
]

# Remove a stack and its configuration
@example "Delete a stack" "pulumi stack rm <stack_name>"
export extern "pulumi stack rm" [
  stack?: string@pulumi-stacks.value | string # Name of the stack to remove
  --force(-f) # Force deletion of the stack, leaving behind any resources managed by the stack
  --preserve-config # Do not delete the corresponding Pulumi.<stack-name>.yaml configuration file
  --remove-backups # Additionally remove backups of the stack state when using local/DIY backend
  --yes(-y) # Skip confirmation prompts and proceed with removal
]

# Show a stack's output properties
@example "Show stack outputs, including secrets, in plaintext" "pulumi stack output --show-secrets"
export extern "pulumi stack output" [
  property_name?: string@pulumi-outputs.value | string # Specific stack output property to display
  --json(-j) # Emit outputs as JSON
  --shell # Emit outputs as a shell script of environment variable exports
  --show-secrets # Display outputs which are marked as secret in plaintext
]

# Display history for a stack
export extern "pulumi stack history" [
  --full-dates # Show full dates instead of relative dates
  --json(-j) # Emit output as JSON
  --page: int # Page number of results to fetch (1-indexed)
  --page-size: int # Number of history entries per page
  --show-secrets # Show secret values in configuration history
]

# Export a stack's dependency graph to a file
export extern "pulumi stack graph" [
  filename: path # Output DOT or graph file path
  --dependency-edge-color: string # Set dependency edge color (default #246C60)
  --ignore-dependency-edges # Ignore edges representing resource property dependencies
  --ignore-parent-edges # Ignore edges representing parent/child relationships
  --parent-edge-color: string # Set parent edge color (default #AA6639)
  --short-node-name # Sets resource short name as the graph node label
]

# Export a stack's deployment to standard out or a file
@example "Export the stack state to a JSON file" "pulumi stack export --file <path_to_file_json>"
export extern "pulumi stack export" [
  --file: path # A filename to write stack output to
  --show-secrets # Emit secrets in plaintext in exported stack
  --version: int # Previous stack checkpoint version to export
]

# Import a deployment from standard in or a file into an existing stack
export extern "pulumi stack import" [
  --file: path # A filename to read stack input from
  --force(-f) # Force the import to occur even if mismatches are detected
]

# Manage stack tags
export extern "pulumi stack tag" []

# Get a single stack tag value
export extern "pulumi stack tag get" [
  name: string # Tag name to retrieve
]

# List all stack tags
export extern "pulumi stack tag ls" [
  --json(-j) # Emit output as JSON
]

# Remove a stack tag
export extern "pulumi stack tag rm" [
  name: string # Tag name to remove
]

# Set a stack tag
export extern "pulumi stack tag set" [
  name: string # Tag name to set
  value: string # Tag value to assign
]

# Rename an existing stack
export extern "pulumi stack rename" [
  new_stack_name: string # New stack name (optionally org/project/stack)
]

# Change the secrets provider for the current stack
export extern "pulumi stack change-secrets-provider" [
  new_secrets_provider: string@$PULUMI_SECRETS_PROVIDERS | string # Target secrets provider type or key URI
]

# Resets stack selection from the current workspace
export extern "pulumi stack unselect" [
]

# Manage stack configuration
@example "View current configuration in JSON format" "pulumi config -j"
@example "View configuration for a specified stack" "pulumi config -s <stack_name>"
@example "Remove multiple configuration values from a specified configuration file" "pulumi config --config-file <path_to_file> rm-all <key1> <key2>"
export extern "pulumi config" [
  --config-file: path # Use the configuration values in the specified file
  --json(-j) # Emit output as JSON
  --open # Open and resolve any ESC environments listed in the stack configuration
  --show-secrets # Show secret values when listing config instead of '[secret]'
]

# Get a single configuration value
@example "Get the value of a configuration key" "pulumi config get <key>"
export extern "pulumi config get" [
  key: string@pulumi-config-keys.value | string # Configuration key to look up
  --config-file: path # Use the configuration values in the specified file
  --json(-j) # Emit output as JSON
  --open # Resolve value through any linked ESC environments
  --path # The key contains a path to a property in a map or list to get
]

# Set configuration value
@example "Set a secret value (e.g" "pulumi config set --secret <key> <S3cr37_value>"
export extern "pulumi config set" [
  key: string@pulumi-config-keys.value | string # Configuration key to set
  value?: string # Configuration value (reads from stdin or prompts if omitted)
  --config-file: path # Save the configuration value into the specified file
  --path # The key contains a path to a property in a map or list to set
  (--plaintext | --secret)?
  --type: string@$PULUMI_CONFIG_TYPES # Save the value with an explicit schema type
]

# Set multiple configuration values in one operation
export extern "pulumi config set-all" [
  --config-file: path # Save the configuration values into the specified file
  --json: string # Set multiple configuration values from a JSON object string
  --path # Parse the keys as paths in a map or list rather than raw strings
  --plaintext*: pulumi-config-kv # Mark a value as plaintext and do not encrypt it ('key=value')
  --secret*: pulumi-config-kv # Mark a value as secret to be encrypted ('key=value')
]

# Remove configuration value
@example "Remove a configuration value" "pulumi config rm <key>"
export extern "pulumi config rm" [
  key: string@pulumi-config-keys.value | string # Configuration key to remove
  --config-file: path # Edit the configuration values in the specified file
  --path # The key contains a path to a property in a map or list to remove
]

# Remove multiple configuration values
export extern "pulumi config rm-all" [
  ...keys: string@pulumi-config-keys.value | string # Configuration keys to remove
  --config-file: path # Edit the configuration values in the specified file
  --path # Parse the keys as paths in a map or list rather than raw strings
]

# Refresh the local configuration based on the most recent deployment of the stack
export extern "pulumi config refresh" [
  --config-file: path # Save the refreshed configuration into the specified file
  --force(-f) # Overwrite configuration file if it exists without prompting
]

# Copy config to another stack
export extern "pulumi config cp" [
  ...keys: string@pulumi-config-keys.value | string # Optional specific keys to copy (copies all if omitted)
  --config-file: path # Use the configuration values in the specified file
  --dest(-d): string@pulumi-stacks.value | string # Destination stack to copy config to
  --path # The keys contain a path to a property in a map or list
]

# Manage ESC environments linked to a stack's configuration
export extern "pulumi config env" []

# Add ESC environments to the end of a stack's import list
export extern "pulumi config env add" [
  ...env_names: string # Environment names to append
  --show-secrets # Show secret values in plaintext rather than '[secret]'
  --yes(-y) # True to save changes without prompting
]

# Create an ESC environment from a stack's configuration
export extern "pulumi config env init" [
  --env-name: string # Name of the environment to create
  --retain-local-config # Retain config values in the local stack file after migrating
  --show-secrets # Show secret values in plaintext
  --yes(-y) # True to save changes without prompting
]

# List ESC environments imported into a stack's configuration
export extern "pulumi config env ls" [
  --json(-j) # Emit output as JSON
]

# Remove an ESC environment from a stack's configuration
export extern "pulumi config env rm" [
  env_name: string # Name of the imported environment to remove
  --show-secrets # Show secret values in plaintext
  --yes(-y) # True to save changes without prompting
]

# Edit the current stack's state
@example "Edit a stack's state in the editor specified by the `$EDITOR` environment variable" "pulumi state edit --stack <stack_name>"
@example "Display help" "pulumi state -h"
export extern "pulumi state" []

# Deletes a resource from a stack's state
export extern "pulumi state delete" [
  urn?: string # URN of the resource to delete from state
  --all # Delete all resources in the stack
  --force # Force deletion of protected resources
  --target-dependents # Delete the URN and all its dependents
  --yes(-y) # Skip confirmation prompts
]

# Unprotect resources in a stack's state
export extern "pulumi state unprotect" [
  urn?: string # URN of the resource to unprotect
  --all # Unprotect all resources in the checkpoint
  --yes(-y) # Skip confirmation prompts
]

# Protect resources in a stack's state
export extern "pulumi state protect" [
  urn?: string # URN of the resource to protect
  --all # Protect all resources in the checkpoint
  --yes(-y) # Skip confirmation prompts
]

# Renames a resource from a stack's state
export extern "pulumi state rename" [
  urn?: string # Current URN of the resource to rename
  new_name?: string # New logical name for the resource
  --yes(-y) # Skip confirmation prompts
]

# Move resources from one stack to another
@example "Move a resource from the current stack to another" "pulumi state move <resource_urn> --dest <stack_name>"
export extern "pulumi state move" [
  ...urns: string # URNs of resources to move between stacks
  --dest: string@pulumi-stacks.value | string # Name of the destination stack
  --include-parents # Include all the parents of the moved resources as well
  --source: string@pulumi-stacks.value | string # Name of the source stack
  --yes(-y) # Automatically approve and perform the move
]

# Repair an invalid state
export extern "pulumi state repair" [
  --yes(-y) # Automatically approve and perform the repair
]

# Migrate existing state files to the latest supported format
export extern "pulumi state upgrade" [
  --yes(-y) # Automatically approve and perform the upgrade
]

# Manage Organization configuration
@example "Display help" "pulumi org -h"
export extern "pulumi org" []

# Get the default org for the current backend
export extern "pulumi org get-default" [
]

# Set the local default org for the current backend
@example "Set the default organization" "pulumi org set-default <organization_name>"
export extern "pulumi org set-default" [
  org_name?: string # Organization name to set as default
]

# Search for resources in Pulumi Cloud
@example "Search for resources in Pulumi Cloud using Pulumi AI with a plaintext natural language query" 'pulumi org search ai -q "<show_me_all_load_balancers_in_my_organization>"'
export extern "pulumi org search" [
  --org: string # Organization name to run search against
  --output(-o): string@$PULUMI_ORG_SEARCH_FORMATS # Output format
  --query(-q)*: string # Pulumi Cloud Resource Search query
]

# Manage Pulumi packages and schemas
export extern "pulumi package" []

# Add a parameterized or local package to your Pulumi project or plugin
export extern "pulumi package add" [
  provider_spec: string # Provider plugin name, path, git URL, or registry package
  ...args: string # Provider parameterization arguments
]

# Generate SDK(s) from a package or schema
export extern "pulumi package gen-sdk" [
  schema_source: string # Package name, plugin path, or schema JSON/YAML file
  --language: string@$PULUMI_LANGUAGES | string # Target SDK language to generate (or 'all')
  --local # Generate an SDK appropriate for local usage
  --out(-o): directory # Directory to write the generated SDK to
  --overlays: directory # Folder of extra overlay files to copy to the generated SDK
  --version: string # Provider plugin version to generate an SDK for
]

# Get the mapping information for a given key from a package
export extern "pulumi package get-mapping" [
  key: string # Source ecosystem mapping key (e.g. 'terraform')
  schema_source?: string # Provider package or plugin source
  --out(-o): path # File path to write mapping data to
]

# Get the schema for a package
export extern "pulumi package get-schema" [
  schema_source: string # Package name, binary path, or schema path
  ...package_params: string # Optional parameterization arguments
]

# Show package, module, resource, or function details from a schema
export extern "pulumi package info" [
  schema_source: string # Package name, binary path, or schema file
  --function(-f): string # Function name to inspect
  --module(-m): string # Module name to filter by
  --resource(-r): string # Resource name to inspect
]

# Pack a language SDK directory into a distributable artifact
export extern "pulumi package pack-sdk" [
  language: string@$PULUMI_LANGUAGES | string # SDK language to pack
  sdk_path: directory # Path to the generated SDK directory
]

# Publish a package to the Private Registry
export extern "pulumi package publish" [
  source: path # Package schema or source directory to publish
  --org: string # Organization whose Private Registry will receive the package
  --readme: path # Path to the package README.md file
]

# Manage language and resource provider plugins
@example "List plugins being used by the current project in JSON format" "pulumi plugin -p -j"
@example "Display help" "pulumi plugin -h"
export extern "pulumi plugin" []

# Install one or more plugins
@example "Install a plugin kind (e.g. resource) with the latest version or a specific one" "pulumi plugin install <kind> <name> <version>"
export extern "pulumi plugin install" [
  kind?: string@$PULUMI_PLUGIN_KINDS # Plugin kind
  name?: string # Plugin name
  version?: string # Plugin semver version
  --checksum: string # Expected SHA-256 checksum for the plugin archive
  --exact # Force installation of an exact version match
  --file(-f): path # Install a plugin from a local binary or tarball
  --reinstall # Reinstall a plugin even if it already exists
  --server: string # A URL to download plugins from
]

# List plugins
export extern "pulumi plugin ls" [
  --json(-j) # Emit output as JSON
  --project(-p) # List only the plugins used by the current project
]

# Remove one or more plugins from the download cache
@example "Remove a plugin kind (e.g. resource) and interactively pick a version or provide a specific one" "pulumi plugin rm <kind> <name> <version>"
export extern "pulumi plugin rm" [
  kind?: string@$PULUMI_PLUGIN_KINDS # Plugin kind to remove
  name?: string # Plugin name to remove
  version?: string # Specific plugin version to remove
  --all(-a) # Remove all plugins
  --yes(-y) # Skip confirmation prompts when removing plugins
]

# Run a command on a plugin binary
export extern "pulumi plugin run" [
  kind_name: string # Plugin selector ('KIND:NAME[@VERSION]' or path)
  --
  ...args: string # Arguments forwarded to the plugin process
]

# Manage resource policies
@example "Display help" "pulumi policy -h"
export extern "pulumi policy" []

# Disable a Policy Pack for a Pulumi organization
@example "Disable a policy with a specific version (defaults to all versions)" "pulumi policy disable <organization_name>/<policy_pack_name> --version <version>"
export extern "pulumi policy disable" [
  policy_pack: string # Policy pack identifier ('<org>/<pack>')
  --policy-group: string # Policy Group name to disable the Policy Pack for
  --version: string # Version of the Policy Pack to disable (disables all if omitted)
]

# Enable a Policy Pack for a Pulumi organization
@example "Enable a policy with a specific version" "pulumi policy enable <organization_name>/<policy_pack_name> <latest_version>"
export extern "pulumi policy enable" [
  policy_pack: string # Policy pack identifier ('<org>/<pack>')
  version: string # Policy Pack version or 'latest'
  --config: path # Path to JSON file containing Policy Pack configuration
  --policy-group: string # Policy Group name to enable the Policy Pack for
]

# Manage policy groups
export extern "pulumi policy group" []

# List all Policy Groups for a Pulumi organization
export extern "pulumi policy group ls" [
  org_name?: string # Optional organization name
  --json(-j) # Emit output as JSON
]

# List all Policy Packs for a Pulumi organization
@example "List all policies for an organization" "pulumi policy ls -j <organization_name>"
export extern "pulumi policy ls" [
  org_name?: string # Optional organization name
  --json(-j) # Emit output as JSON
]

# Create a new Pulumi Policy Pack from a template
@example "Create a new Pulumi Policy Pack from a template or URL" "pulumi policy new --dir <path_to_directory> <template_url>"
export extern "pulumi policy new" [
  template_name?: string # Policy Pack template name or URL
  --dir: directory # Location to place the generated Policy Pack
  --force(-f) # Forces content to be generated even if directory is non-empty
  --generate-only(-g) # Generate the Policy Pack only without installing dependencies
  --offline(-o) # Use locally cached templates without making network requests
]

# Publish a Policy Pack to the Pulumi Cloud
@example "Publish a policy to the Pulumi Cloud" "pulumi policy publish <organization_name>"
export extern "pulumi policy publish" [
  org_name?: string # Optional organization name to publish under
]

# Removes a Policy Pack from a Pulumi organization
export extern "pulumi policy rm" [
  policy_pack: string # Policy pack identifier ('<org>/<pack>')
  version?: string # Version to remove or 'all'
  --yes(-y) # Skip confirmation prompts
]

# Validate a Policy Pack configuration against its schema
@example "Validate syntax of a policy" "pulumi policy validate-config <organization_name>/<policy_pack_name> <version>"
export extern "pulumi policy validate-config" [
  policy_pack: string # Policy pack identifier ('<org>/<pack>')
  version: string # Policy Pack version
  --config: path # Path to JSON file containing Policy Pack configuration
]

# Manage Pulumi ESC environments
@example "Display help" "pulumi env -h"
export extern "pulumi env(esc)" []

# Create an empty environment with the given name
@example "Create an environment" "pulumi env init <environment_name>"
export extern "pulumi env init" [
  env_name?: string # Environment identifier ('[<org>/][<project>/]<environment>')
  --file(-f): path # Path to initial environment YAML definition file (or '-' for stdin)
]

# List environments
export extern "pulumi env ls" [
  --organization(-o): string # Filter returned environments to an organization
  --project(-p): string # Filter returned environments to a project
]

# Get a single value or definition from an environment
export extern "pulumi env get" [
  env_name: string # Environment identifier ('[<org>/][<project>/]<environment>[@<version>]')
  value_path?: string # Optional dot-path within the environment
  --definition # Set to print the raw YAML definition as well
  --show-secrets # Show static secrets in plaintext rather than '[secret]'
  --value: string@$PULUMI_ESC_FORMATS # Format to print the retrieved value in
]

# Set a value within an environment
@example "Set a value in an environment" "pulumi env set <environment_name> <key> <value>"
export extern "pulumi env set" [
  env_name: string # Environment identifier
  value_path: string # Dot-path of the key to set
  value?: string # Value to set (or omit when using --file)
  --draft: string # Set value on a draft without updating the environment ('new' or change-request ID)
  --file(-f): path # Read the value to set from a file (or '-' for stdin)
  (--plaintext | --secret)?
  --string # Always treat the value as a string rather than parsing YAML scalars
]

# Open the environment with the given name and return the resolved result
export extern "pulumi env open" [
  env_name: string # Environment identifier ('[<org>/][<project>/]<environment>[@<version>]')
  value_path?: string # Optional dot-path within the resolved environment
  --draft: string # Open an environment draft with a change-request ID
  --format(-f): string@$PULUMI_ESC_FORMATS # Output format for the opened environment
  --lifetime(-l): string # Lifetime of the opened dynamic credentials (e.g. '2h')
]

# Edit an environment definition
@example "Edit an environment definition" "pulumi env edit <environment_name>"
export extern "pulumi env edit" [
  env_name: string # Environment identifier
  --draft: string # Edit an environment draft ('new' or change-request ID)
  --editor: string # Command to use to edit the environment definition
  --file(-f): path # Replace definition from file instead of launching an editor
  --show-secrets # Show static secrets in plaintext rather than ciphertext
]

# Remove an environment or a value from an environment
@example "Delete a value from an environment" "pulumi env rm <environment_name> <key>"
@example "Delete an environment entirely" "pulumi env rm <environment_name>"
export extern "pulumi env rm" [
  env_name: string # Environment identifier
  value_path?: string # Optional dot-path to remove from the environment
  --draft: string # Remove value from a draft ('new' or change-request ID)
  --yes(-y) # Skip confirmation prompts
]

# Open the environment and run a command with its exported environment variables
export extern "pulumi env run" [
  env_name: string # Environment identifier
  --draft: string # Open an environment draft with a change-request ID
  --interactive(-i) # Treat the executed command as interactive
  --lifetime(-l): string # Lifetime of the opened dynamic credentials
  --
  ...command: string@command
]

# Manage environment versions
export extern "pulumi env version" [
  env_tag?: string # Environment version identifier ('<env>@<version>')
  --utc # Display timestamps in UTC
]

# Show revision history for an environment
export extern "pulumi env version history" [
  env_name: string # Environment identifier
  --utc # Display timestamps in UTC
]

# List tags on an environment's versions
export extern "pulumi env version tag" [
  env_tag?: string # Optional environment tag identifier ('<env>@<tag>')
  --utc # Display timestamps in UTC
]

# Retract a specific revision of an environment
export extern "pulumi env version retract" [
  env_version: string # Environment revision ('<env>@<revision>')
  --reason: string # Reason for retracting the revision
  --replace-with: string # Revision or tag to replace the retracted version with
]

# Roll back an environment to a specific version
export extern "pulumi env version rollback" [
  env_version: string # Target environment version ('<env>@<version>')
  --draft: string # Roll back into a draft ('new' or change-request ID)
]

# Manage environment metadata tags
export extern "pulumi env tag" [
  env_name?: string # Environment identifier
  tag_name?: string # Tag name
  tag_value?: string # Tag value
]

# Get a single environment tag
export extern "pulumi env tag get" [
  env_name: string # Environment identifier
  tag_name: string # Tag name
]

# List environment tags
export extern "pulumi env tag ls" [
  env_name: string # Environment identifier
  --utc # Display timestamps in UTC
]

# Move or rename an environment tag
export extern "pulumi env tag mv" [
  env_name: string # Environment identifier
  current_name: string # Existing tag name
  new_name: string # New tag name
]

# Remove an environment tag
export extern "pulumi env tag rm" [
  env_name: string # Environment identifier
  tag_name: string # Tag name to delete
]

# Set an environment tag
export extern "pulumi env tag set" [
  env_name: string # Environment identifier
  tag_name: string # Tag name
  tag_value?: string # Optional tag value
]

# Show changes between environment versions or environments
export extern "pulumi env diff" [
  env_name: string # Base environment ('[<org>/][<project>/]<env>[@<version>]')
  other_env?: string # Target environment or '@<version>' to compare against
  --draft: string # Diff against an environment draft change-request ID
  --format(-f): string@$PULUMI_ESC_FORMATS # Output format
  --path: string # Subpath within the environment to diff
  --show-secrets # Show static secrets in plaintext rather than '[secret]'
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
