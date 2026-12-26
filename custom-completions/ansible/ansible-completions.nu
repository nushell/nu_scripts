# Completions for Ansible ad-hoc task execution CLI

const ANSIBLE_CONNECTIONS = {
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

const ANSIBLE_BECOME_METHODS = {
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

const ANSIBLE_MODULES = {
  ping: "Verify ability to connect and authenticate to managed nodes"
  command: "Execute a command on remote nodes without a shell"
  shell: "Execute shell commands on target nodes (/bin/sh)"
  raw: "Execute a low-level SSH command bypassing the Ansible module subsystem"
  script: "Transfer and execute a local script on remote nodes"
  copy: "Copy files from the control node to remote locations"
  fetch: "Fetch files from remote nodes to the local machine"
  file: "Manage file, symlink, and directory attributes"
  template: "Render a Jinja2 template out to a target host"
  lineinfile: "Ensure a particular line is present or absent in a file"
  blockinfile: "Insert, update, or remove a multi-line text block"
  replace: "Replace all instances of a regex pattern in a file"
  stat: "Retrieve file or filesystem status facts"
  find: "Return a list of files matching search criteria"
  archive: "Create a compressed archive of one or more files or trees"
  unarchive: "Unpack an archive after optionally copying it from control host"
  apt: "Manage Debian and Ubuntu apt packages"
  dnf: "Manage Fedora/RHEL packages with the dnf package manager"
  yum: "Manage RedHat/CentOS packages with the yum package manager"
  package: "Generic OS package manager abstraction"
  pip: "Manage Python library dependencies with pip"
  systemd: "Manage systemd units and services"
  systemd_service: "Manage systemd services, timers, and daemon reloads"
  service: "Manage system services across init systems"
  user: "Manage user accounts and attributes"
  group: "Add or remove POSIX groups"
  authorized_key: "Add or remove SSH authorized keys"
  cron: "Manage crontab entries and cron.d files"
  git: "Deploy software or files from git checkouts"
  uri: "Interact with HTTP and HTTPS web services"
  get_url: "Download files from HTTP, HTTPS, or FTP to node"
  debug: "Print statements or variable values during execution"
  setup: "Gather facts about remote hosts"
  gather_facts: "Gather facts about remote hosts using configured fact modules"
  wait_for: "Wait for a port, file, or condition before continuing"
  wait_for_connection: "Wait until remote target system is reachable and usable"
  reboot: "Reboot a machine and wait for it to come back up"
  pause: "Pause execution for a duration or interactive prompt"
  fail: "Fail execution with a custom message"
  assert: "Assert that given expressions evaluate to true"
  set_fact: "Set host variable facts dynamically"
  include_role: "Dynamically load and execute a role"
  import_role: "Import a role statically into execution"
  "ansible.builtin.ping": "Built-in ping connectivity check"
  "ansible.builtin.command": "Built-in command execution without shell"
  "ansible.builtin.shell": "Built-in shell command execution"
  "ansible.builtin.copy": "Built-in file copy module"
  "ansible.builtin.file": "Built-in file and directory management"
  "ansible.builtin.systemd": "Built-in systemd unit management"
  "ansible.builtin.setup": "Built-in host fact gathering"
  "ansible.builtin.debug": "Built-in variable debug output"
}

def ansible-parse-cfg-inventories []: nothing -> list<string> {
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

def ansible-extract-line-inventories [inv_param: any, buf: string]: nothing -> list<string> {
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

def ansible-walk-yaml-group [node: any, src_label: string]: nothing -> list<record<value: string, description: string>> {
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
          | append (ansible-walk-yaml-group $row.sub $src_label)
        } | flatten
      } else {
        []
      }
    } catch { [] }
  )
  $host_rows | append $child_rows
}

def ansible-parse-ini-inventory [file_path: string]: nothing -> list<record<value: string, description: string>> {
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

def ansible-parse-inventory-source [src: string]: nothing -> list<record<value: string, description: string>> {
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
            | append (ansible-walk-yaml-group $row.sub $base)
          } | flatten
        } else {
          ansible-parse-ini-inventory $f
        }
      } catch {
        ansible-parse-ini-inventory $f
      }
    } else {
      ansible-parse-ini-inventory $f
    }
  } | flatten
}

# Discover Ansible hosts and groups from -i/--inventory, ansible.cfg, and workspace inventory files
@refresh --watch [ansible.cfg hosts hosts.ini hosts.yml hosts.yaml inventory inventory.ini inventory.yml inventory.yaml]
def ansible-inventory-targets [--inventory: any, buffer?: string]: nothing -> table<value: string, description: string> {
  let explicit = (ansible-extract-line-inventories $inventory ($buffer | default ""))
  let cfg_invs = if ($explicit | is-empty) { ansible-parse-cfg-inventories } else { [] }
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
  let discovered = ($sources | each {|s| ansible-parse-inventory-source $s } | flatten)
  $discovered | append $builtins | uniq-by value
}

