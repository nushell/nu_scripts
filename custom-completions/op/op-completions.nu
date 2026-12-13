# Completions for op (the 1Password CLI), written in the completion language.
#
# Accounts, vaults, items, users, groups, documents and plugins come from op's own JSON output,
# but only while a session is signed in (`op whoami`): completing never asks you to sign in or
# unlock. Set OP_ACCOUNT when you use several accounts. Secret references are typed
# `op://VAULT/ITEM/[SECTION/]FIELD[?QUERY]`, the item narrowing to the vault written before it.

# op's JSON output for `args`, or nothing when no session is signed in or op fails.
def --wrapped op-json [...args: string]: nothing -> list<any> {
    try {
        if (^op whoami --format json | complete).exit_code != 0 { return [] }
        let out = ^op ...$args --format json | complete
        if $out.exit_code == 0 { $out.stdout | from json } else { [] }
    } catch { [] }
}

# The accounts op is set up for.
@refresh 1min
export def op-account []: nothing -> table<value: string, description: string> {
    op-json account list | each {|a| {value: ($a.shorthand? | default $a.account_uuid), description: $a.email} }
}

# The vaults.
@refresh 30sec
export def op-vault []: nothing -> table<value: string, description: string> {
    op-json vault list | each {|v| {value: $v.name, description: $v.id} }
}

# The groups.
@refresh 1min
export def op-group []: nothing -> table<value: string, description: string> {
    op-json group list | each {|g| {value: $g.name, description: ($"($g.state? | default '') ($g.description? | default '')" | str trim)} }
}

# The Connect servers.
@refresh 1min
export def op-server []: nothing -> table<value: string, description: string> {
    op-json connect server list | each {|s| {value: $s.name, description: $s.id} }
}

# The users, by email.
@refresh 1min
export def op-user []: nothing -> table<value: string, description: string> {
    op-json user list | each {|u| {value: $u.email, description: $"($u.name) \(($u.type), ($u.state)\)"} }
}

# The items, by title, with the `vault` that holds them.
@refresh 30sec
export def op-item []: nothing -> table<item: string, vault: string, description: string> {
    op-json item list | each {|i|
        let v = $i.vault.name? | default ''
        {item: $i.title, vault: $v, description: $"($i.category) in ($v)"}
    }
}

# The documents, by title, with the `vault` that holds them.
@refresh 30sec
export def op-document []: nothing -> table<doc: string, vault: string, description: string> {
    op-json document list | each {|d|
        let v = $d.vault?.name? | default ''
        {doc: $d.title, vault: $v, description: $d.id}
    }
}

# The tags used by the items.
@refresh 30sec
export def op-tag []: nothing -> list<string> {
    op-json item list | get --optional tags | flatten | compact | uniq | sort
}

# The shell plugins that are set up, and their executables.
@refresh 1min
export def op-plugins []: nothing -> table<name: string, executable: string> {
    op-json plugin list | each {|p| {name: $p.plugin_name, executable: $p.executable} } | uniq
}

# The fields items of the built-in categories have.
const op_fields = {
    username: "Login, server and database username"
    password: "Login, server and database password"
    "one-time password": "One-time password (TOTP)"
    credential: "API credential"
    notesPlain: "The item's notes"
    "public key": "SSH public key"
    "private key": "SSH private key"
    fingerprint: "SSH key fingerprint"
    hostname: "Server or database host"
    port: "Server or database port"
    database: "Database name"
    url: "Server URL"
}

# The types of item fields, as `[section.]field[type]=value` assignments write them.
const op_field_types = {
    text: "Text (default)"
    password: "Concealed text"
    email: "Email address"
    url: "URL"
    date: "Date (YYYY-MM-DD)"
    monthYear: "Month and year (YYYYMM)"
    phone: "Phone number"
    otp: "One-time password URI (otpauth://)"
    file: "File attachment, from a path"
    delete: "Remove the field (op item edit)"
}

# The common field names. A command, not the constant itself, so that a field of any other name
# still reads: a constant's values are the only ones a word may have.
def op-fields []: nothing -> table<value: string, description: string> {
    $op_fields | transpose value description
}

