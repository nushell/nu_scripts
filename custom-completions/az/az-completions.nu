# Nushell completion module for Microsoft Azure CLI (az)

const AZ_OUTPUTS = {
  options: {case_sensitive: false}
  completions: {
    json: "JSON format"
    jsonc: "Colorized JSON format"
    yaml: "YAML format"
    yamlc: "Colorized YAML format"
    table: "Human-readable ASCII table"
    tsv: "Tab-separated values without headers"
    none: "Suppress standard output"
  }
}

const AZ_LOCATIONS = {
  eastus: "East US (Virginia)"
  eastus2: "East US 2 (Virginia)"
  centralus: "Central US (Iowa)"
  northcentralus: "North Central US (Illinois)"
  southcentralus: "South Central US (Texas)"
  westcentralus: "West Central US (Wyoming)"
  westus: "West US (California)"
  westus2: "West US 2 (Washington)"
  westus3: "West US 3 (Arizona)"
  canadacentral: "Canada Central (Toronto)"
  canadaeast: "Canada East (Quebec)"
  brazilsouth: "Brazil South (Sao Paulo)"
  northeurope: "North Europe (Ireland)"
  westeurope: "West Europe (Netherlands)"
  uksouth: "UK South (London)"
  ukwest: "UK West (Cardiff)"
  francecentral: "France Central (Paris)"
  germanywestcentral: "Germany West Central (Frankfurt)"
  swedencentral: "Sweden Central (Gavle)"
  switzerlandnorth: "Switzerland North (Zurich)"
  norwayeast: "Norway East (Oslo)"
  polandcentral: "Poland Central (Warsaw)"
  eastasia: "East Asia (Hong Kong)"
  southeastasia: "Southeast Asia (Singapore)"
  japaneast: "Japan East (Tokyo)"
  japanwest: "Japan West (Osaka)"
  koreacentral: "Korea Central (Seoul)"
  australiaeast: "Australia East (New South Wales)"
  centralindia: "Central India (Pune)"
  uaenorth: "UAE North (Dubai)"
}

const AZ_VM_SIZES = {
  Standard_B1s: "Burstable 1 vCPU, 1 GiB RAM"
  Standard_B2s: "Burstable 2 vCPU, 4 GiB RAM"
  Standard_B2ms: "Burstable 2 vCPU, 8 GiB RAM"
  Standard_D2s_v5: "General purpose 2 vCPU, 8 GiB RAM"
  Standard_D4s_v5: "General purpose 4 vCPU, 16 GiB RAM"
  Standard_D8s_v5: "General purpose 8 vCPU, 32 GiB RAM"
  Standard_D4as_v5: "AMD EPYC 4 vCPU, 16 GiB RAM"
  Standard_D4ps_v5: "Arm Ampere Altra 4 vCPU, 16 GiB RAM"
  Standard_E4s_v5: "Memory optimized 4 vCPU, 32 GiB RAM"
  Standard_F4s_v2: "Compute optimized 4 vCPU, 8 GiB RAM"
  Standard_NC24ads_A100_v4: "NVIDIA A100 80GB GPU 24 vCPU, 220 GiB RAM"
}

const AZ_VM_IMAGES = {
  Ubuntu2404: "Ubuntu Server 24.04 LTS"
  Ubuntu2204: "Ubuntu Server 22.04 LTS"
  Debian12: "Debian 12 Bookworm"
  RHEL9: "Red Hat Enterprise Linux 9"
  AlmaLinux9: "AlmaLinux OS 9"
  Win2022Datacenter: "Windows Server 2022 Datacenter"
  Win2019Datacenter: "Windows Server 2019 Datacenter"
}

type az-tag = [key: string "=" value: string]

def az-config-dir []: nothing -> string {
  let env_dir = ($env.AZURE_CONFIG_DIR? | default "")
  if ($env_dir | is-not-empty) {
    $env_dir | path expand
  } else {
    "~/.azure" | path expand
  }
}

@refresh --watch [~/.azure/azureProfile.json]
def az-subscriptions []: nothing -> table<value: string, id: string, name: string, tenant: string, description: string> {
  let profile_path = ((az-config-dir) | path join "azureProfile.json")
  if not ($profile_path | path exists) {
    return []
  }
  let raw = (try { open --raw $profile_path | str replace "\u{feff}" "" } catch { "" })
  if ($raw | str trim | is-empty) {
    return []
  }
  let parsed = (try { $raw | from json } catch { {} })
  let subs = ($parsed.subscriptions? | default [])
  mut rows = []
  for sub in $subs {
    let id = ($sub.id? | default "" | into string)
    let name = ($sub.name? | default "" | into string)
    let tenant = ($sub.tenantId? | default "" | into string)
    let is_def = ($sub.isDefault? | default false)
    let state = ($sub.state? | default "Enabled" | into string)
    let marker = (if $is_def { " (default)" } else { "" })
    if ($name | is-not-empty) {
      $rows = ($rows | append {
        value: $name
        id: $id
        name: $name
        tenant: $tenant
        description: $"Azure subscription($marker) [($state)] ($id)"
      })
    }
    if ($id | is-not-empty) and ($id != $name) {
      $rows = ($rows | append {
        value: $id
        id: $id
        name: $name
        tenant: $tenant
        description: $"Subscription ID for ($name)($marker)"
      })
    }
  }
  $rows
}

@refresh --watch [~/.azure/config]
def az-defaults []: nothing -> table<key: string, value: string, description: string> {
  let cfg_path = ((az-config-dir) | path join "config")
  if not ($cfg_path | path exists) {
    return []
  }
  let raw = (try { open --raw $cfg_path } catch { "" })
  mut section = ""
  mut rows = []
  for raw_line in ($raw | lines) {
    let line = ($raw_line | str trim)
    if ($line | is-empty) or ($line | str starts-with "#") or ($line | str starts-with ";") {
      continue
    }
    if ($line | str starts-with "[") and ($line | str ends-with "]") {
      $section = ($line | str substring 1..<-1 | str trim)
    } else if $section == "defaults" and ($line | str contains "=") {
      let parts = ($line | split row -n 2 "=")
      let k = ($parts | get 0 | str trim)
      let v = ($parts | get 1 | str trim)
      if ($k | is-not-empty) and ($v | is-not-empty) {
        $rows = ($rows | append {
          key: $k
          value: $v
          description: $"Configured default ($k) in ~/.azure/config"
        })
      }
    }
  }
  $rows
}

type az-rg = string@az-defaults.value(key: group) | string
type az-location = string@az-defaults.value(key: location) | string@$AZ_LOCATIONS | string

# Common resource group and location options
type az-rg-flags = (
  --resource-group(-g): az-rg # Name of Azure resource group
)

type az-rg-loc-flags = (
  --resource-group(-g): az-rg # Name of Azure resource group
  --location(-l): az-location # Azure region name
)

# Microsoft Azure Command-Line Interface
@global
@example "List Azure Advisor configuration for the entire subscription" "az advisor configuration list"
@example "Show Azure Advisor configuration for the given subscription or resource group" "az advisor configuration show -g <resource_group>"
@example "List Azure Advisor recommendations" "az advisor recommendation list"
@example "Enable Azure Advisor recommendations" "az advisor recommendation enable -g <resource_group>"
@example "Disable Azure Advisor recommendations" "az advisor recommendation disable -g <resource_group>"
@example "List API Management services within a resource group" "az apim list -g <resource_group>"
@example "Create an API Management service instance" "az apim create -n <name> -g <resource_group> --publisher-email <email> --publisher-name <name>"
@example "Delete an API Management service" "az apim delete -n <name> -g <resource_group>"
@example "Show details of an API Management service instance" "az apim show -n <name> -g <resource_group>"
@example "Update an API Management service instance" "az apim update -n <name> -g <resource_group>"
@example "Create an App Configuration" "az appconfig create -n <name> -g <group_name> -l <location>"
@example "Delete a specific App Configuration" "az appconfig delete -g <rg_name> -n <appconfig_name>"
@example "List all App Configurations under the current subscription" "az appconfig list"
@example "List all App Configurations under a specific resource group" "az appconfig list -g <rg_name>"
@example "Show properties of an App Configuration" "az appconfig show -n <appconfig_name>"
@example "Update a specific App Configuration" "az appconfig update -g <rg_name> -n <appconfig_name>"
@example "Create an API Cognitive Services account in a specific location without confirmation required" "az cognitiveservices account create -n <account_name> -g <resource_group> --kind <api_name> -l <location> --sku <sku_name> --yes"
@example "List usages for Azure Cognitive Services account" "az cognitiveservices account list-usage -n <account_name> -g <resource_group>"
@example "Create a deployment for Azure Cognitive Services account" 'az cognitiveservices account deployment create -n <account_name> -g <resource_group> --deployment-name <deploy_name> --model-name <model_name> --model-version "<model_version>" --model-format <format_name>'
@example "Create a commitment plan for Azure Cognitive Services account" 'az cognitiveservices account commitment-plan create -n <account_name> -g <resource_group> --commitment-plan-name "<plan_name>" --hosting-model "<hosting_model>" --plan-type "<plan_type>" --auto-renew <false_true>'
@example "Delete a commitment plan from Azure Cognitive Services account" 'az cognitiveservices account commitment-plan delete -g <resource_group> -n <account_name> --commitment-plan-name "<plan_name>"'
@example "Print all configurations" "az config get"
@example "Print configurations for a specific section" "az config get <section_name>"
@example "Set a configuration" "az config set <configuration_name>=<value>"
@example "Unset a configuration" "az config unset <configuration_name>"
@example "Create a managed disk" "az disk create -g <resource_group> -n <disk_name> -z <size_in_gb>"
@example "List managed disks in a resource group" "az disk list -g <resource_group>"
@example "Delete a managed disk" "az disk delete -g <resource_group> -n <disk_name>"
@example "Grant read or write access to a managed disk (for export)" "az disk grant-access -g <resource_group> -n <disk_name> --access <Read_Write> --duration-in-seconds <seconds>"
@example "Update disk size" "az disk update -g <resource_group> -n <disk_name> -z <new_size_in_gb>"
@example "List the custom images under a resource group" "az image list -g <resource_group>"
@example "Create a custom image from managed disks or snapshots" "az image create -g <resource_group> -n <name> --os-type <windows_linux> --source <os_disk_source>"
@example "Delete a custom image" "az image delete -n <name> -g <resource_group>"
@example "Show details of a custom image" "az image show -n <name> -g <resource_group>"
@example "Update custom images" "az image update -n <name> -g <resource_group> --set <property_value>"
@example "Create a logic app" "az logicapp create -n <name> -g <resource_group> -s <storage_account>"
@example "Delete a logic app" "az logicapp delete -n <name> -g <resource_group>"
@example "List logic apps" "az logicapp list -g <resource_group>"
@example "Restart a logic app" "az logicapp restart -n <name> -g <resource_group>"
@example "Start a logic app" "az logicapp start -n <name> -g <resource_group>"
@example "Stop a logic app" "az logicapp stop -n <name> -g <resource_group>"
@example "Register a provider" "az provider register -n <Microsoft_PolicyInsights>"
@example "Unregister a provider" "az provider unregister -n <Microsoft_Automation>"
@example "List all providers for a subscription" "az provider list"
@example "Show information about a specific provider" "az provider show -n <Microsoft_Storage>"
@example "List all resource types for a specific provider" r#'az provider list --query "[?namespace=='<Microsoft_Network>'].resourceTypes[].resourceType"'#
@example "Create a new Azure Quantum workspace" "az quantum workspace create -g <ResourceGroup> -l <Location> -w <Workspace> -a <MyStorageAccountName>"
@example "List all Azure Quantum workspaces" "az quantum workspace list"
@example "Set a default Azure Quantum workspace" "az quantum workspace set -g <ResourceGroup> -w <Workspace>"
@example "Submit a QIR quantum job to a target" "az quantum job submit -g <ResourceGroup> -w <Workspace> -l <Location> -t <target_id> --job-name <Job> --job-input-file <QirBitcode_bc> --job-input-format <qir_v1>"
@example "List all jobs in a Quantum Workspace" "az quantum job list -g <ResourceGroup> -l <Location> -w <Workspace>"
@example "Get the output of a quantum job" "az quantum job output -g <ResourceGroup> -w <Workspace> --job-id <Job>"
@example "List available provider offerings in a location" "az quantum offerings list -l <Location>"
@example "Set a default target for job submissions" "az quantum target set -t <target_id>"
@example "Connect to a serial console" "az serial-console connect -g <Resource_Group_Name> -n <Virtual_Machine_Name>"
@example "Create a new SSH key" "az sshkey create --name <name> -g <resource_group>"
@example "Upload an existing SSH key" 'az sshkey create --name <name> -g <resource_group> --public-key "<path_to_key_pub>"'
@example "List all SSH public keys" "az sshkey list"
@example "Show information about an SSH public key" "az sshkey show --name <name> -g <resource_group>"
@example "Print marketplace terms" 'az term show --product "<product_identifier>" --plan "<plan_identifier>" --publisher "<publisher_identifier>"'
@example "Accept marketplace terms" 'az term accept --product "<product_identifier>" --plan "<plan_identifier>" --publisher "<publisher_identifier>"'
@example "List all Azure Managed Disks" "az disk list"
@example "Display help" "az --help"
@example "Create an Image based on a running VM" "az image create --resource-group MyRG --name MyTestImage --source MyLinuxVM"
@example "Running VM based on a VHD" 'az disk create  --resource-group "${resource_group}"  --name myManagedDisk  --source "https://${account_name}.blob.core.windows.net/${container}/${vhd}"'
@example "Show own images" "az image list --output table"
@example "Show disks" "az disk list --output table"
@example "Create snapshot" "az snapshot create --resource-group IC-EXASOL-001 --source vm1-disk1 -n vm1-snap1"
@example "Create SAS url for a snapshot" "az snapshot grant-access --resource-group IC-EXASOL-001 --name vm1-snap1 --duration-in-seconds 36000 --query '[accessSas]' -o tsv"
export extern az [
  --subscription: string@az-subscriptions.value | string # Name or ID of Azure subscription
  --output(-o): string@$AZ_OUTPUTS # Output serialization format
  --query: string # JMESPath query string to filter results
  --verbose # Increase logging verbosity to show all debug logs
  --debug # Increase logging verbosity to show full HTTP/SDK traces
  --only-show-errors # Only show errors, suppressing warnings
  --version(-v) # Show the versions of Azure CLI modules and extensions
]

