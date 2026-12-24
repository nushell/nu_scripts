# Completions for HashiCorp Nomad CLI (workload orchestration, job scheduling, allocations, CSI volumes, and Raft)

const NOMAD_LOG_LEVELS = {
    options: {case_sensitive: false}
    completions: {
        trace: "Extremely verbose trace diagnostics"
        debug: "Detailed scheduler and client debugging logs"
        info: "Standard operational messages"
        warn: "Warning and error messages"
        error: "Error messages only"
    }
}

# Parse job names from local *.nomad.hcl, *.nomad, and *.nomad.json job specifications
def nomad-jobs []: nothing -> table<job_name: string, description: string> {
    let hcl_files = ((try { glob *.nomad.hcl } catch { [] }) | append (try { glob *.nomad } catch { [] }))
    let from_hcl = ($hcl_files | each {|f|
        let base = ($f | path basename)
        try {
            open --raw $f
            | lines
            | parse --regex '^\s*job\s+"(?<jname>[A-Za-z0-9._-]+)"'
            | each {|r| {job_name: $r.jname, description: $"Nomad job [($base)]"} }
        } catch { [] }
    } | flatten)

    let json_files = (try { glob *.nomad.json } catch { [] })
    let from_json = ($json_files | each {|f|
        let base = ($f | path basename)
        try {
            let doc = (open --raw $f | from json)
            let jid = ($doc.Job?.ID? | default ($doc.ID? | default ""))
            if $jid != "" {
                [{job_name: $jid, description: $"Nomad JSON job [($base)]"}]
            } else { [] }
        } catch { [] }
    } | flatten)

    $from_hcl | append $from_json | uniq-by job_name
}

# Parse task group names from local *.nomad.hcl and *.nomad job files
def nomad-groups []: nothing -> table<group_name: string, description: string> {
    let hcl_files = ((try { glob *.nomad.hcl } catch { [] }) | append (try { glob *.nomad } catch { [] }))
    $hcl_files | each {|f|
        let base = ($f | path basename)
        try {
            open --raw $f
            | lines
            | parse --regex '^\s*group\s+"(?<gname>[A-Za-z0-9._-]+)"'
            | each {|r| {group_name: $r.gname, description: $"Task group [($base)]"} }
        } catch { [] }
    } | flatten | uniq-by group_name
}

# Parse task names from local *.nomad.hcl and *.nomad job files
def nomad-tasks []: nothing -> table<task_name: string, description: string> {
    let hcl_files = ((try { glob *.nomad.hcl } catch { [] }) | append (try { glob *.nomad } catch { [] }))
    $hcl_files | each {|f|
        let base = ($f | path basename)
        try {
            open --raw $f
            | lines
            | parse --regex '^\s*task\s+"(?<tname>[A-Za-z0-9._-]+)"'
            | each {|r| {task_name: $r.tname, description: $"Task [($base)]"} }
        } catch { [] }
    } | flatten | uniq-by task_name
}

# Parse HCL2 input variable names from *.nomad.hcl and *.nomad job files
def nomad-variables []: nothing -> table<var_name: string, description: string> {
    let hcl_files = ((try { glob *.nomad.hcl } catch { [] }) | append (try { glob *.nomad } catch { [] }))
    $hcl_files | each {|f|
        let base = ($f | path basename)
        try {
            open --raw $f
            | lines
            | parse --regex '^\s*variable\s+"(?<vname>[A-Za-z0-9._-]+)"'
            | each {|r| {var_name: $r.vname, description: $"Job input variable [($base)]"} }
        } catch { [] }
    } | flatten | uniq-by var_name
}

# Discover local *.nomad.hcl, *.nomad, and *.nomad.json job specification files
@refresh 10sec
def nomad-job-files []: nothing -> table<job_file: string, description: string> {
    let files = ((try { glob *.nomad.hcl } catch { [] })
        | append (try { glob *.nomad } catch { [] })
        | append (try { glob *.nomad.json } catch { [] }))
    $files | each {|f|
        {job_file: ($f | path basename), description: "Nomad job specification file"}
    } | uniq-by job_file
}

# Parse CSI and host volume identifiers from *.nomad.hcl and *.hcl volume specification files
def nomad-volumes []: nothing -> table<vol_id: string, description: string> {
    let files = ((try { glob *.nomad.hcl } catch { [] }) | append (try { glob *.hcl } catch { [] }))
    $files | each {|f|
        let base = ($f | path basename)
        let lines = (try { open --raw $f | lines } catch { [] })
        let vblocks = ($lines
            | parse --regex '^\s*volume\s+"(?<vid>[A-Za-z0-9._-]+)"'
            | each {|r| {vol_id: $r.vid, description: $"Volume block [($base)]"} })
        let vids = ($lines
            | parse --regex '^\s*id\s*=\s*"(?<vid>[A-Za-z0-9._-]+)"'
            | each {|r| {vol_id: $r.vid, description: $"CSI volume ID [($base)]"} })
        $vblocks | append $vids
    } | flatten | uniq-by vol_id
}

type nomad-job = string@nomad-jobs.job_name | string
type nomad-group = string@nomad-groups.group_name | string
type nomad-task = string@nomad-tasks.task_name | string
type nomad-job-spec = string@nomad-job-files.job_file | path
type nomad-var-assign = [var_name: string@nomad-variables.var_name | string "=" value: text]
type nomad-meta-kv = [key: string "=" value: text]

