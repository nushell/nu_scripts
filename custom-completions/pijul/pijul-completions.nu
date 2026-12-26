# Completions for Pijul (`pijul`), modeled in Nushell's completion language.

def --wrapped pijul-lines [...args: string]: nothing -> list<string> {
    try {
        let out = ^pijul ...$args | complete
        if $out.exit_code == 0 { $out.stdout | lines | where $it != '' } else { [] }
    } catch { [] }
}

const pijul_output_formats = {
    plaintext: "Human-readable plain text output"
    json: "Structured machine-readable JSON output"
}

const pijul_diff_algorithms = {
    patience: "Patience line-matching diff algorithm"
    histogram: "Histogram diff algorithm"
}

const pijul_project_kinds = {
    rust: "Rust and Cargo .ignore defaults"
    python: "Python and virtualenv .ignore defaults"
    node: "Node.js and npm .ignore defaults"
    c: "C/C++ build artifact .ignore defaults"
    go: "Go module .ignore defaults"
}

# Channels in the current Pijul repository
@refresh 10sec --watch [.pijul/pristine]
def pijul-channels []: nothing -> table<value: string, description: string> {
    pijul-lines channel
    | each {|l|
        let active = ($l starts-with '*')
        let name = ($l | str replace --regex '^\*\s*' '' | str trim)
        {value: $name, description: (if $active { 'Current channel' } else { 'Channel' })}
    }
    | where value != ''
}

# Change hashes recorded on the current channel
@refresh 15sec --watch [.pijul/pristine .pijul/changes]
def pijul-changes []: nothing -> list<string> {
    pijul-lines log --hash-only --limit 100
}

# Merkle state identifiers from the current channel log
@refresh 30sec --watch [.pijul/pristine]
def pijul-states []: nothing -> list<string> {
    pijul-lines log --state --limit 50
    | parse --regex '^\s*State:\s*(?<state>\S+)'
    | get state
}

# Configured remote repositories
@refresh 30sec --watch [.pijul/config .pijul/pristine]
def pijul-remotes []: nothing -> table<value: string, description: string> {
    pijul-lines remote
    | parse --regex '^\s*(?<value>[^:\s]+)(?::\s*(?<description>.*))?$'
    | each {|r| {value: ($r.value | str trim), description: ($r.description | default 'Remote' | str trim)} }
}

# Saved local signing identities
@refresh 1min
def pijul-identities []: nothing -> list<string> {
    pijul-lines identity list
    | parse --regex '^(?<name>[A-Za-z0-9_.-]+)'
    | get name
}

# Compressed state tags in the repository
@refresh 30sec --watch [.pijul/tags .pijul/pristine]
def pijul-tags []: nothing -> list<string> {
    pijul-lines tag
    | parse --regex '^\s*State\s+(?<hash>[A-Z0-9]+)'
    | get hash
}

# Files tracked in the Pijul working tree
@refresh 15sec --watch [.pijul/pristine]
def pijul-tracked-files []: nothing -> list<string> {
    pijul-lines list
}

# Repository path option
type pijul-repo-flags = (
    --repository: directory                    # Operate on repository at PATH
)

# Repository and channel options
type pijul-channel-flags = (
    ...pijul-repo-flags
    --channel: string@pijul-channels           # Operate on CHANNEL instead of current
)

# Change header metadata options
type pijul-header-flags = (
    --message(-m): string                      # Set primary change message summary
    --description: string                      # Set extended change description body
    --author: string                           # Override change author field
    --timestamp: string                        # Override change RFC3339 timestamp
    --identity: string@pijul-identities        # Signing identity name to use
)

# Sound and fast distributed version control based on patch theory
@global [--config --help]
@prefix
export extern pijul [
    --config*: [key: string "=" val: text]     # Override config value as key=value
    --help(-h)                                 # Print help information
    --version(-V)                              # Print Pijul version
]

# Add paths to the internal tracked file tree
export extern "pijul add" [
    --recursive(-r)                            # Add directories recursively
    --force(-f)                                # Add paths even if matching ignore rules
    --salt: int                                # Optional internal path salt
    ...pijul-repo-flags
    --
    ...paths: path
]

# Apply one or more changes to a channel
export extern "pijul apply" [
    --deps-only                                # Apply only dependencies of single change
    ...pijul-channel-flags
    ...changes: string@pijul-changes           # Change hashes (or stdin if omitted)
]