type ansible-extra-vars-arg = [["@" file: path] | [key: string "=" value: text] | string]
type ansible-limit-arg = list<string@ansible-inventory-targets.value | string> | ["@" retry_file: path] | string

# Define and run a single ad-hoc Ansible task playbook against a set of hosts
@example "List hosts belonging to a group" "ansible <group> --list-hosts"
@example "Ping a group of hosts by invoking the ping module" "ansible <group> -m ping"
@example "Display facts about a group of hosts by invoking the setup module" "ansible <group> -m setup"
@example "Execute a command on a group of hosts by invoking command module with arguments" "ansible <group> -m command -a '<my_command>'"
@example "Execute a command with administrative privileges" "ansible <group> -b --ask-become-pass -m command -a '<my_command>'"
@example "Execute a command using a custom inventory file" "ansible <group> -i <inventory_file> -m command -a '<my_command>'"
@example "List the groups in an inventory" "ansible localhost -m debug -a '<var_groups_keys>'"
@example "Run a command on multiple instances at once - using `servers` group from `inventory.yml`" 'ansible -u ansible -i inventory.yml servers -m shell -a "ls /var"'
export extern ansible [
  pattern?: string@ansible-inventory-targets.value | string # Host pattern or inventory group to target
  --args(-a): string # The action's options in space-separated k=v format or raw command string
  --ask-become-pass(-K) # Ask for privilege escalation password
  --ask-pass(-k) # Ask for connection password
  --ask-vault-pass(-J --ask-vault-password) # Ask for vault password interactively
  --background(-B): int # Run asynchronously, failing after X seconds
  --become(-b) # Run operations with become privilege escalation
  --become-method: string@$ANSIBLE_BECOME_METHODS | string # Privilege escalation method to use (default=sudo)
  --become-password-file(--become-pass-file): path # Become password file
  --become-user: string@users | string # Run operations as this user (default=root)
  --check(-C) # Don't make any changes; instead try to predict changes that may occur
  --connection(-c): string@$ANSIBLE_CONNECTIONS | string # Connection type to use (default=smart)
  --connection-password-file(--conn-pass-file): path # Connection password file
  --diff(-D) # Show the differences in small files and templates when changing them
  --extra-vars(-e)*: ansible-extra-vars-arg # Set additional variables as key=value, YAML/JSON, or @filename
  --forks(-f): int # Specify number of parallel processes to use (default=5)
  --help(-h) # Show help message and exit
  --inventory(-i --inventory-file)*: path | string # Specify inventory host path or comma-separated host list
  --limit(-l): ansible-limit-arg # Further limit selected hosts to an additional pattern
  --list-hosts # Outputs a list of matching hosts; does not execute anything else
  --module-name(-m): string@$ANSIBLE_MODULES | string # Name of the action module to execute (default=command)
  --module-path(-M)*: directory # Colon-separated path(s) or directory to module library
  --new-vault-password-file(--new-vault-pass-file): path # New vault password file for rekey
  --one-line(-o) # Condense task output into a single line per host
  --output: path # Output file name for encrypt or decrypt; use - for stdout
  --playbook-dir: directory # Base directory used as a substitute for playbook_dir in ad-hoc runs
  --poll(-P): int # Set the poll interval in seconds if using -B (default=15)
  --private-key(--key-file): path # Use this SSH private key file to authenticate the connection
  --scp-extra-args: string # Specify extra arguments to pass to scp only
  --sftp-extra-args: string # Specify extra arguments to pass to sftp only
  --ssh-common-args: string # Specify common arguments to pass to sftp/scp/ssh
  --ssh-extra-args: string # Specify extra arguments to pass to ssh only
  --syntax-check # Perform a syntax check on the playbook, but do not execute it
  --task-timeout: int # Set task timeout limit in seconds, must be positive
  --timeout(-T): int # Override the connection timeout in seconds (default=10)
  --tree(-t): directory # Log per-host JSON output into this directory
  --user(-u): string@users | string # Connect as this remote user
  --vault-id*: string # The vault identity to use ('[label@]source')
  --vault-password-file(--vault-pass-file)*: path # Vault password file or executable script
  --verbose(-v)* # Verbose mode (-vv/-vvv/-vvvv for more connection debugging)
  --version # Show program's version number, config file location, and module search path
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
