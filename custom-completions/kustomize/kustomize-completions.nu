# Completions for Kustomize Kubernetes native configuration management CLI

const KUSTOMIZE_LOAD_RESTRICTORS = {
  options: {case_sensitive: false}
  completions: {
    LoadRestrictionsRootOnly: "Restrict file loading to files inside the kustomization root"
    LoadRestrictionsNone: "Allow kustomizations to reference files outside their root directory"
  }
}

const KUSTOMIZE_REORDER = {
  options: {case_sensitive: false}
  completions: {
    legacy: "Apply Kustomize legacy resource ordering (Namespaces/CRDs first)"
    none: "Preserve resource ordering as emitted by generators and resources"
  }
}

const KUSTOMIZE_BUILD_METADATA = {
  originAnnotations: "Add config.kubernetes.io/origin annotations tracking source files"
  transformerAnnotations: "Add alpha.config.kubernetes.io/transformations annotations"
  managedByLabel: "Add app.kubernetes.io/managed-by: kustomize label"
}

const KUSTOMIZE_GENERATOR_BEHAVIORS = {
  options: {case_sensitive: false}
  completions: {
    create: "Create a new ConfigMap or Secret resource (default)"
    replace: "Replace an existing ConfigMap or Secret resource"
    merge: "Merge keys into an existing ConfigMap or Secret resource"
  }
}

def kustomize-find-file []: nothing -> string {
  for candidate in ["kustomization.yaml" "kustomization.yml" "Kustomization"] {
    if ($candidate | path exists) {
      return $candidate
    }
  }
  ""
}

def kustomize-extract-pod-images [node: any, src_label: string]: nothing -> list<record<value: string, description: string>> {
  let dtype = ($node | describe)
  if ($dtype =~ '^(list|table)') {
    $node | each {|el| kustomize-extract-pod-images $el $src_label } | flatten
  } else if ($dtype =~ '^record') {
    mut found = []
    let containers = ($node | get -o containers | default [])
    if (($containers | describe) =~ '^(list|table)') {
      for c in $containers {
        if (($c | describe) =~ '^record') {
          let img = ($c | get -o image | default "" | into string)
          if ($img | is-not-empty) {
            let base_img = ($img | split row "@" | first | split row ":" | first)
            $found = ($found | append {value: $base_img, description: $"Container image ($img) in ($src_label)"})
          }
        }
      }
    }
    let init_containers = ($node | get -o initContainers | default [])
    if (($init_containers | describe) =~ '^(list|table)') {
      for c in $init_containers {
        if (($c | describe) =~ '^record') {
          let img = ($c | get -o image | default "" | into string)
          if ($img | is-not-empty) {
            let base_img = ($img | split row "@" | first | split row ":" | first)
            $found = ($found | append {value: $base_img, description: $"Init container image ($img) in ($src_label)"})
          }
        }
      }
    }
    for subk in [spec template jobTemplate] {
      let sub = ($node | get -o $subk)
      if ($sub != null) {
        $found = ($found | append (kustomize-extract-pod-images $sub $src_label))
      }
    }
    $found
  } else {
    []
  }
}

