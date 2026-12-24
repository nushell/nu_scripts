# Nushell completion module for Google Cloud SDK (gcloud)

const GCLOUD_VERBOSITY = {
  debug: "Print all debugging output"
  info: "Print informational messages"
  warning: "Print warning and error messages"
  error: "Print error messages only"
  critical: "Print critical failures only"
  none: "Suppress all log messages"
}

const GCLOUD_BASE_FORMATS = {
  json: "JSON structured output"
  yaml: "YAML structured output"
  text: "Flattened key-value text output"
  none: "Disable formatted output"
  default: "Command default format"
  config: "INI configuration format"
  flattened: "Flattened key-value output"
  list: "Bulleted list output"
  object: "Python-style object dump"
}

const GCP_REGIONS = {
  us-central1: "Council Bluffs, Iowa, North America"
  us-east1: "Moncks Corner, South Carolina, North America"
  us-east4: "Ashburn, Northern Virginia, North America"
  us-east5: "Columbus, Ohio, North America"
  us-south1: "Dallas, Texas, North America"
  us-west1: "The Dalles, Oregon, North America"
  us-west2: "Los Angeles, California, North America"
  us-west3: "Salt Lake City, Utah, North America"
  us-west4: "Las Vegas, Nevada, North America"
  northamerica-northeast1: "Montreal, Quebec, North America"
  northamerica-northeast2: "Toronto, Ontario, North America"
  southamerica-east1: "Osasco, Sao Paulo, South America"
  europe-west1: "St. Ghislain, Belgium, Europe"
  europe-west2: "London, England, Europe"
  europe-west3: "Frankfurt, Germany, Europe"
  europe-west4: "Eemshaven, Netherlands, Europe"
  europe-west6: "Zurich, Switzerland, Europe"
  europe-west9: "Paris, France, Europe"
  europe-north1: "Hamina, Finland, Europe"
  europe-central2: "Warsaw, Poland, Europe"
  asia-east1: "Changhua County, Taiwan, Asia"
  asia-east2: "Hong Kong, Asia"
  asia-northeast1: "Tokyo, Japan, Asia"
  asia-northeast2: "Osaka, Japan, Asia"
  asia-northeast3: "Seoul, South Korea, Asia"
  asia-south1: "Mumbai, India, Asia"
  asia-southeast1: "Jurong West, Singapore, Asia"
  australia-southeast1: "Sydney, Australia"
  me-west1: "Tel Aviv, Israel, Middle East"
}

const GCP_ZONES = {
  us-central1-a: "Iowa zone A"
  us-central1-b: "Iowa zone B"
  us-central1-c: "Iowa zone C"
  us-central1-f: "Iowa zone F"
  us-east1-b: "South Carolina zone B"
  us-east1-c: "South Carolina zone C"
  us-east1-d: "South Carolina zone D"
  us-east4-a: "Northern Virginia zone A"
  us-east4-b: "Northern Virginia zone B"
  us-east4-c: "Northern Virginia zone C"
  us-west1-a: "Oregon zone A"
  us-west1-b: "Oregon zone B"
  us-west2-a: "Los Angeles zone A"
  europe-west1-b: "Belgium zone B"
  europe-west1-c: "Belgium zone C"
  europe-west2-a: "London zone A"
  europe-west3-a: "Frankfurt zone A"
  europe-west4-a: "Netherlands zone A"
  asia-east1-a: "Taiwan zone A"
  asia-northeast1-a: "Tokyo zone A"
  asia-southeast1-a: "Singapore zone A"
}

const GCP_MACHINE_TYPES = {
  e2-micro: "Shared-core 2 vCPU, 1 GB RAM"
  e2-small: "Shared-core 2 vCPU, 2 GB RAM"
  e2-medium: "Shared-core 2 vCPU, 4 GB RAM"
  e2-standard-2: "2 vCPU, 8 GB RAM"
  e2-standard-4: "4 vCPU, 16 GB RAM"
  e2-standard-8: "8 vCPU, 32 GB RAM"
  n2-standard-2: "Intel Cascade/Ice Lake 2 vCPU, 8 GB RAM"
  n2-standard-4: "Intel Cascade/Ice Lake 4 vCPU, 16 GB RAM"
  n2-standard-8: "Intel Cascade/Ice Lake 8 vCPU, 32 GB RAM"
  n2d-standard-4: "AMD EPYC 4 vCPU, 16 GB RAM"
  c3-standard-4: "4th Gen Xeon 4 vCPU, 16 GB RAM"
  c4-standard-4: "5th Gen Xeon 4 vCPU, 15 GB RAM"
  t2a-standard-4: "Ampere Altra Arm 4 vCPU, 16 GB RAM"
  g2-standard-4: "NVIDIA L4 GPU 4 vCPU, 16 GB RAM"
  a2-highgpu-1g: "NVIDIA A100 40GB GPU 12 vCPU, 85 GB RAM"
}

const GCLOUD_CONFIG_PROPS = {
  "core/project": "Default Google Cloud project ID"
  "core/account": "Active Google account email"
  "core/region": "Default region"
  "core/verbosity": "Default logging verbosity"
  "core/disable_prompts": "Disable interactive prompts"
  "compute/region": "Default Compute Engine region"
  "compute/zone": "Default Compute Engine zone"
  "run/region": "Default Cloud Run region"
  "run/platform": "Cloud Run target platform"
  "container/cluster": "Default GKE cluster name"
  "functions/region": "Default Cloud Functions region"
  "artifacts/repository": "Default Artifact Registry repository"
  "artifacts/location": "Default Artifact Registry location"
  "billing/quota_project": "Billing and quota project"
}

const GCLOUD_COMPONENTS = {
  bq: "BigQuery command-line tool"
  gsutil: "Cloud Storage legacy CLI"
  kubectl: "Kubernetes command-line tool"
  gke-gcloud-auth-plugin: "GKE kubeconfig authentication plugin"
  beta: "gcloud Beta Commands"
  alpha: "gcloud Alpha Commands"
  cloud-run-proxy: "Cloud Run local authentication proxy"
  cloud_sql_proxy: "Cloud SQL Auth Proxy"
  docker-credential-gcr: "Docker credential helper for GCR/Artifact Registry"
  pubsub-emulator: "Cloud Pub/Sub local emulator"
  firestore-emulator: "Cloud Firestore local emulator"
  bigtable: "Cloud Bigtable Emulator"
  spanner-emulator: "Cloud Spanner local emulator"
  minikube: "Local Kubernetes cluster manager"
  skaffold: "Continuous Kubernetes development tool"
  terraform-tools: "Google Cloud Terraform validation tools"
}

const GCLOUD_TOPICS = {
  accessibility: "Accessibility features reference"
  cli-trees: "CLI tree file format reference"
  client-certificate: "Client certificate authorization"
  configurations: "Named configuration management"
  datetimes: "Date and time input formats"
  escaping: "List and dictionary escaping syntax"
  filters: "Resource filter expression syntax"
  flags-file: "YAML flags-file reference"
  formats: "Resource output format and projection syntax"
  gcloudignore: ".gcloudignore file syntax"
  projections: "Output projection keys and transforms"
  resource-keys: "Resource key naming reference"
   startup: "Startup performance guide"
  uninstall: "Uninstalling Google Cloud CLI"
}

# Structured gcloud --format projection grammar
type gcloud-format = string@$GCLOUD_BASE_FORMATS | ["value" ("[" attrs: text "]")? "(" fields: text ")"] | ["table" ("[" attrs: text "]")? "(" fields: text ")"] | ["csv" ("[" attrs: text "]")? "(" fields: text ")"] | ["list" ("[" attrs: text "]")? "(" fields: text ")"] | string

# Structured key=value pair
type gcloud-kv = [key: string "=" value: string]

def gcloud-config-dir []: nothing -> string {
  let env_dir = ($env.CLOUDSDK_CONFIG? | default "")
  if ($env_dir | is-not-empty) {
    $env_dir | path expand
  } else {
    "~/.config/gcloud" | path expand
  }
}

def parse-gcloud-ini [file: string, config_name: string, active_name: string]: nothing -> record {
  let content = (try { open --raw $file } catch { "" })
  mut section = "core"
  mut project = ""
  mut account = ""
  mut region = ""
  mut zone = ""
  for raw_line in ($content | lines) {
    let line = ($raw_line | str trim)
    if ($line | is-empty) or ($line | str starts-with "#") or ($line | str starts-with ";") {
      continue
    }
    if ($line | str starts-with "[") and ($line | str ends-with "]") {
      $section = ($line | str substring 1..<-1 | str trim)
    } else if ($line | str contains "=") {
      let parts = ($line | split row -n 2 "=")
      let k = ($parts | get 0 | str trim)
      let v = ($parts | get 1 | str trim)
      if $section == "core" and $k == "project" and ($v | is-not-empty) {
        $project = $v
      } else if $section == "core" and $k == "account" and ($v | is-not-empty) {
        $account = $v
      } else if ($section in ["compute" "run" "functions" "core"]) and $k == "region" and ($v | is-not-empty) and ($region | is-empty) {
        $region = $v
      } else if $section == "compute" and $k == "zone" and ($v | is-not-empty) {
        $zone = $v
      }
    }
  }
  {
    configuration: $config_name
    active: ($config_name == $active_name)
    project: $project
    account: $account
    region: $region
    zone: $zone
  }
}

@refresh --watch [~/.config/gcloud/active_config ~/.config/gcloud/configurations ~/.config/gcloud/properties]
def gcloud-configs []: nothing -> table<configuration: string, project: string, account: string, region: string, zone: string, description: string> {
  let dir = (gcloud-config-dir)
  let active_path = ($dir | path join "active_config")
  let active = (if ($active_path | path exists) {
    try { open --raw $active_path | lines | first | default "" | str trim } catch { "" }
  } else {
    ""
  })
  let cfg_dir = ($dir | path join "configurations")
  mut rows = []
  if ($cfg_dir | path exists) {
    let files = (try { %ls $cfg_dir | where type == file | get name } catch { [] })
    for f in $files {
      let base = ($f | path basename)
      if ($base | str starts-with "config_") {
        let name = ($base | str replace "config_" "")
        let parsed = (parse-gcloud-ini $f $name $active)
        let marker = (if $parsed.active { " (active)" } else { "" })
        let desc_parts = ([$parsed.project $parsed.account $parsed.region] | where {|x| $x | is-not-empty})
        let desc = $"gcloud configuration($marker): ($desc_parts | str join ', ')"
        $rows = ($rows | append {
          configuration: $parsed.configuration
          project: $parsed.project
          account: $parsed.account
          region: $parsed.region
          zone: $parsed.zone
          description: $desc
        })
      }
    }
  }
  let props_path = ($dir | path join "properties")
  if ($props_path | path exists) and ($rows | is-empty) {
    let parsed = (parse-gcloud-ini $props_path "default" "default")
    $rows = ($rows | append {
      configuration: "default"
      project: $parsed.project
      account: $parsed.account
      region: $parsed.region
      zone: $parsed.zone
      description: "gcloud properties configuration"
    })
  }
  $rows
}