const op_categories = [
    "API Credential" "Bank Account" "Credit Card" Database Document "Driver License" "Email Account"
    Identity Login Membership "Outdoor License" Passport Password "Reward Program" "Secure Note" Server
    "Social Security Number" "Software License" "SSH Key" "Wireless Router"
]

const op_vault_icons = [
    airplane application art-supplies bankers-box brown-briefcase brown-gate buildings cabin castle
    circle-of-dots coffee color-wheel curtained-window document doughnut fence galaxy gears globe
    green-backpack green-gem handshake heart-with-monitor house id-card jet large-ship luggage plant
    porthole puzzle rainbow record round-door sandals scales screwdriver shop tall-window
    treasure-chest vault-door vehicle wallet wrench
]

const op_vault_permissions = {
    read_items: "Read items in vault"
    write_items: "Create and edit items (requires read_items)"
    share_items: "Share items from vault (requires read_items)"
}

const op_permissions = {
    allow_viewing: "View, copy, and inspect item history"
    allow_editing: "Create, edit, archive, delete, import, export, share, and print"
    allow_managing: "Manage vault access and settings"
    view_items: "View items (1Password Business)"
    view_and_copy_passwords: "View and copy passwords (1Password Business)"
    view_item_history: "View item history (1Password Business)"
    create_items: "Create items (1Password Business)"
    edit_items: "Edit items (1Password Business)"
    archive_items: "Archive items (1Password Business)"
    delete_items: "Delete items (1Password Business)"
    import_items: "Import items (1Password Business)"
    export_items: "Export items (1Password Business)"
    copy_and_share_items: "Copy and share items (1Password Business)"
    print_items: "Print items (1Password Business)"
    manage_vault: "Manage vault (1Password Business)"
}

const op_features = [signinattempts itemusages auditevents]

const op_durations = {
    "30m": "30 minutes"
    "1h": "1 hour"
    "12h": "12 hours"
    "1d": "1 day"
    "7d": "7 days"
    "2w": "2 weeks"
    "30d": "30 days"
}

const op_file_modes = ["0600" "0640" "0644" "0400"]

# A password recipe: character sets and a length, comma-separated (`letters,digits,32`).
type op-password-recipe = list<string@[letters digits symbols 8 12 16 20 24 32 40 48 64]>

# A vault grant: `VAULT[:PERMISSION,…]`.
type op-vault-grant = [vault: string@op-vault (":" permissions: list<string@$op_vault_permissions>)?]

# The query of a secret reference: `?attribute=otp` or `?ssh-format=openssh`.
type op-ref-query = ["attribute=" attr: string@[otp]]
                  | ["ssh-format=" fmt: string@[openssh]]

# A secret reference: `op://VAULT/ITEM/[SECTION/]FIELD[?QUERY]`.
type op-reference = [
    "op://"
    vault: string@op-vault
    "/"
    item: string@op-item.item
    "/"
    (section: text "/")?
    field: string@op-fields
    ("?" op-ref-query)?
]

# A field assignment of `op item create` and `edit`: `[SECTION.]FIELD[TYPE]=VALUE`.
type op-assignment = [(section: string ".")? field: string@op-fields ("[" type: string@$op_field_types "]")? ("=" value: text)?]

# --- op ------------------------------------------------------------------------------------------

# Print help or the version.
export extern op [
    (
        --help(-h)       # Show help
        | --version(-v)  # Show op's version
    )
]

# 1Password CLI brings 1Password to your terminal.
@global [--account --cache --config --debug --encoding --format --iso-timestamps --no-color --session --help]
export extern op [
    --account: string@op-account              # Account shorthand, sign-in address, account ID or user ID (or OP_ACCOUNT)
    --cache[=]: bool                          # Store and use cached information (default: true)
    --config: directory                       # Use this configuration directory
    --debug                                   # Enable debug mode (or OP_DEBUG)
    --encoding: string@[UTF-8 SHIFT_JIS gbk]  # Character encoding (default: UTF-8)
    --format: string@[human-readable json]    # Output format (default: human-readable, or OP_FORMAT)
    --iso-timestamps                          # Format timestamps as ISO 8601 / RFC 3339
    --no-color                                # Print output without color
    --session: string                         # Authenticate with this session token
    --help(-h)                                # Show help
]