# Discover image names from kustomization.yaml/kustomization.yml and referenced resource manifests
@refresh --watch [kustomization.yaml kustomization.yml Kustomization]
def kustomize-images []: nothing -> table<value: string, description: string> {
  let kfile = (kustomize-find-file)
  if ($kfile | is-empty) {
    return []
  }
  let doc = (try { (open --raw $kfile | from yaml) } catch { {} })
  if (($doc | describe) !~ '^record') {
    return []
  }
  let img_entries = ($doc | get -o images | default [])
  let from_images = if (($img_entries | describe) =~ '^(list|table)') {
    $img_entries | each {|entry|
      if (($entry | describe) =~ '^record') {
        let nm = ($entry | get -o name | default "" | into string)
        let new_nm = ($entry | get -o newName | default $nm | into string)
        let new_tag = ($entry | get -o newTag | default "" | into string)
        let digest = ($entry | get -o digest | default "" | into string)
        if ($nm | is-not-empty) {
          let target = if ($digest | is-not-empty) {
            $"($new_nm)@($digest)"
          } else if ($new_tag | is-not-empty) {
            $"($new_nm):($new_tag)"
          } else {
            $new_nm
          }
          {value: $nm, description: $"Image override -> ($target) \(($kfile)\)"}
        } else {
          null
        }
      } else {
        null
      }
    } | compact
  } else {
    []
  }
  let res_files = ($doc | get -o resources | default [])
  let from_resources = if (($res_files | describe) =~ '^(list|table)') {
    $res_files | each {|rf|
      let rpath = ($rf | into string)
      if ($rpath | path exists) and ((try { $rpath | path type } catch { "" }) == "file") {
        try {
          let rdoc = (open $rpath)
          kustomize-extract-pod-images $rdoc ($rpath | path basename)
        } catch { [] }
      } else {
        []
      }
    } | flatten
  } else {
    []
  }
  $from_images | append $from_resources | uniq-by value
}

# Discover declared resource paths from kustomization.yaml/kustomization.yml
@refresh --watch [kustomization.yaml kustomization.yml Kustomization]
def kustomize-resources []: nothing -> table<value: string, description: string> {
  let kfile = (kustomize-find-file)
  if ($kfile | is-empty) {
    return []
  }
  try {
    let res = ((open --raw $kfile | from yaml) | get -o resources | default [])
    if (($res | describe) =~ '^(list|table)') {
      $res | each {|r| {value: ($r | into string), description: $"Resource in ($kfile)"} }
    } else {
      []
    }
  } catch { [] }
}

# Discover declared component paths from kustomization.yaml/kustomization.yml
@refresh --watch [kustomization.yaml kustomization.yml Kustomization]
def kustomize-components []: nothing -> table<value: string, description: string> {
  let kfile = (kustomize-find-file)
  if ($kfile | is-empty) {
    return []
  }
  try {
    let comps = ((open --raw $kfile | from yaml) | get -o components | default [])
    if (($comps | describe) =~ '^(list|table)') {
      $comps | each {|c| {value: ($c | into string), description: $"Component in ($kfile)"} }
    } else {
      []
    }
  } catch { [] }
}

# Discover declared patch paths from kustomization.yaml/kustomization.yml
@refresh --watch [kustomization.yaml kustomization.yml Kustomization]
def kustomize-patches []: nothing -> table<value: string, description: string> {
  let kfile = (kustomize-find-file)
  if ($kfile | is-empty) {
    return []
  }
  try {
    let doc = ((open --raw $kfile | from yaml))
    let p1 = ($doc | get -o patches | default [])
    let p2 = ($doc | get -o patchesStrategicMerge | default [])
    let rows1 = if (($p1 | describe) =~ '^(list|table)') {
      $p1 | each {|p|
        if (($p | describe) =~ '^string') {
          {value: $p, description: $"Patch in ($kfile)"}
        } else if (($p | describe) =~ '^record') {
          let ppath = ($p | get -o path | default "" | into string)
          if ($ppath | is-not-empty) { {value: $ppath, description: $"Patch in ($kfile)"} } else { null }
        } else {
          null
        }
      } | compact
    } else {
      []
    }
    let rows2 = if (($p2 | describe) =~ '^(list|table)') {
      $p2 | each {|p| {value: ($p | into string), description: $"Strategic merge patch in ($kfile)"} }
    } else {
      []
    }
    $rows1 | append $rows2 | uniq-by value
  } catch { [] }
}

type kustomize-image-spec = [old: string@kustomize-images.value | string "=" (new: string)? ((":" | "@") tag: text)?] | [image: string@kustomize-images.value | string (":" | "@") tag: text]
type kustomize-kv-list = list<[key: string "=" value: text]>
type kustomize-replica-spec = [deployment: string "=" count: int]