@refresh --watch [~/.config/gcloud/active_config ~/.config/gcloud/configurations ~/.config/gcloud/properties]
def gcloud-projects []: nothing -> table<project: string, description: string> {
  let env_proj = ($env.CLOUDSDK_CORE_PROJECT? | default ($env.GOOGLE_CLOUD_PROJECT? | default ""))
  mut seen = []
  mut out = []
  if ($env_proj | is-not-empty) {
    $seen = ($seen | append $env_proj)
    $out = ($out | append {project: $env_proj, description: "Active project from environment"})
  }
  for row in (gcloud-configs) {
    if ($row.project | is-not-empty) and not ($row.project in $seen) {
      $seen = ($seen | append $row.project)
      $out = ($out | append {project: $row.project, description: $"Project from configuration ($row.configuration)"})
    }
  }
  $out
}

@refresh --watch [~/.config/gcloud/active_config ~/.config/gcloud/configurations ~/.config/gcloud/properties]
def gcloud-accounts []: nothing -> table<account: string, description: string> {
  mut seen = []
  mut out = []
  for row in (gcloud-configs) {
    if ($row.account | is-not-empty) and not ($row.account in $seen) {
      $seen = ($seen | append $row.account)
      $out = ($out | append {account: $row.account, description: $"Account in configuration ($row.configuration)"})
    }
  }
  $out
}

@refresh --watch [~/.config/gcloud/active_config ~/.config/gcloud/configurations ~/.config/gcloud/properties]
def gcloud-regions []: nothing -> table<region: string, description: string> {
  mut seen = []
  mut out = []
  for row in (gcloud-configs) {
    if ($row.region | is-not-empty) and not ($row.region in $seen) {
      $seen = ($seen | append $row.region)
      $out = ($out | append {region: $row.region, description: $"Configured default region [($row.configuration)]"})
    }
  }
  $out
}

@refresh --watch [~/.config/gcloud/active_config ~/.config/gcloud/configurations ~/.config/gcloud/properties]
def gcloud-zones []: nothing -> table<zone: string, description: string> {
  mut seen = []
  mut out = []
  for row in (gcloud-configs) {
    if ($row.zone | is-not-empty) and not ($row.zone in $seen) {
      $seen = ($seen | append $row.zone)
      $out = ($out | append {zone: $row.zone, description: $"Configured default zone [($row.configuration)]"})
    }
  }
  $out
}

type gcp-region = string@gcloud-regions.region | string@$GCP_REGIONS | string
type gcp-zone = string@gcloud-zones.zone | string@$GCP_ZONES | string

# Common IAM policy binding options
type gcloud-iam-binding-flags = (
  --member: ["user:" email: string | "serviceAccount:" sa: string | "group:" grp: string | "domain:" dom: string | "allUsers" | "allAuthenticatedUsers" | string] # Principal receiving role
  --role: ["roles/" name: string | "projects/" proj: string "/roles/" custom: string | "organizations/" org: string "/roles/" custom_org: string | string] # IAM role name
  --condition: string # IAM condition specification
  --condition-from-file: path # Read IAM condition from file
)

# Google Cloud CLI root command
@global
@example "Deploy an app's code and configuration to the App Engine server" "gcloud app deploy <deployables>"
@example "List all versions of all services deployed to the App Engine server" "gcloud app versions list"
@example "Open the current app in a web browser" "gcloud app browse"
@example "Create an App Engine app within the current project" "gcloud app create"
@example "Display the latest App Engine app logs" "gcloud app logs read"
@example "Search the `gcloud` CLI reference documents for specific terms" "gcloud help"
@example "Decrypt a file using a specified key, key ring, and location" "gcloud kms decrypt --key=<key_name> --keyring=<keyring_name> --location=<global> --ciphertext-file=<path_to_ciphertext> --plaintext-file=<path_to_plaintext>"
@example "Decrypt a file with additional authenticated data (AAD) and write the decrypted plaintext to `stdout`" "gcloud kms decrypt --key=<key_name> --keyring=<keyring_name> --location=<global> --additional-authenticated-data-file=<path_to_file_aad> --ciphertext-file=<path_to_ciphertext> --plaintext-file=-"
@example "Display help for a given command" "gcloud help <command>"
export extern gcloud [
  --project: string@gcloud-projects.project | string # Google Cloud project ID to use for this invocation
  --account: string@gcloud-accounts.account | string # Google Cloud user or service account to use
  --configuration: string@gcloud-configs.configuration | string # Named gcloud configuration to use
  --billing-project: string@gcloud-projects.project | string # Project charged for quota and billing
  --impersonate-service-account: string # Service account email chain to impersonate
  --format: gcloud-format # Output format or projection expression
  --filter: string # Boolean resource filter expression
  --flatten: list<string> # Flatten resource list slices by key
  --limit: int # Maximum number of resources to list
  --page-size: int # Resource count per API page request
  --sort-by: list<["~" field: string | field: string]> # Comma-separated sort field keys (~ for descending)
  --uri # Print resource URIs instead of formatted records
  --verbosity: string@$GCLOUD_VERBOSITY # Logging verbosity threshold
  --[no-]user-output-enabled # Print user-intended output to the console
  --quiet(-q) # Disable all interactive prompts
  --log-http # Log all HTTP server requests and responses
  --trace-token: string # Token used to route traces of service requests
  --flags-file: path # YAML or JSON dictionary of flag:value pairs
  --access-token-file: path # File containing OAuth2 access token
  --version(-v) # Print gcloud version information
]

# Beta release track commands
export extern "gcloud beta" [
  ...args: string@(argv-of gcloud) # Run any gcloud command in the Beta track
]

# Alpha release track commands
export extern "gcloud alpha" [
  ...args: string@(argv-of gcloud) # Run any gcloud command in the Alpha track
]

# Display information about the current gcloud environment
@example "Check network connectivity and hidden properties" "gcloud info --run-diagnostics"
@example "Print the contents of the most recent log file" "gcloud info --show-log"
export extern "gcloud info" [
  --anonymize # Minimize personal identifiable information
  --run-diagnostics # Run network and connectivity diagnostics
  --show-log # Print contents of the most recent log file
]

# Initialize or reinitialize gcloud workspace settings
@example "Launch a workflow without diagnostics" "gcloud init --skip-diagnostics"
@example "Use the console for authentication" "gcloud init --console-only"
export extern "gcloud init" [
  --console-only # Prevent launching a browser for authorization
  --no-browser # Authorize using another machine without launching browser
  --skip-diagnostics # Bypass network diagnostic checks
]

# Print version information for installed Cloud SDK components
export extern "gcloud version" []

# Provide feedback to the Google Cloud CLI team
@example "Provide feedback to the `gcloud` team and attach a log file" "gcloud feedback --log-file <log_file>"
export extern "gcloud feedback" []

# Display gcloud cheat sheet of common commands
export extern "gcloud cheatsheet" []

# Supplementary help topics for gcloud syntax and concepts
@example "View supplementary help material for non-command topics like accessibility, filtering, and formatting" "gcloud topic <topic_name>"
@example "List all available topics" "gcloud topic --help"
export extern "gcloud topic" [
  topic?: string@$GCLOUD_TOPICS # Supplementary topic to display
]

# Manage oauth2 credentials for the Google Cloud CLI
export extern "gcloud auth" []

# Authorize gcloud to access the Cloud Platform with Google user credentials
export extern "gcloud auth login" [
  account?: string@gcloud-accounts.account | string # User account email to authorize
  --brief # Minimal user output
  --cred-file: path # Authorize using credential or service account file
  --[no-]launch-browser # Launch a browser for web authorization flow
  --no-browser # Authorize via cross-machine flow without local browser
  --update-adc # Write credentials to Application Default Credentials location
  --force # Re-run web authorization even if account already has valid credentials
  --enable-gdrive-access # Request Google Drive scope
  --login-config: path # Workload workforce identity federation login configuration
]

# Authorize access to Google Cloud with a service account key
export extern "gcloud auth activate-service-account" [
  account?: string # Service account email address
  --key-file: path # Path to service account private key JSON/P12 file
  --password-file: path # File containing password for P12 key
  --prompt-for-password # Prompt interactively for P12 key password
]

# Manage active Application Default Credentials (ADC)
export extern "gcloud auth application-default" []

# Acquire new user credentials to use for Application Default Credentials
export extern "gcloud auth application-default login" [
  --client-id-file: path # OAuth2 client ID JSON file
  --[no-]launch-browser # Launch local web browser for OAuth flow
  --no-browser # Use remote browser flow
  --scopes: list<string> # Comma-separated OAuth scopes
  --disable-quota-project # Skip writing quota project to ADC file
  --login-config: path # Workforce identity configuration file
]

# Print an access token for your current Application Default Credentials
export extern "gcloud auth application-default print-access-token" [
  --scopes: list<string> # OAuth scopes to scope token to
]

# Revoke previously generated Application Default Credentials
export extern "gcloud auth application-default revoke" []

# Update or add a quota project in Application Default Credentials
export extern "gcloud auth application-default set-quota-project" [
  quota_project: string@gcloud-projects.project | string # Project ID to bill quota to
]

# Register gcloud as a Docker credential helper
export extern "gcloud auth configure-docker" [
  registries?: list<string> # Comma-separated Container/Artifact Registry hostnames
  --include-artifact-registry # Include all standard Artifact Registry domains
]

# List credentialed accounts and identify the active account
export extern "gcloud auth list" [
  --filter-account: string@gcloud-accounts.account | string # Filter list to one account
]

# Print an access token for the specified account
export extern "gcloud auth print-access-token" [
  account?: string@gcloud-accounts.account | string # Account to print token for
  --lifetime: int # Access token lifetime in seconds
  --scopes: list<string> # Comma-separated OAuth scopes
]

# Print an identity token for the specified account
export extern "gcloud auth print-identity-token" [
  account?: string@gcloud-accounts.account | string # Account to print OIDC token for
  --audiences: string # Intended audience URI for the identity token
  --include-email # Include service account email claim
  --token-format: string@[standard full] # Identity token claims format
]