# --- op account -----------------------------------------------------------------------------------

# Manage locally configured 1Password accounts.
export extern "op account" []

# Add a 1Password account to sign in to on this device.
export extern "op account add" [
    --address: string    # Sign-in address (e.g. my.1password.com)
    --email: string      # Account email address
    --raw                     # Return only the session token when combined with --signin
    --secret-key: string # 1Password Secret Key (or set OP_SECRET_KEY)
    --shorthand: string  # Custom account shorthand
    --signin                  # Sign in immediately after adding the account
]

# Get details about your authenticated 1Password account.
export extern "op account get" []

# List accounts and users configured on this device.
export extern "op account list(ls)" []

# Remove a 1Password account configuration from this device.
export extern "op account forget" [
    --all                         # Forget all configured accounts
    account?: string@op-account   # Account shorthand, address, or ID to forget
]

# --- op completion --------------------------------------------------------------------------------

# Generate shell completion scripts.
export extern "op completion" [
    shell: string@[bash zsh fish powershell]  # Target shell
]

# --- op connect -----------------------------------------------------------------------------------

# Manage 1Password Connect server instances and tokens.
export extern "op connect" []

# Manage group access to Secrets Automation.
export extern "op connect group" []

# Grant a group access to manage Secrets Automation.
export extern "op connect group grant" [
    (
        --all-servers                # Grant access to all current and future Connect servers
        | --server: string@op-server # Target Connect server
    )?
    --group: string@op-group         # Group to grant access to
]

# Revoke a group's access to manage Secrets Automation.
export extern "op connect group revoke" [
    (
        --all-servers                # Revoke access across all Connect servers
        | --server: string@op-server # Target Connect server
    )?
    --group: string@op-group         # Group to revoke access from
]

# Manage 1Password Connect servers.
export extern "op connect server" []

# Register a new 1Password Connect server and write `1password-credentials.json`.
export extern "op connect server create" [
    --force(-f)                       # Overwrite existing credentials file without prompting
    --vaults: list<string@op-vault>   # Grant the Connect server access to these vaults
    name: string                 # Connect server display name
]

# Get details about a Connect server.
export extern "op connect server get" [
    server?: string@op-server  # Connect server name, ID, or `-` for stdin
]

# Rename a Connect server.
export extern "op connect server edit" [
    --name: string       # New name for the Connect server
    server: string@op-server  # Connect server name or ID
]

# Remove a Connect server.
export extern "op connect server delete(rm remove)" [
    server?: string@op-server  # Connect server name, ID, or `-` for stdin
]

# List Connect servers in the account.
export extern "op connect server list(ls)" []

# Manage Connect server access tokens.
export extern "op connect token" []

# Issue a new bearer token for a 1Password Connect server.
export extern "op connect token create" [
    --expires-in: string@$op_durations  # How long the token is valid
    --server: string@op-server          # Target Connect server
    --vault: list<string@op-vault>      # Vaults accessible with this token
    name: string                   # Token name
]

# Rename a Connect server token.
export extern "op connect token edit" [
    --name: string         # New token name
    --server: string@op-server  # Restrict lookup to this Connect server
    token: string          # Token name or ID
]

# Revoke a Connect server token.
export extern "op connect token delete(rm remove)" [
    --server: string@op-server  # Restrict lookup to this Connect server
    token: string          # Token name or ID
]

# List tokens issued for Connect servers.
export extern "op connect token list(ls)" [
    --server: string@op-server  # Only list tokens for this Connect server
]

# Manage Connect server vault access.
export extern "op connect vault" []

# Grant a Connect server access to a vault.
export extern "op connect vault grant" [
    --server: string@op-server  # Connect server to grant access to
    --vault: string@op-vault    # Vault to grant access to
]

# Revoke a Connect server's access to a vault.
export extern "op connect vault revoke" [
    --server: string@op-server  # Connect server to revoke access from
    --vault: string@op-vault    # Vault to revoke access from
]

# --- op document ----------------------------------------------------------------------------------

# Perform CRUD operations on Document items in your vaults.
export extern "op document" []