# Shared KRM function execution options
type kustomize-fn-exec-flags = (
  --as-current-user # Use the uid and gid of the command executor to run the function in the container
  --env(-e)*: [name: string@env | string "=" value: text] # Environment variable to export to the KRM function container
  --enable-exec # Enable support for exec functions (raw executables; do not use for untrusted configs)
  --enable-star # Enable support for Starlark functions
  --mount*: string # Storage mount options to pass to the function container ('type=bind,src=...,dst=...')
  --network # Enable network access for functions that declare it
  --network-name: string # The docker network to run the container in (default 'bridge')
)

# Manages declarative configuration of Kubernetes
@global
export extern kustomize [
  --help(-h) # Help for kustomize
  --stack-trace # Print a stack-trace on error
]

# Build a kustomization target from a directory or VCS URL
@example "Build a kustomization file and deploy it with `kubectl`" "kustomize build . | kubectl apply -f -"
export extern "kustomize build" [
  dir?: directory | string # Directory containing kustomization.yaml or git repository URL (defaults to '.')
  ...kustomize-fn-exec-flags
  --enable-alpha-plugins # Enable kustomize alpha plugins
  --enable-helm # Enable use of the Helm chart inflator generator
  --enable-managedby-label # Enable adding app.kubernetes.io/managed-by
  --helm-api-versions*: string # Kubernetes apiVersions passed by Helm for Capabilities.APIVersions
  --helm-command: string # Helm command (path to executable) (default 'helm')
  --helm-debug # Enable debug output from the Helm chart inflator generator
  --helm-kube-version: string # Kubernetes version passed by Helm for Capabilities.KubeVersion
  --load-restrictor: string@$KUSTOMIZE_LOAD_RESTRICTORS # Controls whether kustomizations may load files outside their root
  --output(-o): path # If specified, write build output to this path or directory
  --reorder: string@$KUSTOMIZE_REORDER # Reorder the resources just before output ('legacy' or 'none')
]

# Create a new kustomization in the current directory
@example "Create a kustomization file with resources and namespace" "kustomize create --resources <deployment_yaml_service_yaml> --namespace <staging>"
@example "Search for Kubernetes resources in the current directory to be added to the kustomization file" "kustomize create --autodetect"
export extern "kustomize create" [
  --annotations: kustomize-kv-list # Add one or more common annotations ('k1=v1,k2=v2')
  --autodetect # Search for Kubernetes resources in the current directory to be added to kustomization.yaml
  --labels: kustomize-kv-list # Add one or more common labels ('k1=v1,k2=v2')
  --nameprefix: string # Sets the value of the namePrefix field in the kustomization file
  --namespace: string # Set the value of the namespace field in the kustomization file
  --namesuffix: string # Sets the value of the nameSuffix field in the kustomization file
  --recursive # Enable recursive directory searching for resource auto-detection
  --resources: string # Comma-separated list of resource paths to add to kustomization.yaml
]

# Creates localized copy of target kustomization root at destination
export extern "kustomize localize" [
  target?: directory | string # Path or remote URL to kustomization root to localize (defaults to '.')
  new_dir?: directory # Destination directory where localized kustomization will be written
  --no-verify # Do not verify that localize output matches target build output
  --scope: directory # Path to directory inside which localize is constrained for local references
]

# Prints the kustomize version
export extern "kustomize version" [
  --json # Print version info as JSON
  --short # Print just the version number
]

# Commands for interacting with the Kubernetes OpenAPI specification data
export extern "kustomize openapi" []

# Fetches the OpenAPI specification from the current kubernetes cluster specified in kubeconfig
export extern "kustomize openapi fetch" [
]

# Prints info about the currently-used OpenAPI specification, including Kubernetes version
export extern "kustomize openapi info" [
]