# Revoke access credentials for an account
export extern "gcloud auth revoke" [
  ...accounts: string@gcloud-accounts.account | string # Accounts to revoke
  --all # Revoke credentials for all accounts
]

# View and edit Google Cloud CLI properties
export extern "gcloud config" []

# Print the value of a Google Cloud CLI property
@example "Fetch the value of a `gcloud` property" "gcloud config get <property>"
export extern "gcloud config get(get-value)" [
  property: string@$GCLOUD_CONFIG_PROPS | [section: string "/" prop: string] | string # Property in section/property form
]

# List Google Cloud CLI properties for the currently active configuration
export extern "gcloud config list" [
  property?: string@$GCLOUD_CONFIG_PROPS | string # Optional section/property to display
  --all # List unset properties as well as set ones
]

# Set a Google Cloud CLI property
@example "Set the project property in the core section" "gcloud config set project <project_id>"
@example "Set the compute zone for future operations" "gcloud config set compute/zone <zone_name>"
@example "Disable prompting to make gcloud suitable for scripting" "gcloud config set disable_prompts true"
@example "Define a property (like compute/zone) for the current configuration" "gcloud config set <property> <value>"
@example "Set the active project" "gcloud config set project <project_name>"
export extern "gcloud config set" [
  property: string@$GCLOUD_CONFIG_PROPS | [section: string "/" prop: string] | string # Property to update
  value: string # New property value
  --installation # Set property across the entire gcloud installation
]

# Unset a Google Cloud CLI property
@example "Unset a previously set property" "gcloud config unset <property_name>"
export extern "gcloud config unset" [
  property: string@$GCLOUD_CONFIG_PROPS | [section: string "/" prop: string] | string # Property to clear
  --installation # Unset property in installation-wide config
]

# Manage the set of gcloud named configurations
export extern "gcloud config configurations" []

# Activate an existing named configuration
@example "Switch between different configuration profiles" "gcloud config configurations activate <configuration_name>"
export extern "gcloud config configurations activate" [
  configuration_name: string@gcloud-configs.configuration | string # Configuration name to activate
]

# Create a new named configuration
@example "Create a new configuration profile" "gcloud config configurations create <configuration_name>"
export extern "gcloud config configurations create" [
  configuration_name: string # Name of configuration to create
  --[no-]activate # Activate the configuration immediately after creation
]

# Delete one or more named configurations
export extern "gcloud config configurations delete" [
  ...configuration_names: string@gcloud-configs.configuration | string # Configurations to delete
]

# Describe a named configuration
export extern "gcloud config configurations describe" [
  configuration_name: string@gcloud-configs.configuration | string # Configuration to inspect
  --all # Include unset properties
]

# List existing named configurations
export extern "gcloud config configurations list" []

# Rename a named configuration
export extern "gcloud config configurations rename" [
  configuration_name: string@gcloud-configs.configuration | string # Existing configuration name
  --new-name: string # Replacement configuration name
]

# List, install, update, or remove Google Cloud CLI components
export extern "gcloud components" []

# Install one or more Google Cloud CLI components
@example "Install one or more components (installs any dependencies as well)" "gcloud components install <component_id1> <component_id2>"
export extern "gcloud components install" [
  ...component_ids: string@$GCLOUD_COMPONENTS | string # Component IDs to install
  --version: string # Specific SDK version
]

# List status of all Google Cloud CLI components
export extern "gcloud components list" [
  --only-local-state # Only show locally installed components
  --show-hidden # Include hidden internal components
  --show-platform # Show operating system and architecture details
]

# Reinstall the Google Cloud CLI with the same components
export extern "gcloud components reinstall" []

# Remove one or more installed components
export extern "gcloud components remove" [
  ...component_ids: string@$GCLOUD_COMPONENTS | string # Component IDs to uninstall
]

# Restore the Google Cloud CLI installation to its previous state
export extern "gcloud components restore" []

# Update all installed components to the latest version
@example "Update all components to a specific version" "gcloud components update --version=<1_2_3>"
@example "Update components without confirmation (useful for automation scripts)" "gcloud components update --quiet"
export extern "gcloud components update" [
  ...component_ids: string@$GCLOUD_COMPONENTS | string # Optional specific component IDs
  --version: string # Target Cloud SDK version
]

# Manage additional component repositories
export extern "gcloud components repositories" []
export extern "gcloud components repositories add" [...urls: string]
export extern "gcloud components repositories list" []
export extern "gcloud components repositories remove" [...urls: string, --all]

# Create and manage project access policies
export extern "gcloud projects" []

@example "Add an IAM policy binding to a specified project" "gcloud projects add-iam-policy-binding <project_id> --member <principal> --role <role>"
export extern "gcloud projects add-iam-policy-binding" [
  project_id: string@gcloud-projects.project | string # Project ID or number
  ...gcloud-iam-binding-flags
]

export extern "gcloud projects remove-iam-policy-binding" [
  project_id: string@gcloud-projects.project | string # Project ID or number
  ...gcloud-iam-binding-flags
  --all # Remove all bindings matching principal and role
]

@example "Create a new project" "gcloud projects create <project_id_project_number>"
export extern "gcloud projects create" [
  project_id?: string # Unique ID for the new project
  --name: string # Human-readable project display name
  --organization: string # Parent organization ID
  --folder: string # Parent folder ID
  --labels: list<gcloud-kv> # Key-value resource labels
  --set-as-default # Set newly created project as core/project
  --enable-cloud-apis # Enable cloudapis.googleapis.com at creation
]

@example "Delete a project" "gcloud projects delete <project_id_project_number>"
export extern "gcloud projects delete" [
  project_id: string@gcloud-projects.project | string # Project ID to delete
]

@example "Display metadata for a project" "gcloud projects describe <project_id>"
export extern "gcloud projects describe" [
  project_id: string@gcloud-projects.project | string # Project ID to inspect
]

export extern "gcloud projects get-ancestors" [
  project_id: string@gcloud-projects.project | string # Project ID
]

export extern "gcloud projects get-iam-policy" [
  project_id: string@gcloud-projects.project | string # Project ID
]

export extern "gcloud projects set-iam-policy" [
  project_id: string@gcloud-projects.project | string # Project ID
  policy_file: path # JSON or YAML IAM policy file
]

export extern "gcloud projects list" []

export extern "gcloud projects move" [
  project_id: string@gcloud-projects.project | string # Project ID to move
  (--organization: string | --folder: string)? # Destination parent
]

export extern "gcloud projects undelete" [
  project_id: string # Project ID to restore
]

export extern "gcloud projects update" [
  project_id: string@gcloud-projects.project | string # Project ID to update
  --name: string # New project display name
  --update-labels: list<gcloud-kv> # Labels to add or update
  --remove-labels: list<string> # Label keys to remove
  --clear-labels # Remove all labels
]

# Manage IAM service accounts, roles, and workload identity pools
@example "List IAM grantable roles for a resource" "gcloud iam list-grantable-roles <resource>"
export extern "gcloud iam" []
export extern "gcloud iam roles" []

@example "Create a custom role for an organization or project" "gcloud iam roles create <role_name> --<organization_project> <organization_project_id> --file <path_to_role_yaml>"
export extern "gcloud iam roles create" [
  role_id: string # Custom role ID
  (--project: string@gcloud-projects.project | string | --organization: string)?
  --title: string # Short human-readable title
  --description: string # Detailed role description
  --permissions: list<string> # Comma-separated IAM permissions
  --stage: string@[ALPHA BETA GA DEPRECATED DISABLED] # Launch stage
  --file: path # YAML definition file
]

export extern "gcloud iam roles copy" [
  --source: string # Source role name
  --destination: string # Destination custom role ID
  --dest-project: string@gcloud-projects.project | string # Destination project
  --dest-organization: string # Destination organization
]

export extern "gcloud iam roles delete" [role_id: string, --organization: string]
export extern "gcloud iam roles describe" [role_id: string, --organization: string]
export extern "gcloud iam roles list" [--organization: string, --show-deleted]
export extern "gcloud iam roles undelete" [role_id: string, --organization: string]
export extern "gcloud iam roles update" [
  role_id: string
  --organization: string
  --title: string
  --description: string
  --permissions: list<string>
  --add-permissions: list<string>
  --remove-permissions: list<string>
  --stage: string@[ALPHA BETA GA DEPRECATED DISABLED]
  --file: path
]

export extern "gcloud iam service-accounts" []
@example "Create a service account for a project" "gcloud iam service-accounts create <name>"
export extern "gcloud iam service-accounts create" [
  name: string # Service account short ID
  --display-name: string # Human-readable display name
  --description: string # Service account description
]
export extern "gcloud iam service-accounts delete" [service_account: string]
export extern "gcloud iam service-accounts describe" [service_account: string]
export extern "gcloud iam service-accounts disable" [service_account: string]
export extern "gcloud iam service-accounts enable" [service_account: string]
export extern "gcloud iam service-accounts list" []
export extern "gcloud iam service-accounts undelete" [account_id: string]
export extern "gcloud iam service-accounts update" [
  service_account: string
  --display-name: string
  --description: string
]
export extern "gcloud iam service-accounts get-iam-policy" [service_account: string]
@example "Replace existing IAM policy binding" "gcloud iam service-accounts set-iam-policy <service_account_email> <policy_file>"
export extern "gcloud iam service-accounts set-iam-policy" [service_account: string, policy_file: path]
@example "Add an IAM policy binding to a service account" "gcloud iam service-accounts add-iam-policy-binding <service_account_email> --member <member> --role <role>"
export extern "gcloud iam service-accounts add-iam-policy-binding" [
  service_account: string
  ...gcloud-iam-binding-flags
]
export extern "gcloud iam service-accounts remove-iam-policy-binding" [
  service_account: string
  ...gcloud-iam-binding-flags
]
export extern "gcloud iam service-accounts sign-blob" [
  input_file: path
  output_file: path
  --iam-account: string # Service account email used to sign
]
export extern "gcloud iam service-accounts sign-jwt" [
  input_file: path
  output_file: path
  --iam-account: string # Service account email used to sign
]