# Upload and create a Document item.
export extern "op document create" [
    --file-name: string     # Stored filename metadata
    --tags: list<string@op-tag>  # Comma-separated item tags
    --title: string         # Document item title
    --vault: string@op-vault     # Destination vault [default: Private]
    file?: path                  # Input file path (omit or `-` for stdin)
]

# Download a Document item.
export extern "op document get" [
    --file-mode: string@$op_file_modes  # Mode of the --out-file file (default: 0600)
    --force                             # Overwrite output file or print binary data to terminal
    --include-archive                   # Search archived documents too
    --out-file(-o): path                # Save document to path instead of stdout
    --vault: string@op-vault            # Look up document in this vault
    doc: string@op-document.doc         # Document title or ID
]

# Replace the file or metadata of a Document item.
export extern "op document edit" [
    --file-name: string     # Updated filename metadata
    --tags: list<string@op-tag>  # Updated comma-separated tags
    --title: string         # Updated document title
    --vault: string@op-vault     # Look up document in this vault
    doc: string@op-document.doc  # Document title or ID
    file?: path                  # Replacement file path (or `-` for stdin)
]

# Permanently delete or archive a Document item.
export extern "op document delete(rm remove)" [
    --archive                     # Move document to the Archive instead of deleting permanently
    --vault: string@op-vault      # Look up document in this vault
    doc?: string@op-document.doc  # Document title, ID, or `-` for stdin
]

# List Document items.
export extern "op document list(ls)" [
    --include-archive         # Include archived Document items
    --vault: string@op-vault  # Only list documents in this vault
]

# --- op environment -------------------------------------------------------------------------------

# Manage 1Password Developer Environments.
export extern "op environment" []

# Read environment variables from a 1Password Environment.
export extern "op environment read" [
    environment: string  # Environment ID
]

# --- op events-api --------------------------------------------------------------------------------

# Manage Events API integration tokens.
export extern "op events-api" []

# Create an Events API integration token.
export extern "op events-api create" [
    --expires-in: string@$op_durations     # How long the token is valid
    --features: list<string@$op_features>  # Events the token can read
    name: string                      # Integration token name
]

# --- op group -------------------------------------------------------------------------------------

# Manage user groups in your 1Password account.
export extern "op group" []

# Create a new group.
export extern "op group create" [
    --description: string  # Group description
    name: string           # Group name
]

# Get details about a group.
export extern "op group get" [
    group?: string@op-group  # Group name, ID, or `-` for stdin
]

# Edit a group's name or description.
export extern "op group edit" [
    --description: string  # New group description
    --name: string         # New group name
    group?: string@op-group     # Group name, ID, or `-` for stdin
]

# Delete a group.
export extern "op group delete(rm remove)" [
    group?: string@op-group  # Group name, ID, or `-` for stdin
]

# List groups in the account.
export extern "op group list(ls)" [
    --user: string@op-user    # Only list groups this user belongs to
    --vault: string@op-vault  # Only list groups with direct access to this vault
]

# Manage user membership in groups.
export extern "op group user" []

# Add a user to a group.
export extern "op group user grant" [
    --group: string@op-group         # Target group
    --role: string@[member manager]  # Group role [default: member]
    --user: string@op-user           # User to add
]

# Remove a user from a group.
export extern "op group user revoke" [
    --group: string@op-group  # Target group
    --user: string@op-user    # User to remove
]

# List users belonging to a group.
export extern "op group user list(ls)" [
    group: string@op-group  # Group name or ID
]

# --- op inject ------------------------------------------------------------------------------------

# Resolve `op://` secret references inside a template file or stdin stream.
@example "Read secret references from a file and save plaintext secrets to a file" "op inject --in-file <path_to_input_file> --out-file <path_to_output_file>"
export extern "op inject" [
    --file-mode: string@$op_file_modes  # Mode of the --out-file file (default: 0600)
    --force(-f)                         # Overwrite existing output file without prompting
    --in-file(-i): path                 # Input template file path [default: stdin]
    --out-file(-o): path                # Output file path [default: stdout]
]

# --- op item --------------------------------------------------------------------------------------

# Perform CRUD operations on items in your 1Password vaults.
export extern "op item" []

