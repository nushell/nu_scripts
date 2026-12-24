# Completions for Ansible Galaxy role and collection management CLI

const ANSIBLE_GALAXY_LIST_FORMATS = {
  options: {case_sensitive: false}
  completions: {
    human: "Human-readable table"
    yaml: "YAML mapping"
    json: "JSON object"
  }
}

const ANSIBLE_GALAXY_ROLE_TYPES = {
  options: {case_sensitive: false}
  completions: {
    default: "Standard Ansible role directory skeleton"
    container: "Container-enabled Ansible role skeleton"
    apb: "Ansible Playbook Bundle skeleton"
    network: "Network automation role skeleton"
  }
}

# Discover Ansible roles from requirements.yml/requirements.yaml and local roles/ directory
@refresh --watch [requirements.yml requirements.yaml galaxy.yml galaxy.yaml]
def galaxy-roles []: nothing -> table<value: string, description: string> {
  let req_files = ([requirements.yml requirements.yaml] | where {|f| $f | path exists })
  let from_reqs = (
    $req_files | each {|f|
      try {
        let doc = (open $f)
        let role_entries = if (($doc | describe) =~ '^(list|table)') {
          $doc
        } else if (($doc | describe) =~ '^record') {
          $doc | get -o roles | default []
        } else {
          []
        }
        if (($role_entries | describe) =~ '^(list|table)') {
          $role_entries | each {|entry|
            if (($entry | describe) =~ '^string') {
              {value: $entry, description: $"Role in ($f)"}
            } else if (($entry | describe) =~ '^record') {
              let rname = ($entry | get -o name | default ($entry | get -o role | default ($entry | get -o src | default "")) | into string)
              let ver = ($entry | get -o version | default "" | into string)
              if ($rname | is-not-empty) {
                let desc = if ($ver | is-not-empty) { $"Role ($ver) in ($f)" } else { $"Role in ($f)" }
                {value: $rname, description: $desc}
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
      } catch { [] }
    } | flatten
  )
  let from_dir = if ("roles" | path exists) {
    try {
      %ls roles
      | where type == dir
      | each {|d|
        let rname = ($d.name | path basename)
        {value: $rname, description: "Local role in ./roles/"}
      }
    } catch { [] }
  } else {
    []
  }
  $from_reqs | append $from_dir | uniq-by value
}

# Discover Ansible collections from requirements.yml/requirements.yaml and galaxy.yml/galaxy.yaml
@refresh --watch [requirements.yml requirements.yaml galaxy.yml galaxy.yaml]
def galaxy-collections []: nothing -> table<value: string, description: string> {
  let req_files = ([requirements.yml requirements.yaml] | where {|f| $f | path exists })
  let from_reqs = (
    $req_files | each {|f|
      try {
        let doc = (open $f)
        let col_entries = if (($doc | describe) =~ '^record') {
          $doc | get -o collections | default []
        } else {
          []
        }
        if (($col_entries | describe) =~ '^(list|table)') {
          $col_entries | each {|entry|
            if (($entry | describe) =~ '^string') {
              {value: $entry, description: $"Collection in ($f)"}
            } else if (($entry | describe) =~ '^record') {
              let cname = ($entry | get -o name | default "" | into string)
              let ver = ($entry | get -o version | default "" | into string)
              if ($cname | is-not-empty) {
                let desc = if ($ver | is-not-empty) { $"Collection ($ver) in ($f)" } else { $"Collection in ($f)" }
                {value: $cname, description: $desc}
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
      } catch { [] }
    } | flatten
  )
  let gal_files = ([galaxy.yml galaxy.yaml] | where {|f| $f | path exists })
  let from_galaxy = (
    $gal_files | each {|f|
      try {
        let doc = (open $f)
        let ns = ($doc | get -o namespace | default "" | into string)
        let nm = ($doc | get -o name | default "" | into string)
        let ver = ($doc | get -o version | default "" | into string)
        let self_row = if ($ns | is-not-empty) and ($nm | is-not-empty) {
          let desc = if ($ver | is-not-empty) { $"Workspace collection v($ver) \(($f)\)" } else { $"Workspace collection \(($f)\)" }
          [{value: $"($ns).($nm)", description: $desc}]
        } else {
          []
        }
        let deps = ($doc | get -o dependencies | default {})
        let dep_rows = if (($deps | describe) =~ '^record') {
          $deps | transpose k v | each {|row|
            {value: $row.k, description: $"Dependency ($row.v) in ($f)"}
          }
        } else {
          []
        }
        $self_row | append $dep_rows
      } catch { [] }
    } | flatten
  )
  $from_galaxy | append $from_reqs | uniq-by value
}

# Galaxy server connection options
type galaxy-server-flags = (
  --api-key(--token): string # The Ansible Galaxy API key or token
  --clear-response-cache # Clear the existing server response cache
  --ignore-certs(-c) # Ignore TLS certificate validation errors
  --no-cache # Do not use the server response cache
  --server(-s): string # The Galaxy API server URL destination
  --timeout: int # The time to wait for operations against the Galaxy server
)

# What `ansible-galaxy role init` and `ansible-galaxy init` take
type galaxy-role-init = (
  role_name: string # Name of the new role to scaffold
  ...galaxy-server-flags
  --force(-f) # Force overwriting an existing role or directory
  --init-path: directory # Path in which the skeleton role will be created
  --offline # Don't query the remote Galaxy API when creating roles
  --role-skeleton: directory # Path to a role skeleton that the new role should be based upon
  --type: string@$ANSIBLE_GALAXY_ROLE_TYPES # Initialize using an alternate role type
)

# What `ansible-galaxy role list` and `ansible-galaxy list` take
type galaxy-role-list = (
  role?: string@galaxy-roles.value | string # Optional specific role name to inspect
  ...galaxy-server-flags
  --roles-path(-p): directory # The path to the directory containing your roles
)

# What `ansible-galaxy role remove` and `ansible-galaxy remove` take
type galaxy-role-remove = (
  ...roles: string@galaxy-roles.value | string # Role name(s) to remove locally
  ...galaxy-server-flags
  --roles-path(-p): directory # The path to the directory containing your roles
)

# What `ansible-galaxy role delete` and `ansible-galaxy delete` take
type galaxy-role-delete = (
  github_user: string # GitHub username or organization
  github_repo: string # GitHub repository name
  ...galaxy-server-flags
)

# What `ansible-galaxy role search` and `ansible-galaxy search` take
type galaxy-role-search = (
  ...searchterms: string # Keywords to search for in Galaxy
  ...galaxy-server-flags
  --author: string # GitHub username of the role author
  --galaxy-tags: string # Comma-separated list of galaxy tags to filter by
  --platforms: string # Comma-separated list of OS platforms to filter by
)

# What `ansible-galaxy role import` and `ansible-galaxy import` take
type galaxy-role-import = (
  github_user: string # GitHub username or organization
  github_repo: string # GitHub repository name
  ...galaxy-server-flags
  --branch: string # The name of a branch to import
  --no-wait # Don't wait for import results
  --role-name: string # The name the role should have, if different than the repo name
  --status # Check the status of the most recent import request for given github_user/github_repo
)

# What `ansible-galaxy role setup` and `ansible-galaxy setup` take
type galaxy-role-setup = (
  source?: string # Integration source name (e.g. travis)
  github_user?: string # GitHub username
  github_repo?: string # GitHub repository
  secret?: string # Integration webhook secret
  ...galaxy-server-flags
  --list # List all of your integrations
  --remove: string # Remove the integration matching the provided ID value
)

# What `ansible-galaxy role info` and `ansible-galaxy info` take
type galaxy-role-info = (
  ...roles: string@galaxy-roles.value | string # Role name(s) ('username.rolename[,version]')
  ...galaxy-server-flags
  --offline # Consult only local installation metadata without querying Galaxy API
  --roles-path(-p): directory # The path to the directory containing your roles
)

# Perform various Role and Collection operations in Ansible Galaxy
@global
@example "List installed roles or collections" "ansible-galaxy <role_collection> list"
@example "Display help about roles or collections" "ansible-galaxy <role_collection> -h"
export extern ansible-galaxy [
  --help(-h) # Show help message and exit
  --verbose(-v)* # Verbose mode (-vvv for more, -vvvv for connection debugging)
  --version # Show program's version number, config file location, and exit
]

# Manage Ansible Galaxy roles
@example "Install or remove role(s)" "ansible-galaxy role <install_remove> <role_name1> <role_name2>"
export extern "ansible-galaxy role" []

# Initialize new role with the base directory structure
@example "Create a new role" "ansible-galaxy role init <role_name>"
export extern "ansible-galaxy role init" [...galaxy-role-init]

# Install role(s) from file(s), URL(s) or Ansible Galaxy
export extern "ansible-galaxy role install" [
  ...roles: string@galaxy-roles.value | path | string # Role name(s), URL(s), or tarballs to install
  ...galaxy-server-flags
  --force(-f) # Force overwriting an existing role
  --force-with-deps # Force overwriting an existing role and its dependencies
  --ignore-errors(-i) # Ignore errors and continue with the next specified role
  --keep-scm-meta # Use tar instead of the scm archive option when packaging the role
  --no-deps(-n) # Don't download roles listed as dependencies
  --role-file(-r): path # A YAML/INI file containing a list of roles to be installed
  --roles-path(-p): directory # The path to the directory containing your roles
]

# Delete roles from roles_path
export extern "ansible-galaxy role remove" [...galaxy-role-remove]

# Removes the role from Galaxy (deprecated Cloud v1 removal)
export extern "ansible-galaxy role delete" [...galaxy-role-delete]

# Show the name and version of each role installed in the roles_path
export extern "ansible-galaxy role list" [...galaxy-role-list]

# Search the Galaxy database by tags, platforms, author and multiple keywords
@example "Search for a role with various levels of verbosely (`-v` should be specified at the end)" "ansible-galaxy role search <keyword> -v<vvvvv>"
export extern "ansible-galaxy role search" [...galaxy-role-search]

# Import a role into a Galaxy server from GitHub
export extern "ansible-galaxy role import" [...galaxy-role-import]

# Manage the integration between Galaxy and the given source
export extern "ansible-galaxy role setup" [...galaxy-role-setup]

# View more details about a specific role
@example "Get information about a role" "ansible-galaxy role info <role_name>"
@example "Get the information for the role # or a collection if you replace `role` with `collection`" "ansible-galaxy role info <user>.<role>"
export extern "ansible-galaxy role info" [...galaxy-role-info]

# Manage Ansible Galaxy collections
@example "Install or remove collection(s)" "ansible-galaxy collection <install_remove> <collection_name1> <collection_name2>"
export extern "ansible-galaxy collection" []

# Initialize new collection with the base structure of a collection
export extern "ansible-galaxy collection init" [
  collection_name: string@galaxy-collections.value | string # Collection FQCN ('namespace.collection_name')
  ...galaxy-server-flags
  --collection-skeleton: directory # Path to a collection skeleton directory to base the new collection upon
  --extra-vars(-e)*: [["@" file: path] | [key: string "=" value: text] | string] # Extra variables for skeleton templates
  --force(-f) # Force overwriting an existing collection directory
  --init-path: directory # Path in which the skeleton collection will be created
]

# Build an Ansible collection artifact that can be published to Galaxy or installed locally
export extern "ansible-galaxy collection build" [
  ...collections: directory # Path to the collection directory(s) to build (defaults to cwd)
  ...galaxy-server-flags
  --force(-f) # Force overwriting an existing collection tarball
  --output-path: directory # Directory in which the built collection artifact `.tar.gz` will be created
]

# Publish a collection artifact to Ansible Galaxy
export extern "ansible-galaxy collection publish" [
  collection_path: path # Path to the built collection `.tar.gz` tarball to publish
  ...galaxy-server-flags
  --import-timeout: int # Time to wait for the collection import process to finish
  --no-wait # Don't wait for import validation results
]

# Install collection(s) from file(s), URL(s) or Ansible Galaxy
export extern "ansible-galaxy collection install" [
  ...collections: string@galaxy-collections.value | path | string # Collection FQCN(s), tarball paths, or git URLs
  ...galaxy-server-flags
  --collections-path(-p): directory # Directory path to install the collection(s) into
  --force(-f) # Force overwriting an existing collection
  --force-with-deps # Force overwriting an existing collection and its dependencies
  --ignore-errors(-i) # Ignore errors during installation and continue with remaining collections
  --keyring: path # GPG keyring path used to verify collection signatures
  --no-deps(-n) # Don't download collections listed as dependencies
  --offline # Install collections from local cache/archives without querying remote servers
  --pre # Include pre-release versions when resolving version ranges
  --requirements-file(-r): path # A YAML file containing a list of collections to be installed
  --signature*: string # Additional detached GPG signature source to verify the collection
  --upgrade(-U) # Upgrade installed collection artifacts to the newest available version
]

# Show the name and version of each collection installed in the collections_path
export extern "ansible-galaxy collection list" [
  collection?: string@galaxy-collections.value | string # Optional collection FQCN to inspect
  ...galaxy-server-flags
  --collections-path(-p)*: directory # One or more directory paths containing installed collections
  --format: string@$ANSIBLE_GALAXY_LIST_FORMATS # Output format
]

# Download collections and their dependencies as a tarball for an offline install
export extern "ansible-galaxy collection download" [
  ...collections: string@galaxy-collections.value | string # Collection FQCN(s) to download
  ...galaxy-server-flags
  --download-path(-p): directory # Directory to download the collection tarballs and requirements.yml into
  --no-deps(-n) # Don't download collection dependencies
  --pre # Include pre-release versions when resolving version ranges
  --requirements-file(-r): path # A YAML file containing a list of collections to download
]

# Compare checksums with the collection(s) found on the server and the installed copy
export extern "ansible-galaxy collection verify" [
  ...collections: string@galaxy-collections.value | path | string # Installed collection FQCN(s) or archive paths to verify
  ...galaxy-server-flags
  --collections-path(-p): directory # Directory path containing installed collections
  --ignore-errors(-i) # Ignore errors during verification and continue with next collection
  --keyring: path # GPG keyring used to verify collection signatures
  --offline # Verify local MANIFEST.json/FILES.json integrity without querying remote server
  --requirements-file(-r): path # A YAML file containing collections to verify
  --signature*: string # Additional GPG signature to verify against
]

# Initialize a new role with the base structure (top-level role alias)
@example "Create a new role" "ansible-galaxy init <role>"
export extern "ansible-galaxy init" [...galaxy-role-init]

# View more details about a specific role (top-level role alias)
export extern "ansible-galaxy info" [...galaxy-role-info]

# Install roles and/or collections from requirements file, URL, or Galaxy
@example "Install a role" "ansible-galaxy install <user>.<role>"
export extern "ansible-galaxy install" [
  ...targets: string@galaxy-roles.value | string@galaxy-collections.value | path | string # Role or collection name(s), paths, or URLs
  ...galaxy-server-flags
  --force(-f) # Force overwriting an existing role or collection
  --force-with-deps # Force overwriting an existing role/collection and its dependencies
  --ignore-errors(-i) # Ignore errors and continue with remaining items
  --keep-scm-meta # Use tar instead of scm archive when packaging roles
  --keyring: path # GPG keyring path used to verify collection signatures
  --no-deps(-n) # Don't download dependencies
  --role-file(-r): path # A YAML requirements file containing roles and/or collections
  --roles-path(-p): directory # Path to the directory containing your roles
]

# List installed roles (top-level role alias)
export extern "ansible-galaxy list" [...galaxy-role-list]

# Delete roles from roles_path (top-level role alias)
@example "Remove a role" "ansible-galaxy remove <user>.<role>"
export extern "ansible-galaxy remove" [...galaxy-role-remove]

# Search the Galaxy database for roles (top-level role alias)
@example "Search for a given role" "ansible-galaxy search <role>"
export extern "ansible-galaxy search" [...galaxy-role-search]

# Import a role into a Galaxy server (top-level role alias)
export extern "ansible-galaxy import" [...galaxy-role-import]

# Manage integration between Galaxy and a source (top-level role alias)
export extern "ansible-galaxy setup" [...galaxy-role-setup]

# Remove a role from Galaxy (top-level role alias)
export extern "ansible-galaxy delete" [...galaxy-role-delete]

# Authenticate with Galaxy server using GitHub credentials (legacy top-level command)
export extern "ansible-galaxy login" [
  ...galaxy-server-flags
  --github-token: string # Authenticate directly with a GitHub personal access token
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