# Nomad HTTP API, TLS, region, namespace, and ACL authentication flags
type nomad-client-flags = (
    -address(--address): string                # Address of the Nomad server (overrides NOMAD_ADDR)
    -region(--region): string                  # Target Nomad region name (overrides NOMAD_REGION)
    -namespace(--namespace): string            # Target Nomad namespace ("*" for all where supported)
    -token(--token): string                    # Nomad ACL SecretID token (overrides NOMAD_TOKEN)
    -ca-cert(--ca-cert): path                  # Path to PEM-encoded CA certificate file
    -ca-path(--ca-path): directory             # Path to directory of PEM-encoded CA certificates
    -client-cert(--client-cert): path          # Path to PEM-encoded client TLS certificate
    -client-key(--client-key): path            # Path to PEM-encoded client TLS private key
    -tls-server-name(--tls-server-name): string # SNI host name used during TLS verification
    -tls-skip-verify(--tls-skip-verify)        # Skip TLS server certificate verification
    -no-color(--no-color)                      # Disable ANSI color sequences in CLI output
)

# Shared HCL2 job variable flags
type nomad-job-var-flags = (
    -var(--var)*: nomad-var-assign             # Set HCL2 job variable value (key=value)
    -var-file(--var-file)*: path               # Load HCL2 job variables from a file
    -hcl1(--hcl1)                              # Parse job specification using legacy HCL1 parser
)

# Orchestrate and schedule containerized and non-containerized workloads across clusters
export extern nomad [
    ...nomad-client-flags
    -help(--help -h)                           # Show Nomad CLI usage help
    -version(--version -v)                     # Print Nomad version
]

# Start a Nomad server and/or client agent process
export extern "nomad agent" [
    -bind(--bind): string                      # Address the agent binds to for internal cluster and HTTP interfaces
    -client(--client)                          # Enable Nomad client workload execution mode
    -config(--config)*: path                   # Path to HCL/JSON configuration file or directory
    -data-dir(--data-dir): directory           # Directory used to store local agent state and allocations
    -dc(--dc): string                          # Datacenter label assigned to this agent
    -dev(--dev)                                # Start standalone combined server+client development agent
    -dev-connect(--dev-connect)                # Start -dev mode binding network interfaces compatible with Consul Connect
    -encrypt(--encrypt): string                # 32-byte Base64 gossip encryption key
    -join(--join)*: string                     # Peer server address to join on startup
    -log-level(--log-level): string@$NOMAD_LOG_LEVELS # Agent log verbosity level
    -log-json(--log-json)                      # Emit agent logs in structured JSON format
    -meta(--meta)*: nomad-meta-kv              # Client node metadata key=value override
    -network-interface(--network-interface): string # Network interface fingerprinted by client mode
    -node(--node): string                      # Logical node name registered in cluster
    -node-pool(--node-pool): string            # Node pool this client belongs to
    -plugin-dir(--plugin-dir): directory       # Directory containing external task driver and CSI binaries
    -region(--region): string                  # Region this agent belongs to
    -server(--server)                          # Enable Nomad Raft server scheduling mode
    -bootstrap-expect(--bootstrap-expect): int # Expected voting servers before bootstrapping Raft quorum
]

# Display runtime statistics and subsystem configuration of a Nomad agent
export extern "nomad agent-info" [
    ...nomad-client-flags
    -json(--json)                              # Output agent runtime statistics as JSON
]

# Stream live log messages from a running Nomad server or client node
export extern "nomad monitor" [
    ...nomad-client-flags
    -log-level(--log-level): string@$NOMAD_LOG_LEVELS # Minimum log level to stream
    -log-json(--log-json)                      # Stream log lines in JSON format
    -node-id(--node-id): string                # Stream logs from a specific client node ID
    -server-id(--server-id): string            # Stream logs from a specific server ID
]

# Manage Nomad server Serf gossip cluster membership
export extern "nomad server" []

# Forcefully eject a failed or left server from the Nomad gossip ring
export extern "nomad server force-leave" [
    ...nomad-client-flags
    -prune(--prune)                            # Immediately remove server entry instead of leaving in left state
    server_name: string                        # Server name (e.g. server1.global)
]

# Join the connected Nomad server to one or more remote server addresses
export extern "nomad server join" [
    ...nomad-client-flags
    ...addresses: string                       # One or more IP:port server gossip addresses
]

# List all Nomad servers participating in the WAN/LAN gossip pool
export extern "nomad server members" [
    ...nomad-client-flags
    -detailed(--detailed)                      # Show full tags, build version, and protocol details
    -json(--json)                              # Output server list as JSON
]

# Open the Nomad Web UI in the default system browser
export extern "nomad ui" [
    ...nomad-client-flags
    -authenticate(--authenticate)              # Exchange active CLI ACL token for a one-time UI login URL
    identifier?: nomad-job                     # Optional job, allocation, node, or deployment ID to open directly
]

# Print the Nomad CLI version
export extern "nomad version" [
]

# Format Nomad HCL2 job and agent configuration files to canonical style
export extern "nomad fmt" [
    -check(--check)                            # Exit non-zero if any input files are not formatted
    -list(--list)[=]: bool                     # List files whose formatting differs from canonical style
    -write(--write)[=]: bool                   # Overwrite files in place with formatted HCL
    -recursive(--recursive)                    # Recursively format files in subdirectories
    ...paths: path                             # Files or directories to format (or - for stdin)
]

# Submit, plan, inspect, scale, and manage Nomad jobs
export extern "nomad job" []