# Create a new vault item.
@example "Create a new item with a category in the default vault" "op item create --category <category_name>"
export extern "op item create" [
    --category: string@$op_categories                                  # Item category
    --dry-run                                                          # Preview resulting item without saving
    --favorite                                                         # Mark item as a favorite
    (
        --generate-password[=]: op-password-recipe                     # Generate a random password (`letters,digits,32`)
        | --template: path                                             # Path to JSON item template
    )?
    --ssh-generate-key[=]: string@[ed25519 rsa rsa2048 rsa3072 rsa4096]  # Generate an SSH key pair
    --tags: list<string@op-tag>                                        # Comma-separated tags
    --title: string                                               # Item title
    --url: string                                                 # Associated website URL
    --vault: string@op-vault                                           # Destination vault [default: Private]
    ...assignment: op-assignment                                  # A field: [SECTION.]FIELD[TYPE]=VALUE
]

# Retrieve an item's details, fields, OTP, or share link.
@example "Print item details in JSON format" "op item get <item_name> --format json"
export extern "op item get" [
    (
        --fields: string     # Comma-separated field selectors (`label=...`, `type=...`)
        | --otp                   # Output primary current TOTP code
        | --share-link            # Output a shareable item link
    )?
    --include-archive             # Search archived items as well
    --reveal                      # Reveal concealed fields in human-readable output
    --vault: string@op-vault      # Look up item in this vault
    item?: string@op-item.item    # Item title, ID, share link, or `-` for stdin
]

# Edit an existing vault item.
export extern "op item edit" [
    --dry-run                                       # Preview updated item without saving
    --favorite: string@["true" "false"]             # Whether the item is a favorite
    (
        --generate-password[=]: op-password-recipe  # Regenerate item password
        | --template: path                          # Path to JSON item template
    )?
    --tags: list<string@op-tag>                     # Replace item tags (empty clears tags)
    --title: string                            # New item title
    --url: string                              # New website URL
    --vault: string@op-vault                        # Vault containing the item
    item: string@op-item.item                       # Item title, ID, or share link
    ...assignment: op-assignment               # A field: [SECTION.]FIELD[TYPE]=VALUE, or FIELD[delete]
]

# Permanently delete or archive one or more items.
export extern "op item delete(rm remove)" [
    --archive                   # Move item to Archive instead of deleting permanently
    --vault: string@op-vault    # Vault containing the item
    item?: string@op-item.item  # Item title, ID, share link, or `-` for stdin
]

# List items across vaults.
export extern "op item list(ls)" [
    --categories: list<string@$op_categories>  # Filter by item categories (comma-separated)
    --favorite                                 # Only list favorite items
    --include-archive                          # Include archived items
    --long                                     # Output extended item metadata
    --tags: list<string@op-tag>                # Filter by tags (comma-separated)
    --vault: string@op-vault                   # Only list items in this vault
]

# Move an item from one vault to another.
export extern "op item move" [
    --current-vault: string@op-vault      # Source vault containing the item
    --destination-vault: string@op-vault  # Target vault to move the item into
    item?: string@op-item.item            # Item title, ID, or `-` for stdin
]

# Generate an external share link for an item.
export extern "op item share" [
    --emails: list<string>                # Only these email addresses can open the link
    (
        --expires-in: string@$op_durations  # Link expiration window [default: 7d]
        | --view-once                       # Expire link immediately after first view
    )?
    --vault: string@op-vault              # Vault containing the item
    item: string@op-item.item             # Item title or ID
]

# Inspect templates for item categories.
export extern "op item template" []

# Return the JSON creation template for an item category.
export extern "op item template get" [
    --file-mode: string@$op_file_modes  # Mode of the --out-file file (default: 0600)
    --force(-f)                         # Overwrite output file without confirmation
    --out-file(-o): path                # Write template to path instead of stdout
    category?: string@$op_categories    # Category name (or `-` for stdin)
]

# List all available item category templates.
export extern "op item template list(ls)" []

# --- op plugin ------------------------------------------------------------------------------------

# Manage 1Password Shell Plugins for third-party CLIs.
export extern "op plugin" []

# List all available 1Password Shell Plugins.
export extern "op plugin list(ls)" []

