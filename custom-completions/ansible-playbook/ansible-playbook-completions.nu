# Completions for Ansible playbook execution CLI

const ANSIBLE_PB_CONNECTIONS = {
  smart: "Automatically select ssh or paramiko based on OpenSSH capabilities"
  ssh: "Native OpenSSH client transport"
  paramiko: "Python Paramiko SSHv2 transport"
  local: "Execute tasks directly on the local control node"
  winrm: "Windows Remote Management HTTP/HTTPS transport"
  psrp: "PowerShell Remoting Protocol transport"
  docker: "Execute inside containers via Docker CLI"
  podman: "Execute inside containers via Podman CLI"
  kubectl: "Execute inside Kubernetes pods via kubectl exec"
  network_cli: "CLI over SSH transport for network appliances"
  httpapi: "REST/HTTP API transport for network appliances"
  netconf: "NETCONF XML over SSH transport"
}

const ANSIBLE_PB_BECOME_METHODS = {
  sudo: "Run privilege escalation via sudo"
  su: "Switch user via su"
  pbrun: "PowerBroker pbrun privilege escalation"
  pfexec: "Solaris/illumos pfexec profile execution"
  doas: "OpenBSD doas privilege escalation"
  dzdo: "Centrify DirectAuthorize dzdo"
  ksu: "Kerberos su privilege escalation"
  runas: "Windows runas privilege escalation"
  machinectl: "systemd machinectl privilege escalation"
  sesu: "CA Privileged Access Manager sesu"
}

def ansible-pb-cfg-inventories []: nothing -> list<string> {
  let cfg_path = if (($env | get -o ANSIBLE_CONFIG | default "") != "") and (($env.ANSIBLE_CONFIG | path exists)) {
    $env.ANSIBLE_CONFIG
  } else if ("ansible.cfg" | path exists) {
    "ansible.cfg"
  } else {
    ""
  }
  if ($cfg_path | is-empty) {
    []
  } else {
    try {
      open --raw $cfg_path
      | lines
      | each {|line| $line | str trim }
      | where {|line| ($line =~ '^inventory\s*=') or ($line =~ '^hostfile\s*=') }
      | each {|line|
        $line
        | str replace -r '^(inventory|hostfile)\s*=\s*' ''
        | str replace -r '\s*[#;].*$' ''
        | str trim -c '"'
        | str trim -c "'"
        | split row ","
        | each {|p| $p | str trim }
      }
      | flatten
      | where {|p| $p | is-not-empty }
    } catch { [] }
  }
}

def ansible-pb-line-inventories [inv_param: any, buf: string]: nothing -> list<string> {
  let from_param = if ($inv_param == null) {
    []
  } else if (($inv_param | describe) =~ '^(list|table)') {
    $inv_param | each {|x| $x | into string }
  } else {
    [$inv_param | into string]
  }
  let tokens = ($buf | str trim | split row -r '\s+' | where {|_w| $_w != "" })
  let n = ($tokens | length)
  mut from_buf = []
  mut idx = 0
  while $idx < $n {
    let tok = ($tokens | get $idx)
    if ($tok == "-i") or ($tok == "--inventory") or ($tok == "--inventory-file") {
      if ($idx + 1) < $n {
        $from_buf = ($from_buf | append ($tokens | get ($idx + 1)))
      }
      $idx = $idx + 2
    } else if ($tok | str starts-with "--inventory=") {
      $from_buf = ($from_buf | append ($tok | str replace "--inventory=" ""))
      $idx = $idx + 1
    } else if ($tok | str starts-with "-i") and (($tok | str length) > 2) and (not ($tok | str starts-with "--")) {
      $from_buf = ($from_buf | append ($tok | str substring 2..))
      $idx = $idx + 1
    } else {
      $idx = $idx + 1
    }
  }
  $from_buf | append $from_param | uniq
}

def ansible-pb-walk-yaml-group [node: any, src_label: string]: nothing -> list<record<value: string, description: string>> {
  if (($node | describe) !~ '^record') {
    return []
  }
  let host_rows = (
    try {
      let hosts_rec = ($node | get -o hosts | default {})
      if (($hosts_rec | describe) =~ '^record') {
        $hosts_rec | columns | each {|h| {value: $h, description: $"Host in ($src_label)"} }
      } else {
        []
      }
    } catch { [] }
  )
  let child_rows = (
    try {
      let children_rec = ($node | get -o children | default {})
      if (($children_rec | describe) =~ '^record') {
        $children_rec | transpose g sub | each {|row|
          [{value: $row.g, description: $"Group in ($src_label)"}]
          | append (ansible-pb-walk-yaml-group $row.sub $src_label)
        } | flatten
      } else {
        []
      }
    } catch { [] }
  )
  $host_rows | append $child_rows
}