# Register a new Nomad job or update an existing running job
@example "Run a job on the cluster" "nomad job run <path_to_file_nomad>"
export extern "nomad job run" [
    ...nomad-client-flags
    ...nomad-job-var-flags
    -check-index(--check-index): int           # Enforce JobModifyIndex CAS check before registering job
    -detach(--detach)                          # Return immediately after evaluation creation without monitoring
    -json(--json)                              # Parse input file strictly as Nomad JSON job specification
    -output(--output)                          # Print the parsed JSON job payload without submitting to Nomad
    -policy-override(--policy-override)        # Override soft-mandatory Sentinel policy failures
    -preserve-counts(--preserve-counts)        # Keep existing running task group counts during job update
    -consul-token(--consul-token): string      # Consul ACL token verifying service registration permissions
    -vault-token(--vault-token): string        # Vault token verifying job Vault policy access
    -verbose(--verbose)                        # Display full evaluation and allocation UUIDs
    job_file: nomad-job-spec                   # Path or HTTP URL to .nomad.hcl / .nomad file (or - for stdin)
]

# Dry-run the Nomad scheduler to preview allocation placements and in-place diffs
@example "Plan a job for execution on the cluster" "nomad job plan <path_to_file_nomad>"
export extern "nomad job plan" [
    ...nomad-client-flags
    ...nomad-job-var-flags
    -diff(--diff)[=]: bool                     # Show structured diff between remote job and planned job
    -json(--json)                              # Parse input file as JSON job specification
    -policy-override(--policy-override)        # Override soft-mandatory Sentinel policy warnings
    -verbose(--verbose)                        # Show verbose diff and placement details
    job_file: nomad-job-spec                   # Path to .nomad.hcl / .nomad file (or - for stdin)
]

# Stop a running Nomad job and optionally purge it from cluster state
export extern "nomad job stop" [
    ...nomad-client-flags
    -detach(--detach)                          # Return immediately without monitoring stop evaluation
    -global(--global)                          # Stop a multiregion job across all federated regions
    -no-shutdown-delay(--no-shutdown-delay)    # Bypass group and task shutdown_delay timers
    -purge(--purge)                            # Immediately purge stopped job from Nomad state and history
    -verbose(--verbose)                        # Show full UUIDs
    -yes(--yes)                                # Automatic yes to prompts
    job: nomad-job                             # Registered job ID to stop
]

# Display summary status and active allocations of Nomad jobs
@example "Show the detailed status information about a specific job" "nomad job status <job_name>"
export extern "nomad job status" [
    ...nomad-client-flags
    -all-allocs(--all-allocs)                  # Display all historical allocations including terminal ones
    -evals(--evals)                            # Display evaluations associated with the job
    -json(--json)                              # Format job status as JSON
    -short(--short)                            # Emit compact summary omitting allocation table
    -verbose(--verbose)                        # Show full allocation and evaluation UUIDs
    job?: nomad-job                            # Optional specific job ID to inspect
]

# Print the raw JSON job specification stored on the Nomad server
export extern "nomad job inspect" [
    ...nomad-client-flags
    -json(--json)                              # Output full API JSON envelope
    -version(--version): int                   # Historical job version number to inspect
    job: nomad-job                             # Registered job ID to inspect
]

# Show tracked version history and diffs across edits of a Nomad job
export extern "nomad job history" [
    ...nomad-client-flags
    -p(--p)                                    # Display structural diffs between consecutive job versions
    -full(--full)                              # Print complete fields alongside diffs
    -json(--json)                              # Output job versions as JSON
    -version(--version): int                   # Show history for a single job version
    job: nomad-job                             # Registered job ID
]

# Revert a Nomad job back to a prior historical version
export extern "nomad job revert" [
    ...nomad-client-flags
    -detach(--detach)                          # Return immediately without monitoring evaluation
    -consul-token(--consul-token): string      # Consul token if job uses Consul Connect/services
    -vault-token(--vault-token): string        # Vault token if job uses Vault templates
    job: nomad-job                             # Registered job ID to revert
    version: int                               # Target job version number to revert to
]

# Promote canary allocations of an active job deployment
export extern "nomad job promote" [
    ...nomad-client-flags
    -all(--all)[=]: bool                       # Promote all task groups (default true unless -group specified)
    -group(--group)*: nomad-group              # Promote only specific task group names
    -verbose(--verbose)                        # Display full deployment UUIDs
    job: nomad-job                             # Registered job ID with active canary deployment
]

# List deployments associated with a Nomad job
export extern "nomad job deployments" [
    ...nomad-client-flags
    -all(--all)                                # List all historical deployments instead of latest
    -json(--json)                              # Output deployments in JSON format
    -latest(--latest)                          # Output only the single most recent deployment
    -verbose(--verbose)                        # Display full UUIDs
    job: nomad-job                             # Registered job ID
]

# List allocations belonging to a Nomad job
export extern "nomad job allocs" [
    ...nomad-client-flags
    -all(--all)                                # Include older terminal allocations
    -json(--json)                              # Output allocations as JSON
    -verbose(--verbose)                        # Show full UUIDs
    job: nomad-job                             # Registered job ID
]

# Dispatch a parameterized batch job instance with metadata and payload
export extern "nomad job dispatch" [
    ...nomad-client-flags
    -detach(--detach)                          # Return immediately without waiting on dispatch evaluation
    -id-prefix-template(--id-prefix-template): string # Custom prefix template for dispatched job ID
    -meta(--meta)*: nomad-meta-kv              # Parameterized metadata key=value passed to dispatched job
    job: nomad-job                             # Parameterized job ID to dispatch
    input_file?: path | string@["-"]           # Optional payload file path (or - for stdin)
]