# Log in to Azure Active Directory / Microsoft Entra ID
@example "Log in with a service principal using a client secret" "az login --service-principal -u <http_azure-cli-service-principal> -p <secret> -t <someone_onmicrosoft_com>"
@example "Log in with a service principal using a client certificate" "az login --service-principal -u <http_azure-cli-service-principal> -p <path_to_cert_pem> -t <someone_onmicrosoft_com>"
@example "Log in using a VM's system assigned identity" "az login -i"
@example "Log in using a VM's user assigned identity" "az login -i -u /subscriptions/<subscription_id>/resourcegroups/<my_rg>/providers/Microsoft.ManagedIdentity/userAssignedIdentities/<my_id>"
export extern "az login" [
  --username(-u): string # User account name, service principal ID, or managed identity ID
  --password(-p): string # Credentials password or path to client certificate
  --tenant(-t): string # Microsoft Entra tenant ID or domain
  --service-principal # Authenticate with a service principal credential
  --identity # Authenticate using VM/container Managed Identity
  --client-id: string # User-assigned managed identity client ID
  --object-id: string # Managed identity object ID
  --resource-id: string # Managed identity ARM resource ID
  --use-device-code # Use OAuth2 device code flow on headless systems
  --use-cert-sn-issuer # Use Subject Name and Issuer certificate authentication
  --allow-no-subscriptions # Support logging into tenants without active subscriptions
  --federated-token: string # Federated OIDC token for workload identity
  --scope: ...string # Microsoft Entra OAuth2 scopes
]

# Log out to remove access to Azure subscriptions
@example "Log out a specific user" "az logout --username <alias_example_com>"
export extern "az logout" [
  --username: string # Account user to log out (defaults to active account)
]

# Manage Azure CLI configuration settings interactively
@example "Configure default storage location" "az configure --defaults location=eastus2"
export extern "az configure" [
  --defaults(-d): ...az-tag # Space-separated key=value defaults (e.g. group=myrg)
  --list-defaults(-l): string@[true false] # List all currently configured defaults
  --scope: string@[global local] # Scope of defaults file
]

# Start interactive Azure CLI shell mode
export extern "az interactive" [
  --style: string@[default brume contrast halloween neon pastel] # Interactive color theme
  --update # Update interactive extension automatically
]

# Send feedback to the Azure CLI team
export extern "az feedback" []

# Search Azure CLI commands and examples
export extern "az find" [
  ...search_query: string # Natural language query or command keywords
]

# Invoke a custom REST request using Azure CLI authentication
export extern "az rest" [
  --method(-m): string@[get put post delete patch head options] # HTTP request method
  --uri(--url -u): string # Request URL or ARM relative URI
  --body(-b): string # Request body (use @file to load from file)
  --headers: ...string # Space-separated key=value or JSON headers
  --uri-parameters: ...string # Query string parameters
  --resource: string # Resource URL for OAuth2 audience token
  --output-file: path # Save raw HTTP response body to file
  --skip-authorization-header # Do not attach Bearer token automatically
]

# Upgrade Azure CLI and installed extensions
@example "Upgrade Azure CLI and Extensions" "az upgrade --all"
@example "Upgrade Azure CLI and Extensions without prompting for confirmation" "az upgrade --all -y"
export extern "az upgrade" [
  --all: string@[true false] # Upgrade installed extensions alongside Azure CLI
  --yes(-y) # Do not prompt for confirmation
]

# Show the versions of Azure CLI modules and extensions in JSON format
@example "Show the current version of Azure CLI modules and extensions in a given format" "az version -o <json_table_tsv>"
export extern "az version" []

# Manage Azure subscription information
export extern "az account" []
export extern "az account clear" []
export extern "az account list" [--all, --refresh]
export extern "az account list-locations" [--include-extended-locations]
@example "Print details of the currently active subscription in a specific format" "az account show -o <json_tsv_table_yaml>"
export extern "az account show" []
@example "Set a `subscription` to be the currently active subscription" "az account set -s <subscription_id>"
export extern "az account set" [
  --subscription(-s): string@az-subscriptions.value | string # Name or ID of subscription to make active
]
@example "Print an access token to be used with `MS Graph API`" "az account get-access-token --resource-type <ms-graph>"
export extern "az account get-access-token" [
  --resource: string # Resource URL audience
  --resource-type: string@[aad-graph arm batch data-lake media-services ms-graph oss-rdbms] # Well-known resource category
  --scope: ...string # OAuth2 scopes
  --tenant(-t): string # Tenant ID
]

# Bicep infrastructure-as-code DSL command group
@example "Uninstall Bicep CLI" "az bicep uninstall"
export extern "az bicep" []
@example "Build a Bicep file" "az bicep build -f <path_to_file_bicep>"
export extern "az bicep build" [--file(-f): path, --outdir: directory, --outfile: path, --stdout, --no-restore]
export extern "az bicep build-params" [--file(-f): path, --outdir: directory, --outfile: path, --stdout]
@example "Attempt to decompile an ARM template file to a Bicep file" "az bicep decompile -f <path_to_template_file_json>"
export extern "az bicep decompile" [--file(-f): path, --force]
export extern "az bicep decompile-params" [--file(-f): path, --bicep-file: path, --outdir: directory, --outfile: path, --stdout]
export extern "az bicep format" [--file(-f): path, --outdir: directory, --outfile: path, --stdout, --insert-final-newline, --indent-kind: string@[Space Tab], --indent-size: int]
export extern "az bicep generate-params" [--file(-f): path, --outdir: directory, --outfile: path, --stdout, --output-format: string@[json bicepparam], --include-params: string@[all required-only]]
export extern "az bicep install" [--version(-v): string, --target-platform(-t): string@[win-x64 linux-musl-x64 linux-x64 osx-x64 linux-arm64 osx-arm64]]
export extern "az bicep lint" [--file(-f): path, --no-restore, --diagnostics-format: string@[default sarif]]
export extern "az bicep list-versions" []
export extern "az bicep publish" [--file(-f): path, --target(-t): string, --documentation-uri(-d): string, --with-source, --force]
export extern "az bicep restore" [--file(-f): path, --force]
export extern "az bicep upgrade" [--target-platform(-t): string@[win-x64 linux-musl-x64 linux-x64 osx-x64 linux-arm64 osx-arm64]]
export extern "az bicep version" []

# Manage and update CLI extensions
export extern "az extension" []
export extern "az extension add" [--name(-n): string, --source(-s): string, --version: string, --upgrade, --yes(-y), --allow-preview: string@[true false]]
export extern "az extension list" []
export extern "az extension list-available" [--show-details(-d)]
export extern "az extension list-versions" [--name(-n): string]
export extern "az extension remove" [--name(-n): string]
export extern "az extension show" [--name(-n): string]
export extern "az extension update" [--name(-n): string]

# Manage resource groups and template deployments
export extern "az group" []
@example "Create a new resource group" "az group create -n <name> -l <location>"
@example r#'Create a resource group named "MyRG" in the 'westus2' region'# "az group create -n MyRG -l westus2"
export extern "az group create" [--name(-n -g): string, --location(-l): az-location, --tags: ...az-tag, --managed-by: string]
@example "Delete a resource group" "az group delete -n <name>"
export extern "az group delete" [--name(-n -g): az-rg, --yes(-y), --no-wait, --force-deletion-types: string]
@example "Check if a resource group exists" "az group exists -n <name>"
export extern "az group exists" [--name(-n -g): az-rg]
export extern "az group export" [--name(-n -g): az-rg, --resource-ids: ...string, --include-comments, --include-parameter-default-value, --skip-all-params]
export extern "az group list" [--tag: az-tag]
export extern "az group show" [--name(-n -g): az-rg]
export extern "az group update" [--name(-n -g): az-rg, --tags: ...az-tag, --set: ...string]
@example "Wait until a condition of the resource group is met" "az group wait -n <name> --<created_deleted_exists_updated>"
export extern "az group wait" [--name(-n -g): az-rg, --created, --deleted, --exists, --updated, --timeout: int]

# Manage Azure Resource Manager (ARM) and Bicep template deployments
export extern "az deployment" []
type az-deployment-create-flags = (
  --name(-n): string # Deployment name
  --template-file(-f): path # Local ARM JSON or Bicep file
  --template-uri(-u): string # Remote ARM template URI
  --template-spec(-s): string # Template spec resource ID
  --parameters(-p)*: ...string # Deployment parameter file (@file) or key=value pairs
  --no-prompt # Skip missing parameter interactive prompts
)
export extern "az deployment group" []
export extern "az deployment group create" [...az-rg-flags, ...az-deployment-create-flags, --mode: string@[Incremental Complete], --confirm-with-what-if(-c), --what-if(-w), --no-wait]
export extern "az deployment group what-if" [...az-rg-flags, ...az-deployment-create-flags, --mode: string@[Incremental Complete], --result-format: string@[FullResourcePayloads ResourceIdOnly]]
export extern "az deployment group validate" [...az-rg-flags, ...az-deployment-create-flags, --mode: string@[Incremental Complete]]
export extern "az deployment group list" [...az-rg-flags]
export extern "az deployment group show" [...az-rg-flags, --name(-n): string]
export extern "az deployment group delete" [...az-rg-flags, --name(-n): string, --no-wait]
export extern "az deployment group export" [...az-rg-flags, --name(-n): string]
export extern "az deployment group cancel" [...az-rg-flags, --name(-n): string]
export extern "az deployment group wait" [...az-rg-flags, --name(-n): string, --created, --deleted, --timeout: int]

export extern "az deployment sub" []
export extern "az deployment sub create" [--location(-l): az-location, ...az-deployment-create-flags, --no-wait]
export extern "az deployment sub what-if" [--location(-l): az-location, ...az-deployment-create-flags]
export extern "az deployment sub validate" [--location(-l): az-location, ...az-deployment-create-flags]
export extern "az deployment sub list" []
export extern "az deployment sub show" [--name(-n): string]
export extern "az deployment sub delete" [--name(-n): string]