def ansible-pb-parse-ini [file_path: string]: nothing -> list<record<value: string, description: string>> {
  let label = ($file_path | path basename)
  let raw_lines = (try { open --raw $file_path | lines } catch { [] })
  mut section = "ungrouped"
  mut mode = "hosts"
  mut out = []
  for raw in $raw_lines {
    let line = ($raw | str trim)
    if ($line | is-empty) or ($line | str starts-with "#") or ($line | str starts-with ";") {
      continue
    }
    if ($line | str starts-with "[") and ($line | str contains "]") {
      let header = ($line | str replace -r '^\[([^\]]+)\].*$' '$1')
      let parts = ($header | split row ":")
      let grp = ($parts | first | str trim)
      let submode = if (($parts | length) > 1) { $parts | get 1 | str trim } else { "hosts" }
      if ($grp | is-not-empty) {
        $section = $grp
        $out = ($out | append {value: $grp, description: $"Group in ($label)"})
      }
      $mode = $submode
    } else if $mode == "children" {
      let child = ($line | split row -r '\s+' | first | str trim)
      if ($child | is-not-empty) and (not ($child | str contains "=")) {
        $out = ($out | append {value: $child, description: $"Child group of [($section)] in ($label)"})
      }
    } else if $mode == "hosts" {
      let host_tok = ($line | split row -r '\s+' | first | str trim)
      if ($host_tok | is-not-empty) and (not ($host_tok | str contains "=")) {
        $out = ($out | append {value: $host_tok, description: $"Host in [($section)] \(($label)\)"})
      }
    }
  }
  $out
}

def ansible-pb-parse-inv-source [src: string]: nothing -> list<record<value: string, description: string>> {
  if ($src | str contains ",") and (not ($src | path exists)) {
    return (
      $src
      | split row ","
      | each {|h| $h | str trim }
      | where {|h| $h | is-not-empty }
      | each {|h| {value: $h, description: "Inline inventory host"} }
    )
  }
  if not ($src | path exists) {
    return []
  }
  let ptype = (try { $src | path type } catch { "file" })
  let files = if $ptype == "dir" {
    try { %ls $src | where type == file | get name } catch { [] }
  } else {
    [$src]
  }
  $files | each {|f|
    let base = ($f | path basename)
    let is_yaml_ext = ($base =~ '\.ya?ml$')
    let raw_head = (try { open --raw $f | str trim } catch { "" })
    if $is_yaml_ext or ($raw_head | str starts-with "---") or ($raw_head =~ '^all\s*:') {
      try {
        let doc = ($raw_head | from yaml)
        if (($doc | describe) =~ '^record') {
          $doc | transpose g sub | each {|row|
            [{value: $row.g, description: $"Group in ($base)"}]
            | append (ansible-pb-walk-yaml-group $row.sub $base)
          } | flatten
        } else {
          ansible-pb-parse-ini $f
        }
      } catch {
        ansible-pb-parse-ini $f
      }
    } else {
      ansible-pb-parse-ini $f
    }
  } | flatten
}

# Discover Ansible hosts and groups for --limit from -i/--inventory, ansible.cfg, and workspace inventories
@refresh --watch [ansible.cfg hosts hosts.ini hosts.yml hosts.yaml inventory inventory.ini inventory.yml inventory.yaml]
def ansible-pb-inventory-targets [--inventory: any, buffer?: string]: nothing -> table<value: string, description: string> {
  let explicit = (ansible-pb-line-inventories $inventory ($buffer | default ""))
  let cfg_invs = if ($explicit | is-empty) { ansible-pb-cfg-inventories } else { [] }
  let fallback_invs = if ($explicit | is-empty) and ($cfg_invs | is-empty) {
    [inventory hosts hosts.ini hosts.yml hosts.yaml inventory.ini inventory.yml inventory.yaml]
    | where {|p| $p | path exists }
  } else {
    []
  }
  let sources = ($explicit | append $cfg_invs | append $fallback_invs | uniq)
  let builtins = [
    {value: "all", description: "All hosts in inventory"}
    {value: "ungrouped", description: "Hosts not belonging to any group"}
    {value: "localhost", description: "Local control node"}
  ]
  let discovered = ($sources | each {|s| ansible-pb-parse-inv-source $s } | flatten)
  $discovered | append $builtins | uniq-by value
}