# Commands for reading and writing configuration directories and KRM resources
export extern "kustomize cfg" []

# Print Resource Config from a local directory
export extern "kustomize cfg cat" [
  dir?: directory # Directory of KRM YAML resources
  --annotate # Annotate resources with their file origins
  --dest: path # Write output to specified file instead of stdout
  --exclude-non-local # If true, exclude non-local-config in output
  --format # Format resource config YAML before printing
  --function-config: path # Path to function config to wrap output in ResourceList
  --include-local # If true, include local-config in output
  --recurse-subpackages(-R) # Print resources recursively in all nested subpackages
  --strip-comments # Strip YAML comments from output
  --style: string # YAML formatting style options
  --wrap-kind: string # If set, wrap output in this list kind (e.g. ResourceList)
  --wrap-version: string # If set, wrap output in this apiVersion
]

# Count Resources Config from a local directory
export extern "kustomize cfg count" [
  dir?: directory # Directory of KRM YAML resources
  --kind # Count resources grouped by resource Kind (default true)
  --recurse-subpackages(-R) # Count resources recursively in all nested subpackages
]

# Create a custom OpenAPI setter for a KRM package (deprecated kpt-style cfg)
export extern "kustomize cfg create-setter" [
  dir: directory # Package directory
  name: string # Setter name
  value?: string # Setter current value to match
  --description: string # Description of the setter
  --field: string # Specific field path to parameterize
  --recurse-subpackages(-R) # Create setter recursively across subpackages
  --required # Mark setter as required before apply
  --schema-path: path # Path to OpenAPI schema file
  --set-by: string # Author or tool that set the default value
  --type: string@[string integer boolean number array object] # OpenAPI scalar or collection type
]

# Create a custom OpenAPI substitution composed of setters
export extern "kustomize cfg create-subst" [
  dir: directory # Package directory
  name: string # Substitution name
  --field: string # Specific field path to target
  --pattern: string # Substitution pattern containing '${setter}' placeholders
  --recurse-subpackages(-R) # Apply substitution recursively across subpackages
  --value*: string # Target field value to parameterize
]

# Format configuration files consistently
export extern "kustomize cfg fmt" [
  ...paths: path # Files or directories of YAML manifests to format
  --keep-annotations # Keep internal file/index tracking annotations
  --override # Overwrite existing files in place instead of writing to stdout
  --pattern: string # Filename pattern when formatting directories
  --recurse-subpackages(-R) # Format configuration files recursively in all nested subpackages
  --set-filenames # Update filename annotations to match current paths
  --use-schema # Use OpenAPI schema field ordering while formatting
]

# Search for matching Resources in a directory or from stdin
export extern "kustomize cfg grep" [
  query: string # Field expression query (e.g. 'spec.replicas=3' or 'kind=Deployment')
  dir?: directory # Directory containing YAML resources (reads stdin if omitted)
  --annotate # Include origin file annotations in matched resources (default true)
  --invert-match(-v) # Selected Resources are those not matching any of the specified patterns
  --keep-annotations # Retain internal config.kubernetes.io/index annotations
  --recurse-subpackages(-R) # Search resources recursively in all nested subpackages
]

# Initialize a directory with a Krmfile
export extern "kustomize cfg init" [
  dir?: directory # Directory to initialize
]

# Merge Resource configuration files from stdin
export extern "kustomize cfg merge" [
  --invert-order # Merge resources in reverse input order
]

# Merge local changes from an original to an updated KRM resource directory
export extern "kustomize cfg merge3" [
  --ancestor: directory # Path to original upstream package directory
  --from: directory # Path to updated upstream package directory
  --path-merge-key # Use file path as part of resource merge identity
  --to: directory # Path to local modified package directory
]