export extern "az deployment mg" []
export extern "az deployment mg create" [--management-group-id(-m): string, --location(-l): az-location, ...az-deployment-create-flags]
export extern "az deployment mg what-if" [--management-group-id(-m): string, --location(-l): az-location, ...az-deployment-create-flags]
export extern "az deployment mg list" [--management-group-id(-m): string]
export extern "az deployment mg show" [--management-group-id(-m): string, --name(-n): string]
export extern "az deployment mg delete" [--management-group-id(-m): string, --name(-n): string]

export extern "az deployment tenant" []
export extern "az deployment tenant create" [--location(-l): az-location, ...az-deployment-create-flags]
export extern "az deployment tenant what-if" [--location(-l): az-location, ...az-deployment-create-flags]
export extern "az deployment tenant list" []
export extern "az deployment tenant show" [--name(-n): string]
export extern "az deployment tenant delete" [--name(-n): string]

# Manage generic Azure resources, tags, and locks
export extern "az resource" []
type az-resource-id-flags = (
  --ids: ...string # One or more full ARM resource IDs
  --name(-n): string # Resource name
  --resource-group(-g): az-rg # Resource group name
  --resource-type: string # Provider/type (e.g. Microsoft.Compute/virtualMachines)
  --namespace: string # Provider namespace
  --parent: string # Parent resource path
  --api-version: string # Explicit ARM API version
)
export extern "az resource create" [...az-resource-id-flags, --location(-l): az-location, --properties(-p): string, --is-full-object]
export extern "az resource delete" [...az-resource-id-flags, --no-wait]
export extern "az resource invoke-action" [...az-resource-id-flags, --action: string, --request-body: string]
export extern "az resource list" [--resource-group(-g): az-rg, --location(-l): az-location, --name(-n): string, --resource-type: string, --tag: string]
export extern "az resource move" [--destination-group: az-rg, --destination-subscription-id: string, --ids: ...string]
export extern "az resource patch" [...az-resource-id-flags, --properties(-p): string, --is-full-object]
export extern "az resource show" [...az-resource-id-flags, --include-response-body]
export extern "az resource tag" [...az-resource-id-flags, --tags: ...az-tag, --is-incremental]
export extern "az resource update" [...az-resource-id-flags, --set: ...string, --add: ...string, --remove: ...string]
export extern "az resource wait" [...az-resource-id-flags, --created, --deleted, --exists, --updated, --timeout: int]
export extern "az resource lock" []
export extern "az resource lock create" [--name(-n): string, --lock-type(-t): string@[CanNotDelete ReadOnly], ...az-resource-id-flags, --notes: string]
export extern "az resource lock delete" [--name(-n): string, ...az-resource-id-flags]
export extern "az resource lock list" [...az-resource-id-flags]
export extern "az resource lock show" [--name(-n): string, ...az-resource-id-flags]

export extern "az tag" []
@example "Create a tag in the subscription" "az tag create -n <tag_name>"
export extern "az tag create" [--name(-n): string, --resource-id: string, --tags: ...az-tag]
@example "Delete a tag from the subscription" "az tag delete -n <tag_name>"
export extern "az tag delete" [--name(-n): string, --resource-id: string, --yes(-y)]
@example "List all tags on a subscription" "az tag list --resource-id /subscriptions/<subscription_id>"
export extern "az tag list" [--resource-id: string]
export extern "az tag update" [--resource-id: string, --operation: string@[Merge Replace Delete], --tags: ...az-tag]
@example "Create a tag value" "az tag add-value -n <tag_name> --value <tag_value>"
export extern "az tag add-value" [--name(-n): string, --value: string]
@example "Delete a tag value for a specific tag name" "az tag remove-value -n <tag_name> --value <tag_value>"
export extern "az tag remove-value" [--name(-n): string, --value: string]

export extern "az lock" []
@example "Create a read-only subscription level lock" "az lock create -n <lock_name> -t ReadOnly"
@example "Create a read-only resource group level lock" "az lock create -n <lock_name> -g <group_name> -t ReadOnly"
export extern "az lock create" [--name(-n): string, --lock-type(-t): string@[CanNotDelete ReadOnly], --resource-group(-g): az-rg, --resource: string, --resource-type: string, --notes: string]
@example "Delete a subscription level lock" "az lock delete -n <lock_name>"
@example "Delete a resource group level lock" "az lock delete -n <lock_name> -g <group_name>"
export extern "az lock delete" [--name(-n): string, --resource-group(-g): az-rg, --ids: ...string]
export extern "az lock list" [--resource-group(-g): az-rg, --filter-string: string]
@example "Show a subscription level lock with a specific name" "az lock show -n <lock_name>"
export extern "az lock show" [--name(-n): string, --resource-group(-g): az-rg, --ids: ...string]
export extern "az lock update" [--name(-n): string, --resource-group(-g): az-rg, --lock-type(-t): string@[CanNotDelete ReadOnly], --notes: string]

# Manage Linux or Windows virtual machines and scale sets
@example "Attach disk" "az vm disk attach --vm-name vm1 -g RESOURCE_GROUP --disk DISK1_ID"
@example "Detach disk" "az vm disk detach --vm-name vm1 -g RESOURCE_GROUP --name DISK1_ID"
export extern "az vm" []
@example "Create a virtual machine using the default Ubuntu image and generate SSH keys" "az vm create -g <rg> -n <vm_name> --image <UbuntuLTS> --admin-user <azureuser> --generate-ssh-keys"
export extern "az vm create" [
  --name(-n): string # Name of the virtual machine
  ...az-rg-loc-flags
  --image: string@$AZ_VM_IMAGES | string # OS image alias, URN, or custom image ID
  --size: string@$AZ_VM_SIZES | string # VM hardware size SKU
  --admin-username: string # OS administrator username
  --admin-password: string # OS administrator password
  --ssh-key-values: ...path # SSH public key paths or strings
  --generate-ssh-keys # Generate SSH key pair if missing
  --authentication-type: string@[ssh password all] # Allowed Linux auth modes
  --vnet-name: string # Virtual network name
  --subnet: string # Subnet name or ID
  --public-ip-address: string # Public IP name ("" for none)
  --public-ip-sku: string@[Basic Standard] # Public IP SKU
  --nsg: string # Network security group name
  --os-disk-size-gb: int # OS disk size in GiB
  --storage-sku: string@[Standard_LRS Premium_LRS StandardSSD_LRS UltraSSD_LRS Premium_ZRS] # Disk storage tier
  --zone(-z): int@[1 2 3] # Availability zone
  --priority: string@[Regular Spot Low] # VM scheduling priority
  --max-price: float # Max hourly Spot price (-1 for on-demand cap)
  --assign-identity?: ...string # System or user managed identities
  --custom-data: path # Cloud-init or custom data file
  --user-data: path # User data file
  --tags: ...az-tag # Resource tags
  --no-wait # Do not wait for long-running operation
]
@example "Delete VM (with the name MyLinuxVM in the group MyRG)" "az vm delete -g MyRG -n MyLinuxVM --yes"
export extern "az vm delete" [--name(-n): string, ...az-rg-flags, --ids: ...string, --yes(-y), --force-deletion: string@[true false], --no-wait]
@example "Deallocate a Virtual Machine" "az vm deallocate -g <rg> -n <vm_name>"
@example "Create an Image based on a running VM" "az vm deallocate -g MyRG -n MyLinuxVM"
export extern "az vm deallocate" [--name(-n): string, ...az-rg-flags, --ids: ...string, --hibernate: string@[true false], --no-wait]
@example "Create an Image based on a running VM" "az vm generalize -g MyRG -n MyLinuxVM"
export extern "az vm generalize" [--name(-n): string, ...az-rg-flags, --ids: ...string, --no-wait]
export extern "az vm get-instance-view" [--name(-n): string, ...az-rg-flags, --ids: ...string]
@example "Display a table of available Virtual Machines" "az vm list --output table"
@example "List only VMs having distinct state" r#'az vm list -d --query "[?powerState=='VM running']" --output table'#
export extern "az vm list" [...az-rg-flags, --show-details(-d)]
@example "List public IP addresses used by the VMs" "az vm list-ip-addresses --output table"
export extern "az vm list-ip-addresses" [--name(-n): string, ...az-rg-flags, --ids: ...string]
export extern "az vm list-sizes" [--location(-l): az-location]
export extern "az vm list-skus" [--location(-l): az-location, --size: string, --zone: string@[true false], --all: string@[true false]]
@example "Open port" "az vm open-port --resource-group MyRG --name MyLinuxVM --port 443 --priority 899"
export extern "az vm open-port" [--name(-n): string, ...az-rg-flags, --port: string, --priority: int, --nsg-name: string]
export extern "az vm resize" [--name(-n): string, ...az-rg-flags, --size: string@$AZ_VM_SIZES | string, --no-wait]
@example "Restart a Virtual Machine" "az vm restart -g <rg> -n <vm_name>"
export extern "az vm restart" [--name(-n): string, ...az-rg-flags, --ids: ...string, --force, --no-wait]
export extern "az vm show" [--name(-n): string, ...az-rg-flags, --ids: ...string, --show-details(-d)]
@example "Start a Virtual Machine" "az vm start -g <rg> -n <vm_name>"
export extern "az vm start" [--name(-n): string, ...az-rg-flags, --ids: ...string, --no-wait]
@example "Stop a Virtual Machine" "az vm stop -g <rg> -n <vm_name>"
export extern "az vm stop" [--name(-n): string, ...az-rg-flags, --ids: ...string, --skip-shutdown, --no-wait]
export extern "az vm update" [--name(-n): string, ...az-rg-flags, --ids: ...string, --set: ...string, --tags: ...az-tag, --no-wait]
export extern "az vm image" []
export extern "az vm image list" [--location(-l): az-location, --publisher(-p): string, --offer(-f): string, --sku(-s): string, --all]
export extern "az vm image list-offers" [--location(-l): az-location, --publisher(-p): string]
export extern "az vm image list-publishers" [--location(-l): az-location]
export extern "az vm image list-skus" [--location(-l): az-location, --publisher(-p): string, --offer(-f): string]
export extern "az vm image show" [--urn: string, --location(-l): az-location]
export extern "az vm run-command" []
export extern "az vm run-command invoke" [--name(-n): string, ...az-rg-flags, --command-id: string@[RunShellScript RunPowerShellScript], --scripts: ...string, --parameters: ...string]
export extern "az vm run-command list" [--location(-l): az-location]
export extern "az vm run-command show" [--command-id: string, --location(-l): az-location]
export extern "az vm user" []
export extern "az vm user update" [--name(-n): string, ...az-rg-flags, --username(-u): string, --password(-p): string, --ssh-key-value: string]
export extern "az vm user delete" [--name(-n): string, ...az-rg-flags, --username(-u): string]
export extern "az vm user reset-ssh" [--name(-n): string, ...az-rg-flags]

export extern "az vmss" []
export extern "az vmss create" [--name(-n): string, ...az-rg-loc-flags, --image: string@$AZ_VM_IMAGES | string, --vm-sku: string@$AZ_VM_SIZES | string, --instance-count: int, --orchestration-mode: string@[Uniform Flexible], --admin-username: string, --generate-ssh-keys, --upgrade-policy-mode: string@[Automatic Manual Rolling], --zones: ...int@[1 2 3]]
export extern "az vmss delete" [--name(-n): string, ...az-rg-flags, --no-wait]
export extern "az vmss deallocate" [--name(-n): string, ...az-rg-flags, --instance-ids: ...string]
export extern "az vmss list" [...az-rg-flags]
export extern "az vmss list-instances" [--name(-n): string, ...az-rg-flags]
export extern "az vmss reimage" [--name(-n): string, ...az-rg-flags, --instance-id: string]
export extern "az vmss restart" [--name(-n): string, ...az-rg-flags, --instance-ids: ...string]
export extern "az vmss scale" [--name(-n): string, ...az-rg-flags, --new-capacity: int, --no-wait]
export extern "az vmss show" [--name(-n): string, ...az-rg-flags]
export extern "az vmss start" [--name(-n): string, ...az-rg-flags, --instance-ids: ...string]
export extern "az vmss stop" [--name(-n): string, ...az-rg-flags, --instance-ids: ...string]
export extern "az vmss update" [--name(-n): string, ...az-rg-flags, --set: ...string]