# Force a fresh scheduler evaluation for an existing Nomad job
export extern "nomad job eval" [
    ...nomad-client-flags
    -detach(--detach)                          # Return evaluation ID immediately
    -force-reschedule(--force-reschedule)      # Reset failed allocation reschedule trackers and retry placement
    job: nomad-job                             # Registered job ID to re-evaluate
]

# Generate a starter example.nomad.hcl job specification file
export extern "nomad job init" [
    -short(--short)                            # Generate a concise minimal job template without comments
    -connect(--connect)                        # Generate a Consul Connect service mesh example job
    filename?: path                            # Output filename (defaults to example.nomad.hcl)
]

# Manage periodic (cron-scheduled) Nomad jobs
export extern "nomad job periodic" []

# Immediately spawn an out-of-schedule run of a periodic Nomad job
export extern "nomad job periodic force" [
    ...nomad-client-flags
    -detach(--detach)                          # Return immediately without monitoring evaluation
    job: nomad-job                             # Periodic job ID
]

# Adjust the desired instance count of a Nomad job or task group
export extern "nomad job scale" [
    ...nomad-client-flags
    -detach(--detach)                          # Return immediately after scaling evaluation is created
    -message(--message): string                # Audit message recorded with the scaling event
    -error(--error)                            # Mark recorded scaling event as an error condition
    -meta(--meta)*: nomad-meta-kv              # Metadata key=value attached to scaling event
    job: nomad-job                             # Registered job ID
    group_or_count?: nomad-group | int         # Task group name (when followed by count) or desired count
    count?: int                                # Desired task group instance count
]

# Validate syntax and driver constraints of a Nomad job file
@example "Validate a job file" "nomad job validate <path_to_file_nomad>"
export extern "nomad job validate" [
    ...nomad-client-flags
    ...nomad-job-var-flags
    -json(--json)                              # Parse input file as JSON job specification
    job_file: nomad-job-spec                   # Path to .nomad.hcl / .nomad file (or - for stdin)
]

# Rolling restart of running allocations or tasks for a Nomad job
export extern "nomad job restart" [
    ...nomad-client-flags
    -all-tasks(--all-tasks)                    # Restart non-main lifecycle sidecar/prestart tasks as well
    -batch-size(--batch-size): string          # Number or percentage of allocations restarted per batch
    -batch-wait(--batch-wait): string          # Wait duration between restart batches
    -group(--group)*: nomad-group              # Restrict rolling restart to specific task groups
    -on-error(--on-error): string@[fail ask ignore] # Behavior if an allocation restart fails
    -reschedule(--reschedule)                  # Stop and reschedule allocations onto fresh nodes instead of in-place
    -task(--task)*: nomad-task                 # Restrict restart to specific tasks
    -yes(--yes)                                # Skip interactive confirmation prompt
    job: nomad-job                             # Registered job ID to restart
]

# Inspect, execute commands in, stream logs from, and control Nomad allocations
export extern "nomad alloc" []

# Execute an interactive or one-shot command inside a running allocation task
export extern "nomad alloc exec" [
    ...nomad-client-flags
    -i(--i)[=]: bool                           # Pass stdin to the remote container/task process
    -t(--t)[=]: bool                           # Allocate a pseudo-TTY for interactive terminal sessions
    -escape(--escape): string                  # Escape character sequence for detaching TTY
    -job(--job)                                # Select a random running allocation belonging to given job ID
    -task(--task): nomad-task                  # Target task name when allocation has multiple tasks
    alloc_or_job: nomad-job                    # Allocation ID prefix (or job ID when -job is set)
    ...command: string@(remote alloc_or_job)   # Command and arguments to execute inside the task
]

# Browse or read files inside an allocation's directory on the client node
export extern "nomad alloc fs" [
    ...nomad-client-flags
    -H(--H)                                    # Format file sizes in human-readable units
    -c(--c): int                               # Byte offset when reading file contents
    -f(--f)                                    # Follow appended file content continuously like tail -f
    -job(--job)                                # Select a random allocation of the given job ID
    -json(--json)                              # Format directory listing as JSON
    -n(--n): int                               # Tail last N bytes of file
    -stat(--stat)                              # Display file metadata stat record instead of contents
    -tail(--tail)                              # Read from end of file rather than beginning
    alloc_or_job: nomad-job                    # Allocation ID prefix (or job ID with -job)
    alloc_path?: string                        # Relative path inside the allocation sandbox
]

# Stream or fetch stdout/stderr logs from a task inside a Nomad allocation
@example "Follow the logs of a specific allocation" "nomad alloc logs <alloc_id>"
export extern "nomad alloc logs" [
    ...nomad-client-flags
    -f(--f)                                    # Follow live log output continuously
    -job(--job)                                # Stream logs from a random allocation of the named job
    -n(--n): int                               # Number of trailing lines/bytes to display with -tail
    -offset(--offset): int                     # Byte offset from start of log file
    -plain(--plain)                            # Omit framing output when streaming raw logs
    -stderr(--stderr)                          # Fetch standard error stream instead of standard output
    -tail(--tail)                              # Show the most recent log output from the end of the stream
    -task(--task): nomad-task                  # Target task name when allocation contains multiple tasks
    alloc_or_job: nomad-job                    # Allocation ID prefix (or job ID with -job)
    task?: nomad-task                          # Optional task name positional
]

# Restart a running allocation or an individual task in place
export extern "nomad alloc restart" [
    ...nomad-client-flags
    -all-tasks(--all-tasks)                    # Restart sidecar/lifecycle tasks in addition to main tasks
    -verbose(--verbose)                        # Display full allocation UUIDs
    alloc_id: string                           # Allocation ID or unique prefix
    task?: nomad-task                          # Optional specific task name to restart
]