def ansible-pb-candidate-files [playbooks_param: any, buf: string]: nothing -> list<string> {
  let from_param = if ($playbooks_param == null) {
    []
  } else if (($playbooks_param | describe) =~ '^(list|table)') {
    $playbooks_param | each {|x| $x | into string }
  } else {
    [$playbooks_param | into string]
  }
  let from_buf = (
    $buf
    | str trim | split row -r '\s+' | where {|_w| $_w != "" }
    | skip 1
    | where {|w| (not ($w | str starts-with "-")) and (not ($w | str starts-with "@")) and ($w =~ '\.ya?ml$') }
  )
  let explicit = ($from_buf | append $from_param | where {|p| $p | path exists } | uniq)
  if ($explicit | is-not-empty) {
    $explicit
  } else {
    try {
      %ls
      | where type == file
      | get name
      | each {|f| $f | path basename }
      | where {|b| ($b =~ '\.ya?ml$') and ($b !~ '^(requirements|galaxy|hosts|inventory)\.ya?ml$') }
    } catch { [] }
  }
}

def ansible-pb-normalize-tags [raw_tags: any]: nothing -> list<string> {
  if ($raw_tags == null) {
    []
  } else if (($raw_tags | describe) =~ '^(list|table)') {
    $raw_tags
    | each {|t| $t | into string | split row "," | each {|s| $s | str trim } }
    | flatten
    | where {|s| $s | is-not-empty }
  } else {
    $raw_tags
    | into string
    | split row ","
    | each {|s| $s | str trim }
    | where {|s| $s | is-not-empty }
  }
}

def ansible-pb-collect-task-items [items: any]: nothing -> record<tags: list<string>, tasks: list<string>> {
  if (($items | describe) !~ '^(list|table)') {
    return {tags: [], tasks: []}
  }
  mut tags = []
  mut tasks = []
  for item in $items {
    if (($item | describe) =~ '^record') {
      let tname = ($item | get -o name | default "" | into string | str trim)
      if ($tname | is-not-empty) {
        $tasks = ($tasks | append $tname)
      }
      $tags = ($tags | append (ansible-pb-normalize-tags ($item | get -o tags)))
      for subkey in [block rescue always] {
        let sub_items = ($item | get -o $subkey)
        if ($sub_items != null) {
          let nested = (ansible-pb-collect-task-items $sub_items)
          $tags = ($tags | append $nested.tags)
          $tasks = ($tasks | append $nested.tasks)
        }
      }
    }
  }
  {tags: ($tags | uniq), tasks: ($tasks | uniq)}
}

def ansible-pb-inspect-file [file_path: string]: nothing -> record<tags: list<record<value: string, description: string>>, tasks: list<record<value: string, description: string>>> {
  let label = ($file_path | path basename)
  let doc = (try { open $file_path } catch { null })
  if ($doc == null) or (($doc | describe) !~ '^(list|table)') {
    return {tags: [], tasks: []}
  }
  mut tags = []
  mut tasks = []
  for play in $doc {
    if (($play | describe) =~ '^record') {
      $tags = ($tags | append (ansible-pb-normalize-tags ($play | get -o tags)))
      let roles_list = ($play | get -o roles | default [])
      if (($roles_list | describe) =~ '^(list|table)') {
        for r in $roles_list {
          if (($r | describe) =~ '^record') {
            $tags = ($tags | append (ansible-pb-normalize-tags ($r | get -o tags)))
          }
        }
      }
      for section in [pre_tasks tasks post_tasks handlers] {
        let sec_items = ($play | get -o $section)
        if ($sec_items != null) {
          let extracted = (ansible-pb-collect-task-items $sec_items)
          $tags = ($tags | append $extracted.tags)
          $tasks = ($tasks | append $extracted.tasks)
        }
      }
    }
  }
  {
    tags: ($tags | uniq | each {|t| {value: $t, description: $"Tag in ($label)"} })
    tasks: ($tasks | uniq | each {|t| {value: $t, description: $"Task in ($label)"} })
  }
}

# Discover playbook tags dynamically from playbook YAML files on the command line or in cwd
@refresh --watch [site.yml site.yaml playbook.yml playbook.yaml main.yml main.yaml deploy.yml deploy.yaml]
def ansible-pb-tags [playbooks?: any, buffer?: string]: nothing -> table<value: string, description: string> {
  let files = (ansible-pb-candidate-files $playbooks ($buffer | default ""))
  let parsed = ($files | each {|f| (ansible-pb-inspect-file $f).tags } | flatten)
  let special = [
    {value: "all", description: "Run all tasks (default)"}
    {value: "always", description: "Tasks tagged 'always'"}
    {value: "never", description: "Tasks tagged 'never'"}
    {value: "tagged", description: "Only tasks that carry at least one tag"}
    {value: "untagged", description: "Only tasks without any tags"}
  ]
  $parsed | append $special | uniq-by value
}