# Manage Azure Kubernetes Service (AKS) clusters
export extern "az aks" []
@example "Create a new AKS cluster" "az aks create -g <resource_group> -n <name> -c <count> --node-vm-size <size>"
export extern "az aks create" [
  --name(-n): string # Name of managed Kubernetes cluster
  ...az-rg-loc-flags
  --kubernetes-version(-k): string # Kubernetes version
  --node-count(-c): int # Initial node count in system pool
  --node-vm-size(-s): string@$AZ_VM_SIZES | string # Node VM size
  --enable-cluster-autoscaler # Enable Kubernetes cluster autoscaler
  --min-count: int # Minimum autoscaler node count
  --max-count: int # Maximum autoscaler node count
  --network-plugin: string@[azure kubenet none] # CNI network plugin
  --network-plugin-mode: string@[overlay] # Azure CNI overlay mode
  --network-policy: string@[azure calico cilium none] # Network policy engine
  --network-dataplane: string@[azure cilium] # Kubernetes network dataplane
  --tier: string@[free standard premium] # AKS control plane SKU tier
  --enable-managed-identity # Use managed identity for cluster control plane
  --enable-oidc-issuer # Enable OIDC issuer URL for workload identity
  --enable-workload-identity # Enable Microsoft Entra Workload ID addon
  --enable-private-cluster # Provision private API server endpoint
  --attach-acr: string # Grant cluster pull permission on ACR name or ID
  --generate-ssh-keys # Auto-generate SSH key pair
  --zones(-z): ...int@[1 2 3] # Availability zones
  --tags: ...az-tag # Resource tags
  --yes(-y)
  --no-wait
]
export extern "az aks browse" [--name(-n): string, ...az-rg-flags, --disable-browser, --listen-port: int]
export extern "az aks check-acr" [--name(-n): string, ...az-rg-flags, --acr: string]
@example "Delete an AKS cluster" "az aks delete -g <resource_group> -n <name>"
export extern "az aks delete" [--name(-n): string, ...az-rg-flags, --yes(-y), --no-wait]
export extern "az aks disable-addons" [--name(-n): string, ...az-rg-flags, --addons(-a): string, --no-wait]
export extern "az aks enable-addons" [--name(-n): string, ...az-rg-flags, --addons(-a): string, --no-wait]
@example "Get the access credentials for an AKS cluster" "az aks get-credentials -g <resource_group> -n <name>"
export extern "az aks get-credentials" [
  --name(-n): string # AKS cluster name
  ...az-rg-flags
  --admin(-a) # Fetch clusterAdministrator credentials instead of clusterUser
  --file(-f): path # Target kubeconfig path (defaults to ~/.kube/config)
  --overwrite-existing # Overwrite any existing context of the same name
  --context: string # Custom kubeconfig context name
  --public-fqdn # Use public FQDN even on private cluster
  --format: string@[exec azure] # Kubeconfig credential plugin format
]
@example "Get the upgrade versions available for an AKS cluster" "az aks get-upgrades -g <resource_group> -n <name>"
export extern "az aks get-upgrades" [--name(-n): string, ...az-rg-flags]
export extern "az aks get-versions" [--location(-l): az-location]
export extern "az aks install-cli" [--client-version: string, --install-location: path, --kubelogin-version: string]
@example "List AKS clusters" "az aks list -g <resource_group>"
export extern "az aks list" [...az-rg-flags]
export extern "az aks rotate-certs" [--name(-n): string, ...az-rg-flags, --yes(-y), --no-wait]
export extern "az aks scale" [--name(-n): string, ...az-rg-flags, --node-count(-c): int, --nodepool-name: string, --no-wait]
export extern "az aks show" [--name(-n): string, ...az-rg-flags]
export extern "az aks start" [--name(-n): string, ...az-rg-flags, --no-wait]
export extern "az aks stop" [--name(-n): string, ...az-rg-flags, --no-wait]
export extern "az aks update" [--name(-n): string, ...az-rg-flags, --enable-cluster-autoscaler, --min-count: int, --max-count: int, --attach-acr: string, --detach-acr: string, --enable-oidc-issuer, --enable-workload-identity, --tier: string@[free standard premium], --yes(-y), --no-wait]
export extern "az aks upgrade" [--name(-n): string, ...az-rg-flags, --kubernetes-version(-k): string, --control-plane-only, --node-image-only, --yes(-y), --no-wait]
export extern "az aks use-dev-spaces" [--name(-n): string, ...az-rg-flags, --space(-s): string, --yes(-y)]
export extern "az aks command" []
export extern "az aks command invoke" [--name(-n): string, ...az-rg-flags, --command(-c): string, --file(-f): path]
export extern "az aks command result" [--name(-n): string, ...az-rg-flags, --command-id(-i): string]
export extern "az aks nodepool" []
export extern "az aks nodepool add" [--name(-n): string, --cluster-name: string, ...az-rg-flags, --node-count(-c): int, --node-vm-size(-s): string@$AZ_VM_SIZES | string, --kubernetes-version(-k): string, --mode: string@[System User], --enable-cluster-autoscaler, --min-count: int, --max-count: int, --priority: string@[Regular Spot], --zones(-z): ...int@[1 2 3], --labels: ...az-tag, --node-taints: list<string>, --no-wait]
export extern "az aks nodepool delete" [--name(-n): string, --cluster-name: string, ...az-rg-flags, --no-wait]
export extern "az aks nodepool list" [--cluster-name: string, ...az-rg-flags]
export extern "az aks nodepool scale" [--name(-n): string, --cluster-name: string, ...az-rg-flags, --node-count(-c): int, --no-wait]
export extern "az aks nodepool show" [--name(-n): string, --cluster-name: string, ...az-rg-flags]
export extern "az aks nodepool start" [--name(-n): string, --cluster-name: string, ...az-rg-flags, --no-wait]
export extern "az aks nodepool stop" [--name(-n): string, --cluster-name: string, ...az-rg-flags, --no-wait]
export extern "az aks nodepool update" [--name(-n): string, --cluster-name: string, ...az-rg-flags, --enable-cluster-autoscaler, --min-count: int, --max-count: int, --labels: ...az-tag, --no-wait]
export extern "az aks nodepool upgrade" [--name(-n): string, --cluster-name: string, ...az-rg-flags, --kubernetes-version(-k): string, --node-image-only, --no-wait]

# Manage private registries with Azure Container Registry (ACR)
export extern "az acr" []
@example "Create a managed container registry" "az acr create -n <registry_name> -g <resource_group> --sku <sku>"
export extern "az acr create" [--name(-n): string, ...az-rg-loc-flags, --sku: string@[Basic Standard Premium], --admin-enabled: string@[true false]]
@example "Delete a managed container registry" "az acr delete -n <registry_name> -g <resource_group> -y"
export extern "az acr delete" [--name(-n): string, ...az-rg-flags, --yes(-y)]
export extern "az acr list" [...az-rg-flags]
export extern "az acr show" [--name(-n): string, ...az-rg-flags]
export extern "az acr update" [--name(-n): string, ...az-rg-flags, --sku: string@[Basic Standard Premium], --admin-enabled: string@[true false], --anonymous-pull-enabled: string@[true false]]
@example "Log in to a registry" "az acr login -n <registry_name>"
export extern "az acr login" [--name(-n): string, --expose-token(-t), --username(-u): string, --password(-p): string]
export extern "az acr build" [
  source?: directory | string # Local build context directory or Git URL
  --registry(-r): string # Target Azure Container Registry name
  --image(-t)*: string # Image repository:tag name
  --file(-f): path # Dockerfile path relative to context
  --build-arg*: az-tag # Docker build argument key=value
  --secret-build-arg*: az-tag # Secret Docker build argument
  --platform: string # Target OS/arch (e.g. linux/amd64, linux/arm64)
  --target: string # Multi-stage Dockerfile build stage
  --no-push # Build without pushing to registry
  --no-logs # Do not stream build logs
  --no-wait # Queue build without waiting
]
export extern "az acr run" [source?: directory | string, --registry(-r): string, --cmd: string, --file(-f): path, --set*: az-tag, --no-logs]
export extern "az acr import" [--name(-n): string, --source: string, --image(-t)*: string, --force, --username: string, --password: string]
export extern "az acr check-health" [--name(-n): string, --yes(-y), --ignore-errors]
export extern "az acr check-name" [--name(-n): string]
export extern "az acr credential" []
export extern "az acr credential show" [--name(-n): string, ...az-rg-flags]
export extern "az acr credential renew" [--name(-n): string, --password-name: string@[password password2], ...az-rg-flags]
export extern "az acr helm" []
export extern "az acr helm list" [--name(-n): string]
export extern "az acr repository" []
@example "List images within a registry" "az acr repository list -n <registry_name> --output table"
export extern "az acr repository list" [--name(-n): string]
export extern "az acr repository show" [--name(-n): string, --repository: string, --image(-t): string]
export extern "az acr repository show-tags" [--name(-n): string, --repository: string, --orderby: string@[time_asc time_desc], --detail]
export extern "az acr repository show-manifests" [--name(-n): string, --repository: string, --orderby: string@[time_asc time_desc]]
@example "Delete an image from a registry" "az acr repository delete -n <registry_name> --repository <image_name>:<tag>"
export extern "az acr repository delete" [--name(-n): string, --repository: string, --image(-t): string, --yes(-y)]
export extern "az acr repository untag" [--name(-n): string, --image(-t): string]
export extern "az acr repository update" [--name(-n): string, --repository: string, --image(-t): string, --delete-enabled: string@[true false], --write-enabled: string@[true false]]
export extern "az acr task" []
export extern "az acr task create" [--name(-n): string, --registry(-r): string, --image(-t)*: string, --context(-c): string, --file(-f): path, --cmd: string, --schedule: string]
export extern "az acr task list" [--registry(-r): string, ...az-rg-flags]
export extern "az acr task show" [--name(-n): string, --registry(-r): string]
export extern "az acr task run" [--name(-n): string, --registry(-r): string, --set*: az-tag]
export extern "az acr task logs" [--registry(-r): string, --name(-n): string, --run-id: string]
export extern "az acr task list-runs" [--registry(-r): string, --name(-n): string]
export extern "az acr task update" [--name(-n): string, --registry(-r): string, --status: string@[Enabled Disabled]]
export extern "az acr task delete" [--name(-n): string, --registry(-r): string, --yes(-y)]
export extern "az acr webhook" []
export extern "az acr webhook create" [--name(-n): string, --registry(-r): string, --uri: string, --actions: ...string@[push delete quarantine chart_push chart_delete]]
export extern "az acr webhook list" [--registry(-r): string]
export extern "az acr webhook show" [--name(-n): string, --registry(-r): string]
export extern "az acr webhook ping" [--name(-n): string, --registry(-r): string]
export extern "az acr webhook get-config" [--name(-n): string, --registry(-r): string]
export extern "az acr webhook list-events" [--name(-n): string, --registry(-r): string]
export extern "az acr webhook update" [--name(-n): string, --registry(-r): string, --uri: string, --status: string@[enabled disabled]]
export extern "az acr webhook delete" [--name(-n): string, --registry(-r): string]