# Deliver a POSIX OS signal to a running allocation's tasks
export extern "nomad alloc signal" [
    ...nomad-client-flags
    -s(--s): string@signals                    # Signal name to send (e.g. SIGHUP, SIGTERM, SIGUSR1)
    -verbose(--verbose)                        # Show full UUIDs
    alloc_id: string                           # Allocation ID or unique prefix
    task?: nomad-task                          # Optional specific task name to signal
]

# Display detailed placement, resource utilization, and task events of an allocation
export extern "nomad alloc status" [
    ...nomad-client-flags
    -json(--json)                              # Output allocation status as JSON
    -short(--short)                            # Compact status summary
    -stats(--stats)                            # Include live CPU and memory cgroup utilization metrics
    -verbose(--verbose)                        # Show full UUIDs and extended task event details
    alloc_id?: string                          # Optional allocation ID or prefix (lists all if omitted)
]

# Stop and reschedule a single running allocation onto another placement
export extern "nomad alloc stop" [
    ...nomad-client-flags
    -detach(--detach)                          # Return immediately without waiting for stop completion
    -no-shutdown-delay(--no-shutdown-delay)    # Ignore configured shutdown_delay timers
    -verbose(--verbose)                        # Display full UUIDs
    alloc_id: string                           # Allocation ID or unique prefix
]

# Inspect, drain, manage scheduling eligibility, metadata, and pools of Nomad client nodes
export extern "nomad node" []

# View or modify runtime configuration of a Nomad client node
export extern "nomad node config" [
    ...nomad-client-flags
    -servers(--servers)                        # List or update the Nomad RPC server list known to client
    -update-servers(--update-servers)*: string # Updated server host:port addresses pushed to client
]

# Enable or cancel workload drain mode on a Nomad client node
export extern "nomad node drain" [
    ...nomad-client-flags
    (-enable(--enable) | -disable(--disable))  # Enable or cancel node drain
    -deadline(--deadline): string              # Max grace duration before force-stopping remaining allocations
    -detach(--detach)                          # Return immediately without monitoring allocation migrations
    -force(--force)                            # Immediately force-stop allocations skipping migration grace
    -ignore-system(--ignore-system)            # Leave system batch/service jobs running until final phase
    -keep-ineligible(--keep-ineligible)        # Keep node marked scheduling-ineligible when disabling drain
    -m(--m): string                            # Operator message recorded in node events
    -no-deadline(--no-deadline)                # Wait indefinitely for allocations to finish naturally
    -self(--self)                              # Target the local client node connected to -address
    -yes(--yes)                                # Bypass interactive confirmation prompt
    node_id?: string                           # Client node ID or unique prefix
]

# Toggle whether a Nomad client node is eligible to receive new allocations
export extern "nomad node eligibility" [
    ...nomad-client-flags
    (-enable(--enable) | -disable(--disable))  # Allow or prevent new allocation placements on node
    -m(--m): string                            # Operator audit message recorded on node
    -self(--self)                              # Target the local client node
    node_id?: string                           # Client node ID or unique prefix
]

# Read or dynamically modify client node metadata attributes
export extern "nomad node meta" []

# Dynamically apply or unset metadata key=value pairs on a Nomad client node
export extern "nomad node meta apply" [
    ...nomad-client-flags
    -node-id(--node-id): string                # Target client node ID (defaults to local client agent)
    -unset(--unset)*: string                   # Metadata attribute key to delete
    ...meta_pairs: nomad-meta-kv               # Metadata key=value assignments to set
]

# Read dynamic and static metadata attributes configured on a Nomad client node
export extern "nomad node meta read" [
    ...nomad-client-flags
    -json(--json)                              # Output metadata map as JSON
    node_id?: string                           # Target client node ID (defaults to local client agent)
]

# Manage Nomad node pools for workload isolation and partitioning
export extern "nomad node pool" [
    ...nomad-client-flags
    ...args: string                            # Node pool subcommand (apply, delete, info, init, jobs, list, nodes)
]

# List Nomad client nodes or inspect hardware, drivers, volumes, and allocations of one node
export extern "nomad node status" [
    ...nomad-client-flags
    -allocs(--allocs)                          # Display count of running allocations per node in list view
    -json(--json)                              # Output node records as JSON
    -os(--os)                                  # Include operating system column in node table
    -pools(--pools)                            # Include node pool column in node table
    -self(--self)                              # Inspect the local client node directly
    -short(--short)                            # Compact node summary
    -stats(--stats)                            # Fetch live host CPU, disk, and memory utilization metrics
    -verbose(--verbose)                        # Display full node UUIDs and driver details
    node_id?: string                           # Optional client node ID or unique prefix
]

# Monitor, promote, pause, resume, or fail rolling job deployments
export extern "nomad deployment" []

# Manually mark an active deployment as failed (triggering auto-revert if configured)
export extern "nomad deployment fail" [
    ...nomad-client-flags
    deployment_id: string                      # Deployment UUID or unique prefix
]

# List recent and active Nomad job deployments
export extern "nomad deployment list" [
    ...nomad-client-flags
    -json(--json)                              # Output deployments in JSON format
    -verbose(--verbose)                        # Display full deployment and job UUIDs
]

# Pause an in-progress rolling deployment from placing further updates
export extern "nomad deployment pause" [
    ...nomad-client-flags
    deployment_id: string                      # Deployment UUID or unique prefix
]