export extern "gcloud iam service-accounts keys" []
export extern "gcloud iam service-accounts keys create" [
  output_file: path
  --iam-account: string # Service account email
  --key-file-type: string@[json p12] # Private key format
]
export extern "gcloud iam service-accounts keys delete" [key_id: string, --iam-account: string]
export extern "gcloud iam service-accounts keys describe" [key_id: string, --iam-account: string]
@example "List a service account's keys" "gcloud iam service-accounts keys list --iam-account <service_account_email>"
export extern "gcloud iam service-accounts keys list" [--iam-account: string, --managed-by: string@[user system any]]
export extern "gcloud iam service-accounts keys upload" [input_file: path, --iam-account: string]

export extern "gcloud iam workload-identity-pools" []
export extern "gcloud iam workload-identity-pools create" [
  pool_id: string
  --location: string@[global] | string
  --display-name: string
  --description: string
  --disabled
]
export extern "gcloud iam workload-identity-pools delete" [pool_id: string, --location: string@[global] | string]
export extern "gcloud iam workload-identity-pools describe" [pool_id: string, --location: string@[global] | string]
export extern "gcloud iam workload-identity-pools list" [--location: string@[global] | string, --show-deleted]
export extern "gcloud iam workload-identity-pools undelete" [pool_id: string, --location: string@[global] | string]
export extern "gcloud iam workload-identity-pools update" [
  pool_id: string
  --location: string@[global] | string
  --display-name: string
  --description: string
  --disabled
]

export extern "gcloud iam workload-identity-pools providers" []
export extern "gcloud iam workload-identity-pools providers create-oidc" [
  provider_id: string
  --workload-identity-pool: string
  --location: string@[global] | string
  --issuer-uri: string
  --allowed-audiences: list<string>
  --attribute-mapping: list<gcloud-kv>
  --attribute-condition: string
]
export extern "gcloud iam workload-identity-pools providers create-aws" [
  provider_id: string
  --workload-identity-pool: string
  --location: string@[global] | string
  --account-id: string
  --attribute-mapping: list<gcloud-kv>
]
export extern "gcloud iam workload-identity-pools providers delete" [provider_id: string, --workload-identity-pool: string, --location: string]
export extern "gcloud iam workload-identity-pools providers describe" [provider_id: string, --workload-identity-pool: string, --location: string]
export extern "gcloud iam workload-identity-pools providers list" [--workload-identity-pool: string, --location: string]

# Create and manipulate Compute Engine virtual machines, disks, and networks
@example "Display a snapshot's details" "gcloud compute snapshots describe <snapshot_name>"
@example "Delete a snapshot" "gcloud compute snapshots delete <snapshot_name>"
export extern "gcloud compute" []

export extern "gcloud compute instances" []
@example "Create a VM instance" "gcloud compute instances create <instance_name>"
export extern "gcloud compute instances create" [
  ...instance_names: string # Names of VM instances to create
  --zone: gcp-zone # Compute zone for the instance
  --machine-type: string@$GCP_MACHINE_TYPES | string # Machine type preset or custom spec
  --image: string # Exact boot disk image name
  --image-family: string # Boot disk image family
  --image-project: string # Project hosting boot disk image
  --boot-disk-size: string # Boot disk capacity (e.g. 50GB)
  --boot-disk-type: string@[pd-standard pd-balanced pd-ssd pd-extreme hyperdisk-balanced] # Boot disk storage class
  --network: string # VPC network name
  --subnet: string # VPC subnetwork name
  --tags: list<string> # Network firewall tags
  --labels: list<gcloud-kv> # Resource labels
  --metadata: list<gcloud-kv> # Instance metadata key=value entries
  --metadata-from-file: list<[key: string "=" file: path]> # Metadata loaded from local files
  --service-account: string # Attached service account email
  --scopes: list<string> # OAuth access scopes
  --preemptible # Create a preemptible VM instance
  --provisioning-model: string@[STANDARD SPOT] # VM provisioning model
  --no-address # Do not assign an external IP address
  --async # Return immediately without waiting for operation completion
]
export extern "gcloud compute instances delete" [...names: string, --zone: gcp-zone, --keep-disks: string@[boot data all none]]
@example "Display a VM instance's details" "gcloud compute instances describe <instance_name>"
export extern "gcloud compute instances describe" [name: string, --zone: gcp-zone]
export extern "gcloud compute instances list" [--zones: list<gcp-zone>, --regexp(-r): string]
export extern "gcloud compute instances start" [...names: string, --zone: gcp-zone, --async]
export extern "gcloud compute instances stop" [...names: string, --zone: gcp-zone, --discard-local-ssd, --async]
export extern "gcloud compute instances reset" [...names: string, --zone: gcp-zone]
export extern "gcloud compute instances suspend" [...names: string, --zone: gcp-zone, --async]
export extern "gcloud compute instances resume" [...names: string, --zone: gcp-zone, --async]
export extern "gcloud compute instances add-tags" [name: string, --zone: gcp-zone, --tags: list<string>]
export extern "gcloud compute instances remove-tags" [name: string, --zone: gcp-zone, --tags: list<string>, --all]
export extern "gcloud compute instances add-metadata" [name: string, --zone: gcp-zone, --metadata: list<gcloud-kv>, --metadata-from-file: list<[key: string "=" file: path]>]
export extern "gcloud compute instances remove-metadata" [name: string, --zone: gcp-zone, --keys: list<string>, --all]
export extern "gcloud compute instances set-machine-type" [name: string, --zone: gcp-zone, --machine-type: string@$GCP_MACHINE_TYPES | string]
export extern "gcloud compute instances attach-disk" [name: string, --zone: gcp-zone, --disk: string, --device-name: string, --mode: string@[ro rw]]
export extern "gcloud compute instances detach-disk" [name: string, --zone: gcp-zone, --disk: string, --device-name: string]
export extern "gcloud compute instances get-serial-port-output" [name: string, --zone: gcp-zone, --port: int@[1 2 3 4]]

@example "Connect to a VM instance using SSH" "gcloud compute ssh <instance_name>"
@example "SSH into a virtual machine instance" "gcloud compute ssh <user>@<instance>"
export extern "gcloud compute ssh" [
  destination: [(user: string "@")? instance: string] # Optional user@ and Compute Engine VM name
  --zone: gcp-zone # Zone of the target VM
  --command: string # Command to execute on the remote VM
  --tunnel-through-iap # Tunnel SSH connection over Identity-Aware Proxy
  --internal-ip # Connect via internal VPC IP address
  --dry-run # Print underlying ssh command without executing
  --plain # Suppress automatic Google SSH key management
  --ssh-flag*: string # Additional flag forwarded to ssh
  --ssh-key-file: path # Path to SSH private key
  --
  ...ssh_args: string # Raw arguments forwarded directly to ssh
]

export extern "gcloud compute scp" [
  ...files: string # Local paths or [[user@]instance:]path remote specs
  --zone: gcp-zone # Zone of the Compute Engine VM
  --recurse # Copy directories recursively
  --compress # Enable SSH compression
  --tunnel-through-iap # Tunnel SCP over Identity-Aware Proxy
  --internal-ip # Connect using internal IP
  --dry-run # Print underlying scp invocation
  --plain # Suppress automatic SSH key handling
  --scp-flag*: string # Additional flag passed to scp
  --port: int # Remote SSH port
]

export extern "gcloud compute start-iap-tunnel" [
  instance_name: string # Target VM instance name
  instance_port: int # Target port on the VM
  --zone: gcp-zone # Zone of the instance
  --local-host-port: [host: string ":" port: int] # Local bind host:port
  --network: string # Network name for NIC selection
  --region: gcp-region # Region for network endpoint groups
]

export extern "gcloud compute disks" []
export extern "gcloud compute disks create" [...names: string, --zone: gcp-zone, --region: gcp-region, --size: string, --type: string@[pd-standard pd-balanced pd-ssd pd-extreme hyperdisk-balanced], --source-snapshot: string, --image: string, --image-family: string]
export extern "gcloud compute disks delete" [...names: string, --zone: gcp-zone, --region: gcp-region]
export extern "gcloud compute disks describe" [name: string, --zone: gcp-zone, --region: gcp-region]
export extern "gcloud compute disks list" [--zones: list<gcp-zone>]
export extern "gcloud compute disks resize" [...names: string, --zone: gcp-zone, --size: string]
@example "Create a snapshot of a persistent disk" "gcloud compute disks snapshot <disk_name> --snapshot-names <snapshot_name>"
export extern "gcloud compute disks snapshot" [...names: string, --zone: gcp-zone, --snapshot-names: list<string>]

export extern "gcloud compute firewall-rules" []
export extern "gcloud compute firewall-rules create" [
  name: string
  --network: string
  --action: string@[ALLOW DENY]
  --direction: string@[INGRESS EGRESS]
  --rules: list<string>
  --allow: list<string>
  --priority: int
  --source-ranges: list<string>
  --destination-ranges: list<string>
  --source-tags: list<string>
  --target-tags: list<string>
  --disabled
]
export extern "gcloud compute firewall-rules delete" [...names: string]
export extern "gcloud compute firewall-rules describe" [name: string]
export extern "gcloud compute firewall-rules list" []
export extern "gcloud compute firewall-rules update" [name: string, --rules: list<string>, --allow: list<string>, --source-ranges: list<string>, --target-tags: list<string>, --priority: int, --disabled]

export extern "gcloud compute networks" []
export extern "gcloud compute networks create" [name: string, --subnet-mode: string@[auto custom legacy], --bgp-routing-mode: string@[regional global], --mtu: int]
export extern "gcloud compute networks delete" [...names: string]
export extern "gcloud compute networks describe" [name: string]
export extern "gcloud compute networks list" []
export extern "gcloud compute networks update" [name: string, --bgp-routing-mode: string@[regional global]]
export extern "gcloud compute networks subnets" []
export extern "gcloud compute networks subnets create" [name: string, --network: string, --region: gcp-region, --range: string, --enable-private-ip-google-access, --enable-flow-logs]
export extern "gcloud compute networks subnets delete" [...names: string, --region: gcp-region]
export extern "gcloud compute networks subnets describe" [name: string, --region: gcp-region]
export extern "gcloud compute networks subnets list" [--regions: list<gcp-region>, --network: string]
export extern "gcloud compute networks subnets update" [name: string, --region: gcp-region, --enable-private-ip-google-access]
export extern "gcloud compute networks peerings" []
export extern "gcloud compute networks peerings create" [name: string, --network: string, --peer-network: string, --peer-project: string]
export extern "gcloud compute networks peerings delete" [name: string, --network: string]
export extern "gcloud compute networks peerings list" [--network: string]