# Discover task names dynamically from playbook YAML files on the command line or in cwd
@refresh --watch [site.yml site.yaml playbook.yml playbook.yaml main.yml main.yaml deploy.yml deploy.yaml]
def ansible-pb-tasks [playbooks?: any, buffer?: string]: nothing -> table<value: string, description: string> {
  let files = (ansible-pb-candidate-files $playbooks ($buffer | default ""))
  $files | each {|f| (ansible-pb-inspect-file $f).tasks } | flatten | uniq-by value
}

type ansible-pb-extra-vars = [["@" file: path] | [key: string "=" value: text] | string]
type ansible-pb-limit = list<string@ansible-pb-inventory-targets.value | string> | ["@" retry_file: path] | string

# Runs Ansible playbooks, executing the defined tasks on the targeted hosts
@example "Run tasks in playbook" "ansible-playbook <playbook>"
@example "Run tasks in playbook with custom host inventory" "ansible-playbook <playbook> -i <inventory_file>"
@example "Run tasks in playbook with extra variables defined via the command-line" 'ansible-playbook <playbook> -e "<variable1>=<value1> <variable2>=<value2>"'
@example "Run tasks in playbook with extra variables defined in a JSON file" 'ansible-playbook <playbook> -e "@<variables_json>"'
@example "Run tasks in playbook for the given tags" "ansible-playbook <playbook> -t <tag1_tag2>"
@example "Run tasks in a playbook starting at a specific task" "ansible-playbook <playbook> --start-at-task <task_name>"
@example "Simulate running tasks in a playbook without making any changes" "ansible-playbook <playbook> -C -D"
export extern ansible-playbook [
  ...playbooks: path # Playbook YAML file(s) to execute
  --ask-become-pass(-K) # Ask for privilege escalation password
  --ask-pass(-k) # Ask for connection password
  --ask-vault-pass(-J --ask-vault-password) # Ask for vault password interactively
  --become(-b) # Run operations with become privilege escalation
  --become-method: string@$ANSIBLE_PB_BECOME_METHODS | string # Privilege escalation method to use (default=sudo)
  --become-password-file(--become-pass-file): path # Become password file
  --become-user: string@users | string # Run operations as this user (default=root)
  --check(-C) # Don't make any changes; instead try to predict changes that may occur
  --connection(-c): string@$ANSIBLE_PB_CONNECTIONS | string # Connection type to use (default=smart)
  --connection-password-file(--conn-pass-file): path # Connection password file
  --diff(-D) # Show the differences in small files and templates when changing them
  --extra-vars(-e)*: ansible-pb-extra-vars # Set additional variables as key=value, YAML/JSON, or @filename
  --flush-cache # Clear the fact cache for every host in inventory
  --force-handlers # Run notified handlers even if a task fails
  --forks(-f): int # Specify number of parallel processes to use (default=5)
  --help(-h) # Show help message and exit
  --inventory(-i --inventory-file)*: path | string # Specify inventory host path or comma-separated host list
  --limit(-l): ansible-pb-limit # Further limit selected hosts to an additional pattern
  --list-hosts # Outputs a list of matching hosts; does not execute anything else
  --list-tags # List all available tags in the selected playbooks
  --list-tasks # List all tasks that would be executed
  --module-path(-M)*: directory # Colon-separated path(s) or directory to module library
  --new-vault-password-file(--new-vault-pass-file): path # New vault password file for rekey
  --output: path # Output file name for encrypt or decrypt; use - for stdout
  --private-key(--key-file): path # Use this SSH private key file to authenticate the connection
  --scp-extra-args: string # Specify extra arguments to pass to scp only
  --sftp-extra-args: string # Specify extra arguments to pass to sftp only
  --skip-tags*: list<string@ansible-pb-tags.value | string> # Only run plays and tasks whose tags do not match these values
  --ssh-common-args: string # Specify common arguments to pass to sftp/scp/ssh
  --ssh-extra-args: string # Specify extra arguments to pass to ssh only
  --start-at-task: string@ansible-pb-tasks.value | string # Start the playbook at the task matching this name
  --step # One-step-at-a-time: confirm each task before running
  --syntax-check # Perform a syntax check on the playbook, but do not execute it
  --tags(-t)*: list<string@ansible-pb-tags.value | string> # Only run plays and tasks tagged with these values
  --task-timeout: int # Set task timeout limit in seconds, must be positive
  --timeout(-T): int # Override the connection timeout in seconds (default=10)
  --user(-u): string@users | string # Connect as this remote user
  --vault-id*: string # The vault identity to use ('[label@]source')
  --vault-password-file(--vault-pass-file)*: path # Vault password file or executable script
  --verbose(-v)* # Verbose mode (-vv/-vvv/-vvvv for more connection debugging)
  --version # Show program's version number, config file location, and module search path
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