# Promote canary allocations of an active deployment to trigger rolling rollout
export extern "nomad deployment promote" [
    ...nomad-client-flags
    -all(--all)[=]: bool                       # Promote all task groups
    -group(--group)*: nomad-group              # Promote specific task group names only
    deployment_id: string                      # Deployment UUID or unique prefix
]

# Resume a previously paused rolling deployment
export extern "nomad deployment resume" [
    ...nomad-client-flags
    deployment_id: string                      # Deployment UUID or unique prefix
]

# Display canary health, placed/healthy task group counts, and status of a deployment
export extern "nomad deployment status" [
    ...nomad-client-flags
    -json(--json)                              # Output deployment details as JSON
    -monitor(--monitor)                        # Stream deployment progress until terminal state
    -verbose(--verbose)                        # Show full UUIDs
    deployment_id?: string                     # Optional deployment UUID or prefix
]

# Unblock a deployment waiting for manual placement promotion
export extern "nomad deployment unblock" [
    ...nomad-client-flags
    deployment_id: string                      # Deployment UUID or unique prefix
]

# Inspect, list, and delete Nomad scheduler evaluations
export extern "nomad eval" []

# Delete blocked or terminal evaluations in bulk (requires operator ACLs)
export extern "nomad eval delete" [
    ...nomad-client-flags
    -filter(--filter): string                  # go-bexpr expression selecting evaluations to delete
    ...eval_ids: string                        # Specific evaluation UUIDs to delete
]

# List recent scheduler evaluations across the Nomad cluster
export extern "nomad eval list" [
    ...nomad-client-flags
    -filter(--filter): string                  # go-bexpr filter expression
    -job(--job): nomad-job                     # Filter evaluations belonging to named job
    -json(--json)                              # Output evaluations as JSON
    -per-page(--per-page): int                 # Number of evaluations returned per page
    -status(--status): string@[blocked pending complete failed canceled] # Filter by evaluation status
    -verbose(--verbose)                        # Show full evaluation UUIDs
]

# Display placement failure diagnostics and status of a scheduler evaluation
export extern "nomad eval status" [
    ...nomad-client-flags
    -json(--json)                              # Output evaluation as JSON
    -monitor(--monitor)                        # Monitor evaluation progress until completion
    -verbose(--verbose)                        # Show full UUIDs
    eval_id: string                            # Evaluation UUID or unique prefix
]

# Create, inspect, list, and delete Nomad workload namespaces
export extern "nomad namespace" []

# Create or update a Nomad namespace from flags or an HCL/JSON spec
export extern "nomad namespace apply" [
    ...nomad-client-flags
    -description(--description): string        # Human-readable description of namespace
    -quota(--quota): string                    # Resource quota specification attached to namespace
    name?: string                              # Namespace name (or omit when passing spec file)
    spec_file?: path                           # Optional HCL or JSON namespace specification file
]

# Delete an empty Nomad namespace
export extern "nomad namespace delete" [
    ...nomad-client-flags
    name: string                               # Namespace name to delete
]

# Output raw JSON representation of a Nomad namespace
export extern "nomad namespace inspect" [
    ...nomad-client-flags
    name: string                               # Namespace name to inspect
]

# List all namespaces in the Nomad cluster
export extern "nomad namespace list" [
    ...nomad-client-flags
    -json(--json)                              # Output namespaces as JSON
]

# Display summary metadata, node pool configuration, and quota of a namespace
export extern "nomad namespace status" [
    ...nomad-client-flags
    -json(--json)                              # Output namespace status as JSON
    name: string                               # Namespace name
]

# Bootstrap and manage Nomad ACL policies, roles, tokens, auth methods, and binding rules
export extern "nomad acl" []

# Bootstrap the Nomad ACL subsystem and obtain the initial management token
export extern "nomad acl bootstrap" [
    ...nomad-client-flags
    -json(--json)                              # Output bootstrapped token as JSON
    secret_file?: path | string@["-"]          # Optional file containing pre-generated root UUID
]

# Manage Nomad ACL policies
export extern "nomad acl policy" [
    ...nomad-client-flags
    ...args: string                            # Policy subcommand (apply, delete, info, list)
]

# Manage Nomad ACL roles
export extern "nomad acl role" [
    ...nomad-client-flags
    ...args: string                            # Role subcommand (create, delete, info, list, update)
]

# Manage Nomad ACL tokens
export extern "nomad acl token" [
    ...nomad-client-flags
    ...args: string                            # Token subcommand (create, delete, info, list, self, update)
]

# Manage Nomad ACL binding rules for JWT/OIDC authentication
export extern "nomad acl binding-rule" [
    ...nomad-client-flags
    ...args: string                            # Binding-rule subcommand (create, delete, info, list, update)
]

# Manage Nomad ACL external OIDC and JWT authentication methods
export extern "nomad acl auth-method" [
    ...nomad-client-flags
    ...args: string                            # Auth-method subcommand (create, delete, info, list, update)
]

# Cluster-level Raft, Autopilot, scheduler, snapshot, and debug operations
export extern "nomad operator" []

# Inspect or modify Nomad server Autopilot settings
export extern "nomad operator autopilot" [
    ...nomad-client-flags
    ...args: string                            # Autopilot subcommand (get-config, set-config, state)
]

# Issue direct authenticated HTTP requests against the Nomad HTTP API
export extern "nomad operator api" [
    ...nomad-client-flags
    -X(--X): string@[GET POST PUT DELETE HEAD] # HTTP method verb
    -H(--H)*: string                           # Custom HTTP header (Key: Value)
    -data(--data): string                      # Request payload string
    api_path: string                           # Nomad HTTP API path (e.g. /v1/jobs)
]