# Manage Azure Network resources (VNets, NSGs, Load Balancers, DNS, Bastion)
@example "List network resources in a region that are used against a subscription quota" "az network list-usages"
export extern "az network" []
export extern "az network vnet" []
@example "Create a virtual network" "az network vnet create --address-prefixes <10_0_0_0_16> -n <vnet> -g <group_name> --subnet-name <subnet> --subnet-prefixes <10_0_0_0_24>"
export extern "az network vnet create" [--name(-n): string, ...az-rg-loc-flags, --address-prefixes: ...string, --subnet-name: string, --subnet-prefixes: ...string, --dns-servers: ...string, --tags: ...az-tag]
export extern "az network vnet delete" [--name(-n): string, ...az-rg-flags]
@example "List virtual networks" "az network vnet list --output table"
export extern "az network vnet list" [...az-rg-flags]
export extern "az network vnet show" [--name(-n): string, ...az-rg-flags]
export extern "az network vnet update" [--name(-n): string, ...az-rg-flags, --address-prefixes: ...string, --dns-servers: ...string]
export extern "az network vnet subnet" []
export extern "az network vnet subnet create" [--name(-n): string, --vnet-name: string, ...az-rg-flags, --address-prefixes: ...string, --network-security-group: string, --route-table: string, --service-endpoints: ...string, --delegations: ...string]
export extern "az network vnet subnet delete" [--name(-n): string, --vnet-name: string, ...az-rg-flags]
export extern "az network vnet subnet list" [--vnet-name: string, ...az-rg-flags]
export extern "az network vnet subnet show" [--name(-n): string, --vnet-name: string, ...az-rg-flags]
export extern "az network vnet subnet update" [--name(-n): string, --vnet-name: string, ...az-rg-flags, --network-security-group: string]
export extern "az network vnet peering" []
export extern "az network vnet peering create" [--name(-n): string, --vnet-name: string, --remote-vnet: string, ...az-rg-flags, --allow-vnet-access, --allow-forwarded-traffic]
export extern "az network vnet peering list" [--vnet-name: string, ...az-rg-flags]
export extern "az network vnet peering show" [--name(-n): string, --vnet-name: string, ...az-rg-flags]
export extern "az network vnet peering delete" [--name(-n): string, --vnet-name: string, ...az-rg-flags]

export extern "az network nsg" []
export extern "az network nsg create" [--name(-n): string, ...az-rg-loc-flags, --tags: ...az-tag]
export extern "az network nsg delete" [--name(-n): string, ...az-rg-flags]
export extern "az network nsg list" [...az-rg-flags]
export extern "az network nsg show" [--name(-n): string, ...az-rg-flags]
export extern "az network nsg rule" []
export extern "az network nsg rule create" [--name(-n): string, --nsg-name: string, ...az-rg-flags, --priority: int, --access: string@[Allow Deny], --direction: string@[Inbound Outbound], --protocol: string@[Tcp Udp Icmp Esp '*' Ah], --source-address-prefixes: ...string, --source-port-ranges: ...string, --destination-address-prefixes: ...string, --destination-port-ranges: ...string]
export extern "az network nsg rule delete" [--name(-n): string, --nsg-name: string, ...az-rg-flags]
export extern "az network nsg rule list" [--nsg-name: string, ...az-rg-flags]
export extern "az network nsg rule show" [--name(-n): string, --nsg-name: string, ...az-rg-flags]
export extern "az network nsg rule update" [--name(-n): string, --nsg-name: string, ...az-rg-flags, --priority: int, --access: string@[Allow Deny]]

export extern "az network public-ip" []
export extern "az network public-ip create" [--name(-n): string, ...az-rg-loc-flags, --sku: string@[Basic Standard], --allocation-method: string@[Static Dynamic], --zone(-z): ...int@[1 2 3], --dns-name: string]
export extern "az network public-ip delete" [--name(-n): string, ...az-rg-flags]
export extern "az network public-ip list" [...az-rg-flags]
export extern "az network public-ip show" [--name(-n): string, ...az-rg-flags]
export extern "az network public-ip update" [--name(-n): string, ...az-rg-flags, --dns-name: string]

export extern "az network lb" []
export extern "az network lb create" [--name(-n): string, ...az-rg-loc-flags, --sku: string@[Basic Standard Gateway], --public-ip-address: string, --vnet-name: string, --subnet: string]
export extern "az network lb delete" [--name(-n): string, ...az-rg-flags]
export extern "az network lb list" [...az-rg-flags]
export extern "az network lb show" [--name(-n): string, ...az-rg-flags]

export extern "az network application-gateway" []
export extern "az network application-gateway create" [--name(-n): string, ...az-rg-loc-flags, --sku: string@[Standard_v2 WAF_v2], --capacity: int, --vnet-name: string, --subnet: string, --public-ip-address: string]
export extern "az network application-gateway delete" [--name(-n): string, ...az-rg-flags]
export extern "az network application-gateway list" [...az-rg-flags]
export extern "az network application-gateway show" [--name(-n): string, ...az-rg-flags]
export extern "az network application-gateway start" [--name(-n): string, ...az-rg-flags]
export extern "az network application-gateway stop" [--name(-n): string, ...az-rg-flags]

export extern "az network dns" []
export extern "az network dns zone" []
export extern "az network dns zone create" [--name(-n): string, ...az-rg-flags, --zone-type: string@[Public Private]]
export extern "az network dns zone delete" [--name(-n): string, ...az-rg-flags, --yes(-y)]
export extern "az network dns zone list" [...az-rg-flags]
export extern "az network dns zone show" [--name(-n): string, ...az-rg-flags]
export extern "az network dns zone import" [--name(-n): string, ...az-rg-flags, --file-name(-f): path]
export extern "az network dns zone export" [--name(-n): string, ...az-rg-flags, --file-name(-f): path]
export extern "az network dns record-set" []
export extern "az network dns record-set list" [--zone-name(-z): string, ...az-rg-flags]

export extern "az network private-endpoint" []
export extern "az network private-endpoint create" [--name(-n): string, ...az-rg-loc-flags, --vnet-name: string, --subnet: string, --private-connection-resource-id: string, --group-id: ...string, --connection-name: string]
export extern "az network private-endpoint delete" [--name(-n): string, ...az-rg-flags]
export extern "az network private-endpoint list" [...az-rg-flags]
export extern "az network private-endpoint show" [--name(-n): string, ...az-rg-flags]

export extern "az network nic" []
export extern "az network nic create" [--name(-n): string, ...az-rg-loc-flags, --vnet-name: string, --subnet: string, --network-security-group: string, --public-ip-address: string]
export extern "az network nic delete" [--name(-n): string, ...az-rg-flags]
@example "List virtual networks adapters" "az network nic list --output table"
export extern "az network nic list" [...az-rg-flags]
export extern "az network nic show" [--name(-n): string, ...az-rg-flags]
@example "Enable accelerated networking for a network interface card" "az network nic update --accelerated-networking true -n <nic> -g <resource_group>"
export extern "az network nic update" [--name(-n): string, ...az-rg-flags, --network-security-group: string]

export extern "az network bastion" []
export extern "az network bastion create" [--name(-n): string, ...az-rg-loc-flags, --public-ip-address: string, --vnet-name: string, --sku: string@[Basic Standard Developer Premium], --enable-tunneling: string@[true false]]
export extern "az network bastion delete" [--name(-n): string, ...az-rg-flags]
export extern "az network bastion list" [...az-rg-flags]
export extern "az network bastion show" [--name(-n): string, ...az-rg-flags]
export extern "az network bastion ssh" [--name(-n): string, ...az-rg-flags, --target-resource-id: string, --auth-type: string@[ssh-key password AAD], --username: string, --ssh-key: path]
export extern "az network bastion tunnel" [--name(-n): string, ...az-rg-flags, --target-resource-id: string, --resource-port: int, --port: int]
export extern "az network bastion rdp" [--name(-n): string, ...az-rg-flags, --target-resource-id: string]

# Manage Azure Cloud Storage resources (accounts, blobs, containers, files, queues, tables)
@example "Insert an entity into a table" "az storage entity insert -e <space_separated_key_value_pairs> -t <table_name> --account-name <storage_account_name> --account-key <storage_account_key>"
@example "Delete an existing entity from a table" "az storage entity delete --partition-key <partition_key> --row-key <row_key> -t <table_name> --account-name <storage_account_name> --account-key <storage_account_key>"
@example "Update an existing entity by merging its properties" "az storage entity merge -e <space_separated_key_value_pairs> -t <table_name> --account-name <storage_account_name> --account-key <storage_account_key>"
@example "List entities which satisfy a query" "az storage entity query --filter <query_filter> -t <table_name> --account-name <storage_account_name> --account-key <storage_account_key>"
@example "Get an entity from the specified table" "az storage entity show --partition-key <partition_key> --row-key <row_key> -t <table_name> --account-name <storage_account_name> --account-key <storage_account_key>"
export extern "az storage" []
type az-storage-auth = (
  --account-name: string # Storage account name
  --account-key: string # Storage account access key
  --connection-string: string # Storage account connection string
  --sas-token: string # Shared Access Signature token
  --auth-mode: string@[login key] # Authentication mechanism
)
@example "Generate a shared access signature for a specific storage account" "az storage account generate-sas --account-name <storage_account_name> -n <account_name> --permissions <sas_permissions> --expiry <expiry_date> --services <storage_services> --resource-types <resource_types>"
export extern "az storage account" []
@example "Create a storage account" "az storage account create -n <storage_account_name> -g <azure_resource_group> --location <azure_location> --sku <storage_account_sku>"
@example "Create a storage account specifying a location" "az storage account create -g <group_name> -n <account_name> -l <location> --sku <account_sku>"
export extern "az storage account create" [--name(-n): string, ...az-rg-loc-flags, --sku: string@[Standard_LRS Standard_GRS Standard_RAGRS Standard_ZRS Premium_LRS Premium_ZRS Standard_GZRS], --kind: string@[StorageV2 BlobStorage BlockBlobStorage FileStorage Storage], --access-tier: string@[Hot Cool Cold], --allow-blob-public-access: string@[true false], --min-tls-version: string@[TLS1_2], --https-only: string@[true false], --enable-hierarchical-namespace: string@[true false], --tags: ...az-tag]
@example "Delete a specific storage account" "az storage account delete -n <storage_account_name> -g <azure_resource_group>"
@example "Delete a storage account" "az storage account delete -g <group_name> -n <account_name>"
export extern "az storage account delete" [--name(-n): string, ...az-rg-flags, --yes(-y)]
@example "List storage accounts" "az storage account list -g <azure_resource_group>"
@example "List all storage accounts in a resource group" "az storage account list -g <group_name>"
@example "Show storage accounts" "az storage account list --output table"
export extern "az storage account list" [...az-rg-flags]
export extern "az storage account show" [--name(-n): string, ...az-rg-flags]
export extern "az storage account show-connection-string" [--name(-n): string, ...az-rg-flags, --key: string@[primary secondary]]
@example "Update the minimum tls version setting for a storage account" "az storage account update --min-tls-version <TLS1_0_TLS1_1_TLS1_2> -g <group_name> -n <account_name>"
export extern "az storage account update" [--name(-n): string, ...az-rg-flags, --sku: string@[Standard_LRS Standard_GRS Standard_ZRS Premium_LRS], --access-tier: string@[Hot Cool Cold], --allow-blob-public-access: string@[true false]]
export extern "az storage account keys" []
@example "List the access keys for a storage account" "az storage account keys list -g <group_name> -n <account_name>"
@example "List account keys" "az storage account keys list  --account-name STORAGE_NAME --resource-group RESOURCE_GROUP"
export extern "az storage account keys list" [--account-name(-n): string, ...az-rg-flags]
export extern "az storage account keys renew" [--account-name(-n): string, ...az-rg-flags, --key: string@[key1 key2 primary secondary]]

export extern "az storage container" []
@example "Create a container in a storage account" "az storage container create --account-name <storage_account_name> -n <container_name> --public-access <access_level> --fail-on-exist"
export extern "az storage container create" [--name(-n): string, ...az-storage-auth, --public-access: string@[off blob container]]
@example "Mark the specified container for deletion" "az storage container delete --account-name <storage_account_name> -n <container_name> --fail-not-exist"
export extern "az storage container delete" [--name(-n): string, ...az-storage-auth]
export extern "az storage container exists" [--name(-n): string, ...az-storage-auth]
@example "List containers in a storage account" "az storage container list --account-name <storage_account_name> --prefix <filter_prefix>"
@example "Show containers for an account" "az storage container list --account-name mystorageaccount --output table"
export extern "az storage container list" [...az-storage-auth, --prefix: string]
export extern "az storage container show" [--name(-n): string, ...az-storage-auth]
@example "Generate a shared access signature for the container" "az storage container generate-sas --account-name <storage_account_name> -n <container_name> --permissions <sas_permissions> --expiry <expiry_date> --https-only"
export extern "az storage container generate-sas" [--name(-n): string, ...az-storage-auth, --permissions: string, --expiry: string, --https-only, --as-user]