# Create a `.tar.gz` archive of a channel or state
export extern "pijul archive" [
    --remote: string@pijul-remotes             # Ask remote server to build archive
    -k                                         # Skip HTTPS certificate verification
    --state: string@pijul-states               # Archive repository at specific state
    --change*: string@pijul-changes            # Apply extra changes before archiving
    --prefix: string                           # Path prefix prepended inside archive
    --umask: string                            # Octal file permission umask
    -o: path                                   # Output archive filename
    ...pijul-channel-flags
]

# Inspect the contents and dependencies of a particular change
export extern "pijul change" [
    --context                                  # Emit structured JSON palimpsest in context
    ...pijul-repo-flags
    hash?: string@pijul-changes                # Change hash or unambiguous prefix
]

# List or manage repository channels
export extern "pijul channel" [
    ...pijul-repo-flags
]

# Delete an existing non-current channel
export extern "pijul channel delete" [
    ...pijul-repo-flags
    delete: string@pijul-channels              # Channel to delete
]

# Create a new empty channel
export extern "pijul channel new" [
    --empty                                    # Initialize channel with zero changes
    ...pijul-repo-flags
    name: string                               # New channel name
]

# Rename an existing channel
export extern "pijul channel rename" [
    ...pijul-repo-flags
    from: string@pijul-channels                # Channel to rename (or new name)
    to?: string                                # New channel name
]

# Switch the working copy to another channel
export extern "pijul channel switch" [
    ...pijul-repo-flags
    to?: string@pijul-channels                 # Target channel name
]

# Authenticate interactively against an HTTP Pijul server
export extern "pijul client" [
    url: string                                # Server URL to authenticate with
]

# Clone an existing Pijul repository
@at-most-one [--change --state]
export extern "pijul clone" [
    --channel: string                          # Remote channel to clone (default: main)
    --change: string                           # Clone single change and its dependencies
    --state: string                            # Clone repository up to specific state
    --path*: string                            # Partial clone restricted to path(s)
    --into: directory                          # Import into subdirectory of current repo
    -k                                         # Skip HTTPS certificate verification
    remote: string                             # Remote URL, SSH target, or local path
    path?: directory                           # Destination directory
    salt?: int                                 # Optional path salt
]

# Generate shell completion scripts
export extern "pijul completion" []

# Generate Bash completion script
export extern "pijul completion bash" []

# Generate Elvish completion script
export extern "pijul completion elvish" []

# Generate Fish completion script
export extern "pijul completion fish" []

# Generate PowerShell completion script
export extern "pijul completion powershell" []

# Generate Zsh completion script
export extern "pijul completion zsh" []

# Show which change last modified each line of a tracked file
export extern "pijul credit" [
    --output-format: string@$pijul_output_formats  # Plaintext or JSON attribution output
    ...pijul-channel-flags
    file: string@pijul-tracked-files           # Tracked file to annotate
]

# Dump internal graph and Sanakirja B-tree debugging state
export extern "pijul debug" [
    --sanakirja-only                           # Inspect Sanakirja database pages only
    ...pijul-channel-flags
    root?: string                              # Optional sub-root path
]

# List the transitive closure of reverse change dependencies
export extern "pijul dependents" [
    ...pijul-repo-flags
    hash?: string@pijul-changes                # Base change hash or prefix
]

# Show unrecorded differences in the working copy
export extern "pijul diff" [
    --output-format: string@$pijul_output_formats  # Plaintext or JSON diff output
    --json                                     # Emit JSON diff (alias of --output-format)
    --context                                  # Show inline JSON palimpsest over full file
    --short(-s)                                # Show compact file-level summary
    --untracked(-u)                            # Include untracked files in summary
    --algorithm: string@$pijul_diff_algorithms # Line-diffing algorithm
    ...pijul-channel-flags
    --
    ...prefixes: path
]

# Generate man pages or Markdown command documentation
export extern "pijul docgen" []

# Generate troff `.1` man pages into directory
export extern "pijul docgen man" [
    outdir: directory                          # Output directory for man pages
]

# Generate Markdown reference pages into directory
export extern "pijul docgen markdown" [
    outdir: directory                          # Output directory for Markdown files
]

# Create a new channel forked from current channel, state, or change
@at-most-one [--state --channel --change]
export extern "pijul fork" [
    --state: string@pijul-states               # Fork from specific Merkle state
    --channel: string@pijul-channels           # Source channel to fork from
    --change: string@pijul-changes             # Apply single change onto new channel
    ...pijul-repo-flags
    to: string                                 # Name for the new channel
]

# Import a Git repository into Pijul
export extern "pijul git" [
    --stats: path                              # Write import timing statistics to file
    git_path?: directory                       # Source Git repository path
    pijul_path?: directory                     # Destination Pijul repository path
]

# Manage shared repository hooks declared in `pijul.toml`
export extern "pijul hooks" [
    ...pijul-repo-flags
]