# Inspect low-level BoltDB state on a Nomad client data directory
export extern "nomad operator client-state" [
    ...nomad-client-flags
    ...args: string                            # Client-state inspection arguments
]

# Capture an archive of server/client logs, pprof profiles, and cluster state
export extern "nomad operator debug" [
    ...nomad-client-flags
    -duration(--duration): string              # Profiling capture duration
    -interval(--interval): string              # Metrics collection interval
    -max-nodes(--max-nodes): int               # Limit number of client nodes polled
    -node-id(--node-id): string                # Target specific client node IDs
    -output(--output): directory               # Directory where debug archive is written
    -pprof-duration(--pprof-duration): string  # CPU profile sample window
    -server-id(--server-id): string            # Target specific Nomad server IDs
]

# Manage Serf gossip encryption keyring across Nomad servers
export extern "nomad operator gossip" [
    ...nomad-client-flags
    ...args: string                            # Gossip subcommand (keyring)
]

# Inspect and manage the Nomad Raft consensus quorum
export extern "nomad operator raft" [
    ...nomad-client-flags
    ...args: string                            # Raft subcommand (info, list-peers, logs, remove-peer, state)
]

# Inspect or update Nomad scheduler algorithm (binpack/spread) and preemption configuration
export extern "nomad operator scheduler" [
    ...nomad-client-flags
    ...args: string                            # Scheduler subcommand (get-config, set-config, info)
]

# Save, restore, and inspect atomic Nomad Raft cluster snapshots
export extern "nomad operator snapshot" []

# Inspect metadata of a saved Nomad Raft snapshot archive
export extern "nomad operator snapshot inspect" [
    file: path                                 # Snapshot .snap archive file
]

# Restore a Nomad Raft state snapshot onto the cluster
export extern "nomad operator snapshot restore" [
    ...nomad-client-flags
    file: path                                 # Snapshot .snap archive file to restore
]

# Save an atomic Nomad Raft state snapshot to disk
export extern "nomad operator snapshot save" [
    ...nomad-client-flags
    -stale(--stale)                            # Allow non-leader server to generate snapshot
    file: path                                 # Destination file path for saved .snap archive
]

# Manage Nomad Enterprise resource quotas
export extern "nomad quota" [
    ...nomad-client-flags
    ...args: string                            # Quota subcommand (apply, delete, init, inspect, list, status)
]

# Manage Nomad Enterprise dynamic application sizing recommendations
export extern "nomad recommendation" [
    ...nomad-client-flags
    ...args: string                            # Recommendation subcommand (apply, dismiss, info, list)
]

# Inspect autoscaling policies attached to Nomad jobs and cluster nodes
export extern "nomad scaling" [
    ...nomad-client-flags
    ...args: string                            # Scaling subcommand (policy list, policy info)
]

# Manage Nomad Enterprise Sentinel governance policies
export extern "nomad sentinel" [
    ...nomad-client-flags
    ...args: string                            # Sentinel subcommand (apply, delete, list, read)
]

# Inspect and manage native Nomad service discovery registrations
export extern "nomad service" []

# Deregister a specific native Nomad service registration instance
export extern "nomad service delete" [
    ...nomad-client-flags
    service_name: string                       # Registered Nomad service name
    service_id: string                         # Specific service registration ID
]

# List all healthy/unhealthy instances advertising a native Nomad service
export extern "nomad service info" [
    ...nomad-client-flags
    -json(--json)                              # Output service registrations as JSON
    service_name: string                       # Native Nomad service name to query
]

# List all native Nomad services registered in the target namespace
export extern "nomad service list" [
    ...nomad-client-flags
    -json(--json)                              # Output services as JSON
]

# Trigger Nomad garbage collection and state summary reconciliation
export extern "nomad system" []

# Trigger immediate cluster garbage collection of terminal evaluations, allocations, and nodes
export extern "nomad system gc" [
    ...nomad-client-flags
]

# Reconcile internal state summaries on the Nomad leader
export extern "nomad system reconcile" []

# Reconcile job allocation count summaries across all registered jobs
export extern "nomad system reconcile summaries" [
    ...nomad-client-flags
]

# Generate and inspect Nomad mTLS Certificate Authority and node certificates
export extern "nomad tls" [
    ...args: string                            # TLS subcommand (ca, cert)
]

# Read, write, list, and purge encrypted Nomad Variables (key-value secrets for jobs)
export extern "nomad var" []

# Read an encrypted Nomad Variable item at the given path
export extern "nomad var get" [
    ...nomad-client-flags
    -out(--out): string@[table json hcl template go-template none] # Output format for variable items
    var_path: string                           # Nomad Variable path (e.g. nomad/jobs/web)
]

# Write a starter Nomad Variable specification template file
export extern "nomad var init" [
    -out(--out): string@[hcl json]             # Template syntax to generate
    filename?: path                            # Output filename (defaults to spec.nv.hcl)
]

# List Nomad Variable paths accessible in the target namespace
export extern "nomad var list" [
    ...nomad-client-flags
    -out(--out): string@[table json]           # Output format
    prefix?: string                            # Optional variable path prefix filter
]

# Delete a Nomad Variable stored at the specified path
export extern "nomad var purge" [
    ...nomad-client-flags
    -check-index(--check-index): int           # Enforce ModifyIndex CAS check before deleting
    var_path: string                           # Nomad Variable path to purge
]