export extern "az storage blob" []
@example "Upload a local file to blob storage" "az storage blob upload --account-name <account_name> --account-key <account_key> -c <container_name> -n <blob_name> -f <path_to_file>"
@example "Running VM based on a VHD" 'az storage blob upload --account-name "${account_name}"   --account-key "${account_key}" --container-name "${container}" --type page  --file "${file}" --name "${vhd}"'
export extern "az storage blob upload" [--container-name(-c): string, --file(-f): path, --name(-n): string, ...az-storage-auth, --overwrite: string@[true false], --content-type: string, --tier: string@[Hot Cool Cold Archive]]
export extern "az storage blob upload-batch" [--destination(-d): string, --source(-s): directory, ...az-storage-auth, --pattern: string, --overwrite: string@[true false]]
@example "Download a blob to a file path specifying a source container" "az storage blob download --account-name <account_name> --account-key <account_key> -c <container_name> -n <blob_name> -f <path_to_file>"
export extern "az storage blob download" [--container-name(-c): string, --name(-n): string, --file(-f): path, ...az-storage-auth]
@example "Download blobs from a blob container recursively" "az storage blob download-batch --account-name <account_name> --account-key <account_key> -s <container_name> --pattern <filename_regex> -d <path_to_destination>"
export extern "az storage blob download-batch" [--destination(-d): directory, --source(-s): string, ...az-storage-auth, --pattern: string]
@example "Show blobs in a container" "az storage blob list --account-name mystorageaccount  --container-name mycontainer  --output table"
export extern "az storage blob list" [--container-name(-c): string, ...az-storage-auth, --prefix: string]
export extern "az storage blob show" [--container-name(-c): string, --name(-n): string, ...az-storage-auth]
@example "Delete a blob object" "az storage blob delete --account-name <account_name> --account-key <account_key> -c <container_name> -n <blob_name>"
export extern "az storage blob delete" [--container-name(-c): string, --name(-n): string, ...az-storage-auth]
export extern "az storage blob exists" [--container-name(-c): string, --name(-n): string, ...az-storage-auth]
export extern "az storage blob url" [--container-name(-c): string, --name(-n): string, ...az-storage-auth]
export extern "az storage blob copy" []
@example "Copy blob" "az storage blob copy start  --source-uri 'https://xxx.blob.core.windows.net/jzwuuuzzapn0/abcd?...'  --account-key XXXXXXXXXX==  --account-name destaccount  --destination-container vms  --destination-blob DESTINATION-blob.vhd"
export extern "az storage blob copy start" [--destination-blob(-b): string, --destination-container(-c): string, --source-uri(-u): string, ...az-storage-auth]
@example "Generate a shared access signature for a blob" "az storage blob generate-sas --account-name <account_name> --account-key <account_key> -c <container_name> -n <blob_name> --permissions <permission_set> --expiry <Y-m-d_T_H_M_Z> --https-only"
export extern "az storage blob generate-sas" [--container-name(-c): string, --name(-n): string, ...az-storage-auth, --permissions: string, --expiry: string, --https-only, --as-user, --full-uri]

export extern "az storage share" []
export extern "az storage share create" [--name(-n): string, ...az-storage-auth, --quota: int]
export extern "az storage share delete" [--name(-n): string, ...az-storage-auth]
export extern "az storage share list" [...az-storage-auth]
export extern "az storage share show" [--name(-n): string, ...az-storage-auth]

export extern "az storage file" []
export extern "az storage file list" [--share-name(-s): string, --path(-p): string, ...az-storage-auth]
export extern "az storage file upload" [--share-name(-s): string, --source: path, --path(-p): string, ...az-storage-auth]
export extern "az storage file download" [--share-name(-s): string, --path(-p): string, --dest: path, ...az-storage-auth]
export extern "az storage file delete" [--share-name(-s): string, --path(-p): string, ...az-storage-auth]
export extern "az storage file show" [--share-name(-s): string, --path(-p): string, ...az-storage-auth]

@example "Generate a shared access signature for the queue" "az storage queue generate-sas --account-name <storage_account_name> -n <queue_name> --permissions <queue_permissions> --expiry <expiry_date> --https-only"
export extern "az storage queue" []
@example "Create a queue" "az storage queue create --account-name <storage_account_name> -n <queue_name> --metadata <queue_metadata>"
export extern "az storage queue create" [--name(-n): string, ...az-storage-auth]
@example "Delete the specified queue and any messages it contains" "az storage queue delete --account-name <storage_account_name> -n <queue_name> --fail-not-exist"
export extern "az storage queue delete" [--name(-n): string, ...az-storage-auth]
@example "List queues in a storage account" "az storage queue list --prefix <filter_prefix> --account-name <storage_account_name>"
export extern "az storage queue list" [...az-storage-auth]
export extern "az storage queue clear" [--name(-n): string, ...az-storage-auth]

@example "Generate a shared access signature for the table" "az storage table generate-sas --account-name <storage_account_name> -n <table_name> --permissions <sas_permissions> --expiry <expiry_date> --https-only"
export extern "az storage table" []
@example "Create a new table in the storage account" "az storage table create --account-name <storage_account_name> -n <table_name> --fail-on-exist"
export extern "az storage table create" [--name(-n): string, ...az-storage-auth]
@example "Delete the specified table and any data it contains" "az storage table delete --account-name <storage_account_name> -n <table_name> --fail-not-exist"
export extern "az storage table delete" [--name(-n): string, ...az-storage-auth]
@example "List tables in a storage account" "az storage table list --account-name <storage_account_name>"
export extern "az storage table list" [...az-storage-auth]

# Manage KeyVault keys, secrets, and certificates
export extern "az keyvault" []
export extern "az keyvault create" [--name(-n): string, ...az-rg-loc-flags, --sku: string@[standard premium], --enable-rbac-authorization: string@[true false], --enable-purge-protection: string@[true false], --retention-days: int]
export extern "az keyvault delete" [--name(-n): string, ...az-rg-flags]
export extern "az keyvault list" [...az-rg-flags]
export extern "az keyvault show" [--name(-n): string, ...az-rg-flags]
export extern "az keyvault purge" [--name(-n): string, --location(-l): az-location]
export extern "az keyvault recover" [--name(-n): string, --location(-l): az-location]
export extern "az keyvault update" [--name(-n): string, ...az-rg-flags, --enable-rbac-authorization: string@[true false], --enable-purge-protection: string@[true false]]
export extern "az keyvault set-policy" [--name(-n): string, ...az-rg-flags, --object-id: string, --spn: string, --upn: string, --secret-permissions: ...string@[get list set delete backup restore recover purge], --key-permissions: ...string@[get list create delete update import backup restore sign verify encrypt decrypt], --certificate-permissions: ...string@[get list create delete update import]]
export extern "az keyvault secret" []
export extern "az keyvault secret set" [--vault-name: string, --name(-n): string, --value: string, --file(-f): path, --expires: string, --content-type: string]
export extern "az keyvault secret show" [--vault-name: string, --name(-n): string, --version(-v): string, --id: string]
export extern "az keyvault secret list" [--vault-name: string, --include-managed: string@[true false]]
export extern "az keyvault secret delete" [--vault-name: string, --name(-n): string]
export extern "az keyvault secret purge" [--vault-name: string, --name(-n): string]
export extern "az keyvault secret recover" [--vault-name: string, --name(-n): string]
export extern "az keyvault secret download" [--vault-name: string, --name(-n): string, --file(-f): path, --encoding: string@[utf-8 base64 hex ascii]]
export extern "az keyvault secret backup" [--vault-name: string, --name(-n): string, --file(-f): path]
export extern "az keyvault secret restore" [--vault-name: string, --file(-f): path]
export extern "az keyvault key" []
export extern "az keyvault key create" [--vault-name: string, --name(-n): string, --kty: string@[EC EC-HSM RSA RSA-HSM oct], --size: int@[2048 3072 4096], --curve: string@[P-256 P-384 P-521 P-256K]]
export extern "az keyvault key list" [--vault-name: string]
export extern "az keyvault key show" [--vault-name: string, --name(-n): string]
export extern "az keyvault key delete" [--vault-name: string, --name(-n): string]
export extern "az keyvault certificate" []
export extern "az keyvault certificate create" [--vault-name: string, --name(-n): string, --policy(-p): string]
export extern "az keyvault certificate import" [--vault-name: string, --name(-n): string, --file(-f): path, --password: string]
export extern "az keyvault certificate list" [--vault-name: string]
export extern "az keyvault certificate show" [--vault-name: string, --name(-n): string]
export extern "az keyvault certificate delete" [--vault-name: string, --name(-n): string]
export extern "az keyvault certificate download" [--vault-name: string, --name(-n): string, --file(-f): path, --encoding: string@[DER PEM]]

# Manage App Service web apps, Function Apps, and Container Apps
@example "List available runtimes for a web application" "az webapp list-runtimes -os <windows_linux>"
export extern "az webapp" []
export extern "az webapp create" [--name(-n): string, ...az-rg-flags, --plan(-p): string, --runtime(-r): string, --deployment-container-image-name(-i): string, --assign-identity?: ...string, --https-only: string@[true false]]
@example "Create a web application" "az webapp up -n <name> -l <location> -r <runtime>"
export extern "az webapp up" [--name(-n): string, ...az-rg-loc-flags, --plan(-p): string, --sku: string@[F1 B1 B2 S1 P1V2 P1V3], --runtime(-r): string, --html, --logs]
export extern "az webapp deploy" [--name(-n): string, ...az-rg-flags, --src-path: path, --type: string@[zip war jar ear static startup lib], --slot(-s): string, --async: string@[true false]]
@example "Delete a specific web application" "az webapp delete -n <name> -g <resource_group>"
export extern "az webapp delete" [--name(-n): string, ...az-rg-flags, --slot(-s): string]
export extern "az webapp list" [...az-rg-flags]
export extern "az webapp show" [--name(-n): string, ...az-rg-flags, --slot(-s): string]
export extern "az webapp start" [--name(-n): string, ...az-rg-flags, --slot(-s): string]
export extern "az webapp stop" [--name(-n): string, ...az-rg-flags, --slot(-s): string]
export extern "az webapp restart" [--name(-n): string, ...az-rg-flags, --slot(-s): string]
export extern "az webapp browse" [--name(-n): string, ...az-rg-flags, --slot(-s): string]
export extern "az webapp ssh" [--name(-n): string, ...az-rg-flags, --slot(-s): string, --port(-p): int]
export extern "az webapp update" [--name(-n): string, ...az-rg-flags, --https-only: string@[true false], --client-affinity-enabled: string@[true false]]
export extern "az webapp config" []
export extern "az webapp config set" [--name(-n): string, ...az-rg-flags, --always-on: string@[true false], --ftps-state: string@[AllAllowed FtpsOnly Disabled], --http20-enabled: string@[true false], --min-tls-version: string@[1.2 1.3], --startup-file: string]
export extern "az webapp config show" [--name(-n): string, ...az-rg-flags]
export extern "az webapp config appsettings" []
export extern "az webapp config appsettings list" [--name(-n): string, ...az-rg-flags, --slot(-s): string]
export extern "az webapp config appsettings set" [--name(-n): string, ...az-rg-flags, --slot(-s): string, --settings: ...az-tag, --slot-settings: ...az-tag]
export extern "az webapp config appsettings delete" [--name(-n): string, ...az-rg-flags, --slot(-s): string, --setting-names: ...string]
export extern "az webapp deployment" []
export extern "az webapp deployment slot" []
export extern "az webapp deployment slot create" [--name(-n): string, ...az-rg-flags, --slot(-s): string, --configuration-source: string]
export extern "az webapp deployment slot list" [--name(-n): string, ...az-rg-flags]
export extern "az webapp deployment slot swap" [--name(-n): string, ...az-rg-flags, --slot(-s): string, --target-slot: string, --action: string@[swap preview reset]]
export extern "az webapp deployment slot delete" [--name(-n): string, ...az-rg-flags, --slot(-s): string]
export extern "az webapp identity" []
export extern "az webapp identity assign" [--name(-n): string, ...az-rg-flags, --identities: ...string, --role: string, --scope: string]
export extern "az webapp identity show" [--name(-n): string, ...az-rg-flags]
export extern "az webapp identity remove" [--name(-n): string, ...az-rg-flags, --identities: ...string]
export extern "az webapp log" []
export extern "az webapp log tail" [--name(-n): string, ...az-rg-flags, --slot(-s): string, --filter: string]
export extern "az webapp log download" [--name(-n): string, ...az-rg-flags, --log-file: path]
export extern "az webapp log config" [--name(-n): string, ...az-rg-flags, --application-logging: string@[filesystem azureblobstorage off], --web-server-logging: string@[filesystem storage off], --level: string@[error warning information verbose]]