export extern "gcloud compute addresses" []
export extern "gcloud compute addresses create" [...names: string, --region: gcp-region, --global, --subnet: string, --addresses: string]
export extern "gcloud compute addresses delete" [...names: string, --region: gcp-region, --global]
export extern "gcloud compute addresses describe" [name: string, --region: gcp-region, --global]
export extern "gcloud compute addresses list" [--regions: list<gcp-region>, --global]

export extern "gcloud compute forwarding-rules" []
export extern "gcloud compute forwarding-rules create" [name: string, --region: gcp-region, --global, --ports: list<string>, --address: string, --target-http-proxy: string, --target-https-proxy: string, --backend-service: string]
export extern "gcloud compute forwarding-rules delete" [...names: string, --region: gcp-region, --global]
export extern "gcloud compute forwarding-rules describe" [name: string, --region: gcp-region, --global]
export extern "gcloud compute forwarding-rules list" [--regions: list<gcp-region>, --global]

export extern "gcloud compute images" []
export extern "gcloud compute images create" [name: string, --source-disk: string, --source-disk-zone: gcp-zone, --family: string]
export extern "gcloud compute images delete" [...names: string]
export extern "gcloud compute images deprecate" [name: string, --state: string@[ACTIVE DEPRECATED OBSOLETE DELETED], --replacement: string]
export extern "gcloud compute images describe" [name: string]
export extern "gcloud compute images describe-from-family" [family: string]
export extern "gcloud compute images list" [--no-standard-images, --show-deprecated]

export extern "gcloud compute machine-types" []
export extern "gcloud compute machine-types describe" [name: string@$GCP_MACHINE_TYPES | string, --zone: gcp-zone]
export extern "gcloud compute machine-types list" [--zones: list<gcp-zone>]

export extern "gcloud compute project-info" []
export extern "gcloud compute project-info describe" []
export extern "gcloud compute project-info add-metadata" [--metadata: list<gcloud-kv>, --metadata-from-file: list<[key: string "=" file: path]>]
export extern "gcloud compute project-info remove-metadata" [--keys: list<string>, --all]

export extern "gcloud compute regions" []
export extern "gcloud compute regions describe" [name: gcp-region]
export extern "gcloud compute regions list" []

export extern "gcloud compute zones" []
export extern "gcloud compute zones describe" [name: gcp-zone]
export extern "gcloud compute zones list" []

export extern "gcloud compute target-pools" []
export extern "gcloud compute target-pools create" [name: string, --region: gcp-region, --health-check: string]
export extern "gcloud compute target-pools delete" [...names: string, --region: gcp-region]
export extern "gcloud compute target-pools describe" [name: string, --region: gcp-region]
export extern "gcloud compute target-pools list" [--regions: list<gcp-region>]
export extern "gcloud compute target-pools add-instances" [name: string, --instances: list<string>, --instances-zone: gcp-zone]
export extern "gcloud compute target-pools remove-instances" [name: string, --instances: list<string>, --instances-zone: gcp-zone]

export extern "gcloud compute url-maps" []
export extern "gcloud compute url-maps create" [name: string, --default-service: string, --region: gcp-region, --global]
export extern "gcloud compute url-maps delete" [...names: string, --region: gcp-region, --global]
export extern "gcloud compute url-maps describe" [name: string, --region: gcp-region, --global]
export extern "gcloud compute url-maps list" [--global]
export extern "gcloud compute url-maps invalidate-cdn-cache" [name: string, --path: string, --host: string, --async]
export extern "gcloud compute url-maps validate" [--source: path, --region: gcp-region, --global]

# Deploy and manage clusters of machines for running containers (GKE)
export extern "gcloud container" []
export extern "gcloud container clusters" []
@example "Create a cluster to run GKE containers" "gcloud container clusters create <cluster_name>"
export extern "gcloud container clusters create" [
  name: string # GKE cluster name
  --region: gcp-region # Regional cluster location
  --zone: gcp-zone # Zonal cluster location
  --machine-type: string@$GCP_MACHINE_TYPES | string # Node VM machine type
  --num-nodes: int # Nodes per zone
  --min-nodes: int # Autoscaler minimum node count
  --max-nodes: int # Autoscaler maximum node count
  --enable-autoscaling # Enable cluster autoscaler
  --cluster-version: string # Kubernetes control plane version
  --release-channel: string@[rapid regular stable extended None] # GKE release channel
  --network: string # VPC network
  --subnetwork: string # VPC subnetwork
  --enable-ip-alias # Use VPC-native alias IPs
  --enable-private-nodes # Provision nodes with internal IPs only
  --workload-pool: string # Workload Identity pool (PROJECT_ID.svc.id.goog)
  --spot # Provision Spot VM nodes
  --async # Do not wait for creation
]
export extern "gcloud container clusters create-auto" [
  name: string # GKE Autopilot cluster name
  --region: gcp-region # Regional location for Autopilot cluster
  --release-channel: string@[rapid regular stable extended] # GKE release channel
  --network: string # VPC network
  --subnetwork: string # VPC subnetwork
  --async
]
export extern "gcloud container clusters delete" [...names: string, --region: gcp-region, --zone: gcp-zone, --async]
@example "Describe an existing cluster for running containers" "gcloud container clusters describe <cluster_name>"
export extern "gcloud container clusters describe" [name: string, --region: gcp-region, --zone: gcp-zone]
@example "Update kubeconfig to get `kubectl` to use a GKE cluster" "gcloud container clusters get-credentials <cluster_name>"
export extern "gcloud container clusters get-credentials" [
  name: string # Cluster name to write to kubeconfig
  --region: gcp-region # Cluster region
  --zone: gcp-zone # Cluster zone
  --internal-ip # Use private control-plane endpoint in kubeconfig
  --dns-endpoint # Use DNS control-plane endpoint
]
export extern "gcloud container clusters list" [--region: gcp-region, --zone: gcp-zone]
export extern "gcloud container clusters resize" [name: string, --num-nodes: int, --node-pool: string, --region: gcp-region, --zone: gcp-zone, --async]
export extern "gcloud container clusters update" [name: string, --region: gcp-region, --zone: gcp-zone, --enable-autoscaling, --min-nodes: int, --max-nodes: int, --workload-pool: string, --release-channel: string@[rapid regular stable extended None], --async]
export extern "gcloud container clusters upgrade" [name: string, --region: gcp-region, --zone: gcp-zone, --master, --cluster-version: string, --node-pool: string, --async]

export extern "gcloud container node-pools" []
export extern "gcloud container node-pools create" [name: string, --cluster: string, --region: gcp-region, --zone: gcp-zone, --machine-type: string@$GCP_MACHINE_TYPES | string, --num-nodes: int, --enable-autoscaling, --min-nodes: int, --max-nodes: int, --spot, --disk-size: string, --disk-type: string@[pd-standard pd-balanced pd-ssd]]
export extern "gcloud container node-pools delete" [name: string, --cluster: string, --region: gcp-region, --zone: gcp-zone, --async]
export extern "gcloud container node-pools describe" [name: string, --cluster: string, --region: gcp-region, --zone: gcp-zone]
export extern "gcloud container node-pools list" [--cluster: string, --region: gcp-region, --zone: gcp-zone]
export extern "gcloud container node-pools rollback" [name: string, --cluster: string, --region: gcp-region, --zone: gcp-zone]
export extern "gcloud container node-pools update" [name: string, --cluster: string, --region: gcp-region, --zone: gcp-zone, --enable-autoscaling, --min-nodes: int, --max-nodes: int]

export extern "gcloud container fleet" []
export extern "gcloud container fleet memberships" []
export extern "gcloud container fleet memberships list" [--location: string]
export extern "gcloud container fleet memberships describe" [membership: string, --location: string]
export extern "gcloud container fleet memberships get-credentials" [membership: string, --location: string]
export extern "gcloud container fleet memberships register" [membership_name: string, --gke-cluster: string, --gke-uri: string, --enable-workload-identity]
export extern "gcloud container fleet memberships unregister" [membership_name: string, --gke-cluster: string, --gke-uri: string]

export extern "gcloud container hub" []
export extern "gcloud container hub memberships" []
export extern "gcloud container hub memberships list" []
export extern "gcloud container hub memberships describe" [membership: string]

export extern "gcloud container images" []
export extern "gcloud container images list" [--repository: string]
@example "List tag and digest metadata for a container image" "gcloud container images list-tags <image>"
export extern "gcloud container images list-tags" [image: string]
export extern "gcloud container images describe" [image: string]
export extern "gcloud container images delete" [...images: string, --force-delete-tags]
export extern "gcloud container images untag" [...images: string]

# Deploy and manage serverless containerized applications on Cloud Run
export extern "gcloud run" []

export extern "gcloud run deploy" [
  service?: string # Cloud Run service name
  --image: string # Container image URL (Artifact Registry or Docker)
  --source: directory # Build and deploy from local source directory
  --region: gcp-region # Cloud Run region
  --platform: string@[managed gke kubernetes] # Target execution platform
  (--allow-unauthenticated | --no-allow-unauthenticated)? # Public HTTP invocation policy
  --port: int # Container listening port
  --memory: string # Memory limit (e.g. 512Mi, 2Gi)
  --cpu: string # CPU allocation (e.g. 1, 2, 4, 1000m)
  --[no-]cpu-throttling # Throttle CPU outside active request processing
  --[no-]cpu-boost # Boost CPU during container startup
  --min-instances: int # Minimum warm container instances
  --max-instances: int # Maximum autoscaled container instances
  --concurrency: int # Maximum concurrent requests per container instance
  --timeout: string # Request timeout duration (e.g. 300s, 15m)
  --set-env-vars: list<gcloud-kv> # Replace environment variables
  --update-env-vars: list<gcloud-kv> # Add or update environment variables
  --remove-env-vars: list<string> # Remove environment variable keys
  --clear-env-vars # Clear all environment variables
  --env-vars-file: path # YAML file of environment variables
  --set-secrets: list<gcloud-kv> # Mount or expose Secret Manager secrets
  --service-account: string # Runtime IAM service account email
  --ingress: string@[all internal internal-and-cloud-load-balancing] # Allowed network ingress traffic
  --vpc-connector: string # Serverless VPC Access connector
  --vpc-egress: string@[all-traffic private-ranges-only] # VPC egress routing mode
  --network: string # Direct VPC egress network
  --subnet: string # Direct VPC egress subnet
  --execution-environment: string@[gen1 gen2] # Sandbox execution generation
  --tag: string # Revision traffic tag
  --no-traffic # Do not route traffic to the new revision
  --labels: list<gcloud-kv> # Resource labels
  --add-cloudsql-instances: list<string> # Cloud SQL connection names
  --async # Return without waiting for deployment readiness
]