# Clear configured credentials for a Shell Plugin.
export extern "op plugin clear(reset)" [
    --all                            # Clear directory, session, and global default configurations
    --force(-f)                      # Clear immediately without prompting
    plugin: string@op-plugins.name   # Shell plugin name
]

# Interactively initialize a Shell Plugin for a third-party CLI.
export extern "op plugin init" [
    executable?: string@op-plugins.executable  # Third-party CLI executable name (e.g. `aws`, `gh`)
]

# Inspect active credential resolution rules for a Shell Plugin.
export extern "op plugin inspect(info)" [
    plugin?: string@op-plugins.name  # Shell plugin name
]

# Provision credentials via a Shell Plugin and execute the wrapped command.
export extern "op plugin run" [
    ...command: string@command  # The command to run, after --
]

# Manage stored credentials for Shell Plugins.
export extern "op plugin credential" []

# Import local credentials into 1Password for a Shell Plugin.
export extern "op plugin credential import" [
    plugin: string@op-plugins.name  # Shell plugin name
]

# --- op read & op run -----------------------------------------------------------------------------

# Read a secret value referenced by an `op://` URI.
@example "Print a referenced secret to `stdout`" "op read <secret_reference>"
export extern "op read" [
    --file-mode: string@$op_file_modes  # Mode of the --out-file file (default: 0600)
    --force(-f)                         # Overwrite existing output file without prompting
    --no-newline(-n)                    # Omit trailing newline from output
    --out-file(-o): path                # Write secret directly to file instead of stdout
    reference: op-reference             # Secret reference (`op://vault/item[/section]/field`)
]

# Pass `op://` secrets as environment variables to a subprocess.
@example "Pass secret references from exported environment variables to a command" "op run -- <command>"
@example "Pass secret references from an environment file to a command" "op run --env-file <path_to_env_file_env> -- <command>"
export extern "op run" [
    --env-file*: path                  # Read environment variables from this .env file
    --environment*: string             # Read the variables of this 1Password Environment
    --no-masking                       # Do not mask secret values printed to stdout/stderr
    ...command: string@command         # The command to run, after --
]

# --- op service-account ---------------------------------------------------------------------------

# Manage 1Password Service Accounts.
export extern "op service-account" []

# Create a new 1Password Service Account and issue its token.
export extern "op service-account create" [
    --can-create-vaults                 # Allow the service account to create new vaults
    --expires-in: string@$op_durations  # How long the token is valid
    --raw                               # Output only the raw service account token
    --vault*: op-vault-grant            # Give access to a vault: VAULT[:PERMISSION,…]
    name: string                   # Display name of the service account
]

# Inspect rate-limit usage for the active or specified service account.
export extern "op service-account ratelimit(ratelimits)" [
    account?: string  # Service account name or ID
]

# --- op signin, signout, update, whoami -----------------------------------------------------------

# Sign in to a 1Password account and return a session token.
export extern "op signin" [
    (
        --force(-f)  # Ignore warnings and print the raw output
        | --raw      # Output only the raw session token
    )?
    account?: string@op-account  # The account to sign in to
]

# Sign out of one or all active 1Password CLI sessions.
export extern "op signout" [
    --all     # Sign out of every active session
    --forget  # Also forget the account configuration on this device
]

# Check for and download 1Password CLI updates.
export extern "op update" [
    --channel: string@[stable beta]  # Release channel [default: stable]
    --directory: directory           # Destination directory for downloaded update archive
]

# Display identity details of the currently signed-in account or service account.
export extern "op whoami" []

# --- op user --------------------------------------------------------------------------------------

# Manage users within the authenticated 1Password account.
export extern "op user" []

# Invite and provision a new user in the account.
export extern "op user provision" [
    --email: string     # User's email address
    --language: string  # Account UI language code [default: en]
    --name: string      # User's full name
]

# Confirm accepted users waiting for administrator confirmation.
export extern "op user confirm" [
    --all                 # Confirm all pending users
    user?: string@op-user # User email, name, ID, or `-` for stdin
]