# Set values on Resources using OpenAPI setters
export extern "kustomize cfg set" [
  dir: directory # Package directory
  name?: string # Setter name
  ...values: string # Value(s) to assign to the setter
  --description: string # Record description for this change
  --recurse-subpackages(-R) # Apply setter values recursively in all nested subpackages
  --set-by: string # Record who updated the setter value
]

# Display Resource structure from a directory or stdin as a tree
export extern "kustomize cfg tree" [
  dir?: directory # Directory of KRM YAML resources (or '-' for stdin)
  --all # Print all well-known resource fields
  --args # Print container args field
  --command # Print container command field
  --env # Print container env field
  --exclude-non-local # Exclude non-local resources
  --field*: string # Print arbitrary dot-separated field path(s)
  --graph-structure: string@[owners directory] # Tree hierarchy grouping strategy
  --image # Print container image field
  --include-local # Include local-config resources
  --name # Print resource metadata.name
  --ports # Print container/service ports
  --replicas # Print workload replica counts
  --resources # Print container CPU/memory resource requests and limits
]

# Commands for running KRM functions against configuration
export extern "kustomize fn" []

# Export function pipelines as workflow definitions for CI/CD systems
export extern "kustomize fn export" [
  dir: directory # Directory containing KRM resources and function declarations
  --output: path # File path to write generated workflow file
  --workflow-orchestrator: string@[github-actions gitlab-ci cloud-build tekton jenkins] # Target CI/CD orchestrator
]

# Run KRM configuration functions over local resources
export extern "kustomize fn run" [
  dir?: directory # Directory containing resources and functions to run
  ...kustomize-fn-exec-flags
  --dry-run # Print transformed resources to stdout instead of writing back to disk
  --fn-path*: path # Read functions from these directories instead of the configuration directory
  --global-scope # Set global scope for functions rather than directory-scoped execution
  --image: string # Run this single container image as a KRM function instead of discovering functions
  --include-subpackages # Also run functions across nested subpackages (default true)
  --log-steps # Log step execution progress to stderr
  --results-dir: directory # Write structured function validation results to this directory
  --
  ...fn_params: [key: string "=" value: text] # Key=value arguments converted into a ConfigMap functionConfig
]

# Specify a directory as a KRM ResourceList sink
export extern "kustomize fn sink" [
  dir?: directory # Output directory to write ResourceList items into
]

# Specify a directory as a KRM ResourceList source
export extern "kustomize fn source" [
  ...dirs: directory # Input directories to read and emit as a ResourceList
  --function-config: path # Path to functionConfig YAML file to attach to the ResourceList
  --wrap-kind: string # Wrapper resource kind (default ResourceList)
  --wrap-version: string # Wrapper resource apiVersion
]

# Wrap an executable or container into an executable KRM function adapter
export extern "kustomize fn wrap" [
]

# Edits a kustomization file in the current directory
export extern "kustomize edit" []

# Adds an item to the kustomization file
export extern "kustomize edit add" []

# Add one or more commonAnnotations to kustomization.yaml
export extern "kustomize edit add annotation" [
  ...annotations: kustomize-kv-list # Annotations in 'key:value' or 'key=value' format
  --force(-f) # Overwrite commonAnnotations if they already exist
]

# Adds one or more bases to the kustomization.yaml in current directory
export extern "kustomize edit add base" [
  ...bases: directory | string # Comma-separated or space-separated directory paths to kustomize bases
]

# Add the name of a file or directory containing a component to the kustomization file
export extern "kustomize edit add component" [
  ...components: directory | string # Component directory paths or remote URLs
]

# Adds a configmap to the kustomization.yaml file
export extern "kustomize edit add configmap" [
  name: string # Name of the ConfigMap to generate
  --behavior: string@$KUSTOMIZE_GENERATOR_BEHAVIORS # Generator behavior ('create', 'replace', or 'merge')
  --disableNameSuffixHash # Disable the content hash suffix appended to the ConfigMap name
  --from-env-file: path # Specify the path to a file to read lines of key=val pairs to create a configmap
  --from-file*: path | [key: string "=" source: path] # Key files can be specified using their file path or key=file
  --from-literal*: [key: string "=" value: text] # Specify a key and literal value to insert in configmap ('mykey=somevalue')
  --namespace: string # Namespace of the generated ConfigMap
]