export extern "gcloud run services" []
export extern "gcloud run services list" [--region: gcp-region, --platform: string@[managed gke kubernetes]]
export extern "gcloud run services describe" [service: string, --region: gcp-region]
export extern "gcloud run services delete" [service: string, --region: gcp-region, --async]
export extern "gcloud run services proxy" [service: string, --region: gcp-region, --port: int]
export extern "gcloud run services replace" [file: path, --region: gcp-region, --async]
export extern "gcloud run services update" [
  service: string
  --region: gcp-region
  --image: string
  --memory: string
  --cpu: string
  --min-instances: int
  --max-instances: int
  --concurrency: int
  --timeout: string
  --update-env-vars: list<gcloud-kv>
  --set-env-vars: list<gcloud-kv>
  --remove-env-vars: list<string>
  --set-secrets: list<gcloud-kv>
  --service-account: string
  --ingress: string@[all internal internal-and-cloud-load-balancing]
  --no-traffic
  --tag: string
  --async
]
export extern "gcloud run services update-traffic" [
  service: string
  --region: gcp-region
  (--to-latest | --to-revisions: list<gcloud-kv> | --to-tags: list<gcloud-kv>)?
  --set-tags: list<gcloud-kv>
  --remove-tags: list<string>
  --clear-tags
]
export extern "gcloud run services add-iam-policy-binding" [service: string, --region: gcp-region, ...gcloud-iam-binding-flags]
export extern "gcloud run services remove-iam-policy-binding" [service: string, --region: gcp-region, ...gcloud-iam-binding-flags]
export extern "gcloud run services get-iam-policy" [service: string, --region: gcp-region]
export extern "gcloud run services set-iam-policy" [service: string, policy_file: path, --region: gcp-region]
export extern "gcloud run services logs" []
export extern "gcloud run services logs read" [service: string, --region: gcp-region, --limit: int]
export extern "gcloud run services logs tail" [service: string, --region: gcp-region]

export extern "gcloud run revisions" []
export extern "gcloud run revisions list" [--service: string, --region: gcp-region]
export extern "gcloud run revisions describe" [revision: string, --region: gcp-region]
export extern "gcloud run revisions delete" [revision: string, --region: gcp-region, --async]

export extern "gcloud run jobs" []
export extern "gcloud run jobs create" [job: string, --image: string, --region: gcp-region, --tasks: int, --parallelism: int, --max-retries: int, --task-timeout: string, --memory: string, --cpu: string, --set-env-vars: list<gcloud-kv>, --service-account: string, --execute-now, --wait]
export extern "gcloud run jobs update" [job: string, --image: string, --region: gcp-region, --tasks: int, --parallelism: int, --max-retries: int, --set-env-vars: list<gcloud-kv>, --update-env-vars: list<gcloud-kv>]
export extern "gcloud run jobs deploy" [job: string, --image: string, --source: directory, --region: gcp-region, --tasks: int, --execute-now]
export extern "gcloud run jobs execute" [job: string, --region: gcp-region, --tasks: int, --wait, --async]
export extern "gcloud run jobs list" [--region: gcp-region]
export extern "gcloud run jobs describe" [job: string, --region: gcp-region]
export extern "gcloud run jobs delete" [job: string, --region: gcp-region]
export extern "gcloud run jobs replace" [file: path, --region: gcp-region]
export extern "gcloud run jobs executions" []
export extern "gcloud run jobs executions list" [--job: string, --region: gcp-region]
export extern "gcloud run jobs executions describe" [execution: string, --region: gcp-region]
export extern "gcloud run jobs executions cancel" [execution: string, --region: gcp-region]
export extern "gcloud run jobs executions delete" [execution: string, --region: gcp-region]

export extern "gcloud run domain-mappings" []
export extern "gcloud run domain-mappings create" [--service: string, --domain: string, --region: gcp-region]
export extern "gcloud run domain-mappings delete" [--domain: string, --region: gcp-region]
export extern "gcloud run domain-mappings describe" [--domain: string, --region: gcp-region]
export extern "gcloud run domain-mappings list" [--region: gcp-region]

export extern "gcloud run regions" []
export extern "gcloud run regions list" []

# Manage Google Cloud Functions (1st gen and 2nd gen)
export extern "gcloud functions" []
export extern "gcloud functions deploy" [
  name: string # Cloud Function name
  --region: gcp-region # Deployment region
  --[no-]gen2 # Use Cloud Functions 2nd gen (Cloud Run backed)
  --runtime: string@[nodejs22 nodejs20 nodejs18 python312 python311 python310 go122 go121 java21 java17 dotnet8 ruby33 php83] | string # Execution runtime
  --entry-point: string # Exported source function entry point
  --source: directory | string # Local directory or Cloud Storage/Repo URI
  --trigger-http # Trigger function via HTTP requests
  --trigger-topic: string # Trigger function from Pub/Sub topic
  --trigger-bucket: string # Trigger function from Cloud Storage bucket events
  --trigger-event-filters*: gcloud-kv # Eventarc event filter key=value
  (--allow-unauthenticated | --no-allow-unauthenticated)?
  --memory: string # Function memory allocation (e.g. 256MB, 1Gi)
  --cpu: string # CPU limit for 2nd gen functions
  --timeout: string # Execution timeout
  --min-instances: int # Minimum warm instances
  --max-instances: int # Maximum concurrent instances
  --set-env-vars: list<gcloud-kv> # Environment variables
  --update-env-vars: list<gcloud-kv> # Update environment variables
  --set-secrets: list<gcloud-kv> # Secret Manager bindings
  --service-account: string # Runtime service account email
]
export extern "gcloud functions delete" [name: string, --region: gcp-region, --gen2]
export extern "gcloud functions describe" [name: string, --region: gcp-region, --gen2]
export extern "gcloud functions list" [--regions: list<gcp-region>, --v2]
export extern "gcloud functions call" [name: string, --region: gcp-region, --gen2, --data: string, --event: string]
export extern "gcloud functions logs" []
export extern "gcloud functions logs read" [name?: string, --region: gcp-region, --gen2, --limit: int, --min-log-level: string@[debug info error]]
export extern "gcloud functions regions" []
export extern "gcloud functions regions list" []

# Create and manage Cloud Storage buckets and objects
export extern "gcloud storage" []
export extern "gcloud storage ls" [
  ...urls: ["gs://" bucket: text] | path # gs:// bucket/object URLs or paths
  --long(-l) # Print object sizes and timestamps
  --recursive(-r -R) # List bucket subdirectories recursively
  --all-versions(-a) # Include noncurrent object versions
  --readable-sizes # Format sizes in human-readable units
  --buckets(-b) # Only list bucket metadata
]
export extern "gcloud storage cp" [
  ...urls: ["gs://" bucket: text] | path # Source(s) followed by destination URL or path
  --recursive(-r -R) # Copy directories and prefixes recursively
  --no-clobber(-n) # Do not overwrite existing objects or files
  --preserve-posix(-P) # Preserve POSIX file attributes
  --content-type: string # Set explicit MIME Content-Type header
  --cache-control: string # Set Cache-Control metadata header
  --gzip-in-flight-all(-J) # Gzip-compress all uploaded files in transit
  --parallel-composite-upload-threshold: string # File size threshold for parallel composite uploads
]
export extern "gcloud storage mv" [...urls: ["gs://" bucket: text] | path, --no-clobber(-n)]
export extern "gcloud storage rm" [...urls: ["gs://" bucket: text] | path, --recursive(-r -R), --all-versions(-a), --continue-on-error(-c)]
export extern "gcloud storage rsync" [
  source: ["gs://" bucket: text] | directory
  destination: ["gs://" bucket: text] | directory
  --recursive(-r -R) # Synchronize subdirectories recursively
  --delete-unmatched-destination-objects # Delete extra files in destination
  --checksums-only(-c) # Compare hashes instead of mtimes
  --dry-run # Preview transfers without modifying storage
  --exclude: string # Python regex pattern of paths to skip
]
export extern "gcloud storage cat" [...urls: ["gs://" bucket: text] | path, --range(-r): string]
export extern "gcloud storage du" [...urls: ["gs://" bucket: text], --summarize(-s), --readable-sizes(-h), --total(-c)]
export extern "gcloud storage hash" [...urls: ["gs://" bucket: text] | path, --hex, --skip-crc32c, --skip-md5]
export extern "gcloud storage sign-url" [
  ...urls: ["gs://" bucket: text]
  --duration(-d): string # Validity duration (e.g. 1h, 30m)
  --http-verb(-m): string@[GET PUT DELETE HEAD POST RESUMABLE] # Permitted HTTP verb
  --private-key-file: path # Service account key file
  --region: gcp-region # Region for V4 signature
]
export extern "gcloud storage buckets" []
export extern "gcloud storage buckets create" [
  ...urls: ["gs://" bucket: text]
  --location(-l): gcp-region # Bucket location or dual/multi-region
  --default-storage-class(-c): string@[STANDARD NEARLINE COLDLINE ARCHIVE] # Default storage class
  --uniform-bucket-level-access(-b) # Enforce uniform IAM access without ACLs
  --public-access-prevention # Enforce public access prevention
  --enable-autoclass # Automatically transition object storage classes
]
export extern "gcloud storage buckets delete" [...urls: ["gs://" bucket: text]]
export extern "gcloud storage buckets describe" [url: ["gs://" bucket: text]]
export extern "gcloud storage buckets list" [...urls: ["gs://" bucket: text]]
export extern "gcloud storage buckets update" [...urls: ["gs://" bucket: text], --uniform-bucket-level-access, --versioning, --clear-lifecycle, --lifecycle-file: path]
export extern "gcloud storage buckets add-iam-policy-binding" [url: ["gs://" bucket: text], ...gcloud-iam-binding-flags]
export extern "gcloud storage buckets get-iam-policy" [url: ["gs://" bucket: text]]
export extern "gcloud storage objects" []
export extern "gcloud storage objects describe" [url: ["gs://" bucket: text]]
export extern "gcloud storage objects list" [...urls: ["gs://" bucket: text]]
export extern "gcloud storage objects update" [...urls: ["gs://" bucket: text], --cache-control: string, --content-type: string, --storage-class: string@[STANDARD NEARLINE COLDLINE ARCHIVE]]