# Create or update an encrypted Nomad Variable with key=value items or a spec file
export extern "nomad var put" [
    ...nomad-client-flags
    -check-index(--check-index): int           # Enforce ModifyIndex CAS check (0 = create only)
    -force(--force)                            # Write without CAS read-modify-write check
    -in(--in): string@[hcl json]               # Input specification format when reading from file/stdin
    -out(--out): string@[table json hcl none]  # Output format after storing variable
    var_path_or_spec: string | path            # Nomad Variable path (or spec file / - for stdin)
    ...items: [key: string "=" value: text] # Key=value items stored inside the variable
]

# Create, register, snapshot, detach, and inspect CSI and dynamic host volumes
export extern "nomad volume" []

# Provision a new external storage volume via a CSI controller plugin
export extern "nomad volume create" [
    ...nomad-client-flags
    spec_file: path                            # HCL volume creation specification file
]

# Destroy an external storage volume via its CSI controller plugin
export extern "nomad volume delete" [
    ...nomad-client-flags
    volume_id: string@nomad-volumes.vol_id | string # CSI or dynamic host volume ID to destroy
]

# Remove a registered CSI volume record from Nomad without destroying backing storage
export extern "nomad volume deregister" [
    ...nomad-client-flags
    -force(--force)                            # Force deregistration even if controller cleanup fails
    volume_id: string@nomad-volumes.vol_id | string # CSI volume ID to deregister
]

# Detach an unused CSI volume from a client node
export extern "nomad volume detach" [
    ...nomad-client-flags
    volume_id: string@nomad-volumes.vol_id | string # CSI volume ID
    node_id: string                            # Client node ID holding volume attachment
]

# Generate a sample CSI or host volume HCL specification file
export extern "nomad volume init" [
    -type(--type): string@[csi host]           # Volume specification type to generate
    filename?: path                            # Output filename
]

# Register an existing external CSI storage volume into Nomad
export extern "nomad volume register" [
    ...nomad-client-flags
    spec_file: path                            # HCL CSI volume registration file
]

# Create, list, and delete point-in-time CSI storage volume snapshots
export extern "nomad volume snapshot" [
    ...nomad-client-flags
    ...args: string                            # Snapshot subcommand (create, delete, list)
]

# List registered volumes or inspect claims and attachments of a specific volume
export extern "nomad volume status" [
    ...nomad-client-flags
    -type(--type): string@[csi host]           # Volume subsystem type (default csi)
    -node-id(--node-id): string                # Filter dynamic host volumes by client node ID
    -plugin-id(--plugin-id): string            # Filter CSI volumes by plugin ID
    -json(--json)                              # Output volume records as JSON
    -verbose(--verbose)                        # Display full node and allocation UUIDs
    volume_id?: string@nomad-volumes.vol_id | string # Optional specific volume ID to inspect
]

# Inspect status and healthy node count of CSI storage plugins
export extern "nomad plugin" []

# List registered CSI plugins or inspect controller/node health for one plugin
export extern "nomad plugin status" [
    ...nomad-client-flags
    -type(--type): string@[csi]                # Plugin type filter
    -json(--json)                              # Output plugin status as JSON
    -short(--short)                            # Compact summary output
    -verbose(--verbose)                        # Show full allocation and node UUIDs
    plugin_id?: string                         # Optional CSI plugin ID
]

# Deploy and manage parameterized Nomad Pack templates and registries
export extern "nomad pack" []

# Render and deploy a Nomad Pack application template to the cluster
export extern "nomad pack run" [
    ...nomad-client-flags
    ...nomad-job-var-flags
    -name(--name): string                      # Deployment name identifier
    -registry(--registry): string              # Pack registry name to source pack from
    -ref(--ref): string                        # Git ref or tag of pack in registry
    pack_name: string | directory              # Pack name in registry or path to local pack directory
]

# Preview scheduler diff for a rendered Nomad Pack template
export extern "nomad pack plan" [
    ...nomad-client-flags
    ...nomad-job-var-flags
    -name(--name): string                      # Deployment name identifier
    -registry(--registry): string              # Pack registry name
    -ref(--ref): string                        # Git ref or tag
    pack_name: string | directory              # Pack name or local pack directory
]

# Stop running jobs deployed by a Nomad Pack without purging
export extern "nomad pack stop" [
    ...nomad-client-flags
    -name(--name): string                      # Deployment name identifier
    -global(--global)                          # Stop multiregion pack jobs globally
    -purge(--purge)                            # Purge jobs after stopping
    pack_name: string | directory              # Pack name or local pack directory
]

# Stop and purge all jobs deployed by a Nomad Pack
export extern "nomad pack destroy" [
    ...nomad-client-flags
    -name(--name): string                      # Deployment name identifier
    -global(--global)                          # Destroy multiregion pack jobs globally
    pack_name: string | directory              # Pack name or local pack directory
]

# Render a Nomad Pack's templates locally to stdout or disk
export extern "nomad pack render" [
    ...nomad-job-var-flags
    -name(--name): string                      # Deployment name identifier
    -registry(--registry): string              # Pack registry name
    -ref(--ref): string                        # Git ref or tag
    -to-dir(--to-dir): directory               # Write rendered job files into target directory
    pack_name: string | directory              # Pack name or local pack directory
]

# Display variables, metadata, and README documentation of a Nomad Pack
export extern "nomad pack info" [
    -registry(--registry): string              # Pack registry name
    -ref(--ref): string                        # Git ref or tag
    pack_name: string | directory              # Pack name or local pack directory
]

# List all locally cached Nomad Packs across configured registries
export extern "nomad pack list" [
]

# Query deployment status of jobs managed by Nomad Pack
export extern "nomad pack status" [
    ...nomad-client-flags
    -name(--name): string                      # Filter by deployment name
    pack_name?: string                         # Optional pack name filter
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