export extern "az functionapp" []
export extern "az functionapp create" [--name(-n): string, ...az-rg-flags, --storage-account(-s): string, --consumption-plan-location(-c): az-location, --plan(-p): string, --runtime: string@[dotnet-isolated dotnet node python java powershell custom], --runtime-version: string, --functions-version: int@[4], --os-type: string@[Linux Windows]]
export extern "az functionapp delete" [--name(-n): string, ...az-rg-flags]
export extern "az functionapp list" [...az-rg-flags]
export extern "az functionapp show" [--name(-n): string, ...az-rg-flags]
export extern "az functionapp start" [--name(-n): string, ...az-rg-flags]
export extern "az functionapp stop" [--name(-n): string, ...az-rg-flags]
export extern "az functionapp restart" [--name(-n): string, ...az-rg-flags]
export extern "az functionapp update" [--name(-n): string, ...az-rg-flags, --plan: string, --set: ...string]
export extern "az functionapp config" []
export extern "az functionapp config appsettings" []
export extern "az functionapp config appsettings list" [--name(-n): string, ...az-rg-flags]
export extern "az functionapp config appsettings set" [--name(-n): string, ...az-rg-flags, --settings: ...az-tag]
export extern "az functionapp config appsettings delete" [--name(-n): string, ...az-rg-flags, --setting-names: ...string]

export extern "az containerapp" []
export extern "az containerapp create" [
  --name(-n): string
  ...az-rg-flags
  --environment: string
  --image(-i): string
  --target-port: int
  --ingress: string@[external internal]
  --transport: string@[auto http http2 tcp]
  --cpu: string
  --memory: string
  --min-replicas: int
  --max-replicas: int
  --env-vars: ...az-tag
  --secrets: ...az-tag
  --registry-server: string
  --system-assigned
  --yaml: path
]
export extern "az containerapp up" [--name(-n): string, ...az-rg-loc-flags, --environment: string, --image(-i): string, --source: directory, --ingress: string@[external internal], --target-port: int]
export extern "az containerapp update" [--name(-n): string, ...az-rg-flags, --image(-i): string, --cpu: string, --memory: string, --min-replicas: int, --max-replicas: int, --set-env-vars: ...az-tag]
export extern "az containerapp delete" [--name(-n): string, ...az-rg-flags, --yes(-y)]
export extern "az containerapp list" [...az-rg-flags, --environment: string]
export extern "az containerapp show" [--name(-n): string, ...az-rg-flags]
export extern "az containerapp exec" [--name(-n): string, ...az-rg-flags, --command: string, --container: string]
export extern "az containerapp logs" []
export extern "az containerapp logs show" [--name(-n): string, ...az-rg-flags, --follow: string@[true false], --tail: int, --type: string@[console system]]
export extern "az containerapp env" []
export extern "az containerapp env create" [--name(-n): string, ...az-rg-loc-flags, --logs-workspace-id: string, --enable-workload-profiles: string@[true false]]
export extern "az containerapp env list" [...az-rg-flags]
export extern "az containerapp env show" [--name(-n): string, ...az-rg-flags]
export extern "az containerapp env delete" [--name(-n): string, ...az-rg-flags, --yes(-y)]
export extern "az containerapp revision" []
export extern "az containerapp revision list" [--name(-n): string, ...az-rg-flags, --all]
export extern "az containerapp revision show" [--name(-n): string, ...az-rg-flags, --revision: string]
export extern "az containerapp revision activate" [--name(-n): string, ...az-rg-flags, --revision: string]
export extern "az containerapp revision deactivate" [--name(-n): string, ...az-rg-flags, --revision: string]
export extern "az containerapp revision restart" [--name(-n): string, ...az-rg-flags, --revision: string]
export extern "az containerapp secret" []
export extern "az containerapp secret list" [--name(-n): string, ...az-rg-flags]
export extern "az containerapp secret set" [--name(-n): string, ...az-rg-flags, --secrets: ...az-tag]
export extern "az containerapp secret remove" [--name(-n): string, ...az-rg-flags, --secret-names: ...string]

export extern "az container" []
@example "Create a container in a container group" "az container create -g <resource_group> -n <name> --image <image_name> -os <windows_linux> --cpu <number_of_cpu_cores> --memory <memory_in_GB>"
export extern "az container create" [--name(-n): string, ...az-rg-loc-flags, --image: string, --cpu: float, --memory: float, --ports: ...int, --dns-name-label: string, --environment-variables(-e): ...az-tag, --secure-environment-variables: ...az-tag, --restart-policy: string@[Always OnFailure Never], --command-line: string, --file(-f): path]
@example "Delete a container group" "az container delete -n <name> -g <resource_group>"
export extern "az container delete" [--name(-n): string, ...az-rg-flags, --yes(-y)]
export extern "az container list" [...az-rg-flags]
@example "Get the details of a container group" "az container show -n <name> -g <resource_group>"
export extern "az container show" [--name(-n): string, ...az-rg-flags]
@example "Examine the logs of a container in a container group" "az container logs -n <name> -g <resource_group>"
export extern "az container logs" [--name(-n): string, ...az-rg-flags, --follow]
@example "Execute a command from within a running container of a container group" 'az container exec -g <resource_group> -n <container_group_name> --exec-command "<command>"'
export extern "az container exec" [--name(-n): string, ...az-rg-flags, --exec-command: string]
export extern "az container attach" [--name(-n): string, ...az-rg-flags]
@example "Start all containers in a container group" "az container start -n <name> -g <resource_group>"
export extern "az container start" [--name(-n): string, ...az-rg-flags]
@example "Stop all containers in a container group" "az container stop -n <name> -g <resource_group>"
export extern "az container stop" [--name(-n): string, ...az-rg-flags]
export extern "az container restart" [--name(-n): string, ...az-rg-flags]

# Manage Azure Databases (SQL, PostgreSQL Flexible Server, Cosmos DB, Cache for Redis)
export extern "az sql" []
export extern "az sql server" []
export extern "az sql server create" [--name(-n): string, ...az-rg-loc-flags, --admin-user(-u): string, --admin-password(-p): string, --enable-ad-only-auth]
export extern "az sql server delete" [--name(-n): string, ...az-rg-flags, --yes(-y)]
export extern "az sql server list" [...az-rg-flags]
export extern "az sql server show" [--name(-n): string, ...az-rg-flags]
export extern "az sql server update" [--name(-n): string, ...az-rg-flags, --admin-password(-p): string]
export extern "az sql server firewall-rule" []
export extern "az sql server firewall-rule create" [--name(-n): string, --server(-s): string, ...az-rg-flags, --start-ip-address: string, --end-ip-address: string]
export extern "az sql server firewall-rule list" [--server(-s): string, ...az-rg-flags]
export extern "az sql server firewall-rule delete" [--name(-n): string, --server(-s): string, ...az-rg-flags]
export extern "az sql db" []
export extern "az sql db create" [--name(-n): string, --server(-s): string, ...az-rg-flags, --service-objective: string, --edition: string@[Basic Standard Premium GeneralPurpose BusinessCritical Hyperscale], --compute-model: string@[Provisioned Serverless], --max-size: string]
export extern "az sql db delete" [--name(-n): string, --server(-s): string, ...az-rg-flags, --yes(-y)]
export extern "az sql db list" [--server(-s): string, ...az-rg-flags]
export extern "az sql db show" [--name(-n): string, --server(-s): string, ...az-rg-flags]
export extern "az sql db copy" [--name(-n): string, --dest-name: string, --server(-s): string, ...az-rg-flags]

export extern "az postgres" []
export extern "az postgres flexible-server" []
export extern "az postgres flexible-server create" [--name(-n): string, ...az-rg-loc-flags, --admin-user(-u): string, --admin-password(-p): string, --sku-name: string, --tier: string@[Burstable GeneralPurpose MemoryOptimized], --version: string@[16 15 14 13], --storage-size: int, --public-access: string, --vnet: string, --subnet: string, --high-availability: string@[Disabled ZoneRedundant SameZone], --yes(-y)]
export extern "az postgres flexible-server delete" [--name(-n): string, ...az-rg-flags, --yes(-y)]
export extern "az postgres flexible-server list" [...az-rg-flags]
export extern "az postgres flexible-server show" [--name(-n): string, ...az-rg-flags]
export extern "az postgres flexible-server start" [--name(-n): string, ...az-rg-flags]
export extern "az postgres flexible-server stop" [--name(-n): string, ...az-rg-flags]
export extern "az postgres flexible-server restart" [--name(-n): string, ...az-rg-flags]
export extern "az postgres flexible-server update" [--name(-n): string, ...az-rg-flags, --sku-name: string, --storage-size: int]
export extern "az postgres flexible-server connect" [--name(-n): string, --admin-user(-u): string, --admin-password(-p): string, --database-name(-d): string, --interactive]
export extern "az postgres flexible-server execute" [--name(-n): string, --admin-user(-u): string, --admin-password(-p): string, --database-name(-d): string, --querytext(-q): string, --file-path(-f): path]
export extern "az postgres flexible-server db" []
export extern "az postgres flexible-server db create" [--database-name(-d): string, --server-name(-s): string, ...az-rg-flags]
export extern "az postgres flexible-server db list" [--server-name(-s): string, ...az-rg-flags]
export extern "az postgres flexible-server db show" [--database-name(-d): string, --server-name(-s): string, ...az-rg-flags]
export extern "az postgres flexible-server db delete" [--database-name(-d): string, --server-name(-s): string, ...az-rg-flags, --yes(-y)]

export extern "az cosmosdb" []
export extern "az cosmosdb create" [--name(-n): string, ...az-rg-flags, --kind: string@[GlobalDocumentDB MongoDB Parse], --default-consistency-level: string@[Eventual ConsistentPrefix Session BoundedStaleness Strong], --locations: ...string, --enable-serverless, --enable-free-tier: string@[true false]]
export extern "az cosmosdb delete" [--name(-n): string, ...az-rg-flags, --yes(-y)]
export extern "az cosmosdb list" [...az-rg-flags]
export extern "az cosmosdb show" [--name(-n): string, ...az-rg-flags]
export extern "az cosmosdb keys" []
export extern "az cosmosdb keys list" [--name(-n): string, ...az-rg-flags, --type: string@[keys read-only-keys connection-strings]]
export extern "az cosmosdb sql" []
export extern "az cosmosdb sql database" []
export extern "az cosmosdb sql database create" [--account-name(-a): string, --name(-n): string, ...az-rg-flags, --throughput: int]
export extern "az cosmosdb sql database list" [--account-name(-a): string, ...az-rg-flags]
export extern "az cosmosdb sql container" []
export extern "az cosmosdb sql container create" [--account-name(-a): string, --database-name(-d): string, --name(-n): string, --partition-key-path(-p): string, ...az-rg-flags]
export extern "az cosmosdb sql container list" [--account-name(-a): string, --database-name(-d): string, ...az-rg-flags]