# Show shared and personal hooks and their approval status
export extern "pijul hooks show(status)" [
    ...pijul-repo-flags
]

# Approve shared hooks in `pijul.toml` to run on `pijul record`
export extern "pijul hooks approve" [
    ...pijul-repo-flags
]

# Revoke approval of shared repository hooks
export extern "pijul hooks revoke" [
    ...pijul-repo-flags
]

# Mint an HTTP bearer token for a Nest using your SSH key
export extern "pijul http-token" [
    --identity: string@pijul-identities        # Signing identity to authenticate with
    remote?: string@pijul-remotes              # Target HTTP remote name or URL
]

# Manage user cryptographic signing identities and keys
export extern "pijul identity(id key)" [
    --no-cert-check(-k)                        # Skip TLS certificate verification
    ...pijul-repo-flags
]

# Create a new Pijul signing identity
export extern "pijul identity new(generate)" [
    --no-link                                  # Do not link keys with remote server
    --username: string                         # Remote account username
    --remote: string                           # Default remote host
    --display-name: string                     # Full author display name
    --email: string                            # Author email address
    --expiry: string                           # Key expiration timestamp
    --no-cert-check(-k)                        # Skip TLS certificate verification
    ...pijul-repo-flags
    name?: string                              # Local identity profile name
]

# Migrate or repair on-disk identity storage
export extern "pijul identity repair" [
    --no-cert-check(-k)                        # Skip TLS certificate verification
    ...pijul-repo-flags
]

# Prove ownership of a local identity to a remote server
export extern "pijul identity prove" [
    --name: string@pijul-identities            # Local identity name to prove
    --no-cert-check(-k)                        # Skip TLS certificate verification
    ...pijul-repo-flags
    server?: string@pijul-remotes              # Remote server hostname or URL
]

# List all valid signing identities on disk
export extern "pijul identity list" [
    --no-cert-check(-k)                        # Skip TLS certificate verification
    ...pijul-repo-flags
]

# Edit an existing signing identity
export extern "pijul identity edit" [
    --no-link                                  # Do not link keys with remote server
    --username: string                         # Updated remote username
    --remote: string                           # Updated default remote
    --display-name: string                     # Updated display name
    --email: string                            # Updated email address
    --new-name: string                         # Rename identity profile
    --expiry: string                           # Updated key expiry timestamp
    --no-cert-check(-k)                        # Skip TLS certificate verification
    ...pijul-repo-flags
    old_name?: string@pijul-identities         # Existing identity name to edit
]

# Delete a signing identity from disk
export extern "pijul identity remove(rm)" [
    --name: string@pijul-identities            # Identity name to remove
    --no-cert-check(-k)                        # Skip TLS certificate verification
    ...pijul-repo-flags
]

# Initialize an empty Pijul repository
export extern "pijul init" [
    --channel: string                          # Initial channel name (default: main)
    --kind(-k): string@$pijul_project_kinds    # Populate .ignore for project kind
    path?: directory                           # Directory to initialize
]

# List files currently tracked by Pijul
export extern "pijul list(ls)" [
    ...pijul-repo-flags
]

# Show the log of recorded changes on a channel
@at-most-one [--hash-only --files]
export extern "pijul log" [
    --hash-only                                # Print change hashes only
    --state                                    # Include Merkle state identifiers
    --description                              # Include full multi-line descriptions
    --files                                    # List files touched by each change
    --offset: int                              # Skip the first N log entries
    --limit: int                               # Show at most N log entries
    --output-format: string@$pijul_output_formats  # Plaintext or JSON log output
    ...pijul-channel-flags
    --
    ...filters: string@pijul-tracked-files
]

# Move or rename paths in the working copy and internal tree
export extern "pijul move(mv)" [
    --salt: int                                # Optional internal path salt
    ...pijul-repo-flags
    --
    ...paths: path
]

# Internal SSH wire protocol server endpoint
export extern "pijul protocol" [
    --version: int                             # Wire protocol version number
    ...pijul-repo-flags
]

# Pull changes from a remote upstream or local channel
export extern "pijul pull" [
    --to-channel: string@pijul-channels        # Destination local channel
    --all(-a)                                  # Pull all available changes without editor
    --no-notify                                # Do not open editor for remote unrecords
    --json                                     # Emit resulting conflicts as JSON
    -k                                         # Skip HTTPS certificate verification
    --complete                                 # Download full change file contents
    --path*: path                              # Restrict pull to changes touching path
    --from-channel: string                     # Source channel on remote
    --dry-run                                  # Print pullable change hashes only
    ...pijul-repo-flags
    from?: string@pijul-remotes                # Source remote name, URL, or path
    --
    ...changes: string@pijul-changes
]