# Add the name of a file containing a generator configuration to the kustomization file
export extern "kustomize edit add generator" [
  ...paths: path # Generator YAML file path(s)
]

# Add one or more commonLabels or labels to kustomization.yaml
export extern "kustomize edit add label" [
  ...labels: kustomize-kv-list # Labels in 'key:value' or 'key=value' format
  --force(-f) # Overwrite existing label keys if already defined
  --include-templates # Include labels in templates (e.g. Pod template metadata)
  --without-selector # Add labels without injecting them into workload label selectors
]

# Add an item to patches field in kustomization.yaml
export extern "kustomize edit add patch" [
  --annotation-selector: string # annotationSelector in patch target
  --group: string # API group in patch target
  --kind: string # Resource kind in patch target
  --label-selector: string # labelSelector in patch target
  --name: string # Resource metadata.name in patch target
  --namespace: string # Resource metadata.namespace in patch target
  --patch: string # Literal inline string of a JSON or Strategic Merge patch
  --path: path # Path to the patch YAML or JSON file
  --version: string # API version in patch target
]

# Add the name of a file containing a resource to the kustomization file
export extern "kustomize edit add resource" [
  ...resources: path | string # Resource YAML file paths, glob patterns, or remote URLs
  --no-verify # Do not verify that the target resource files exist on disk
]

# Adds a secret to the kustomization file
export extern "kustomize edit add secret" [
  name: string # Name of the Secret to generate
  --behavior: string@$KUSTOMIZE_GENERATOR_BEHAVIORS # Generator behavior ('create', 'replace', or 'merge')
  --disableNameSuffixHash # Disable the content hash suffix appended to the Secret name
  --from-env-file: path # Specify the path to a file to read lines of key=val pairs to create a secret
  --from-file*: path | [key: string "=" source: path] # Key files can be specified using their file path or key=file
  --from-literal*: [key: string "=" value: text] # Specify a key and literal value to insert in secret
  --namespace: string # Namespace of the generated Secret
  --type: string # Secret type (default 'Opaque', e.g. 'kubernetes.io/tls')
]

# Add the name of a file containing a transformer configuration to the kustomization file
export extern "kustomize edit add transformer" [
  ...paths: path # Transformer YAML file path(s)
]

# Removes items from the kustomization file
export extern "kustomize edit remove" []

# Removes one or more commonAnnotations from kustomization.yaml
export extern "kustomize edit remove annotation" [
  ...keys: string # Annotation keys (comma-separated or space-separated) to remove
  --ignore-non-existence(-i) # Ignore error if the given annotation key does not exist
]

# Removes one or more bases from the kustomization.yaml
export extern "kustomize edit remove base" [
  ...bases: string@kustomize-resources.value | directory | string # Base paths to remove
]

# Removes one or more buildMetadata options from the kustomization.yaml
export extern "kustomize edit remove buildmetadata" [
  ...options: list<string@$KUSTOMIZE_BUILD_METADATA> # BuildMetadata options to remove
]

# Removes one or more components from the kustomization.yaml
export extern "kustomize edit remove component" [
  ...components: string@kustomize-components.value | directory | string # Component paths to remove
]

# Removes the specified configmap(s) from kustomization.yaml
export extern "kustomize edit remove configmap" [
  ...names: string # ConfigMap generator name(s) to remove
  --namespace: string # Namespace of the ConfigMap generator to remove
]

# Removes one or more commonLabels from kustomization.yaml
export extern "kustomize edit remove label" [
  ...keys: string # Label keys to remove
  --ignore-non-existence(-i) # Ignore error if the given label key does not exist
]