@example "Update a Redis cache" "az redis update -n <name> -g <resource_group> --sku <Basic_Premium_Standard> --vm-size <c0_c1_c2_c3_c4_c5_c6_p1_p2_p3_p4_p5>"
@example "Export data stored in a Redis cache" "az redis export --container <container> --file-format <file_format> -n <name> --prefix <prefix> -g <resource_group>"
export extern "az redis" []
@example "Create a new Redis cache instance" "az redis create --location <location> -n <name> -g <resource_group> --sku <Basic_Premium_Standard> --vm-size <c0_c1_c2_c3_c4_c5_c6_p1_p2_p3_p4_p5>"
export extern "az redis create" [--name(-n): string, ...az-rg-loc-flags, --sku: string@[Basic Standard Premium], --vm-size: string@[c0 c1 c2 c3 c4 c5 c6 p1 p2 p3 p4 p5], --redis-version: string@[6]]
@example "Delete a Redis cache" "az redis delete -n <name> -g <resource_group> -y"
export extern "az redis delete" [--name(-n): string, ...az-rg-flags, --yes(-y)]
export extern "az redis list" [...az-rg-flags]
export extern "az redis show" [--name(-n): string, ...az-rg-flags]
export extern "az redis list-keys" [--name(-n): string, ...az-rg-flags]
export extern "az redis regenerate-keys" [--name(-n): string, ...az-rg-flags, --key-type: string@[Primary Secondary]]

# Manage Azure RBAC roles, Microsoft Entra ID (AD), and Managed Identities
export extern "az role" []
export extern "az role assignment" []
export extern "az role assignment create" [--assignee: string, --assignee-object-id: string, --assignee-principal-type: string@[User Group ServicePrincipal ForeignGroup], --role: string, --scope: string, ...az-rg-flags, --description: string, --condition: string]
export extern "az role assignment delete" [--assignee: string, --role: string, --scope: string, ...az-rg-flags, --ids: ...string]
export extern "az role assignment list" [--assignee: string, --role: string, --scope: string, ...az-rg-flags, --all, --include-inherited]
export extern "az role definition" []
export extern "az role definition list" [--name(-n): string, --custom-role-only: string@[true false], --scope: string]
export extern "az role definition create" [--role-definition: string]
export extern "az role definition update" [--role-definition: string]
export extern "az role definition delete" [--name(-n): string, --scope: string]

export extern "az ad" []
export extern "az ad app" []
export extern "az ad app create" [--display-name: string, --sign-in-audience: string@[AzureADMyOrg AzureADMultipleOrgs AzureADandPersonalMicrosoftAccount], --web-redirect-uris: ...string, --identifier-uris: ...string]
export extern "az ad app list" [--display-name: string, --app-id: string, --filter: string, --all, --show-mine]
export extern "az ad app show" [--id: string]
export extern "az ad app delete" [--id: string]
export extern "az ad app update" [--id: string, --display-name: string, --set: ...string]
export extern "az ad sp" []
export extern "az ad sp create" [--id: string]
export extern "az ad sp create-for-rbac" [--name(-n): string, --role: string, --scopes: ...string, --json-auth, --years: int, --cert: string, --create-cert, --keyvault: string]
export extern "az ad sp list" [--display-name: string, --spn: string, --filter: string, --all, --show-mine]
export extern "az ad sp show" [--id: string]
export extern "az ad sp delete" [--id: string]
export extern "az ad user" []
export extern "az ad user list" [--display-name: string, --upn: string, --filter: string]
export extern "az ad user show" [--id: string]
export extern "az ad user create" [--display-name: string, --password: string, --user-principal-name: string]
export extern "az ad user delete" [--id: string]
export extern "az ad group" []
export extern "az ad group list" [--display-name: string, --filter: string]
export extern "az ad group show" [--group(-g): string]
export extern "az ad group create" [--display-name: string, --mail-nickname: string]
export extern "az ad group delete" [--group(-g): string]

export extern "az identity" []
export extern "az identity create" [--name(-n): string, ...az-rg-loc-flags, --tags: ...az-tag]
export extern "az identity delete" [--name(-n): string, ...az-rg-flags]
export extern "az identity list" [...az-rg-flags]
export extern "az identity show" [--name(-n): string, ...az-rg-flags]
export extern "az identity list-resources" [--name(-n): string, ...az-rg-flags]
export extern "az identity federated-credential" []
export extern "az identity federated-credential create" [--name(-n): string, --identity-name: string, ...az-rg-flags, --issuer: string, --subject: string, --audiences: ...string]
export extern "az identity federated-credential list" [--identity-name: string, ...az-rg-flags]
export extern "az identity federated-credential show" [--name(-n): string, --identity-name: string, ...az-rg-flags]
export extern "az identity federated-credential delete" [--name(-n): string, --identity-name: string, ...az-rg-flags, --yes(-y)]

# Manage Azure Monitor logs, metrics, autoscale, and diagnostic settings
export extern "az monitor" []
export extern "az monitor activity-log" []
export extern "az monitor activity-log list" [...az-rg-flags, --offset: string, --start-time: string, --end-time: string, --status: string, --caller: string, --max-events: int]
export extern "az monitor autoscale" []
export extern "az monitor autoscale create" [--name(-n): string, ...az-rg-flags, --resource: string, --min-count: int, --max-count: int, --count: int]
export extern "az monitor autoscale list" [...az-rg-flags]
export extern "az monitor autoscale show" [--name(-n): string, ...az-rg-flags]
export extern "az monitor autoscale delete" [--name(-n): string, ...az-rg-flags]
export extern "az monitor diagnostic-settings" []
export extern "az monitor diagnostic-settings create" [--name(-n): string, --resource: string, --workspace: string, --storage-account: string, --logs: string, --metrics: string]
export extern "az monitor diagnostic-settings list" [--resource: string]
export extern "az monitor diagnostic-settings show" [--name(-n): string, --resource: string]
export extern "az monitor diagnostic-settings delete" [--name(-n): string, --resource: string]
export extern "az monitor log-analytics" []
export extern "az monitor log-analytics query" [--workspace(-w): string, --analytics-query: string, --timespan(-t): string]
export extern "az monitor log-analytics workspace" []
export extern "az monitor log-analytics workspace create" [--workspace-name(-n): string, ...az-rg-loc-flags, --sku: string@[PerGB2018 CapacityReservation], --retention-time: int]
export extern "az monitor log-analytics workspace list" [...az-rg-flags]
export extern "az monitor log-analytics workspace show" [--workspace-name(-n): string, ...az-rg-flags]
export extern "az monitor log-analytics workspace delete" [--workspace-name(-n): string, ...az-rg-flags, --yes(-y)]
export extern "az monitor metrics" []
export extern "az monitor metrics list" [--resource: string, --metrics: ...string, --aggregation: ...string@[Average Count Maximum Minimum Total], --interval: string, --start-time: string, --end-time: string]
export extern "az monitor metrics list-definitions" [--resource: string]
export extern "az monitor metrics list-namespaces" [--resource: string]

# Manage Azure DevOps organizations, pipelines, repos, artifacts, and boards
type az-devops-flags = (
  --organization(--org): string # Azure DevOps organization URL
  --project(-p): string # Azure DevOps team project name or ID
)
@example "List members of a specific team working on a particular project" "az devops team list-member -p <project_name> --team <team_name>"
export extern "az devops" []
@example "Set the Personal Access Token (PAT) to log in to a particular organization" "az devops login --org <organization_url>"
export extern "az devops login" [--organization(--org): string]
export extern "az devops logout" [--organization(--org): string]
@example "Check the Azure DevOps CLI current configuration" "az devops configure -l"
@example "Configure the Azure DevOps CLI behavior by setting a default project and a default organization" "az devops configure -d project=<project_name> organization=<organization_url>"
export extern "az devops configure" [--defaults(-d): ...az-tag, --list(-l)]
export extern "az devops project" []
export extern "az devops project list" [--organization(--org): string]
@example "Open a project in the browser" "az devops project show -p <project_name> --open"
export extern "az devops project show" [--project(-p): string, --organization(--org): string]
export extern "az devops project create" [--name: string, --organization(--org): string, --visibility: string@[private public]]

@example "Update a specific pipeline" "az pipelines update --org <organization_url> -p <project_name> --name <pipeline_name> --new-name <pipeline_new_name> --new-folder-path <user1_production_pipelines>"
@example "List all agents in a pool" "az pipelines agent list --org <organization_url> --pool-id <agent_pool>"
export extern "az pipelines" []
@example "List pipelines" "az pipelines list --org <organization_url> -p <project_name>"
export extern "az pipelines list" [...az-devops-flags, --name: string]
@example "Get the details of a specific pipeline" "az pipelines show --org <organization_url> -p <project_name> --name <pipeline_name>"
export extern "az pipelines show" [...az-devops-flags, --id: int, --name: string]
@example "Enqueue a specific pipeline to run" "az pipelines run --org <organization_url> -p <project_name> --name <pipeline_name>"
export extern "az pipelines run" [...az-devops-flags, --id: int, --name: string, --branch: string, --parameters: ...az-tag, --variables: ...az-tag, --open]
@example "Create a new Azure Pipeline (YAML based)" "az pipelines create --org <organization_url> -p <project_name> --name <pipeline_name> --description <description> --repository <repository_name> --branch <branch_name>"
export extern "az pipelines create" [...az-devops-flags, --name: string, --repository: string, --branch: string, --yml-path: string]
@example "Delete a specific pipeline" "az pipelines delete --org <organization_url> -p <project_name> --id <pipeline_id>"
export extern "az pipelines delete" [...az-devops-flags, --id: int, --yes(-y)]
export extern "az pipelines runs" []
export extern "az pipelines runs list" [...az-devops-flags, --pipeline-ids: ...int, --branch: string, --status: string@[cancelling completed inProgress none notStarted postponed]]
export extern "az pipelines runs show" [...az-devops-flags, --id: int]

@example "Add policy on a specific branch of a specific repository to restrict basic merge" "az repos policy merge-strategy create --repository-id <repository_id_in_repos_list> --branch <branch_name> --blocking --enabled --allow-no-fast-forward false --allow-rebase true --allow-rebase-merge true --allow-squash true"
@example "Add build validation on a specific repository, using an existing build pipeline, to be triggered automatically on source update" "az repos policy build create --repository-id <repository_id> --build-definition-id <build_pipeline_id> --branch main --blocking --enabled --queue-on-source-update-only true --display-name <name> --valid-duration <minutes>"
export extern "az repos" []
@example "List all repos in a specific project" "az repos list -p <project_name>"
export extern "az repos list" [...az-devops-flags]
export extern "az repos show" [...az-devops-flags, --repository(-r): string]
export extern "az repos create" [...az-devops-flags, --name: string]
export extern "az repos delete" [...az-devops-flags, --id: string, --yes(-y)]
export extern "az repos pr" []
export extern "az repos pr create" [...az-devops-flags, --repository(-r): string, --source-branch(-s): string, --target-branch(-t): string, --title: string, --description: ...string, --draft: string@[true false], --reviewers: ...string, --auto-complete: string@[true false]]
@example "List all active Pull Requests on a specific repository within a specific project" "az repos pr list -p <project_name> -r <repository_name> --status active"
export extern "az repos pr list" [...az-devops-flags, --repository(-r): string, --status: string@[active abandoned all completed], --creator: string, --reviewer: string]
export extern "az repos pr show" [--id: int, --organization(--org): string, --open]
export extern "az repos pr checkout" [--id: int, --remote-name: string]
export extern "az repos pr set-vote" [--id: int, --vote: string@[approve approve-with-suggestions no-vote reject wait-for-author], --organization(--org): string]

export extern "az artifacts" []
export extern "az artifacts universal" []
export extern "az artifacts universal publish" [...az-devops-flags, --feed: string, --name: string, --version: string, --path: path, --scope: string@[project organization], --description: string]
export extern "az artifacts universal download" [...az-devops-flags, --feed: string, --name: string, --version: string, --path: directory, --scope: string@[project organization]]

export extern "az boards" []
export extern "az boards query" [...az-devops-flags, --wiql: string, --id: string]
export extern "az boards work-item" []
export extern "az boards work-item show" [--id: int, --organization(--org): string, --open]
export extern "az boards work-item create" [...az-devops-flags, --title: string, --type: string, --assigned-to: string, --description: string, --fields(-f): ...az-tag]
export extern "az boards work-item update" [--id: int, --organization(--org): string, --state: string, --assigned-to: string, --title: string, --fields(-f): ...az-tag]
export extern "az boards work-item delete" [--id: int, ...az-devops-flags, --yes(-y)]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
# Some examples are from cheat.sheets (https://github.com/chubin/cheat.sheets), under the MIT license.