# Push local changes to a remote upstream
export extern "pijul push" [
    --from-channel: string@pijul-channels      # Local source channel to push from
    --all(-a)                                  # Push all changes without opening editor
    -k                                         # Skip HTTPS certificate verification
    --no-notify                                # Suppress interactive remote notice
    --path*: path                              # Push only changes touching path
    --to-channel: string                       # Target channel on remote
    --dry-run                                  # Print pushable change hashes only
    ...pijul-repo-flags
    to?: string@pijul-remotes                  # Destination remote name, URL, or path
    --
    ...changes: string@pijul-changes
]

# Record working copy modifications into a new or amended change
@at-most-one [--split-per-root --amend]
@at-most-one [--split-per-root --force]
@at-most-one [--from-change --all]
export extern "pijul record" [
    --all(-a)                                  # Record all changed hunks non-interactively
    --split-per-root                           # Split into one commuting change per sub-root
    --force                                    # Allow single change across multiple sub-roots
    --accept-conflict-markers                  # Permit literal conflict markers in files
    --amend?: string@pijul-changes             # Amend latest or specified change hash
    --algorithm: string@$pijul_diff_algorithms # Diff algorithm for change calculation
    --from-change: path                        # Non-interactively record change text file
    ...pijul-channel-flags
    ...pijul-header-flags
    --
    ...prefixes: path
]

# List or manage remote repository associations
export extern "pijul remote" [
    ...pijul-repo-flags
]

# Set the default remote for push and pull
export extern "pijul remote default" [
    ...pijul-repo-flags
    remote: string@pijul-remotes               # Remote name or URL
]

# Delete a saved remote association
@at-most-one [--exact --flood]
export extern "pijul remote delete" [
    --exact(-1)                                # Delete strictly the named datum or ID
    --flood                                    # Delete all linked names and database IDs
    ...pijul-repo-flags
    remote: string@pijul-remotes               # Remote name or ID to remove
]

# Remove paths from the tree of tracked files
export extern "pijul remove(rm)" [
    ...pijul-repo-flags
    --
    ...paths: string@pijul-tracked-files
]

# Replay a `.pijul/replay.log` trace against a repository
export extern "pijul replay" [
    --log: path                                # Path to replay.log file
    --count(-n): int                           # Execute only the first N logged steps
    ...pijul-repo-flags
]

# Reset working copy files to the last recorded state on channel
export extern "pijul reset" [
    --channel: string@pijul-channels           # Switch and reset to specified channel
    --dry-run                                  # Write pristine single file to stdout
    ...pijul-repo-flags
    --
    ...files: path
]

# Replace several changes on a channel with a single squashed change
@requires [--remote-channel] [--remote]
@requires [-k] [--remote]
export extern "pijul squash" [
    --channel: string@pijul-channels           # Squash changes on specified channel
    --force                                    # Allow spanning multiple sub-roots
    --remote?: string@pijul-remotes            # Squash all local changes absent on remote
    --remote-channel: string                   # Remote channel to compare with --remote
    -k                                         # Skip HTTPS certificate check for --remote
    ...pijul-repo-flags
    ...pijul-header-flags
    ...change_ids: string@pijul-changes
]

# Show a brief overview of working copy modifications and conflicts
export extern "pijul status" [
    --output-format: string@$pijul_output_formats  # Plaintext or JSON status summary
    ...pijul-channel-flags
    --
    ...prefixes: path
]

# Manage compressed state tags
export extern "pijul tag" [
    ...pijul-repo-flags
]

# Check out a tag into a new channel
export extern "pijul tag checkout" [
    --to-channel: string                       # Name of channel to create from tag
    ...pijul-repo-flags
    tag: string@pijul-tags                     # Tag state hash to check out
]

# Create a compressed state tag for the current channel state
export extern "pijul tag create" [
    ...pijul-channel-flags
    ...pijul-header-flags
]

# Delete a state tag from the channel
export extern "pijul tag delete" [
    ...pijul-channel-flags
    tag: string@pijul-tags                     # Tag state hash to delete
]

# Reset the working copy directly to a tagged state
export extern "pijul tag reset" [
    ...pijul-repo-flags
    tag: string@pijul-tags                     # Tag state hash to reset to
]

# Remove recorded changes from a channel log
export extern "pijul unrecord" [
    --channel: string@pijul-channels           # Channel to unrecord changes from
    --reset                                    # Also revert unrecorded changes in files
    --show-changes: int                        # Number of recent changes in editor picker
    ...pijul-repo-flags
    ...change_ids: string@pijul-changes
]