# Create and manage Google Cloud SQL instances, databases, and backups
export extern "gcloud sql" []
export extern "gcloud sql connect" [instance: string, --user(-u): string, --database(-d): string]
export extern "gcloud sql instances" []
export extern "gcloud sql instances create" [
  instance: string
  --database-version: string@[POSTGRES_16 POSTGRES_15 POSTGRES_14 MYSQL_8_4 MYSQL_8_0 SQLSERVER_2022_STANDARD] | string
  --region: gcp-region
  --tier(-t): string
  --cpu: int
  --memory: string
  --edition: string@[ENTERPRISE ENTERPRISE_PLUS]
  --storage-size: string
  --storage-type: string@[SSD HDD]
  --availability-type: string@[ZONAL REGIONAL]
  --network: string
  --no-assign-ip
  --root-password: string
]
export extern "gcloud sql instances clone" [source: string, destination: string, --point-in-time: string]
export extern "gcloud sql instances delete" [instance: string]
export extern "gcloud sql instances describe" [instance: string]
export extern "gcloud sql instances failover" [instance: string]
export extern "gcloud sql instances list" []
export extern "gcloud sql instances patch" [instance: string, --tier: string, --storage-size: string, --activation-policy: string@[ALWAYS NEVER], --database-flags: list<gcloud-kv>]
export extern "gcloud sql instances restart" [instance: string]
export extern "gcloud sql instances restore-backup" [instance: string, --backup-id: string, --backup-instance: string]

export extern "gcloud sql databases" []
export extern "gcloud sql databases create" [database: string, --instance(-i): string, --charset: string, --collation: string]
export extern "gcloud sql databases delete" [database: string, --instance(-i): string]
export extern "gcloud sql databases describe" [database: string, --instance(-i): string]
export extern "gcloud sql databases list" [--instance(-i): string]
export extern "gcloud sql databases patch" [database: string, --instance(-i): string, --charset: string, --collation: string]

export extern "gcloud sql users" []
export extern "gcloud sql users create" [username: string, --instance(-i): string, --password: string, --host: string, --type: string@[BUILT_IN CLOUD_IAM_USER CLOUD_IAM_SERVICE_ACCOUNT]]
export extern "gcloud sql users delete" [username: string, --instance(-i): string, --host: string]
export extern "gcloud sql users describe" [username: string, --instance(-i): string, --host: string]
export extern "gcloud sql users list" [--instance(-i): string]
export extern "gcloud sql users set-password" [username: string, --instance(-i): string, --password: string, --prompt-for-password]

export extern "gcloud sql backups" []
export extern "gcloud sql backups create" [--instance(-i): string, --description: string, --async]
export extern "gcloud sql backups delete" [id: string, --instance(-i): string]
@example "Retrieve information about a backup" "gcloud sql backups describe <backup_id> --instance=<instance_id>"
export extern "gcloud sql backups describe" [id: string, --instance(-i): string]
export extern "gcloud sql backups list" [--instance(-i): string]
export extern "gcloud sql backups restore" [id: string, --restore-instance: string, --backup-instance: string]

export extern "gcloud sql export" []
@example "Export data from a specific Cloud SQL instance to a Google Cloud Storage bucket as an SQL dump file" "gcloud sql export sql <instance> gs://<bucket_name>/<file_name>"
@example "Export data asynchronously, returning immediately without waiting for the operation to complete" "gcloud sql export sql <instance> gs://<bucket_name>/<file_name> --async"
@example "Export data from specific databases within the Cloud SQL instance" "gcloud sql export sql <instance> gs://<bucket_name>/<file_name> --database=<database1_database2>"
@example "Export specific tables from a specified database within the Cloud SQL instance" "gcloud sql export sql <instance> gs://<bucket_name>/<file_name> --database=<database> --table=<table1_table2>"
@example "Export data while offloading the operation to a temporary instance to reduce strain on the source instance" "gcloud sql export sql <instance> gs://<bucket_name>/<file_name> --offload"
@example "Export data and compress the output with `gzip`" "gcloud sql export sql <instance> gs://<bucket_name>/<file_name>.gz"
export extern "gcloud sql export sql" [instance: string, uri: ["gs://" bucket: text], --database(-d): list<string>, --offload]
export extern "gcloud sql export csv" [instance: string, uri: ["gs://" bucket: text], --query: string, --database(-d): string]
export extern "gcloud sql export bak" [instance: string, uri: ["gs://" bucket: text], --database(-d): string]

export extern "gcloud sql import" []
export extern "gcloud sql import sql" [instance: string, uri: ["gs://" bucket: text], --database(-d): string, --user: string]
export extern "gcloud sql import csv" [instance: string, uri: ["gs://" bucket: text], --database(-d): string, --table: string]
export extern "gcloud sql import bak" [instance: string, uri: ["gs://" bucket: text], --database(-d): string]

export extern "gcloud sql operations" []
export extern "gcloud sql operations describe" [operation: string]
export extern "gcloud sql operations list" [--instance(-i): string]
export extern "gcloud sql operations wait" [...operations: string, --timeout: int]

# Manage Artifact Registry repositories, container images, and packages
export extern "gcloud artifacts" []
export extern "gcloud artifacts repositories" []
export extern "gcloud artifacts repositories create" [
  repository: string
  --repository-format: string@[docker maven npm python apt yum go generic kfp kubeflow]
  --location: gcp-region
  --description: string
  --mode: string@[standard-repository virtual-repository remote-repository]
  --immutable-tags
]
export extern "gcloud artifacts repositories delete" [repository: string, --location: gcp-region]
export extern "gcloud artifacts repositories describe" [repository: string, --location: gcp-region]
export extern "gcloud artifacts repositories list" [--location: gcp-region]
export extern "gcloud artifacts repositories update" [repository: string, --location: gcp-region, --description: string, --immutable-tags]

export extern "gcloud artifacts docker" []
export extern "gcloud artifacts docker images" []
export extern "gcloud artifacts docker images list" [image_path?: string, --include-tags, --show-occurrences]
export extern "gcloud artifacts docker images describe" [image: string, --show-build-details, --show-package-vulnerability]
export extern "gcloud artifacts docker images delete" [image: string, --delete-tags, --async]
export extern "gcloud artifacts docker tags" []
export extern "gcloud artifacts docker tags add" [docker_image: string, docker_tag: string]
export extern "gcloud artifacts docker tags list" [image_path?: string]
export extern "gcloud artifacts docker tags delete" [docker_tag: string]

export extern "gcloud artifacts packages" []
export extern "gcloud artifacts packages list" [--repository: string, --location: gcp-region]
export extern "gcloud artifacts packages describe" [package: string, --repository: string, --location: gcp-region]
export extern "gcloud artifacts packages delete" [package: string, --repository: string, --location: gcp-region]

export extern "gcloud artifacts files" []
export extern "gcloud artifacts files list" [--repository: string, --location: gcp-region, --package: string, --version: string]
export extern "gcloud artifacts files describe" [file: string, --repository: string, --location: gcp-region]
export extern "gcloud artifacts files download" [file: string, --destination: directory, --repository: string, --location: gcp-region]
export extern "gcloud artifacts files delete" [file: string, --repository: string, --location: gcp-region]

export extern "gcloud artifacts tags" []
export extern "gcloud artifacts tags create" [tag: string, --package: string, --version: string, --repository: string, --location: gcp-region]
export extern "gcloud artifacts tags list" [--package: string, --repository: string, --location: gcp-region]
export extern "gcloud artifacts tags describe" [tag: string, --package: string, --repository: string, --location: gcp-region]
export extern "gcloud artifacts tags delete" [tag: string, --package: string, --repository: string, --location: gcp-region]

export extern "gcloud artifacts versions" []
export extern "gcloud artifacts versions list" [--package: string, --repository: string, --location: gcp-region]
export extern "gcloud artifacts versions describe" [version: string, --package: string, --repository: string, --location: gcp-region]
export extern "gcloud artifacts versions delete" [version: string, --package: string, --repository: string, --location: gcp-region, --delete-tags]
export extern "gcloud artifacts versions export" [version: string, --package: string, --repository: string, --location: gcp-region, --gcs-path: string]

# Create and manage builds for Google Cloud Build
export extern "gcloud builds" []
export extern "gcloud builds submit" [
  source?: path # Source directory, tarball, or --no-source
  --no-source # Run build with no source archive upload
  --tag(-t): string # Container image tag to build with Docker
  --config: path # Cloud Build YAML or JSON config file
  --substitutions: list<gcloud-kv> # Build variable substitutions (_KEY=VALUE)
  --region: gcp-region # Cloud Build worker region
  --machine-type: string@[e2-medium e2-highcpu-8 e2-highcpu-32 n1-highcpu-8 n1-highcpu-32] # Build VM size
  --disk-size: int # Build disk size in GB
  --worker-pool: string # Private worker pool resource name
  --timeout: string # Build timeout duration
  --gcs-source-staging-dir: ["gs://" bucket: text] # GCS staging folder
  --async # Return immediately after queuing build
]
export extern "gcloud builds list" [--region: gcp-region, --ongoing]
export extern "gcloud builds describe" [build: string, --region: gcp-region]
export extern "gcloud builds cancel" [...builds: string, --region: gcp-region]
export extern "gcloud builds log" [build: string, --region: gcp-region, --stream]
export extern "gcloud builds triggers" []
export extern "gcloud builds triggers list" [--region: gcp-region]
export extern "gcloud builds triggers describe" [trigger: string, --region: gcp-region]
export extern "gcloud builds triggers delete" [trigger: string, --region: gcp-region]
export extern "gcloud builds triggers import" [--source: path, --region: gcp-region]
export extern "gcloud builds triggers run" [trigger: string, --region: gcp-region, --branch: string, --tag: string, --sha: string, --substitutions: list<gcloud-kv>]

# Manage secrets on Google Cloud Secret Manager
export extern "gcloud secrets" []
export extern "gcloud secrets create" [
  secret: string
  --data-file: path # Initial secret payload file (- for stdin)
  --replication-policy: string@[automatic user-managed]
  --locations: list<gcp-region>
  --labels: list<gcloud-kv>
  --ttl: string
]
export extern "gcloud secrets delete" [secret: string]
export extern "gcloud secrets describe" [secret: string]
export extern "gcloud secrets list" []
export extern "gcloud secrets update" [secret: string, --update-labels: list<gcloud-kv>, --remove-labels: list<string>, --ttl: string]
export extern "gcloud secrets add-iam-policy-binding" [secret: string, ...gcloud-iam-binding-flags]
export extern "gcloud secrets get-iam-policy" [secret: string]
export extern "gcloud secrets versions" []
export extern "gcloud secrets versions access" [version: string@[latest] | string, --secret: string, --out-file: path]
export extern "gcloud secrets versions add" [secret: string, --data-file: path]
export extern "gcloud secrets versions describe" [version: string@[latest] | string, --secret: string]
export extern "gcloud secrets versions destroy" [version: string, --secret: string]
export extern "gcloud secrets versions disable" [version: string, --secret: string]
export extern "gcloud secrets versions enable" [version: string, --secret: string]
export extern "gcloud secrets versions list" [secret: string]