# Retrieve details, public key, or fingerprint for a user.
export extern "op user get" [
    --fingerprint         # Print the user's public key fingerprint
    --me                  # Inspect the currently authenticated user
    --public-key          # Print the user's public key
    user?: string@op-user # User email, name, ID, or `-` for stdin
]

# Update a user's name or Travel Mode state.
export extern "op user edit" [
    --name: string            # Updated user display name
    --travel-mode: string@[on off] # Toggle Travel Mode (`on` or `off`)
    user?: string@op-user          # User email, name, ID, or `-` for stdin
]

# Suspend a user account.
export extern "op user suspend" [
    --deauthorize-devices-after: string@$op_durations  # Delay before deauthorizing active devices
    user?: string@op-user                              # User email, name, ID, or `-` for stdin
]

# Reactivate a suspended user account.
export extern "op user reactivate" [
    user?: string@op-user  # User email, name, ID, or `-` for stdin
]

# Permanently remove a user and their private vaults from the account.
export extern "op user delete(rm remove)" [
    user?: string@op-user  # User email, name, ID, or `-` for stdin
]

# List users in the account.
export extern "op user list(ls)" [
    --group: string@op-group  # Filter to members of this group
    --vault: string@op-vault  # Filter to users with direct access to this vault
]

# --- op vault -------------------------------------------------------------------------------------

# Manage vaults and vault permissions in 1Password.
export extern "op vault" []

# Create a new vault.
export extern "op vault create" [
    --allow-admins-to-manage: string@["true" "false"]  # Whether administrators can manage the vault
    --description: string          # Vault description
    --icon: string@$op_vault_icons      # Vault icon identifier
    name: string                   # Vault name
]

# Get metadata about a vault.
export extern "op vault get" [
    vault?: string@op-vault  # Vault name, ID, or `-` for stdin
]

# Update a vault's name, description, icon, or Travel Mode inclusion.
export extern "op vault edit" [
    --description: string      # Updated vault description
    --icon: string@$op_vault_icons  # Updated vault icon
    --name: string             # Updated vault name
    --travel-mode: string@[on off]  # Mark vault safe for Travel Mode (`on` or `off`)
    vault?: string@op-vault         # Vault name, ID, or `-` for stdin
]

# Permanently delete a vault.
export extern "op vault delete(rm remove)" [
    vault?: string@op-vault  # Vault name, ID, or `-` for stdin
]

# List vaults in the account.
export extern "op vault list(ls)" [
    (
        --group: string@op-group                # List vaults accessible to this group
        | --user: string@op-user                # List vaults accessible to this user
    )?
    --permission: list<string@$op_permissions>  # Filter to vaults granted these permissions
]

# Manage group permissions on vaults.
export extern "op vault group" []

# Grant a group permissions on a vault.
export extern "op vault group grant" [
    --group: string@op-group                     # Target group
    --no-input                                   # Do not prompt interactively
    --permissions: list<string@$op_permissions>  # Comma-separated permissions to grant
    --vault: string@op-vault                     # Target vault
]

# Revoke permissions on a vault from a group.
export extern "op vault group revoke" [
    --group: string@op-group                     # Target group
    --no-input                                   # Do not prompt interactively
    --permissions: list<string@$op_permissions>  # Comma-separated permissions to revoke
    --vault: string@op-vault                     # Target vault
]

# List groups that have access to a vault.
export extern "op vault group list(ls)" [
    vault?: string@op-vault  # Vault name, ID, or `-` for stdin
]

# Manage user permissions on vaults.
export extern "op vault user" []

# Grant a user permissions on a vault.
export extern "op vault user grant" [
    --no-input                                   # Do not prompt interactively
    --permissions: list<string@$op_permissions>  # Comma-separated permissions to grant
    --user: string@op-user                       # Target user
    --vault: string@op-vault                     # Target vault
]

# Revoke permissions on a vault from a user.
export extern "op vault user revoke" [
    --no-input                                   # Do not prompt interactively
    --permissions: list<string@$op_permissions>  # Comma-separated permissions to revoke
    --user: string@op-user                       # Target user
    --vault: string@op-vault                     # Target vault
]

# List users with access to a vault and their permissions.
export extern "op vault user list(ls)" [
    vault: string@op-vault  # Vault name or ID
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