# Removes a patch from kustomization.yaml
export extern "kustomize edit remove patch" [
  --annotation-selector: string # annotationSelector in patch target
  --group: string # API group in patch target
  --kind: string # Resource kind in patch target
  --label-selector: string # labelSelector in patch target
  --name: string # Resource name in patch target
  --namespace: string # Resource namespace in patch target
  --patch: string # Literal string of patch content to match for removal
  --path: string@kustomize-patches.value | path # Path to the patch file to remove
  --version: string # API version in patch target
]

# Removes one or more resource file paths from kustomization.yaml
export extern "kustomize edit remove resource" [
  ...resources: string@kustomize-resources.value | path | string # Resource paths or globs to remove
]

# Removes the specified secret(s) from kustomization.yaml
export extern "kustomize edit remove secret" [
  ...names: string # Secret generator name(s) to remove
  --namespace: string # Namespace of the Secret generator to remove
]

# Removes one or more transformers from kustomization.yaml
export extern "kustomize edit remove transformer" [
  ...paths: path # Transformer file path(s) to remove
]

# Sets the value of different fields in kustomization file
export extern "kustomize edit set" []

# Edits the value of an existing key in commonAnnotations in kustomization.yaml
export extern "kustomize edit set annotation" [
  ...annotations: kustomize-kv-list # Annotations to update ('key:value' or 'key=value')
]

# Sets one or more buildMetadata options in the kustomization.yaml
export extern "kustomize edit set buildmetadata" [
  ...options: list<string@$KUSTOMIZE_BUILD_METADATA> # BuildMetadata options ('originAnnotations', 'transformerAnnotations', 'managedByLabel')
]

# Edits the value for an existing key or adds a new key to a configMapGenerator in kustomization.yaml
export extern "kustomize edit set configmap" [
  name: string # ConfigMap generator name to modify
  --from-literal*: [key: string "=" value: text] # Key and new literal value ('key=newvalue')
  --namespace: string # Namespace of the ConfigMap generator
  --new-namespace: string # New namespace to assign to the ConfigMap generator
]

# Sets images and their new names, new tags or digests in the kustomization file
@example "Set an image in the kustomization file" "kustomize edit set image <busybox_alpine_3_6>"
export extern "kustomize edit set image" [
  ...images: kustomize-image-spec # Image override ('old=new:tag', 'old=new@digest', or 'image:newtag')
]

# Edits the value of an existing key in commonLabels in kustomization.yaml
export extern "kustomize edit set label" [
  ...labels: kustomize-kv-list # Labels to update ('key:value' or 'key=value')
]

# Sets the value of the namePrefix field in the kustomization file
export extern "kustomize edit set nameprefix" [
  prefix: string # Name prefix string (use '--' before prefixes starting with '-')
]

# Sets the value of the namespace field in the kustomization file
export extern "kustomize edit set namespace" [
  namespace: string # Target Kubernetes namespace
]

# Sets the value of the nameSuffix field in the kustomization file
export extern "kustomize edit set namesuffix" [
  suffix: string # Name suffix string (use '--' before suffixes starting with '-')
]

# Sets replicas count for resources in the kustomization file
export extern "kustomize edit set replicas" [
  ...replicas: kustomize-replica-spec # Workload replica specification ('deployment-name=count')
]

# Edits the value for an existing key or adds a new key to a secretGenerator in kustomization.yaml
export extern "kustomize edit set secret" [
  name: string # Secret generator name to modify
  --from-literal*: [key: string "=" value: text] # Key and new literal value ('key=newvalue')
  --namespace: string # Namespace of the Secret generator
  --new-namespace: string # New namespace to assign to the Secret generator
]

# Fix the missing fields or migrate deprecated fields in kustomization file
export extern "kustomize edit fix" [
  --vars # Convert legacy kustomize 'vars' to 'replacements'
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