# Manage Cloud Pub/Sub topics and subscriptions
export extern "gcloud pubsub" []
export extern "gcloud pubsub topics" []
export extern "gcloud pubsub topics create" [...topics: string, --message-retention-duration: string, --labels: list<gcloud-kv>]
export extern "gcloud pubsub topics delete" [...topics: string]
export extern "gcloud pubsub topics describe" [topic: string]
export extern "gcloud pubsub topics list" []
export extern "gcloud pubsub topics list-subscriptions" [topic: string]
export extern "gcloud pubsub topics publish" [topic: string, --message: string, --attribute: list<gcloud-kv>, --ordering-key: string]
export extern "gcloud pubsub topics update" [topic: string, --message-retention-duration: string, --clear-message-retention-duration]

export extern "gcloud pubsub subscriptions" []
export extern "gcloud pubsub subscriptions create" [...subscriptions: string, --topic: string, --ack-deadline: int, --push-endpoint: string, --dead-letter-topic: string, --max-delivery-attempts: int, --enable-message-ordering]
export extern "gcloud pubsub subscriptions delete" [...subscriptions: string]
export extern "gcloud pubsub subscriptions describe" [subscription: string]
export extern "gcloud pubsub subscriptions list" []
export extern "gcloud pubsub subscriptions pull" [subscription: string, --auto-ack, --max-messages: int, --wait]
export extern "gcloud pubsub subscriptions ack" [subscription: string, --ack-ids: list<string>]
export extern "gcloud pubsub subscriptions seek" [subscription: string, (--time: string | --snapshot: string)]
export extern "gcloud pubsub subscriptions update" [subscription: string, --ack-deadline: int, --push-endpoint: string]

# Manage Cloud DNS managed-zones and record-sets
export extern "gcloud dns" []
export extern "gcloud dns managed-zones" []
export extern "gcloud dns managed-zones create" [zone_name: string, --dns-name: string, --description: string, --visibility: string@[public private], --networks: list<string>, --dnssec-state: string@[off on transfer]]
export extern "gcloud dns managed-zones delete" [zone_name: string]
export extern "gcloud dns managed-zones describe" [zone_name: string]
export extern "gcloud dns managed-zones list" []
export extern "gcloud dns managed-zones update" [zone_name: string, --description: string, --dnssec-state: string@[off on transfer]]

export extern "gcloud dns record-sets" []
export extern "gcloud dns record-sets create" [dns_name: string, --zone(-z): string, --type: string@[A AAAA CNAME MX NS PTR SOA SRV TXT CAA], --ttl: int, --rrdatas: list<string>]
export extern "gcloud dns record-sets update" [dns_name: string, --zone(-z): string, --type: string@[A AAAA CNAME MX NS PTR SOA SRV TXT CAA], --ttl: int, --rrdatas: list<string>]
export extern "gcloud dns record-sets delete" [dns_name: string, --zone(-z): string, --type: string@[A AAAA CNAME MX NS PTR SOA SRV TXT CAA]]
export extern "gcloud dns record-sets describe" [dns_name: string, --zone(-z): string, --type: string@[A AAAA CNAME MX NS PTR SOA SRV TXT CAA]]
export extern "gcloud dns record-sets list" [--zone(-z): string, --name: string, --type: string]
export extern "gcloud dns record-sets import" [records_file: path, --zone(-z): string, --zone-file-format, --delete-all-existing]
export extern "gcloud dns record-sets export" [records_file: path, --zone(-z): string, --zone-file-format]
export extern "gcloud dns record-sets transaction" []
export extern "gcloud dns record-sets transaction start" [--zone(-z): string]
export extern "gcloud dns record-sets transaction add" [...rrdatas: string, --zone(-z): string, --name: string, --type: string@[A AAAA CNAME MX NS TXT SRV CAA], --ttl: int]
export extern "gcloud dns record-sets transaction remove" [...rrdatas: string, --zone(-z): string, --name: string, --type: string@[A AAAA CNAME MX NS TXT SRV CAA], --ttl: int]
export extern "gcloud dns record-sets transaction execute" [--zone(-z): string]
export extern "gcloud dns record-sets transaction abort" [--zone(-z): string]
export extern "gcloud dns record-sets transaction describe" [--zone(-z): string]

# Manage Cloud Logging entries, sinks, and log-based metrics
export extern "gcloud logging" []
export extern "gcloud logging read" [
  log_filter?: string # Cloud Logging query filter expression
  --freshness: string # Relative lookback duration (e.g. 1h, 7d)
  --order: string@[desc asc] # Timestamp sort direction
  --organization: string
  --folder: string
  --billing-account: string
]
export extern "gcloud logging write" [
  log_name: string
  message: string
  --payload-type: string@[text json]
  --severity: string@[DEFAULT DEBUG INFO NOTICE WARNING ERROR CRITICAL ALERT EMERGENCY]
]
export extern "gcloud logging logs" []
@example "List all logs for a specific log bucket and location" "gcloud logging logs list --bucket=<bucket_id> --location=<location>"
@example "List all logs for a specific view in a log bucket" "gcloud logging logs list --bucket=<bucket_id> --location=<location> --view=<view_id>"
@example "List logs with a filter expression" 'gcloud logging logs list --filter="<expression>"'
@example "List a specified number of logs" "gcloud logging logs list --limit=<number>"
@example "List logs sorted by a specific field in ascending or descending order (`~` for descending)" 'gcloud logging logs list --sort-by="<field_name>"'
@example "List logs sorted by multiple fields" 'gcloud logging logs list --sort-by="<field1>,~<field2>"'
@example "List logs with verbose output, showing additional details" "gcloud logging logs list --verbosity=debug"
export extern "gcloud logging logs list" []
export extern "gcloud logging logs delete" [log_name: string]
export extern "gcloud logging sinks" []
export extern "gcloud logging sinks create" [sink_name: string, destination: string, --log-filter: string, --include-children]
export extern "gcloud logging sinks delete" [sink_name: string]
export extern "gcloud logging sinks describe" [sink_name: string]
export extern "gcloud logging sinks list" []
export extern "gcloud logging sinks update" [sink_name: string, destination?: string, --log-filter: string]
export extern "gcloud logging metrics" []
export extern "gcloud logging metrics create" [metric_name: string, --description: string, --log-filter: string, --config-from-file: path]
export extern "gcloud logging metrics delete" [metric_name: string]
export extern "gcloud logging metrics describe" [metric_name: string]
export extern "gcloud logging metrics list" []
export extern "gcloud logging metrics update" [metric_name: string, --description: string, --log-filter: string, --config-from-file: path]

# Manage Cloud Monitoring dashboards, notification channels, and snoozes
export extern "gcloud monitoring" []
export extern "gcloud monitoring dashboards" []
export extern "gcloud monitoring dashboards create" [--config-from-file: path]
export extern "gcloud monitoring dashboards delete" [dashboard: string]
export extern "gcloud monitoring dashboards describe" [dashboard: string]
export extern "gcloud monitoring dashboards list" []
export extern "gcloud monitoring dashboards update" [dashboard: string, --config-from-file: path]
export extern "gcloud monitoring channels" []
export extern "gcloud monitoring channels list" []
export extern "gcloud monitoring channels describe" [channel: string]
export extern "gcloud monitoring channels delete" [channel: string]
export extern "gcloud monitoring snoozes" []
export extern "gcloud monitoring snoozes list" []
export extern "gcloud monitoring snoozes describe" [snooze: string]
export extern "gcloud monitoring snoozes cancel" [snooze: string]

# Manage Cloud Memorystore for Redis instances
export extern "gcloud redis" []
export extern "gcloud redis instances" []
export extern "gcloud redis instances create" [instance: string, --region: gcp-region, --size: int, --tier: string@[basic standard], --redis-version: string@[redis_7_2 redis_7_0 redis_6_x], --network: string]
export extern "gcloud redis instances delete" [instance: string, --region: gcp-region]
export extern "gcloud redis instances describe" [instance: string, --region: gcp-region]
export extern "gcloud redis instances list" [--region: gcp-region]
export extern "gcloud redis instances update" [instance: string, --region: gcp-region, --size: int]
export extern "gcloud redis instances failover" [instance: string, --region: gcp-region, --data-protection-mode: string@[limited-data-loss force-data-loss]]
export extern "gcloud redis regions" []
export extern "gcloud redis regions list" []
export extern "gcloud redis regions describe" [region: gcp-region]

# Manage Cloud Spanner instances, databases, and backups
export extern "gcloud spanner" []
export extern "gcloud spanner instances" []
export extern "gcloud spanner instances create" [instance: string, --config: string, --description: string, --nodes: int, --processing-units: int]
export extern "gcloud spanner instances delete" [instance: string]
export extern "gcloud spanner instances describe" [instance: string]
export extern "gcloud spanner instances list" []
export extern "gcloud spanner instances update" [instance: string, --description: string, --nodes: int, --processing-units: int]
export extern "gcloud spanner databases" []
export extern "gcloud spanner databases create" [database: string, --instance: string, --ddl-file: path, --database-dialect: string@[GOOGLE_STANDARD_SQL POSTGRESQL]]
export extern "gcloud spanner databases delete" [database: string, --instance: string]
export extern "gcloud spanner databases describe" [database: string, --instance: string]
export extern "gcloud spanner databases list" [--instance: string]
export extern "gcloud spanner databases execute-sql" [database: string, --instance: string, --sql: string]

# Manage Cloud Firestore databases, indexes, and exports
export extern "gcloud firestore" []
export extern "gcloud firestore databases" []
export extern "gcloud firestore databases create" [--database: string, --location: gcp-region, --type: string@[firestore-native datastore-mode]]
export extern "gcloud firestore databases delete" [--database: string]
export extern "gcloud firestore databases describe" [--database: string]
export extern "gcloud firestore databases list" []
export extern "gcloud firestore export" [output_uri_prefix: ["gs://" bucket: text], --database: string, --collection-ids: list<string>, --async]
export extern "gcloud firestore import" [input_uri_prefix: ["gs://" bucket: text], --database: string, --collection-ids: list<string>, --async]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
