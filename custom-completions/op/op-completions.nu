# Completions for op (the 1Password CLI), written in the completion language.
#
# Accounts, vaults, items, users, groups, documents and plugins come from op's own JSON output,
# but only while a session is signed in (`op whoami`): completing never asks you to sign in or
# unlock. Set OP_ACCOUNT when you use several accounts. Secret references are typed
# `op://VAULT/ITEM/FIELD`, the item narrowing to the vault written before it.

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
export def op-item []: nothing -> table<value: string, vault: string, description: string> {
    op-json item list | each {|i| {value: $i.title, vault: ($i.vault.name? | default ''), description: $"($i.category) in ($i.vault.name? | default '')"} }
}

# The documents, by title.
@refresh 30sec
export def op-document []: nothing -> table<value: string, description: string> {
    op-json document list | each {|d| {value: $d.title, description: $d.id} }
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

const op_categories = [
    "API Credential" "Bank Account" "Credit Card" Database Document "Driver License" "Email Account"
    Identity Login Membership "Outdoor License" Passport Password "Reward Program" "Secure Note" Server
    "Social Security Number" "Software License" "SSH Key" "Wireless Router"
]

const op_vault_permissions = [
    [value description];
    [read_items "Read"]
    [write_items "Write (needs read_items)"]
    [share_items "Share (needs read_items)"]
]

const op_permissions = [
    [value description];
    [allow_viewing "View, copy and see history"]
    [allow_editing "Create, edit, archive, delete, import, export, share and print"]
    [allow_managing "Manage the vault"]
    [view_items "Viewing (Business)"]
    [view_and_copy_passwords "Viewing (Business)"]
    [view_item_history "Viewing (Business)"]
    [create_items "Editing (Business)"]
    [edit_items "Editing (Business)"]
    [archive_items "Editing (Business)"]
    [delete_items "Editing (Business)"]
    [import_items "Editing (Business)"]
    [export_items "Editing (Business)"]
    [copy_and_share_items "Editing (Business)"]
    [print_items "Editing (Business)"]
    [manage_vault "Managing (Business)"]
]

const op_features = [signinattempts itemusages auditevents]

const op_durations = [
    [value description];
    [30m "30 minutes"] [1h "1 hour"] [12h "12 hours"] [1d "1 day"] [7d "7 days"] [2w "2 weeks"] [30d "30 days"]
]

# A password recipe: character sets and a length, comma-separated (`letters,digits,32`).
type op-password-recipe = list<string@[letters digits symbols 8 12 16 20 24 32 40 48 64]>

# A vault grant: `VAULT[:PERMISSION,…]`.
type op-vault-grant = [vault: string@op-vault (":" string@$op_vault_permissions ("," string@$op_vault_permissions)*)?]

# A secret reference: `op://VAULT/ITEM/[SECTION/]FIELD`.
type op-reference = ["op://" vault: string@op-vault "/" item: string@op-item ("/" text)*]

# 1Password CLI brings 1Password to your terminal.
export extern op [
    --account: string@op-account              # Select the account to execute the command by account shorthand, sign-in address, account ID, or user ID. For a list of available accounts, run 'op account list'. Can be set as the OP_ACCOUNT environment variable
    --cache                                   # Store and use cached information. Caching is enabled by default on UNIX-like systems. Caching is not available on Windows. Options: true, false. Can also be set with the OP_CACHE environment variable. (default true)
    --config: directory                       # Use this configuration directory
    --debug                                   # Enable debug mode. Can also be enabled by setting the OP_DEBUG environment variable to true
    --encoding: string@[UTF-8 SHIFT_JIS gbk]  # Use this character encoding type. Default: UTF-8. Supported: SHIFT_JIS, gbk
    --format: string@[human-readable json]    # Use this output format. Can be 'human-readable' or 'json'. Can be set as the OP_FORMAT environment variable. (default "human-readable")
    --iso-timestamps                          # Format timestamps according to ISO 8601 / RFC 3339. Can be set as the OP_ISO_TIMESTAMPS environment variable
    --no-color                                # Print output without color
    --session: string@none                    # Authenticate with this session token. 1Password CLI outputs session tokens for successful 'op signin' commands when 1Password app integration is not enabled
]

# Print help or the version.
export extern op [
    (
        --help(-h)       # Get help for op
        | --version(-v)  # Version for op
    )
]

# Manage your locally configured 1Password accounts
export extern "op account" [
    --account: string@op-account              # Select the account to execute the command by account shorthand, sign-in address, account ID, or user ID. For a list of available accounts, run 'op account list'. Can be set as the OP_ACCOUNT environment variable
    --cache                                   # Store and use cached information. Caching is enabled by default on UNIX-like systems. Caching is not available on Windows. Options: true, false. Can also be set with the OP_CACHE environment variable. (default true)
    --config: directory                       # Use this configuration directory
    --debug                                   # Enable debug mode. Can also be enabled by setting the OP_DEBUG environment variable to true
    --encoding: string@[UTF-8 SHIFT_JIS gbk]  # Use this character encoding type. Default: UTF-8. Supported: SHIFT_JIS, gbk
    --format: string@[human-readable json]    # Use this output format. Can be 'human-readable' or 'json'. Can be set as the OP_FORMAT environment variable. (default "human-readable")
    --iso-timestamps                          # Format timestamps according to ISO 8601 / RFC 3339. Can be set as the OP_ISO_TIMESTAMPS environment variable
    --no-color                                # Print output without color
    --session: string@none                    # Authenticate with this session token. 1Password CLI outputs session tokens for successful 'op signin' commands when 1Password app integration is not enabled
    --version(-v)                             # Version for op
    --help(-h)                                # Help for account
]

# Add an account to sign in to for the first time
export extern "op account add" [
    --account: string@op-account              # Select the account to execute the command by account shorthand, sign-in address, account ID, or user ID. For a list of available accounts, run 'op account list'. Can be set as the OP_ACCOUNT environment variable
    --cache                                   # Store and use cached information. Caching is enabled by default on UNIX-like systems. Caching is not available on Windows. Options: true, false. Can also be set with the OP_CACHE environment variable. (default true)
    --config: directory                       # Use this configuration directory
    --debug                                   # Enable debug mode. Can also be enabled by setting the OP_DEBUG environment variable to true
    --encoding: string@[UTF-8 SHIFT_JIS gbk]  # Use this character encoding type. Default: UTF-8. Supported: SHIFT_JIS, gbk
    --format: string@[human-readable json]    # Use this output format. Can be 'human-readable' or 'json'. Can be set as the OP_FORMAT environment variable. (default "human-readable")
    --iso-timestamps                          # Format timestamps according to ISO 8601 / RFC 3339. Can be set as the OP_ISO_TIMESTAMPS environment variable
    --no-color                                # Print output without color
    --session: string@none                    # Authenticate with this session token. 1Password CLI outputs session tokens for successful 'op signin' commands when 1Password app integration is not enabled
    --version(-v)                             # Version for op
    --help(-h)                                # Help for add
    --address: string@none                    # The sign-in address for your account
    --email: string@none                      # The email address associated with your account
    --raw                                     # Only return the session token
    --shorthand: string@none                  # Set a custom account shorthand for your account
    --signin                                  # Immediately sign in to the added account
]

# Get details about your account
export extern "op account get" [
    --account: string@op-account              # Select the account to execute the command by account shorthand, sign-in address, account ID, or user ID. For a list of available accounts, run 'op account list'. Can be set as the OP_ACCOUNT environment variable
    --cache                                   # Store and use cached information. Caching is enabled by default on UNIX-like systems. Caching is not available on Windows. Options: true, false. Can also be set with the OP_CACHE environment variable. (default true)
    --config: directory                       # Use this configuration directory
    --debug                                   # Enable debug mode. Can also be enabled by setting the OP_DEBUG environment variable to true
    --encoding: string@[UTF-8 SHIFT_JIS gbk]  # Use this character encoding type. Default: UTF-8. Supported: SHIFT_JIS, gbk
    --format: string@[human-readable json]    # Use this output format. Can be 'human-readable' or 'json'. Can be set as the OP_FORMAT environment variable. (default "human-readable")
    --iso-timestamps                          # Format timestamps according to ISO 8601 / RFC 3339. Can be set as the OP_ISO_TIMESTAMPS environment variable
    --no-color                                # Print output without color
    --session: string@none                    # Authenticate with this session token. 1Password CLI outputs session tokens for successful 'op signin' commands when 1Password app integration is not enabled
    --version(-v)                             # Version for op
    --help(-h)                                # Help for get
]

# List users and accounts set up on this device
export extern "op account list" [
    --account: string@op-account              # Select the account to execute the command by account shorthand, sign-in address, account ID, or user ID. For a list of available accounts, run 'op account list'. Can be set as the OP_ACCOUNT environment variable
    --cache                                   # Store and use cached information. Caching is enabled by default on UNIX-like systems. Caching is not available on Windows. Options: true, false. Can also be set with the OP_CACHE environment variable. (default true)
    --config: directory                       # Use this configuration directory
    --debug                                   # Enable debug mode. Can also be enabled by setting the OP_DEBUG environment variable to true
    --encoding: string@[UTF-8 SHIFT_JIS gbk]  # Use this character encoding type. Default: UTF-8. Supported: SHIFT_JIS, gbk
    --format: string@[human-readable json]    # Use this output format. Can be 'human-readable' or 'json'. Can be set as the OP_FORMAT environment variable. (default "human-readable")
    --iso-timestamps                          # Format timestamps according to ISO 8601 / RFC 3339. Can be set as the OP_ISO_TIMESTAMPS environment variable
    --no-color                                # Print output without color
    --session: string@none                    # Authenticate with this session token. 1Password CLI outputs session tokens for successful 'op signin' commands when 1Password app integration is not enabled
    --version(-v)                             # Version for op
    --help(-h)                                # Help for list
]

# Remove a 1Password account from this device
export extern "op account forget" [
    --account: string@op-account              # Select the account to execute the command by account shorthand, sign-in address, account ID, or user ID. For a list of available accounts, run 'op account list'. Can be set as the OP_ACCOUNT environment variable
    --cache                                   # Store and use cached information. Caching is enabled by default on UNIX-like systems. Caching is not available on Windows. Options: true, false. Can also be set with the OP_CACHE environment variable. (default true)
    --config: directory                       # Use this configuration directory
    --debug                                   # Enable debug mode. Can also be enabled by setting the OP_DEBUG environment variable to true
    --encoding: string@[UTF-8 SHIFT_JIS gbk]  # Use this character encoding type. Default: UTF-8. Supported: SHIFT_JIS, gbk
    --format: string@[human-readable json]    # Use this output format. Can be 'human-readable' or 'json'. Can be set as the OP_FORMAT environment variable. (default "human-readable")
    --iso-timestamps                          # Format timestamps according to ISO 8601 / RFC 3339. Can be set as the OP_ISO_TIMESTAMPS environment variable
    --no-color                                # Print output without color
    --session: string@none                    # Authenticate with this session token. 1Password CLI outputs session tokens for successful 'op signin' commands when 1Password app integration is not enabled
    --version(-v)                             # Version for op
    --help(-h)                                # Help for forget
    --all                                     # Forget all authenticated accounts
    account?: string@op-account               # The account to forget
]

# Manage Connect server instances and tokens in your 1Password account
export extern "op connect" [
    --account: string@op-account              # Select the account to execute the command by account shorthand, sign-in address, account ID, or user ID. For a list of available accounts, run 'op account list'. Can be set as the OP_ACCOUNT environment variable
    --cache                                   # Store and use cached information. Caching is enabled by default on UNIX-like systems. Caching is not available on Windows. Options: true, false. Can also be set with the OP_CACHE environment variable. (default true)
    --config: directory                       # Use this configuration directory
    --debug                                   # Enable debug mode. Can also be enabled by setting the OP_DEBUG environment variable to true
    --encoding: string@[UTF-8 SHIFT_JIS gbk]  # Use this character encoding type. Default: UTF-8. Supported: SHIFT_JIS, gbk
    --format: string@[human-readable json]    # Use this output format. Can be 'human-readable' or 'json'. Can be set as the OP_FORMAT environment variable. (default "human-readable")
    --iso-timestamps                          # Format timestamps according to ISO 8601 / RFC 3339. Can be set as the OP_ISO_TIMESTAMPS environment variable
    --no-color                                # Print output without color
    --session: string@none                    # Authenticate with this session token. 1Password CLI outputs session tokens for successful 'op signin' commands when 1Password app integration is not enabled
    --version(-v)                             # Version for op
    --help(-h)                                # Help for connect
]

# Manage group access to Secrets Automation
export extern "op connect group" [
    --account: string@op-account              # Select the account to execute the command by account shorthand, sign-in address, account ID, or user ID. For a list of available accounts, run 'op account list'. Can be set as the OP_ACCOUNT environment variable
    --cache                                   # Store and use cached information. Caching is enabled by default on UNIX-like systems. Caching is not available on Windows. Options: true, false. Can also be set with the OP_CACHE environment variable. (default true)
    --config: directory                       # Use this configuration directory
    --debug                                   # Enable debug mode. Can also be enabled by setting the OP_DEBUG environment variable to true
    --encoding: string@[UTF-8 SHIFT_JIS gbk]  # Use this character encoding type. Default: UTF-8. Supported: SHIFT_JIS, gbk
    --format: string@[human-readable json]    # Use this output format. Can be 'human-readable' or 'json'. Can be set as the OP_FORMAT environment variable. (default "human-readable")
    --iso-timestamps                          # Format timestamps according to ISO 8601 / RFC 3339. Can be set as the OP_ISO_TIMESTAMPS environment variable
    --no-color                                # Print output without color
    --session: string@none                    # Authenticate with this session token. 1Password CLI outputs session tokens for successful 'op signin' commands when 1Password app integration is not enabled
    --version(-v)                             # Version for op
    --help(-h)                                # Help for group
]

# Grant a group access to manage Secrets Automation
export extern "op connect group grant" [
    --account: string@op-account              # Select the account to execute the command by account shorthand, sign-in address, account ID, or user ID. For a list of available accounts, run 'op account list'. Can be set as the OP_ACCOUNT environment variable
    --cache                                   # Store and use cached information. Caching is enabled by default on UNIX-like systems. Caching is not available on Windows. Options: true, false. Can also be set with the OP_CACHE environment variable. (default true)
    --config: directory                       # Use this configuration directory
    --debug                                   # Enable debug mode. Can also be enabled by setting the OP_DEBUG environment variable to true
    --encoding: string@[UTF-8 SHIFT_JIS gbk]  # Use this character encoding type. Default: UTF-8. Supported: SHIFT_JIS, gbk
    --format: string@[human-readable json]    # Use this output format. Can be 'human-readable' or 'json'. Can be set as the OP_FORMAT environment variable. (default "human-readable")
    --iso-timestamps                          # Format timestamps according to ISO 8601 / RFC 3339. Can be set as the OP_ISO_TIMESTAMPS environment variable
    --no-color                                # Print output without color
    --session: string@none                    # Authenticate with this session token. 1Password CLI outputs session tokens for successful 'op signin' commands when 1Password app integration is not enabled
    --version(-v)                             # Version for op
    --help(-h)                                # Help for grant
    (
        --all-servers                         # Grant access to all current and future servers in the authenticated account
        | --server: string@op-server          # The server to grant access to
    )?
    --group: string@op-group                  # The group to receive access
]

# Revoke a group's access to manage Secrets Automation
export extern "op connect group revoke" [
    --account: string@op-account              # Select the account to execute the command by account shorthand, sign-in address, account ID, or user ID. For a list of available accounts, run 'op account list'. Can be set as the OP_ACCOUNT environment variable
    --cache                                   # Store and use cached information. Caching is enabled by default on UNIX-like systems. Caching is not available on Windows. Options: true, false. Can also be set with the OP_CACHE environment variable. (default true)
    --config: directory                       # Use this configuration directory
    --debug                                   # Enable debug mode. Can also be enabled by setting the OP_DEBUG environment variable to true
    --encoding: string@[UTF-8 SHIFT_JIS gbk]  # Use this character encoding type. Default: UTF-8. Supported: SHIFT_JIS, gbk
    --format: string@[human-readable json]    # Use this output format. Can be 'human-readable' or 'json'. Can be set as the OP_FORMAT environment variable. (default "human-readable")
    --iso-timestamps                          # Format timestamps according to ISO 8601 / RFC 3339. Can be set as the OP_ISO_TIMESTAMPS environment variable
    --no-color                                # Print output without color
    --session: string@none                    # Authenticate with this session token. 1Password CLI outputs session tokens for successful 'op signin' commands when 1Password app integration is not enabled
    --version(-v)                             # Version for op
    --help(-h)                                # Help for revoke
    (
        --all-servers                         # Revoke access to all current and future servers in the authenticated account
        | --server: string@op-server          # The server to revoke access to
    )?
    --group: string@op-group                  # The group to revoke access from
]

# Manage Connect servers
export extern "op connect server" [
    --account: string@op-account              # Select the account to execute the command by account shorthand, sign-in address, account ID, or user ID. For a list of available accounts, run 'op account list'. Can be set as the OP_ACCOUNT environment variable
    --cache                                   # Store and use cached information. Caching is enabled by default on UNIX-like systems. Caching is not available on Windows. Options: true, false. Can also be set with the OP_CACHE environment variable. (default true)
    --config: directory                       # Use this configuration directory
    --debug                                   # Enable debug mode. Can also be enabled by setting the OP_DEBUG environment variable to true
    --encoding: string@[UTF-8 SHIFT_JIS gbk]  # Use this character encoding type. Default: UTF-8. Supported: SHIFT_JIS, gbk
    --format: string@[human-readable json]    # Use this output format. Can be 'human-readable' or 'json'. Can be set as the OP_FORMAT environment variable. (default "human-readable")
    --iso-timestamps                          # Format timestamps according to ISO 8601 / RFC 3339. Can be set as the OP_ISO_TIMESTAMPS environment variable
    --no-color                                # Print output without color
    --session: string@none                    # Authenticate with this session token. 1Password CLI outputs session tokens for successful 'op signin' commands when 1Password app integration is not enabled
    --version(-v)                             # Version for op
    --help(-h)                                # Help for server
]

# Set up a Connect server
export extern "op connect server create" [
    --account: string@op-account              # Select the account to execute the command by account shorthand, sign-in address, account ID, or user ID. For a list of available accounts, run 'op account list'. Can be set as the OP_ACCOUNT environment variable
    --cache                                   # Store and use cached information. Caching is enabled by default on UNIX-like systems. Caching is not available on Windows. Options: true, false. Can also be set with the OP_CACHE environment variable. (default true)
    --config: directory                       # Use this configuration directory
    --debug                                   # Enable debug mode. Can also be enabled by setting the OP_DEBUG environment variable to true
    --encoding: string@[UTF-8 SHIFT_JIS gbk]  # Use this character encoding type. Default: UTF-8. Supported: SHIFT_JIS, gbk
    --format: string@[human-readable json]    # Use this output format. Can be 'human-readable' or 'json'. Can be set as the OP_FORMAT environment variable. (default "human-readable")
    --iso-timestamps                          # Format timestamps according to ISO 8601 / RFC 3339. Can be set as the OP_ISO_TIMESTAMPS environment variable
    --no-color                                # Print output without color
    --session: string@none                    # Authenticate with this session token. 1Password CLI outputs session tokens for successful 'op signin' commands when 1Password app integration is not enabled
    --version(-v)                             # Version for op
    --force(-f)                               # Do not prompt for confirmation when overwriting credential files
    --help(-h)                                # Help for create
    --vaults: list<string@op-vault>           # Grant the Connect server access to these vaults
    name: string@none                         # Name
]

# Get a Connect server
export extern "op connect server get" [
    --account: string@op-account              # Select the account to execute the command by account shorthand, sign-in address, account ID, or user ID. For a list of available accounts, run 'op account list'. Can be set as the OP_ACCOUNT environment variable
    --cache                                   # Store and use cached information. Caching is enabled by default on UNIX-like systems. Caching is not available on Windows. Options: true, false. Can also be set with the OP_CACHE environment variable. (default true)
    --config: directory                       # Use this configuration directory
    --debug                                   # Enable debug mode. Can also be enabled by setting the OP_DEBUG environment variable to true
    --encoding: string@[UTF-8 SHIFT_JIS gbk]  # Use this character encoding type. Default: UTF-8. Supported: SHIFT_JIS, gbk
    --format: string@[human-readable json]    # Use this output format. Can be 'human-readable' or 'json'. Can be set as the OP_FORMAT environment variable. (default "human-readable")
    --iso-timestamps                          # Format timestamps according to ISO 8601 / RFC 3339. Can be set as the OP_ISO_TIMESTAMPS environment variable
    --no-color                                # Print output without color
    --session: string@none                    # Authenticate with this session token. 1Password CLI outputs session tokens for successful 'op signin' commands when 1Password app integration is not enabled
    --version(-v)                             # Version for op
    --help(-h)                                # Help for get
    server?: string@op-server                 # [{ <serverName> | <serverID> | - }]
]

# Rename a Connect server
export extern "op connect server edit" [
    --account: string@op-account              # Select the account to execute the command by account shorthand, sign-in address, account ID, or user ID. For a list of available accounts, run 'op account list'. Can be set as the OP_ACCOUNT environment variable
    --cache                                   # Store and use cached information. Caching is enabled by default on UNIX-like systems. Caching is not available on Windows. Options: true, false. Can also be set with the OP_CACHE environment variable. (default true)
    --config: directory                       # Use this configuration directory
    --debug                                   # Enable debug mode. Can also be enabled by setting the OP_DEBUG environment variable to true
    --encoding: string@[UTF-8 SHIFT_JIS gbk]  # Use this character encoding type. Default: UTF-8. Supported: SHIFT_JIS, gbk
    --format: string@[human-readable json]    # Use this output format. Can be 'human-readable' or 'json'. Can be set as the OP_FORMAT environment variable. (default "human-readable")
    --iso-timestamps                          # Format timestamps according to ISO 8601 / RFC 3339. Can be set as the OP_ISO_TIMESTAMPS environment variable
    --no-color                                # Print output without color
    --session: string@none                    # Authenticate with this session token. 1Password CLI outputs session tokens for successful 'op signin' commands when 1Password app integration is not enabled
    --version(-v)                             # Version for op
    --help                                    # Help for edit
    --name: string@none                       # Change the server's name
    server: string@op-server                  # [{ <serverName> | <serverID> }
]

# Remove a Connect server
export extern "op connect server delete" [
    --account: string@op-account              # Select the account to execute the command by account shorthand, sign-in address, account ID, or user ID. For a list of available accounts, run 'op account list'. Can be set as the OP_ACCOUNT environment variable
    --cache                                   # Store and use cached information. Caching is enabled by default on UNIX-like systems. Caching is not available on Windows. Options: true, false. Can also be set with the OP_CACHE environment variable. (default true)
    --config: directory                       # Use this configuration directory
    --debug                                   # Enable debug mode. Can also be enabled by setting the OP_DEBUG environment variable to true
    --encoding: string@[UTF-8 SHIFT_JIS gbk]  # Use this character encoding type. Default: UTF-8. Supported: SHIFT_JIS, gbk
    --format: string@[human-readable json]    # Use this output format. Can be 'human-readable' or 'json'. Can be set as the OP_FORMAT environment variable. (default "human-readable")
    --iso-timestamps                          # Format timestamps according to ISO 8601 / RFC 3339. Can be set as the OP_ISO_TIMESTAMPS environment variable
    --no-color                                # Print output without color
    --session: string@none                    # Authenticate with this session token. 1Password CLI outputs session tokens for successful 'op signin' commands when 1Password app integration is not enabled
    --version(-v)                             # Version for op
    --help(-h)                                # Help for delete
    server?: string@op-server                 # [{ <serverName> | <serverID> | - }]
]

# List Connect servers
export extern "op connect server list" [
    --account: string@op-account              # Select the account to execute the command by account shorthand, sign-in address, account ID, or user ID. For a list of available accounts, run 'op account list'. Can be set as the OP_ACCOUNT environment variable
    --cache                                   # Store and use cached information. Caching is enabled by default on UNIX-like systems. Caching is not available on Windows. Options: true, false. Can also be set with the OP_CACHE environment variable. (default true)
    --config: directory                       # Use this configuration directory
    --debug                                   # Enable debug mode. Can also be enabled by setting the OP_DEBUG environment variable to true
    --encoding: string@[UTF-8 SHIFT_JIS gbk]  # Use this character encoding type. Default: UTF-8. Supported: SHIFT_JIS, gbk
    --format: string@[human-readable json]    # Use this output format. Can be 'human-readable' or 'json'. Can be set as the OP_FORMAT environment variable. (default "human-readable")
    --iso-timestamps                          # Format timestamps according to ISO 8601 / RFC 3339. Can be set as the OP_ISO_TIMESTAMPS environment variable
    --no-color                                # Print output without color
    --session: string@none                    # Authenticate with this session token. 1Password CLI outputs session tokens for successful 'op signin' commands when 1Password app integration is not enabled
    --version(-v)                             # Version for op
    --help(-h)                                # Help for list
]

# Manage Connect server tokens
export extern "op connect token" [
    --account: string@op-account              # Select the account to execute the command by account shorthand, sign-in address, account ID, or user ID. For a list of available accounts, run 'op account list'. Can be set as the OP_ACCOUNT environment variable
    --cache                                   # Store and use cached information. Caching is enabled by default on UNIX-like systems. Caching is not available on Windows. Options: true, false. Can also be set with the OP_CACHE environment variable. (default true)
    --config: directory                       # Use this configuration directory
    --debug                                   # Enable debug mode. Can also be enabled by setting the OP_DEBUG environment variable to true
    --encoding: string@[UTF-8 SHIFT_JIS gbk]  # Use this character encoding type. Default: UTF-8. Supported: SHIFT_JIS, gbk
    --format: string@[human-readable json]    # Use this output format. Can be 'human-readable' or 'json'. Can be set as the OP_FORMAT environment variable. (default "human-readable")
    --iso-timestamps                          # Format timestamps according to ISO 8601 / RFC 3339. Can be set as the OP_ISO_TIMESTAMPS environment variable
    --no-color                                # Print output without color
    --session: string@none                    # Authenticate with this session token. 1Password CLI outputs session tokens for successful 'op signin' commands when 1Password app integration is not enabled
    --version(-v)                             # Version for op
    --help(-h)                                # Help for token
]

# Issue a token for a 1Password Connect server
export extern "op connect token create" [
    --account: string@op-account              # Select the account to execute the command by account shorthand, sign-in address, account ID, or user ID. For a list of available accounts, run 'op account list'. Can be set as the OP_ACCOUNT environment variable
    --cache                                   # Store and use cached information. Caching is enabled by default on UNIX-like systems. Caching is not available on Windows. Options: true, false. Can also be set with the OP_CACHE environment variable. (default true)
    --config: directory                       # Use this configuration directory
    --debug                                   # Enable debug mode. Can also be enabled by setting the OP_DEBUG environment variable to true
    --encoding: string@[UTF-8 SHIFT_JIS gbk]  # Use this character encoding type. Default: UTF-8. Supported: SHIFT_JIS, gbk
    --format: string@[human-readable json]    # Use this output format. Can be 'human-readable' or 'json'. Can be set as the OP_FORMAT environment variable. (default "human-readable")
    --iso-timestamps                          # Format timestamps according to ISO 8601 / RFC 3339. Can be set as the OP_ISO_TIMESTAMPS environment variable
    --no-color                                # Print output without color
    --session: string@none                    # Authenticate with this session token. 1Password CLI outputs session tokens for successful 'op signin' commands when 1Password app integration is not enabled
    --version(-v)                             # Version for op
    --expires-in: string@$op_durations        # Set how long the Connect token is valid for in (s)econds, (m)inutes, (h)ours, (d)ays, and/or (w)eeks
    --help(-h)                                # Help for create
    --server: string@op-server                # Issue a token for this server
    --vault: list<string@op-vault>            # Issue a token on these vaults
    tokenName: string@none                    # Name of the token
]

# Rename a Connect server token
export extern "op connect token edit" [
    --account: string@op-account              # Select the account to execute the command by account shorthand, sign-in address, account ID, or user ID. For a list of available accounts, run 'op account list'. Can be set as the OP_ACCOUNT environment variable
    --cache                                   # Store and use cached information. Caching is enabled by default on UNIX-like systems. Caching is not available on Windows. Options: true, false. Can also be set with the OP_CACHE environment variable. (default true)
    --config: directory                       # Use this configuration directory
    --debug                                   # Enable debug mode. Can also be enabled by setting the OP_DEBUG environment variable to true
    --encoding: string@[UTF-8 SHIFT_JIS gbk]  # Use this character encoding type. Default: UTF-8. Supported: SHIFT_JIS, gbk
    --format: string@[human-readable json]    # Use this output format. Can be 'human-readable' or 'json'. Can be set as the OP_FORMAT environment variable. (default "human-readable")
    --iso-timestamps                          # Format timestamps according to ISO 8601 / RFC 3339. Can be set as the OP_ISO_TIMESTAMPS environment variable
    --no-color                                # Print output without color
    --session: string@none                    # Authenticate with this session token. 1Password CLI outputs session tokens for successful 'op signin' commands when 1Password app integration is not enabled
    --version(-v)                             # Version for op
    --help(-h)                                # Help for edit
    --name: string@none                       # Change the token's name
    --server: string@op-server                # Only look for tokens for this 1Password Connect server
    token: string@none                        # The token
]

# Revoke a token for a Connect server
export extern "op connect token delete" [
    --account: string@op-account              # Select the account to execute the command by account shorthand, sign-in address, account ID, or user ID. For a list of available accounts, run 'op account list'. Can be set as the OP_ACCOUNT environment variable
    --cache                                   # Store and use cached information. Caching is enabled by default on UNIX-like systems. Caching is not available on Windows. Options: true, false. Can also be set with the OP_CACHE environment variable. (default true)
    --config: directory                       # Use this configuration directory
    --debug                                   # Enable debug mode. Can also be enabled by setting the OP_DEBUG environment variable to true
    --encoding: string@[UTF-8 SHIFT_JIS gbk]  # Use this character encoding type. Default: UTF-8. Supported: SHIFT_JIS, gbk
    --format: string@[human-readable json]    # Use this output format. Can be 'human-readable' or 'json'. Can be set as the OP_FORMAT environment variable. (default "human-readable")
    --iso-timestamps                          # Format timestamps according to ISO 8601 / RFC 3339. Can be set as the OP_ISO_TIMESTAMPS environment variable
    --no-color                                # Print output without color
    --session: string@none                    # Authenticate with this session token. 1Password CLI outputs session tokens for successful 'op signin' commands when 1Password app integration is not enabled
    --version(-v)                             # Version for op
    --help(-h)                                # Help for delete
    --server: string@op-server                # Only look for tokens for this 1Password Connect server
    token: string@none                        # The token
]
# export alias "connect token rm" = connect token delete
# export alias "connect token remove" = connect token delete

# Get a list of tokens
export extern "op connect token list" [
    --account: string@op-account              # Select the account to execute the command by account shorthand, sign-in address, account ID, or user ID. For a list of available accounts, run 'op account list'. Can be set as the OP_ACCOUNT environment variable
    --cache                                   # Store and use cached information. Caching is enabled by default on UNIX-like systems. Caching is not available on Windows. Options: true, false. Can also be set with the OP_CACHE environment variable. (default true)
    --config: directory                       # Use this configuration directory
    --debug                                   # Enable debug mode. Can also be enabled by setting the OP_DEBUG environment variable to true
    --encoding: string@[UTF-8 SHIFT_JIS gbk]  # Use this character encoding type. Default: UTF-8. Supported: SHIFT_JIS, gbk
    --format: string@[human-readable json]    # Use this output format. Can be 'human-readable' or 'json'. Can be set as the OP_FORMAT environment variable. (default "human-readable")
    --iso-timestamps                          # Format timestamps according to ISO 8601 / RFC 3339. Can be set as the OP_ISO_TIMESTAMPS environment variable
    --no-color                                # Print output without color
    --session: string@none                    # Authenticate with this session token. 1Password CLI outputs session tokens for successful 'op signin' commands when 1Password app integration is not enabled
    --version(-v)                             # Version for op
    --help(-h)                                # Help for list
    --server: string@op-server                # Only list tokens for this Connect server
]

# Manage Connect server vault access
export extern "op connect vault" [
    --account: string@op-account              # Select the account to execute the command by account shorthand, sign-in address, account ID, or user ID. For a list of available accounts, run 'op account list'. Can be set as the OP_ACCOUNT environment variable
    --cache                                   # Store and use cached information. Caching is enabled by default on UNIX-like systems. Caching is not available on Windows. Options: true, false. Can also be set with the OP_CACHE environment variable. (default true)
    --config: directory                       # Use this configuration directory
    --debug                                   # Enable debug mode. Can also be enabled by setting the OP_DEBUG environment variable to true
    --encoding: string@[UTF-8 SHIFT_JIS gbk]  # Use this character encoding type. Default: UTF-8. Supported: SHIFT_JIS, gbk
    --format: string@[human-readable json]    # Use this output format. Can be 'human-readable' or 'json'. Can be set as the OP_FORMAT environment variable. (default "human-readable")
    --iso-timestamps                          # Format timestamps according to ISO 8601 / RFC 3339. Can be set as the OP_ISO_TIMESTAMPS environment variable
    --no-color                                # Print output without color
    --session: string@none                    # Authenticate with this session token. 1Password CLI outputs session tokens for successful 'op signin' commands when 1Password app integration is not enabled
    --version(-v)                             # Version for op
    --help(-h)                                # Help for vault
]

# Grant a Connect server access to a vault
export extern "op connect vault grant" [
    --account: string@op-account              # Select the account to execute the command by account shorthand, sign-in address, account ID, or user ID. For a list of available accounts, run 'op account list'. Can be set as the OP_ACCOUNT environment variable
    --cache                                   # Store and use cached information. Caching is enabled by default on UNIX-like systems. Caching is not available on Windows. Options: true, false. Can also be set with the OP_CACHE environment variable. (default true)
    --config: directory                       # Use this configuration directory
    --debug                                   # Enable debug mode. Can also be enabled by setting the OP_DEBUG environment variable to true
    --encoding: string@[UTF-8 SHIFT_JIS gbk]  # Use this character encoding type. Default: UTF-8. Supported: SHIFT_JIS, gbk
    --format: string@[human-readable json]    # Use this output format. Can be 'human-readable' or 'json'. Can be set as the OP_FORMAT environment variable. (default "human-readable")
    --iso-timestamps                          # Format timestamps according to ISO 8601 / RFC 3339. Can be set as the OP_ISO_TIMESTAMPS environment variable
    --no-color                                # Print output without color
    --session: string@none                    # Authenticate with this session token. 1Password CLI outputs session tokens for successful 'op signin' commands when 1Password app integration is not enabled
    --version(-v)                             # Version for op
    --help                                    # Help for grant
    --server: string@op-server                # The server to be granted access
    --vault: string@op-vault                  # The vault to grant access to
]

# Revoke a Connect server's access to a vault
export extern "op connect vault revoke" [
    --account: string@op-account              # Select the account to execute the command by account shorthand, sign-in address, account ID, or user ID. For a list of available accounts, run 'op account list'. Can be set as the OP_ACCOUNT environment variable
    --cache                                   # Store and use cached information. Caching is enabled by default on UNIX-like systems. Caching is not available on Windows. Options: true, false. Can also be set with the OP_CACHE environment variable. (default true)
    --config: directory                       # Use this configuration directory
    --debug                                   # Enable debug mode. Can also be enabled by setting the OP_DEBUG environment variable to true
    --encoding: string@[UTF-8 SHIFT_JIS gbk]  # Use this character encoding type. Default: UTF-8. Supported: SHIFT_JIS, gbk
    --format: string@[human-readable json]    # Use this output format. Can be 'human-readable' or 'json'. Can be set as the OP_FORMAT environment variable. (default "human-readable")
    --iso-timestamps                          # Format timestamps according to ISO 8601 / RFC 3339. Can be set as the OP_ISO_TIMESTAMPS environment variable
    --no-color                                # Print output without color
    --session: string@none                    # Authenticate with this session token. 1Password CLI outputs session tokens for successful 'op signin' commands when 1Password app integration is not enabled
    --version(-v)                             # Version for op
    --help                                    # Help for revoke
    --server: string@op-server                # The server to revoke access from
    --vault: string@op-vault                  # The vault to revoke a server's access to
]

# Perform CRUD operations on Document items in your vaults
export extern "op document" [
    --account: string@op-account              # Select the account to execute the command by account shorthand, sign-in address, account ID, or user ID. For a list of available accounts, run 'op account list'. Can be set as the OP_ACCOUNT environment variable
    --cache                                   # Store and use cached information. Caching is enabled by default on UNIX-like systems. Caching is not available on Windows. Options: true, false. Can also be set with the OP_CACHE environment variable. (default true)
    --config: directory                       # Use this configuration directory
    --debug                                   # Enable debug mode. Can also be enabled by setting the OP_DEBUG environment variable to true
    --encoding: string@[UTF-8 SHIFT_JIS gbk]  # Use this character encoding type. Default: UTF-8. Supported: SHIFT_JIS, gbk
    --format: string@[human-readable json]    # Use this output format. Can be 'human-readable' or 'json'. Can be set as the OP_FORMAT environment variable. (default "human-readable")
    --iso-timestamps                          # Format timestamps according to ISO 8601 / RFC 3339. Can be set as the OP_ISO_TIMESTAMPS environment variable
    --no-color                                # Print output without color
    --session: string@none                    # Authenticate with this session token. 1Password CLI outputs session tokens for successful 'op signin' commands when 1Password app integration is not enabled
    --version(-v)                             # Version for op
    --help(-h)                                # Help for document
]

# Create a document item
export extern "op document create" [
    --account: string@op-account              # Select the account to execute the command by account shorthand, sign-in address, account ID, or user ID. For a list of available accounts, run 'op account list'. Can be set as the OP_ACCOUNT environment variable
    --cache                                   # Store and use cached information. Caching is enabled by default on UNIX-like systems. Caching is not available on Windows. Options: true, false. Can also be set with the OP_CACHE environment variable. (default true)
    --config: directory                       # Use this configuration directory
    --debug                                   # Enable debug mode. Can also be enabled by setting the OP_DEBUG environment variable to true
    --encoding: string@[UTF-8 SHIFT_JIS gbk]  # Use this character encoding type. Default: UTF-8. Supported: SHIFT_JIS, gbk
    --format: string@[human-readable json]    # Use this output format. Can be 'human-readable' or 'json'. Can be set as the OP_FORMAT environment variable. (default "human-readable")
    --iso-timestamps                          # Format timestamps according to ISO 8601 / RFC 3339. Can be set as the OP_ISO_TIMESTAMPS environment variable
    --no-color                                # Print output without color
    --session: string@none                    # Authenticate with this session token. 1Password CLI outputs session tokens for successful 'op signin' commands when 1Password app integration is not enabled
    --version(-v)                             # Version for op
    --file-name: string@none                  # Set the file's name
    --help(-h)                                # Help for create
    --tags: list<string@op-tag>               # Set the tags to the specified (comma-separated) values
    --title: string@none                      # Set the document item's title
    --vault: string@op-vault                  # Save the document in this vault. Default: Private
    file?: path                               # [{ <file> | - }]
]

# Download a document
export extern "op document get" [
    --account: string@op-account               # Select the account to execute the command by account shorthand, sign-in address, account ID, or user ID. For a list of available accounts, run 'op account list'. Can be set as the OP_ACCOUNT environment variable
    --cache                                    # Store and use cached information. Caching is enabled by default on UNIX-like systems. Caching is not available on Windows. Options: true, false. Can also be set with the OP_CACHE environment variable. (default true)
    --config: directory                        # Use this configuration directory
    --debug                                    # Enable debug mode. Can also be enabled by setting the OP_DEBUG environment variable to true
    --encoding: string@[UTF-8 SHIFT_JIS gbk]   # Use this character encoding type. Default: UTF-8. Supported: SHIFT_JIS, gbk
    --format: string@[human-readable json]     # Use this output format. Can be 'human-readable' or 'json'. Can be set as the OP_FORMAT environment variable. (default "human-readable")
    --iso-timestamps                           # Format timestamps according to ISO 8601 / RFC 3339. Can be set as the OP_ISO_TIMESTAMPS environment variable
    --no-color                                 # Print output without color
    --session: string@none                     # Authenticate with this session token. 1Password CLI outputs session tokens for successful 'op signin' commands when 1Password app integration is not enabled
    --version(-v)                              # Version for op
    --file-mode: string@[0600 0640 0644 0400]  # Set filemode for the output file. It is ignored without the --out-file flag. (default 0600)
    --force                                    # Forcibly print an unintelligible document to an interactive terminal. If --out-file is specified, save the document to a file without prompting for confirmation
    --help                                     # Help for get
    --include-archive                          # Include document items in the Archive. Can also be set using OP_INCLUDE_ARCHIVE environment variable
    --out-file(-o): path                       # Save the document to the file path instead of stdout
    --vault: string@op-vault                   # Look for the document in this vault
    item: string@op-document                   # { <itemName> | <itemID> }
]

# Edit a document item
export extern "op document edit" [
    --account: string@op-account              # Select the account to execute the command by account shorthand, sign-in address, account ID, or user ID. For a list of available accounts, run 'op account list'. Can be set as the OP_ACCOUNT environment variable
    --cache                                   # Store and use cached information. Caching is enabled by default on UNIX-like systems. Caching is not available on Windows. Options: true, false. Can also be set with the OP_CACHE environment variable. (default true)
    --config: directory                       # Use this configuration directory
    --debug                                   # Enable debug mode. Can also be enabled by setting the OP_DEBUG environment variable to true
    --encoding: string@[UTF-8 SHIFT_JIS gbk]  # Use this character encoding type. Default: UTF-8. Supported: SHIFT_JIS, gbk
    --format: string@[human-readable json]    # Use this output format. Can be 'human-readable' or 'json'. Can be set as the OP_FORMAT environment variable. (default "human-readable")
    --iso-timestamps                          # Format timestamps according to ISO 8601 / RFC 3339. Can be set as the OP_ISO_TIMESTAMPS environment variable
    --no-color                                # Print output without color
    --session: string@none                    # Authenticate with this session token. 1Password CLI outputs session tokens for successful 'op signin' commands when 1Password app integration is not enabled
    --version(-v)                             # Version for op
    --file-name: string@none                  # Set the file's name
    --help(-h)                                # Help for edit
    --tags: list<string@op-tag>               # Set the tags to the specified (comma-separated) values. An empty value removes all tags
    --title: string@none                      # Set the document item's title
    --vault: string@op-vault                  # Look up document in this vault
    item: string@op-document                  # { <itemName> | <itemID> }
    file?: path                               # [{ <file> | - }]
]

# Delete or archive a document item
export extern "op document delete" [
    --account: string@op-account              # Select the account to execute the command by account shorthand, sign-in address, account ID, or user ID. For a list of available accounts, run 'op account list'. Can be set as the OP_ACCOUNT environment variable
    --cache                                   # Store and use cached information. Caching is enabled by default on UNIX-like systems. Caching is not available on Windows. Options: true, false. Can also be set with the OP_CACHE environment variable. (default true)
    --config: directory                       # Use this configuration directory
    --debug                                   # Enable debug mode. Can also be enabled by setting the OP_DEBUG environment variable to true
    --encoding: string@[UTF-8 SHIFT_JIS gbk]  # Use this character encoding type. Default: UTF-8. Supported: SHIFT_JIS, gbk
    --format: string@[human-readable json]    # Use this output format. Can be 'human-readable' or 'json'. Can be set as the OP_FORMAT environment variable. (default "human-readable")
    --iso-timestamps                          # Format timestamps according to ISO 8601 / RFC 3339. Can be set as the OP_ISO_TIMESTAMPS environment variable
    --no-color                                # Print output without color
    --session: string@none                    # Authenticate with this session token. 1Password CLI outputs session tokens for successful 'op signin' commands when 1Password app integration is not enabled
    --version(-v)                             # Version for op
    --archive                                 # Move the document to the Archive
    --help(-h)                                # Help for delete
    --vault: string@op-vault                  # Delete the document in this vault
    item?: string@op-document                 # [{ <itemName> | <itemID> | - }]
]

# Get a list of documents
export extern "op document list" [
    --account: string@op-account              # Select the account to execute the command by account shorthand, sign-in address, account ID, or user ID. For a list of available accounts, run 'op account list'. Can be set as the OP_ACCOUNT environment variable
    --cache                                   # Store and use cached information. Caching is enabled by default on UNIX-like systems. Caching is not available on Windows. Options: true, false. Can also be set with the OP_CACHE environment variable. (default true)
    --config: directory                       # Use this configuration directory
    --debug                                   # Enable debug mode. Can also be enabled by setting the OP_DEBUG environment variable to true
    --encoding: string@[UTF-8 SHIFT_JIS gbk]  # Use this character encoding type. Default: UTF-8. Supported: SHIFT_JIS, gbk
    --format: string@[human-readable json]    # Use this output format. Can be 'human-readable' or 'json'. Can be set as the OP_FORMAT environment variable. (default "human-readable")
    --iso-timestamps                          # Format timestamps according to ISO 8601 / RFC 3339. Can be set as the OP_ISO_TIMESTAMPS environment variable
    --no-color                                # Print output without color
    --session: string@none                    # Authenticate with this session token. 1Password CLI outputs session tokens for successful 'op signin' commands when 1Password app integration is not enabled
    --version(-v)                             # Version for op
    --help                                    # Help for list
    --include-archive                         # Include document items in the Archive. Can also be set using OP_INCLUDE_ARCHIVE environment variable
    --vault: string@op-vault                  # Only list documents in this vault
]

# Manage Events API integrations in your 1Password connect
export extern "op events-api" [
    --account: string@op-account              # Select the account to execute the command by account shorthand, sign-in address, account ID, or user ID. For a list of available accounts, run 'op account list'. Can be set as the OP_ACCOUNT environment variable
    --cache                                   # Store and use cached information. Caching is enabled by default on UNIX-like systems. Caching is not available on Windows. Options: true, false. Can also be set with the OP_CACHE environment variable. (default true)
    --config: directory                       # Use this configuration directory
    --debug                                   # Enable debug mode. Can also be enabled by setting the OP_DEBUG environment variable to true
    --encoding: string@[UTF-8 SHIFT_JIS gbk]  # Use this character encoding type. Default: UTF-8. Supported: SHIFT_JIS, gbk
    --format: string@[human-readable json]    # Use this output format. Can be 'human-readable' or 'json'. Can be set as the OP_FORMAT environment variable. (default "human-readable")
    --iso-timestamps                          # Format timestamps according to ISO 8601 / RFC 3339. Can be set as the OP_ISO_TIMESTAMPS environment variable
    --no-color                                # Print output without color
    --session: string@none                    # Authenticate with this session token. 1Password CLI outputs session tokens for successful 'op signin' commands when 1Password app integration is not enabled
    --version(-v)                             # Version for op
    --help(-h)                                # Help for events-api
]

# Create an Events API integration token.
export extern "op events-api create" [
    --account: string@op-account              # Select the account to execute the command by account shorthand, sign-in address, account ID, or user ID. For a list of available accounts, run 'op account list'. Can be set as the OP_ACCOUNT environment variable
    --cache                                   # Store and use cached information. Caching is enabled by default on UNIX-like systems. Caching is not available on Windows. Options: true, false. Can also be set with the OP_CACHE environment variable. (default true)
    --config: directory                       # Use this configuration directory
    --debug                                   # Enable debug mode. Can also be enabled by setting the OP_DEBUG environment variable to true
    --encoding: string@[UTF-8 SHIFT_JIS gbk]  # Use this character encoding type. Default: UTF-8. Supported: SHIFT_JIS, gbk
    --format: string@[human-readable json]    # Use this output format. Can be 'human-readable' or 'json'. Can be set as the OP_FORMAT environment variable. (default "human-readable")
    --iso-timestamps                          # Format timestamps according to ISO 8601 / RFC 3339. Can be set as the OP_ISO_TIMESTAMPS environment variable
    --no-color                                # Print output without color
    --session: string@none                    # Authenticate with this session token. 1Password CLI outputs session tokens for successful 'op signin' commands when 1Password app integration is not enabled
    --version(-v)                             # Version for op
    --expires-in: string@$op_durations        # Set how the long the events-api token is valid for in (s)econds, (m)inutes, (h)ours, (d)ays, and/or (w)eeks
    --features: list<string@$op_features>     # Set the comma-separated list of features the integration token can be used for. Options: 'signinattempts', 'itemusages', 'auditevents'
    --help(-h)                                # Help for create
    name: string@none                         # Name
]

# Manage the groups in your 1Password account
export extern "op group" [
    --account: string@op-account              # Select the account to execute the command by account shorthand, sign-in address, account ID, or user ID. For a list of available accounts, run 'op account list'. Can be set as the OP_ACCOUNT environment variable
    --cache                                   # Store and use cached information. Caching is enabled by default on UNIX-like systems. Caching is not available on Windows. Options: true, false. Can also be set with the OP_CACHE environment variable. (default true)
    --config: directory                       # Use this configuration directory
    --debug                                   # Enable debug mode. Can also be enabled by setting the OP_DEBUG environment variable to true
    --encoding: string@[UTF-8 SHIFT_JIS gbk]  # Use this character encoding type. Default: UTF-8. Supported: SHIFT_JIS, gbk
    --format: string@[human-readable json]    # Use this output format. Can be 'human-readable' or 'json'. Can be set as the OP_FORMAT environment variable. (default "human-readable")
    --iso-timestamps                          # Format timestamps according to ISO 8601 / RFC 3339. Can be set as the OP_ISO_TIMESTAMPS environment variable
    --no-color                                # Print output without color
    --session: string@none                    # Authenticate with this session token. 1Password CLI outputs session tokens for successful 'op signin' commands when 1Password app integration is not enabled
    --version(-v)                             # Version for op
    --help(-h)                                # Help for group
]

# Create a group
export extern "op group create" [
    --account: string@op-account              # Select the account to execute the command by account shorthand, sign-in address, account ID, or user ID. For a list of available accounts, run 'op account list'. Can be set as the OP_ACCOUNT environment variable
    --cache                                   # Store and use cached information. Caching is enabled by default on UNIX-like systems. Caching is not available on Windows. Options: true, false. Can also be set with the OP_CACHE environment variable. (default true)
    --config: directory                       # Use this configuration directory
    --debug                                   # Enable debug mode. Can also be enabled by setting the OP_DEBUG environment variable to true
    --encoding: string@[UTF-8 SHIFT_JIS gbk]  # Use this character encoding type. Default: UTF-8. Supported: SHIFT_JIS, gbk
    --format: string@[human-readable json]    # Use this output format. Can be 'human-readable' or 'json'. Can be set as the OP_FORMAT environment variable. (default "human-readable")
    --iso-timestamps                          # Format timestamps according to ISO 8601 / RFC 3339. Can be set as the OP_ISO_TIMESTAMPS environment variable
    --no-color                                # Print output without color
    --session: string@none                    # Authenticate with this session token. 1Password CLI outputs session tokens for successful 'op signin' commands when 1Password app integration is not enabled
    --version(-v)                             # Version for op
    --description: string@none                # Set the group's description
    --help                                    # Help for create
    name: string@none                         # Name
]

# Get details about a group
export extern "op group get" [
    --account: string@op-account              # Select the account to execute the command by account shorthand, sign-in address, account ID, or user ID. For a list of available accounts, run 'op account list'. Can be set as the OP_ACCOUNT environment variable
    --cache                                   # Store and use cached information. Caching is enabled by default on UNIX-like systems. Caching is not available on Windows. Options: true, false. Can also be set with the OP_CACHE environment variable. (default true)
    --config: directory                       # Use this configuration directory
    --debug                                   # Enable debug mode. Can also be enabled by setting the OP_DEBUG environment variable to true
    --encoding: string@[UTF-8 SHIFT_JIS gbk]  # Use this character encoding type. Default: UTF-8. Supported: SHIFT_JIS, gbk
    --format: string@[human-readable json]    # Use this output format. Can be 'human-readable' or 'json'. Can be set as the OP_FORMAT environment variable. (default "human-readable")
    --iso-timestamps                          # Format timestamps according to ISO 8601 / RFC 3339. Can be set as the OP_ISO_TIMESTAMPS environment variable
    --no-color                                # Print output without color
    --session: string@none                    # Authenticate with this session token. 1Password CLI outputs session tokens for successful 'op signin' commands when 1Password app integration is not enabled
    --version(-v)                             # Version for op
    --help(-h)                                # Help for get
    group?: string@op-group                   # [{ <groupName> | <groupID> | - }]
]

# Edit a group's name or description
export extern "op group edit" [
    --account: string@op-account              # Select the account to execute the command by account shorthand, sign-in address, account ID, or user ID. For a list of available accounts, run 'op account list'. Can be set as the OP_ACCOUNT environment variable
    --cache                                   # Store and use cached information. Caching is enabled by default on UNIX-like systems. Caching is not available on Windows. Options: true, false. Can also be set with the OP_CACHE environment variable. (default true)
    --config: directory                       # Use this configuration directory
    --debug                                   # Enable debug mode. Can also be enabled by setting the OP_DEBUG environment variable to true
    --encoding: string@[UTF-8 SHIFT_JIS gbk]  # Use this character encoding type. Default: UTF-8. Supported: SHIFT_JIS, gbk
    --format: string@[human-readable json]    # Use this output format. Can be 'human-readable' or 'json'. Can be set as the OP_FORMAT environment variable. (default "human-readable")
    --iso-timestamps                          # Format timestamps according to ISO 8601 / RFC 3339. Can be set as the OP_ISO_TIMESTAMPS environment variable
    --no-color                                # Print output without color
    --session: string@none                    # Authenticate with this session token. 1Password CLI outputs session tokens for successful 'op signin' commands when 1Password app integration is not enabled
    --version(-v)                             # Version for op
    --description: string@none                # Change the group's description
    --help                                    # Help for edit
    --name: string@none                       # Change the group's name
    group?: string@op-group                   # [{ <groupName> | <groupID> | - }]
]

# Remove a group
export extern "op group delete" [
    --account: string@op-account              # Select the account to execute the command by account shorthand, sign-in address, account ID, or user ID. For a list of available accounts, run 'op account list'. Can be set as the OP_ACCOUNT environment variable
    --cache                                   # Store and use cached information. Caching is enabled by default on UNIX-like systems. Caching is not available on Windows. Options: true, false. Can also be set with the OP_CACHE environment variable. (default true)
    --config: directory                       # Use this configuration directory
    --debug                                   # Enable debug mode. Can also be enabled by setting the OP_DEBUG environment variable to true
    --encoding: string@[UTF-8 SHIFT_JIS gbk]  # Use this character encoding type. Default: UTF-8. Supported: SHIFT_JIS, gbk
    --format: string@[human-readable json]    # Use this output format. Can be 'human-readable' or 'json'. Can be set as the OP_FORMAT environment variable. (default "human-readable")
    --iso-timestamps                          # Format timestamps according to ISO 8601 / RFC 3339. Can be set as the OP_ISO_TIMESTAMPS environment variable
    --no-color                                # Print output without color
    --session: string@none                    # Authenticate with this session token. 1Password CLI outputs session tokens for successful 'op signin' commands when 1Password app integration is not enabled
    --version(-v)                             # Version for op
    --help(-h)                                # Help for delete
    group?: string@op-group                   # [{ <groupName> | <groupID> | - }]
]

# List groups
export extern "op group list" [
    --account: string@op-account              # Select the account to execute the command by account shorthand, sign-in address, account ID, or user ID. For a list of available accounts, run 'op account list'. Can be set as the OP_ACCOUNT environment variable
    --cache                                   # Store and use cached information. Caching is enabled by default on UNIX-like systems. Caching is not available on Windows. Options: true, false. Can also be set with the OP_CACHE environment variable. (default true)
    --config: directory                       # Use this configuration directory
    --debug                                   # Enable debug mode. Can also be enabled by setting the OP_DEBUG environment variable to true
    --encoding: string@[UTF-8 SHIFT_JIS gbk]  # Use this character encoding type. Default: UTF-8. Supported: SHIFT_JIS, gbk
    --format: string@[human-readable json]    # Use this output format. Can be 'human-readable' or 'json'. Can be set as the OP_FORMAT environment variable. (default "human-readable")
    --iso-timestamps                          # Format timestamps according to ISO 8601 / RFC 3339. Can be set as the OP_ISO_TIMESTAMPS environment variable
    --no-color                                # Print output without color
    --session: string@none                    # Authenticate with this session token. 1Password CLI outputs session tokens for successful 'op signin' commands when 1Password app integration is not enabled
    --version(-v)                             # Version for op
    --help(-h)                                # Help for list
    --user: string@op-user                    # List groups that a user belongs to
    --vault: string@op-vault                  # List groups that have direct access to a vault
]

# Manage group membership
export extern "op group user" [
    --account: string@op-account              # Select the account to execute the command by account shorthand, sign-in address, account ID, or user ID. For a list of available accounts, run 'op account list'. Can be set as the OP_ACCOUNT environment variable
    --cache                                   # Store and use cached information. Caching is enabled by default on UNIX-like systems. Caching is not available on Windows. Options: true, false. Can also be set with the OP_CACHE environment variable. (default true)
    --config: directory                       # Use this configuration directory
    --debug                                   # Enable debug mode. Can also be enabled by setting the OP_DEBUG environment variable to true
    --encoding: string@[UTF-8 SHIFT_JIS gbk]  # Use this character encoding type. Default: UTF-8. Supported: SHIFT_JIS, gbk
    --format: string@[human-readable json]    # Use this output format. Can be 'human-readable' or 'json'. Can be set as the OP_FORMAT environment variable. (default "human-readable")
    --iso-timestamps                          # Format timestamps according to ISO 8601 / RFC 3339. Can be set as the OP_ISO_TIMESTAMPS environment variable
    --no-color                                # Print output without color
    --session: string@none                    # Authenticate with this session token. 1Password CLI outputs session tokens for successful 'op signin' commands when 1Password app integration is not enabled
    --version(-v)                             # Version for op
    --help(-h)                                # Help for user
]

# Add a user to a group
export extern "op group user grant" [
    --account: string@op-account              # Select the account to execute the command by account shorthand, sign-in address, account ID, or user ID. For a list of available accounts, run 'op account list'. Can be set as the OP_ACCOUNT environment variable
    --cache                                   # Store and use cached information. Caching is enabled by default on UNIX-like systems. Caching is not available on Windows. Options: true, false. Can also be set with the OP_CACHE environment variable. (default true)
    --config: directory                       # Use this configuration directory
    --debug                                   # Enable debug mode. Can also be enabled by setting the OP_DEBUG environment variable to true
    --encoding: string@[UTF-8 SHIFT_JIS gbk]  # Use this character encoding type. Default: UTF-8. Supported: SHIFT_JIS, gbk
    --format: string@[human-readable json]    # Use this output format. Can be 'human-readable' or 'json'. Can be set as the OP_FORMAT environment variable. (default "human-readable")
    --iso-timestamps                          # Format timestamps according to ISO 8601 / RFC 3339. Can be set as the OP_ISO_TIMESTAMPS environment variable
    --no-color                                # Print output without color
    --session: string@none                    # Authenticate with this session token. 1Password CLI outputs session tokens for successful 'op signin' commands when 1Password app integration is not enabled
    --version(-v)                             # Version for op
    --group: string@op-group                  # Specify the group to add the user to
    --help(-h)                                # Help for grant
    --role: string@[member manager]           # Specify the user's role as a member or manager. Default: member
    --user: string@op-user                    # Specify the user to add to the group
]

# Remove a user from a group
export extern "op group user revoke" [
    --account: string@op-account              # Select the account to execute the command by account shorthand, sign-in address, account ID, or user ID. For a list of available accounts, run 'op account list'. Can be set as the OP_ACCOUNT environment variable
    --cache                                   # Store and use cached information. Caching is enabled by default on UNIX-like systems. Caching is not available on Windows. Options: true, false. Can also be set with the OP_CACHE environment variable. (default true)
    --config: directory                       # Use this configuration directory
    --debug                                   # Enable debug mode. Can also be enabled by setting the OP_DEBUG environment variable to true
    --encoding: string@[UTF-8 SHIFT_JIS gbk]  # Use this character encoding type. Default: UTF-8. Supported: SHIFT_JIS, gbk
    --format: string@[human-readable json]    # Use this output format. Can be 'human-readable' or 'json'. Can be set as the OP_FORMAT environment variable. (default "human-readable")
    --iso-timestamps                          # Format timestamps according to ISO 8601 / RFC 3339. Can be set as the OP_ISO_TIMESTAMPS environment variable
    --no-color                                # Print output without color
    --session: string@none                    # Authenticate with this session token. 1Password CLI outputs session tokens for successful 'op signin' commands when 1Password app integration is not enabled
    --version(-v)                             # Version for op
    --group: string@op-group                  # Specify the group to remove the user from
    --help(-h)                                # Help for revoke
    --user: string@op-user                    # Specify the user to remove from the group
]

# Retrieve users that belong to a group
export extern "op group user list" [
    --account: string@op-account              # Select the account to execute the command by account shorthand, sign-in address, account ID, or user ID. For a list of available accounts, run 'op account list'. Can be set as the OP_ACCOUNT environment variable
    --cache                                   # Store and use cached information. Caching is enabled by default on UNIX-like systems. Caching is not available on Windows. Options: true, false. Can also be set with the OP_CACHE environment variable. (default true)
    --config: directory                       # Use this configuration directory
    --debug                                   # Enable debug mode. Can also be enabled by setting the OP_DEBUG environment variable to true
    --encoding: string@[UTF-8 SHIFT_JIS gbk]  # Use this character encoding type. Default: UTF-8. Supported: SHIFT_JIS, gbk
    --format: string@[human-readable json]    # Use this output format. Can be 'human-readable' or 'json'. Can be set as the OP_FORMAT environment variable. (default "human-readable")
    --iso-timestamps                          # Format timestamps according to ISO 8601 / RFC 3339. Can be set as the OP_ISO_TIMESTAMPS environment variable
    --no-color                                # Print output without color
    --session: string@none                    # Authenticate with this session token. 1Password CLI outputs session tokens for successful 'op signin' commands when 1Password app integration is not enabled
    --version(-v)                             # Version for op
    --help(-h)                                # Help for list
    group: string@op-group                    # The group
]
# export alias "group user ls" = op group user list

# Perform CRUD operations on the 1Password items in your vaults
export extern "op item" [
    --account: string@op-account              # Select the account to execute the command by account shorthand, sign-in address, account ID, or user ID. For a list of available accounts, run 'op account list'. Can be set as the OP_ACCOUNT environment variable
    --cache                                   # Store and use cached information. Caching is enabled by default on UNIX-like systems. Caching is not available on Windows. Options: true, false. Can also be set with the OP_CACHE environment variable. (default true)
    --config: directory                       # Use this configuration directory
    --debug                                   # Enable debug mode. Can also be enabled by setting the OP_DEBUG environment variable to true
    --encoding: string@[UTF-8 SHIFT_JIS gbk]  # Use this character encoding type. Default: UTF-8. Supported: SHIFT_JIS, gbk
    --format: string@[human-readable json]    # Use this output format. Can be 'human-readable' or 'json'. Can be set as the OP_FORMAT environment variable. (default "human-readable")
    --iso-timestamps                          # Format timestamps according to ISO 8601 / RFC 3339. Can be set as the OP_ISO_TIMESTAMPS environment variable
    --no-color                                # Print output without color
    --session: string@none                    # Authenticate with this session token. 1Password CLI outputs session tokens for successful 'op signin' commands when 1Password app integration is not enabled
    --version(-v)                             # Version for op
    --help(-h)                                # Help for item
]

# Create an item
export extern "op item create" [
    --account: string@op-account                 # Select the account to execute the command by account shorthand, sign-in address, account ID, or user ID. For a list of available accounts, run 'op account list'. Can be set as the OP_ACCOUNT environment variable
    --cache                                      # Store and use cached information. Caching is enabled by default on UNIX-like systems. Caching is not available on Windows. Options: true, false. Can also be set with the OP_CACHE environment variable. (default true)
    --config: directory                          # Use this configuration directory
    --debug                                      # Enable debug mode. Can also be enabled by setting the OP_DEBUG environment variable to true
    --encoding: string@[UTF-8 SHIFT_JIS gbk]     # Use this character encoding type. Default: UTF-8. Supported: SHIFT_JIS, gbk
    --format: string@[human-readable json]       # Use this output format. Can be 'human-readable' or 'json'. Can be set as the OP_FORMAT environment variable. (default "human-readable")
    --iso-timestamps                             # Format timestamps according to ISO 8601 / RFC 3339. Can be set as the OP_ISO_TIMESTAMPS environment variable
    --no-color                                   # Print output without color
    --session: string@none                       # Authenticate with this session token. 1Password CLI outputs session tokens for successful 'op signin' commands when 1Password app integration is not enabled
    --version(-v)                                # Version for op
    --category: string@["API Credential" "Bank Account" "Credit Card" Database Document "Driver License" "Email Account" Identity Login Membership "Outdoor License" Passport Password "Reward Program" "Secure Note" Server "Social Security Number" "Software License" "SSH Key" "Wireless Router"]  # Set the item's category
    --dry-run                                    # Test the command and output a preview of the resulting item
    --favorite                                   # Add item to favorites
    (
        --generate-password: op-password-recipe  # Add a randomly-generated password to a Login or Password item
        | --template: path                       # Specify the file path to read an item template from
    )?
    --help(-h)                                   # Help for create
    --ssh-generate-key: string@[ed25519 rsa rsa2048 rsa3072 rsa4096]  # The type of SSH key to create: Ed25519 or RSA. For RSA, specify 2048, 3072, or 4096 (default) bits. Possible values: 'ed25519', 'rsa', 'rsa2048', 'rsa3072', 'rsa4096'. (default Ed25519)
    --tags: list<string@op-tag>                  # Set the tags to the specified (comma-separated) values
    --title: string@none                         # Set the item's title
    --url: string@none                           # Set the URL associated with the item
    --vault: string@op-vault                     # Save the item in this vault. Default: Private
    ...assignments: string@none                  # Field assignments: [section.]field[type]=value
]

# Get an item's details
export extern "op item get" [
    --account: string@op-account              # Select the account to execute the command by account shorthand, sign-in address, account ID, or user ID. For a list of available accounts, run 'op account list'. Can be set as the OP_ACCOUNT environment variable
    --cache                                   # Store and use cached information. Caching is enabled by default on UNIX-like systems. Caching is not available on Windows. Options: true, false. Can also be set with the OP_CACHE environment variable. (default true)
    --config: directory                       # Use this configuration directory
    --debug                                   # Enable debug mode. Can also be enabled by setting the OP_DEBUG environment variable to true
    --encoding: string@[UTF-8 SHIFT_JIS gbk]  # Use this character encoding type. Default: UTF-8. Supported: SHIFT_JIS, gbk
    --format: string@[human-readable json]    # Use this output format. Can be 'human-readable' or 'json'. Can be set as the OP_FORMAT environment variable. (default "human-readable")
    --iso-timestamps                          # Format timestamps according to ISO 8601 / RFC 3339. Can be set as the OP_ISO_TIMESTAMPS environment variable
    --no-color                                # Print output without color
    --session: string@none                    # Authenticate with this session token. 1Password CLI outputs session tokens for successful 'op signin' commands when 1Password app integration is not enabled
    --version(-v)                             # Version for op
    (
        --fields: string@none                 # Return data from specific fields. Use 'label=' to get the field by name or 'type=' to filter fields by type. Specify multiple in a comma-separated list
        | --otp                               # Output the primary one-time password for this item
        | --share-link                        # Get a shareable link for the item
    )?
    --help(-h)                                # Help for get
    --include-archive                         # Include items in the Archive. Can also be set using OP_INCLUDE_ARCHIVE environment variable
    --reveal                                  # Don't conceal the private SSH key when using human-readable output
    --vault: string@op-vault                  # Look for the item in this vault
    items?: string@op-item                    # [{ <itemName> | <itemID> | <shareLink> | - }]
]

# Edit an item's details
export extern "op item edit" [
    --account: string@op-account                 # Select the account to execute the command by account shorthand, sign-in address, account ID, or user ID. For a list of available accounts, run 'op account list'. Can be set as the OP_ACCOUNT environment variable
    --cache                                      # Store and use cached information. Caching is enabled by default on UNIX-like systems. Caching is not available on Windows. Options: true, false. Can also be set with the OP_CACHE environment variable. (default true)
    --config: directory                          # Use this configuration directory
    --debug                                      # Enable debug mode. Can also be enabled by setting the OP_DEBUG environment variable to true
    --encoding: string@[UTF-8 SHIFT_JIS gbk]     # Use this character encoding type. Default: UTF-8. Supported: SHIFT_JIS, gbk
    --format: string@[human-readable json]       # Use this output format. Can be 'human-readable' or 'json'. Can be set as the OP_FORMAT environment variable. (default "human-readable")
    --iso-timestamps                             # Format timestamps according to ISO 8601 / RFC 3339. Can be set as the OP_ISO_TIMESTAMPS environment variable
    --no-color                                   # Print output without color
    --session: string@none                       # Authenticate with this session token. 1Password CLI outputs session tokens for successful 'op signin' commands when 1Password app integration is not enabled
    --version(-v)                                # Version for op
    --dry-run                                    # Perform a dry run of the command and output a preview of the resulting item
    --favorite: string@["true" "false"]          # Whether this item is a favorite item. Options: true, false
    (
        --generate-password: op-password-recipe  # Give the item a randomly generated password
        | --template: path                       # Specify the filepath to read an item template from
    )?
    --help(-h)                                   # Help for edit
    --tags: list<string@op-tag>                  # Set the tags to the specified (comma-separated) values. An empty value will remove all tags
    --title: string@none                         # Set the item's title
    --url: string@none                           # Set the URL associated with the item
    --vault: string@op-vault                     # Edit the item in this vault
    item: string@op-item                         # { <itemName> | <itemID> | <shareLink> }
    ...assignments: string@none                  # [ <assignment> ... ]
]

# Delete or archive an item
export extern "op item delete" [
    --account: string@op-account              # Select the account to execute the command by account shorthand, sign-in address, account ID, or user ID. For a list of available accounts, run 'op account list'. Can be set as the OP_ACCOUNT environment variable
    --cache                                   # Store and use cached information. Caching is enabled by default on UNIX-like systems. Caching is not available on Windows. Options: true, false. Can also be set with the OP_CACHE environment variable. (default true)
    --config: directory                       # Use this configuration directory
    --debug                                   # Enable debug mode. Can also be enabled by setting the OP_DEBUG environment variable to true
    --encoding: string@[UTF-8 SHIFT_JIS gbk]  # Use this character encoding type. Default: UTF-8. Supported: SHIFT_JIS, gbk
    --format: string@[human-readable json]    # Use this output format. Can be 'human-readable' or 'json'. Can be set as the OP_FORMAT environment variable. (default "human-readable")
    --iso-timestamps                          # Format timestamps according to ISO 8601 / RFC 3339. Can be set as the OP_ISO_TIMESTAMPS environment variable
    --no-color                                # Print output without color
    --session: string@none                    # Authenticate with this session token. 1Password CLI outputs session tokens for successful 'op signin' commands when 1Password app integration is not enabled
    --version(-v)                             # Version for op
    --archive                                 # Move the item to the Archive
    --help                                    # Help for delete
    --vault: string@op-vault                  # Look for the item in this vault
    items?: string@op-item                    # [{ <itemName> | <itemID> | <shareLink> | - }]
]

# List items
export extern "op item list" [
    --account: string@op-account               # Select the account to execute the command by account shorthand, sign-in address, account ID, or user ID. For a list of available accounts, run 'op account list'. Can be set as the OP_ACCOUNT environment variable
    --cache                                    # Store and use cached information. Caching is enabled by default on UNIX-like systems. Caching is not available on Windows. Options: true, false. Can also be set with the OP_CACHE environment variable. (default true)
    --config: directory                        # Use this configuration directory
    --debug                                    # Enable debug mode. Can also be enabled by setting the OP_DEBUG environment variable to true
    --encoding: string@[UTF-8 SHIFT_JIS gbk]   # Use this character encoding type. Default: UTF-8. Supported: SHIFT_JIS, gbk
    --format: string@[human-readable json]     # Use this output format. Can be 'human-readable' or 'json'. Can be set as the OP_FORMAT environment variable. (default "human-readable")
    --iso-timestamps                           # Format timestamps according to ISO 8601 / RFC 3339. Can be set as the OP_ISO_TIMESTAMPS environment variable
    --no-color                                 # Print output without color
    --session: string@none                     # Authenticate with this session token. 1Password CLI outputs session tokens for successful 'op signin' commands when 1Password app integration is not enabled
    --version(-v)                              # Version for op
    --categories: list<string@$op_categories>  # Only list items in these categories (comma-separated)
    --favorite                                 # Only list favorite items
    --help(-h)                                 # Help for list
    --include-archive                          # Include items in the Archive. Can also be set using OP_INCLUDE_ARCHIVE environment variable
    --long                                     # Output a more detailed item list
    --tags: list<string@op-tag>                # Only list items with these tags (comma-separated)
    --vault: string@op-vault                   # Only list items in this vault
]

# Move an item between vaults
export extern "op item move" [
    --account: string@op-account              # Select the account to execute the command by account shorthand, sign-in address, account ID, or user ID. For a list of available accounts, run 'op account list'. Can be set as the OP_ACCOUNT environment variable
    --cache                                   # Store and use cached information. Caching is enabled by default on UNIX-like systems. Caching is not available on Windows. Options: true, false. Can also be set with the OP_CACHE environment variable. (default true)
    --config: directory                       # Use this configuration directory
    --debug                                   # Enable debug mode. Can also be enabled by setting the OP_DEBUG environment variable to true
    --encoding: string@[UTF-8 SHIFT_JIS gbk]  # Use this character encoding type. Default: UTF-8. Supported: SHIFT_JIS, gbk
    --format: string@[human-readable json]    # Use this output format. Can be 'human-readable' or 'json'. Can be set as the OP_FORMAT environment variable. (default "human-readable")
    --iso-timestamps                          # Format timestamps according to ISO 8601 / RFC 3339. Can be set as the OP_ISO_TIMESTAMPS environment variable
    --no-color                                # Print output without color
    --session: string@none                    # Authenticate with this session token. 1Password CLI outputs session tokens for successful 'op signin' commands when 1Password app integration is not enabled
    --version(-v)                             # Version for op
    --current-vault: string@op-vault          # Vault where the item is currently saved
    --destination-vault: string@op-vault      # The vault you want to move the item to
    --help                                    # Help for move
    items?: string@op-item                    # [{ <itemName> | <itemID> | <shareLink> | - }]
]

# Share an item
export extern "op item share" [
    --account: string@op-account              # Select the account to execute the command by account shorthand, sign-in address, account ID, or user ID. For a list of available accounts, run 'op account list'. Can be set as the OP_ACCOUNT environment variable
    --cache                                   # Store and use cached information. Caching is enabled by default on UNIX-like systems. Caching is not available on Windows. Options: true, false. Can also be set with the OP_CACHE environment variable. (default true)
    --config: directory                       # Use this configuration directory
    --debug                                   # Enable debug mode. Can also be enabled by setting the OP_DEBUG environment variable to true
    --encoding: string@[UTF-8 SHIFT_JIS gbk]  # Use this character encoding type. Default: UTF-8. Supported: SHIFT_JIS, gbk
    --format: string@[human-readable json]    # Use this output format. Can be 'human-readable' or 'json'. Can be set as the OP_FORMAT environment variable. (default "human-readable")
    --iso-timestamps                          # Format timestamps according to ISO 8601 / RFC 3339. Can be set as the OP_ISO_TIMESTAMPS environment variable
    --no-color                                # Print output without color
    --session: string@none                    # Authenticate with this session token. 1Password CLI outputs session tokens for successful 'op signin' commands when 1Password app integration is not enabled
    --version(-v)                             # Version for op
    --emails: string@none                     # Email addresses to share with
    (
        --expires-in: string@$op_durations    # Expire link after the duration specified in (s)econds, (m)inutes, (h)ours, (d)ays, and/or (w)eeks. (default 7d)
        | --view-once                         # Expire link after a single view
    )?
    --help                                    # Help for share
    --vault: string@op-vault                  # Look for the item in this vault
    item: string@op-item                      # { <itemName> | <itemID> }
]

# Manage templates for item categories
export extern "op item template" [
    --account: string@op-account              # Select the account to execute the command by account shorthand, sign-in address, account ID, or user ID. For a list of available accounts, run 'op account list'. Can be set as the OP_ACCOUNT environment variable
    --cache                                   # Store and use cached information. Caching is enabled by default on UNIX-like systems. Caching is not available on Windows. Options: true, false. Can also be set with the OP_CACHE environment variable. (default true)
    --config: directory                       # Use this configuration directory
    --debug                                   # Enable debug mode. Can also be enabled by setting the OP_DEBUG environment variable to true
    --encoding: string@[UTF-8 SHIFT_JIS gbk]  # Use this character encoding type. Default: UTF-8. Supported: SHIFT_JIS, gbk
    --format: string@[human-readable json]    # Use this output format. Can be 'human-readable' or 'json'. Can be set as the OP_FORMAT environment variable. (default "human-readable")
    --iso-timestamps                          # Format timestamps according to ISO 8601 / RFC 3339. Can be set as the OP_ISO_TIMESTAMPS environment variable
    --no-color                                # Print output without color
    --session: string@none                    # Authenticate with this session token. 1Password CLI outputs session tokens for successful 'op signin' commands when 1Password app integration is not enabled
    --version(-v)                             # Version for op
    --help(-h)                                # Help for template
]

# Get an item template
export extern "op item template get" [
    --account: string@op-account               # Select the account to execute the command by account shorthand, sign-in address, account ID, or user ID. For a list of available accounts, run 'op account list'. Can be set as the OP_ACCOUNT environment variable
    --cache                                    # Store and use cached information. Caching is enabled by default on UNIX-like systems. Caching is not available on Windows. Options: true, false. Can also be set with the OP_CACHE environment variable. (default true)
    --config: directory                        # Use this configuration directory
    --debug                                    # Enable debug mode. Can also be enabled by setting the OP_DEBUG environment variable to true
    --encoding: string@[UTF-8 SHIFT_JIS gbk]   # Use this character encoding type. Default: UTF-8. Supported: SHIFT_JIS, gbk
    --format: string@[human-readable json]     # Use this output format. Can be 'human-readable' or 'json'. Can be set as the OP_FORMAT environment variable. (default "human-readable")
    --iso-timestamps                           # Format timestamps according to ISO 8601 / RFC 3339. Can be set as the OP_ISO_TIMESTAMPS environment variable
    --no-color                                 # Print output without color
    --session: string@none                     # Authenticate with this session token. 1Password CLI outputs session tokens for successful 'op signin' commands when 1Password app integration is not enabled
    --version(-v)                              # Version for op
    --file-mode: string@[0600 0640 0644 0400]  # Set filemode for the output file. It is ignored without the --out-file flag. (default 0600)
    --force(-f)                                # Do not prompt for confirmation
    --help(-h)                                 # Help for get
    --out-file(-o): path                       # Write the template to a file instead of stdout
    category?: string@["API Credential" "Bank Account" "Credit Card" Database Document "Driver License" "Email Account" Identity Login Membership "Outdoor License" Passport Password "Reward Program" "Secure Note" Server "Social Security Number" "Software License" "SSH Key" "Wireless Router"]  # [{ <category> | - }]
]

# Get a list of templates
export extern "op item template list" [
    --account: string@op-account              # Select the account to execute the command by account shorthand, sign-in address, account ID, or user ID. For a list of available accounts, run 'op account list'. Can be set as the OP_ACCOUNT environment variable
    --cache                                   # Store and use cached information. Caching is enabled by default on UNIX-like systems. Caching is not available on Windows. Options: true, false. Can also be set with the OP_CACHE environment variable. (default true)
    --config: directory                       # Use this configuration directory
    --debug                                   # Enable debug mode. Can also be enabled by setting the OP_DEBUG environment variable to true
    --encoding: string@[UTF-8 SHIFT_JIS gbk]  # Use this character encoding type. Default: UTF-8. Supported: SHIFT_JIS, gbk
    --format: string@[human-readable json]    # Use this output format. Can be 'human-readable' or 'json'. Can be set as the OP_FORMAT environment variable. (default "human-readable")
    --iso-timestamps                          # Format timestamps according to ISO 8601 / RFC 3339. Can be set as the OP_ISO_TIMESTAMPS environment variable
    --no-color                                # Print output without color
    --session: string@none                    # Authenticate with this session token. 1Password CLI outputs session tokens for successful 'op signin' commands when 1Password app integration is not enabled
    --version(-v)                             # Version for op
    --help(-h)                                # Help for list
]

# Manage the shell plugins you use to authenticate third-party CLIs
export extern "op plugin" [
    --account: string@op-account              # Select the account to execute the command by account shorthand, sign-in address, account ID, or user ID. For a list of available accounts, run 'op account list'. Can be set as the OP_ACCOUNT environment variable
    --cache                                   # Store and use cached information. Caching is enabled by default on UNIX-like systems. Caching is not available on Windows. Options: true, false. Can also be set with the OP_CACHE environment variable. (default true)
    --config: directory                       # Use this configuration directory
    --debug                                   # Enable debug mode. Can also be enabled by setting the OP_DEBUG environment variable to true
    --encoding: string@[UTF-8 SHIFT_JIS gbk]  # Use this character encoding type. Default: UTF-8. Supported: SHIFT_JIS, gbk
    --format: string@[human-readable json]    # Use this output format. Can be 'human-readable' or 'json'. Can be set as the OP_FORMAT environment variable. (default "human-readable")
    --iso-timestamps                          # Format timestamps according to ISO 8601 / RFC 3339. Can be set as the OP_ISO_TIMESTAMPS environment variable
    --no-color                                # Print output without color
    --session: string@none                    # Authenticate with this session token. 1Password CLI outputs session tokens for successful 'op signin' commands when 1Password app integration is not enabled
    --version(-v)                             # Version for op
    --help(-h)                                # Help for plugin
]

# List all available shell plugins
export extern "op plugin list" [
    --account: string@op-account              # Select the account to execute the command by account shorthand, sign-in address, account ID, or user ID. For a list of available accounts, run 'op account list'. Can be set as the OP_ACCOUNT environment variable
    --cache                                   # Store and use cached information. Caching is enabled by default on UNIX-like systems. Caching is not available on Windows. Options: true, false. Can also be set with the OP_CACHE environment variable. (default true)
    --config: directory                       # Use this configuration directory
    --debug                                   # Enable debug mode. Can also be enabled by setting the OP_DEBUG environment variable to true
    --encoding: string@[UTF-8 SHIFT_JIS gbk]  # Use this character encoding type. Default: UTF-8. Supported: SHIFT_JIS, gbk
    --format: string@[human-readable json]    # Use this output format. Can be 'human-readable' or 'json'. Can be set as the OP_FORMAT environment variable. (default "human-readable")
    --iso-timestamps                          # Format timestamps according to ISO 8601 / RFC 3339. Can be set as the OP_ISO_TIMESTAMPS environment variable
    --no-color                                # Print output without color
    --session: string@none                    # Authenticate with this session token. 1Password CLI outputs session tokens for successful 'op signin' commands when 1Password app integration is not enabled
    --version(-v)                             # Version for op
    --help(-h)                                # Help for list
]

# Clear shell plugin configuration
export extern "op plugin clear" [
    --account: string@op-account              # Select the account to execute the command by account shorthand, sign-in address, account ID, or user ID. For a list of available accounts, run 'op account list'. Can be set as the OP_ACCOUNT environment variable
    --cache                                   # Store and use cached information. Caching is enabled by default on UNIX-like systems. Caching is not available on Windows. Options: true, false. Can also be set with the OP_CACHE environment variable. (default true)
    --config: directory                       # Use this configuration directory
    --debug                                   # Enable debug mode. Can also be enabled by setting the OP_DEBUG environment variable to true
    --encoding: string@[UTF-8 SHIFT_JIS gbk]  # Use this character encoding type. Default: UTF-8. Supported: SHIFT_JIS, gbk
    --format: string@[human-readable json]    # Use this output format. Can be 'human-readable' or 'json'. Can be set as the OP_FORMAT environment variable. (default "human-readable")
    --iso-timestamps                          # Format timestamps according to ISO 8601 / RFC 3339. Can be set as the OP_ISO_TIMESTAMPS environment variable
    --no-color                                # Print output without color
    --session: string@none                    # Authenticate with this session token. 1Password CLI outputs session tokens for successful 'op signin' commands when 1Password app integration is not enabled
    --version(-v)                             # Version for op
    --all                                     # Clear all configurations for this plugin that apply to this directory and/or terminal session, including the global default
    --force(-f)                               # Apply immediately without asking for confirmation
    --help(-h)                                # Help for clear
    plugin_name: string@op-plugins.name       # The plugin
]
# export alias "plugin reset" = op plugin clear

# Configure a shell plugin
export extern "op plugin init" [
    --account: string@op-account              # Select the account to execute the command by account shorthand, sign-in address, account ID, or user ID. For a list of available accounts, run 'op account list'. Can be set as the OP_ACCOUNT environment variable
    --cache                                   # Store and use cached information. Caching is enabled by default on UNIX-like systems. Caching is not available on Windows. Options: true, false. Can also be set with the OP_CACHE environment variable. (default true)
    --config: directory                       # Use this configuration directory
    --debug                                   # Enable debug mode. Can also be enabled by setting the OP_DEBUG environment variable to true
    --encoding: string@[UTF-8 SHIFT_JIS gbk]  # Use this character encoding type. Default: UTF-8. Supported: SHIFT_JIS, gbk
    --format: string@[human-readable json]    # Use this output format. Can be 'human-readable' or 'json'. Can be set as the OP_FORMAT environment variable. (default "human-readable")
    --iso-timestamps                          # Format timestamps according to ISO 8601 / RFC 3339. Can be set as the OP_ISO_TIMESTAMPS environment variable
    --no-color                                # Print output without color
    --session: string@none                    # Authenticate with this session token. 1Password CLI outputs session tokens for successful 'op signin' commands when 1Password app integration is not enabled
    --version(-v)                             # Version for op
    --help(-h)                                # Help for init
    executable: string@op-plugins.executable  # [ <plugin-executable> ]
]

# Inspect your existing shell plugin configurations
export extern "op plugin inspect" [
    --account: string@op-account              # Select the account to execute the command by account shorthand, sign-in address, account ID, or user ID. For a list of available accounts, run 'op account list'. Can be set as the OP_ACCOUNT environment variable
    --cache                                   # Store and use cached information. Caching is enabled by default on UNIX-like systems. Caching is not available on Windows. Options: true, false. Can also be set with the OP_CACHE environment variable. (default true)
    --config: directory                       # Use this configuration directory
    --debug                                   # Enable debug mode. Can also be enabled by setting the OP_DEBUG environment variable to true
    --encoding: string@[UTF-8 SHIFT_JIS gbk]  # Use this character encoding type. Default: UTF-8. Supported: SHIFT_JIS, gbk
    --format: string@[human-readable json]    # Use this output format. Can be 'human-readable' or 'json'. Can be set as the OP_FORMAT environment variable. (default "human-readable")
    --iso-timestamps                          # Format timestamps according to ISO 8601 / RFC 3339. Can be set as the OP_ISO_TIMESTAMPS environment variable
    --no-color                                # Print output without color
    --session: string@none                    # Authenticate with this session token. 1Password CLI outputs session tokens for successful 'op signin' commands when 1Password app integration is not enabled
    --version(-v)                             # Version for op
    --help(-h)                                # Help for inspect
    plugin_name: string@op-plugins.name       # The plugin
]
# export alias "plugin info" = op plugin inspect

# Provision credentials from 1Password and run this command
export extern "op plugin run" [
    --account: string@op-account              # Select the account to execute the command by account shorthand, sign-in address, account ID, or user ID. For a list of available accounts, run 'op account list'. Can be set as the OP_ACCOUNT environment variable
    --cache                                   # Store and use cached information. Caching is enabled by default on UNIX-like systems. Caching is not available on Windows. Options: true, false. Can also be set with the OP_CACHE environment variable. (default true)
    --config: directory                       # Use this configuration directory
    --debug                                   # Enable debug mode. Can also be enabled by setting the OP_DEBUG environment variable to true
    --encoding: string@[UTF-8 SHIFT_JIS gbk]  # Use this character encoding type. Default: UTF-8. Supported: SHIFT_JIS, gbk
    --format: string@[human-readable json]    # Use this output format. Can be 'human-readable' or 'json'. Can be set as the OP_FORMAT environment variable. (default "human-readable")
    --iso-timestamps                          # Format timestamps according to ISO 8601 / RFC 3339. Can be set as the OP_ISO_TIMESTAMPS environment variable
    --no-color                                # Print output without color
    --session: string@none                    # Authenticate with this session token. 1Password CLI outputs session tokens for successful 'op signin' commands when 1Password app integration is not enabled
    --version(-v)                             # Version for op
    --help(-h)                                # Help for run
    ...command: string@command                # The command to run
]

# Manage credentials for shell plugins
export extern "op plugin credential" [
    --account: string@op-account              # Select the account to execute the command by account shorthand, sign-in address, account ID, or user ID. For a list of available accounts, run 'op account list'. Can be set as the OP_ACCOUNT environment variable
    --cache                                   # Store and use cached information. Caching is enabled by default on UNIX-like systems. Caching is not available on Windows. Options: true, false. Can also be set with the OP_CACHE environment variable. (default true)
    --config: directory                       # Use this configuration directory
    --debug                                   # Enable debug mode. Can also be enabled by setting the OP_DEBUG environment variable to true
    --encoding: string@[UTF-8 SHIFT_JIS gbk]  # Use this character encoding type. Default: UTF-8. Supported: SHIFT_JIS, gbk
    --format: string@[human-readable json]    # Use this output format. Can be 'human-readable' or 'json'. Can be set as the OP_FORMAT environment variable. (default "human-readable")
    --iso-timestamps                          # Format timestamps according to ISO 8601 / RFC 3339. Can be set as the OP_ISO_TIMESTAMPS environment variable
    --no-color                                # Print output without color
    --session: string@none                    # Authenticate with this session token. 1Password CLI outputs session tokens for successful 'op signin' commands when 1Password app integration is not enabled
    --version(-v)                             # Version for op
    --help(-h)                                # Help for credential
]

# Import credentials for a shell plugin
export extern "op plugin credential import" [
    --account: string@op-account              # Select the account to execute the command by account shorthand, sign-in address, account ID, or user ID. For a list of available accounts, run 'op account list'. Can be set as the OP_ACCOUNT environment variable
    --cache                                   # Store and use cached information. Caching is enabled by default on UNIX-like systems. Caching is not available on Windows. Options: true, false. Can also be set with the OP_CACHE environment variable. (default true)
    --config: directory                       # Use this configuration directory
    --debug                                   # Enable debug mode. Can also be enabled by setting the OP_DEBUG environment variable to true
    --encoding: string@[UTF-8 SHIFT_JIS gbk]  # Use this character encoding type. Default: UTF-8. Supported: SHIFT_JIS, gbk
    --format: string@[human-readable json]    # Use this output format. Can be 'human-readable' or 'json'. Can be set as the OP_FORMAT environment variable. (default "human-readable")
    --iso-timestamps                          # Format timestamps according to ISO 8601 / RFC 3339. Can be set as the OP_ISO_TIMESTAMPS environment variable
    --no-color                                # Print output without color
    --session: string@none                    # Authenticate with this session token. 1Password CLI outputs session tokens for successful 'op signin' commands when 1Password app integration is not enabled
    --version(-v)                             # Version for op
    --help(-h)                                # Help for import
    plugin_name: string@op-plugins.name       # The plugin
]

# Manage service accounts
export extern "op service-account" [
    --account: string@op-account              # Select the account to execute the command by account shorthand, sign-in address, account ID, or user ID. For a list of available accounts, run 'op account list'. Can be set as the OP_ACCOUNT environment variable
    --cache                                   # Store and use cached information. Caching is enabled by default on UNIX-like systems. Caching is not available on Windows. Options: true, false. Can also be set with the OP_CACHE environment variable. (default true)
    --config: directory                       # Use this configuration directory
    --debug                                   # Enable debug mode. Can also be enabled by setting the OP_DEBUG environment variable to true
    --encoding: string@[UTF-8 SHIFT_JIS gbk]  # Use this character encoding type. Default: UTF-8. Supported: SHIFT_JIS, gbk
    --format: string@[human-readable json]    # Use this output format. Can be 'human-readable' or 'json'. Can be set as the OP_FORMAT environment variable. (default "human-readable")
    --iso-timestamps                          # Format timestamps according to ISO 8601 / RFC 3339. Can be set as the OP_ISO_TIMESTAMPS environment variable
    --no-color                                # Print output without color
    --session: string@none                    # Authenticate with this session token. 1Password CLI outputs session tokens for successful 'op signin' commands when 1Password app integration is not enabled
    --version(-v)                             # Version for op
    --help(-h)                                # Help for service-account
]

# Create a service account
export extern "op service-account create" [
    --account: string@op-account              # Select the account to execute the command by account shorthand, sign-in address, account ID, or user ID. For a list of available accounts, run 'op account list'. Can be set as the OP_ACCOUNT environment variable
    --cache                                   # Store and use cached information. Caching is enabled by default on UNIX-like systems. Caching is not available on Windows. Options: true, false. Can also be set with the OP_CACHE environment variable. (default true)
    --config: directory                       # Use this configuration directory
    --debug                                   # Enable debug mode. Can also be enabled by setting the OP_DEBUG environment variable to true
    --encoding: string@[UTF-8 SHIFT_JIS gbk]  # Use this character encoding type. Default: UTF-8. Supported: SHIFT_JIS, gbk
    --format: string@[human-readable json]    # Use this output format. Can be 'human-readable' or 'json'. Can be set as the OP_FORMAT environment variable. (default "human-readable")
    --iso-timestamps                          # Format timestamps according to ISO 8601 / RFC 3339. Can be set as the OP_ISO_TIMESTAMPS environment variable
    --no-color                                # Print output without color
    --session: string@none                    # Authenticate with this session token. 1Password CLI outputs session tokens for successful 'op signin' commands when 1Password app integration is not enabled
    --version(-v)                             # Version for op
    --can-create-vaults                       # Allow the service account to create new vaults
    --expires-in: string@$op_durations        # Set how long the service account is valid for in (s)econds, (m)inutes, (h)ours, (d)ays, or (w)eeks
    --help(-h)                                # Help for create
    --raw                                     # Only return the service account token
    --vault: op-vault-grant                   # Give access to this vault with a set of permissions. Has syntax <vault-name>:<permission>[,<permission>]
    serviceAccountName: string@none           # Name of the service account
]

# Retrieve rate limit usage for a service account
export extern "op service-account ratelimit" [
    --account: string@op-account              # Select the account to execute the command by account shorthand, sign-in address, account ID, or user ID. For a list of available accounts, run 'op account list'. Can be set as the OP_ACCOUNT environment variable
    --cache                                   # Store and use cached information. Caching is enabled by default on UNIX-like systems. Caching is not available on Windows. Options: true, false. Can also be set with the OP_CACHE environment variable. (default true)
    --config: directory                       # Use this configuration directory
    --debug                                   # Enable debug mode. Can also be enabled by setting the OP_DEBUG environment variable to true
    --encoding: string@[UTF-8 SHIFT_JIS gbk]  # Use this character encoding type. Default: UTF-8. Supported: SHIFT_JIS, gbk
    --format: string@[human-readable json]    # Use this output format. Can be 'human-readable' or 'json'. Can be set as the OP_FORMAT environment variable. (default "human-readable")
    --iso-timestamps                          # Format timestamps according to ISO 8601 / RFC 3339. Can be set as the OP_ISO_TIMESTAMPS environment variable
    --no-color                                # Print output without color
    --session: string@none                    # Authenticate with this session token. 1Password CLI outputs session tokens for successful 'op signin' commands when 1Password app integration is not enabled
    --version(-v)                             # Version for op
    --help(-h)                                # Help for ratelimit
    account: string@none                      # [{ <serviceAccountName> | <serviceAccountID> }]
]
# export alias "service-account ratelimits" = op service-account ratelimit

# Manage users within this 1Password account
export extern "op user" [
    --account: string@op-account              # Select the account to execute the command by account shorthand, sign-in address, account ID, or user ID. For a list of available accounts, run 'op account list'. Can be set as the OP_ACCOUNT environment variable
    --cache                                   # Store and use cached information. Caching is enabled by default on UNIX-like systems. Caching is not available on Windows. Options: true, false. Can also be set with the OP_CACHE environment variable. (default true)
    --config: directory                       # Use this configuration directory
    --debug                                   # Enable debug mode. Can also be enabled by setting the OP_DEBUG environment variable to true
    --encoding: string@[UTF-8 SHIFT_JIS gbk]  # Use this character encoding type. Default: UTF-8. Supported: SHIFT_JIS, gbk
    --format: string@[human-readable json]    # Use this output format. Can be 'human-readable' or 'json'. Can be set as the OP_FORMAT environment variable. (default "human-readable")
    --iso-timestamps                          # Format timestamps according to ISO 8601 / RFC 3339. Can be set as the OP_ISO_TIMESTAMPS environment variable
    --no-color                                # Print output without color
    --session: string@none                    # Authenticate with this session token. 1Password CLI outputs session tokens for successful 'op signin' commands when 1Password app integration is not enabled
    --version(-v)                             # Version for op
    --help(-h)                                # Help for user
]

# Provision a user in the authenticated account
export extern "op user provision" [
    --account: string@op-account              # Select the account to execute the command by account shorthand, sign-in address, account ID, or user ID. For a list of available accounts, run 'op account list'. Can be set as the OP_ACCOUNT environment variable
    --cache                                   # Store and use cached information. Caching is enabled by default on UNIX-like systems. Caching is not available on Windows. Options: true, false. Can also be set with the OP_CACHE environment variable. (default true)
    --config: directory                       # Use this configuration directory
    --debug                                   # Enable debug mode. Can also be enabled by setting the OP_DEBUG environment variable to true
    --encoding: string@[UTF-8 SHIFT_JIS gbk]  # Use this character encoding type. Default: UTF-8. Supported: SHIFT_JIS, gbk
    --format: string@[human-readable json]    # Use this output format. Can be 'human-readable' or 'json'. Can be set as the OP_FORMAT environment variable. (default "human-readable")
    --iso-timestamps                          # Format timestamps according to ISO 8601 / RFC 3339. Can be set as the OP_ISO_TIMESTAMPS environment variable
    --no-color                                # Print output without color
    --session: string@none                    # Authenticate with this session token. 1Password CLI outputs session tokens for successful 'op signin' commands when 1Password app integration is not enabled
    --version(-v)                             # Version for op
    --email: string@none                      # Provide the user's email address
    --help(-h)                                # Help for provision
    --language: string@none                   # Provide the user's account language. (default "en")
    --name: string@none                       # Provide the user's name
]

# Confirm a user
export extern "op user confirm" [
    --account: string@op-account              # Select the account to execute the command by account shorthand, sign-in address, account ID, or user ID. For a list of available accounts, run 'op account list'. Can be set as the OP_ACCOUNT environment variable
    --cache                                   # Store and use cached information. Caching is enabled by default on UNIX-like systems. Caching is not available on Windows. Options: true, false. Can also be set with the OP_CACHE environment variable. (default true)
    --config: directory                       # Use this configuration directory
    --debug                                   # Enable debug mode. Can also be enabled by setting the OP_DEBUG environment variable to true
    --encoding: string@[UTF-8 SHIFT_JIS gbk]  # Use this character encoding type. Default: UTF-8. Supported: SHIFT_JIS, gbk
    --format: string@[human-readable json]    # Use this output format. Can be 'human-readable' or 'json'. Can be set as the OP_FORMAT environment variable. (default "human-readable")
    --iso-timestamps                          # Format timestamps according to ISO 8601 / RFC 3339. Can be set as the OP_ISO_TIMESTAMPS environment variable
    --no-color                                # Print output without color
    --session: string@none                    # Authenticate with this session token. 1Password CLI outputs session tokens for successful 'op signin' commands when 1Password app integration is not enabled
    --version(-v)                             # Version for op
    --all                                     # Confirm all unconfirmed users
    --help(-h)                                # Help for confirm
    user?: string@op-user                     # [{ <email> | <name> | <userID> | - }]
]

# Get details about a user
export extern "op user get" [
    --account: string@op-account              # Select the account to execute the command by account shorthand, sign-in address, account ID, or user ID. For a list of available accounts, run 'op account list'. Can be set as the OP_ACCOUNT environment variable
    --cache                                   # Store and use cached information. Caching is enabled by default on UNIX-like systems. Caching is not available on Windows. Options: true, false. Can also be set with the OP_CACHE environment variable. (default true)
    --config: directory                       # Use this configuration directory
    --debug                                   # Enable debug mode. Can also be enabled by setting the OP_DEBUG environment variable to true
    --encoding: string@[UTF-8 SHIFT_JIS gbk]  # Use this character encoding type. Default: UTF-8. Supported: SHIFT_JIS, gbk
    --format: string@[human-readable json]    # Use this output format. Can be 'human-readable' or 'json'. Can be set as the OP_FORMAT environment variable. (default "human-readable")
    --iso-timestamps                          # Format timestamps according to ISO 8601 / RFC 3339. Can be set as the OP_ISO_TIMESTAMPS environment variable
    --no-color                                # Print output without color
    --session: string@none                    # Authenticate with this session token. 1Password CLI outputs session tokens for successful 'op signin' commands when 1Password app integration is not enabled
    --version(-v)                             # Version for op
    --fingerprint                             # Get the user's public key fingerprint
    --help(-h)                                # Help for get
    --me                                      # Get the authenticated user's details
    --public-key                              # Get the user's public key
    user?: string@op-user                     # [{ <email> | <name> | <userID> | --me | - }]
]

# Edit a user's name or Travel Mode status
export extern "op user edit" [
    --account: string@op-account              # Select the account to execute the command by account shorthand, sign-in address, account ID, or user ID. For a list of available accounts, run 'op account list'. Can be set as the OP_ACCOUNT environment variable
    --cache                                   # Store and use cached information. Caching is enabled by default on UNIX-like systems. Caching is not available on Windows. Options: true, false. Can also be set with the OP_CACHE environment variable. (default true)
    --config: directory                       # Use this configuration directory
    --debug                                   # Enable debug mode. Can also be enabled by setting the OP_DEBUG environment variable to true
    --encoding: string@[UTF-8 SHIFT_JIS gbk]  # Use this character encoding type. Default: UTF-8. Supported: SHIFT_JIS, gbk
    --format: string@[human-readable json]    # Use this output format. Can be 'human-readable' or 'json'. Can be set as the OP_FORMAT environment variable. (default "human-readable")
    --iso-timestamps                          # Format timestamps according to ISO 8601 / RFC 3339. Can be set as the OP_ISO_TIMESTAMPS environment variable
    --no-color                                # Print output without color
    --session: string@none                    # Authenticate with this session token. 1Password CLI outputs session tokens for successful 'op signin' commands when 1Password app integration is not enabled
    --version(-v)                             # Version for op
    --help                                    # Help for edit
    --name: string@none                       # Set the user's name
    --travel-mode: string@[on off]            # Turn Travel Mode on or off for the user. (default off)
    user?: string@op-user                     # [{ <email> | <name> | <userID> | - }]
]

# Suspend a user
export extern "op user suspend" [
    --account: string@op-account                       # Select the account to execute the command by account shorthand, sign-in address, account ID, or user ID. For a list of available accounts, run 'op account list'. Can be set as the OP_ACCOUNT environment variable
    --cache                                            # Store and use cached information. Caching is enabled by default on UNIX-like systems. Caching is not available on Windows. Options: true, false. Can also be set with the OP_CACHE environment variable. (default true)
    --config: directory                                # Use this configuration directory
    --debug                                            # Enable debug mode. Can also be enabled by setting the OP_DEBUG environment variable to true
    --encoding: string@[UTF-8 SHIFT_JIS gbk]           # Use this character encoding type. Default: UTF-8. Supported: SHIFT_JIS, gbk
    --format: string@[human-readable json]             # Use this output format. Can be 'human-readable' or 'json'. Can be set as the OP_FORMAT environment variable. (default "human-readable")
    --iso-timestamps                                   # Format timestamps according to ISO 8601 / RFC 3339. Can be set as the OP_ISO_TIMESTAMPS environment variable
    --no-color                                         # Print output without color
    --session: string@none                             # Authenticate with this session token. 1Password CLI outputs session tokens for successful 'op signin' commands when 1Password app integration is not enabled
    --version(-v)                                      # Version for op
    --deauthorize-devices-after: string@$op_durations  # Deauthorize the user's devices after a time (rounded down to seconds)
    --help(-h)                                         # Help for suspend
    user?: string@op-user                              # [{ <email> | <name> | <userID> | - }]
]

# Reactivate a suspended user
export extern "op user reactivate" [
    --account: string@op-account              # Select the account to execute the command by account shorthand, sign-in address, account ID, or user ID. For a list of available accounts, run 'op account list'. Can be set as the OP_ACCOUNT environment variable
    --cache                                   # Store and use cached information. Caching is enabled by default on UNIX-like systems. Caching is not available on Windows. Options: true, false. Can also be set with the OP_CACHE environment variable. (default true)
    --config: directory                       # Use this configuration directory
    --debug                                   # Enable debug mode. Can also be enabled by setting the OP_DEBUG environment variable to true
    --encoding: string@[UTF-8 SHIFT_JIS gbk]  # Use this character encoding type. Default: UTF-8. Supported: SHIFT_JIS, gbk
    --format: string@[human-readable json]    # Use this output format. Can be 'human-readable' or 'json'. Can be set as the OP_FORMAT environment variable. (default "human-readable")
    --iso-timestamps                          # Format timestamps according to ISO 8601 / RFC 3339. Can be set as the OP_ISO_TIMESTAMPS environment variable
    --no-color                                # Print output without color
    --session: string@none                    # Authenticate with this session token. 1Password CLI outputs session tokens for successful 'op signin' commands when 1Password app integration is not enabled
    --version(-v)                             # Version for op
    --help(-h)                                # Help for reactivate
    user?: string@op-user                     # [{ <email> | <name> | <userID> | - }]
]

# Remove a user and all their data from the account
export extern "op user delete" [
    --account: string@op-account              # Select the account to execute the command by account shorthand, sign-in address, account ID, or user ID. For a list of available accounts, run 'op account list'. Can be set as the OP_ACCOUNT environment variable
    --cache                                   # Store and use cached information. Caching is enabled by default on UNIX-like systems. Caching is not available on Windows. Options: true, false. Can also be set with the OP_CACHE environment variable. (default true)
    --config: directory                       # Use this configuration directory
    --debug                                   # Enable debug mode. Can also be enabled by setting the OP_DEBUG environment variable to true
    --encoding: string@[UTF-8 SHIFT_JIS gbk]  # Use this character encoding type. Default: UTF-8. Supported: SHIFT_JIS, gbk
    --format: string@[human-readable json]    # Use this output format. Can be 'human-readable' or 'json'. Can be set as the OP_FORMAT environment variable. (default "human-readable")
    --iso-timestamps                          # Format timestamps according to ISO 8601 / RFC 3339. Can be set as the OP_ISO_TIMESTAMPS environment variable
    --no-color                                # Print output without color
    --session: string@none                    # Authenticate with this session token. 1Password CLI outputs session tokens for successful 'op signin' commands when 1Password app integration is not enabled
    --version(-v)                             # Version for op
    --help(-h)                                # Help for delete
    user?: string@op-user                     # [{ <email> | <name> | <userID> | - }]
]

# List users
export extern "op user list" [
    --account: string@op-account              # Select the account to execute the command by account shorthand, sign-in address, account ID, or user ID. For a list of available accounts, run 'op account list'. Can be set as the OP_ACCOUNT environment variable
    --cache                                   # Store and use cached information. Caching is enabled by default on UNIX-like systems. Caching is not available on Windows. Options: true, false. Can also be set with the OP_CACHE environment variable. (default true)
    --config: directory                       # Use this configuration directory
    --debug                                   # Enable debug mode. Can also be enabled by setting the OP_DEBUG environment variable to true
    --encoding: string@[UTF-8 SHIFT_JIS gbk]  # Use this character encoding type. Default: UTF-8. Supported: SHIFT_JIS, gbk
    --format: string@[human-readable json]    # Use this output format. Can be 'human-readable' or 'json'. Can be set as the OP_FORMAT environment variable. (default "human-readable")
    --iso-timestamps                          # Format timestamps according to ISO 8601 / RFC 3339. Can be set as the OP_ISO_TIMESTAMPS environment variable
    --no-color                                # Print output without color
    --session: string@none                    # Authenticate with this session token. 1Password CLI outputs session tokens for successful 'op signin' commands when 1Password app integration is not enabled
    --version(-v)                             # Version for op
    --group: string@op-group                  # List users who belong to a group
    --help(-h)                                # Help for list
    --vault: string@op-vault                  # List users who have direct access to vault
]

# Manage permissions and perform CRUD operations on your 1Password vaults
export extern "op vault" [
    --account: string@op-account              # Select the account to execute the command by account shorthand, sign-in address, account ID, or user ID. For a list of available accounts, run 'op account list'. Can be set as the OP_ACCOUNT environment variable
    --cache                                   # Store and use cached information. Caching is enabled by default on UNIX-like systems. Caching is not available on Windows. Options: true, false. Can also be set with the OP_CACHE environment variable. (default true)
    --config: directory                       # Use this configuration directory
    --debug                                   # Enable debug mode. Can also be enabled by setting the OP_DEBUG environment variable to true
    --encoding: string@[UTF-8 SHIFT_JIS gbk]  # Use this character encoding type. Default: UTF-8. Supported: SHIFT_JIS, gbk
    --format: string@[human-readable json]    # Use this output format. Can be 'human-readable' or 'json'. Can be set as the OP_FORMAT environment variable. (default "human-readable")
    --iso-timestamps                          # Format timestamps according to ISO 8601 / RFC 3339. Can be set as the OP_ISO_TIMESTAMPS environment variable
    --no-color                                # Print output without color
    --session: string@none                    # Authenticate with this session token. 1Password CLI outputs session tokens for successful 'op signin' commands when 1Password app integration is not enabled
    --version(-v)                             # Version for op
    --help(-h)                                # Help for vault
]

# Create a new vault
export extern "op vault create" [
    --account: string@op-account                       # Select the account to execute the command by account shorthand, sign-in address, account ID, or user ID. For a list of available accounts, run 'op account list'. Can be set as the OP_ACCOUNT environment variable
    --cache                                            # Store and use cached information. Caching is enabled by default on UNIX-like systems. Caching is not available on Windows. Options: true, false. Can also be set with the OP_CACHE environment variable. (default true)
    --config: directory                                # Use this configuration directory
    --debug                                            # Enable debug mode. Can also be enabled by setting the OP_DEBUG environment variable to true
    --encoding: string@[UTF-8 SHIFT_JIS gbk]           # Use this character encoding type. Default: UTF-8. Supported: SHIFT_JIS, gbk
    --format: string@[human-readable json]             # Use this output format. Can be 'human-readable' or 'json'. Can be set as the OP_FORMAT environment variable. (default "human-readable")
    --iso-timestamps                                   # Format timestamps according to ISO 8601 / RFC 3339. Can be set as the OP_ISO_TIMESTAMPS environment variable
    --no-color                                         # Print output without color
    --session: string@none                             # Authenticate with this session token. 1Password CLI outputs session tokens for successful 'op signin' commands when 1Password app integration is not enabled
    --version(-v)                                      # Version for op
    --allow-admins-to-manage: string@["true" "false"]  # Set whether administrators can manage the vault. If not provided, the default policy for the account applies
    --description: string@none                         # Set the group's description
    --help(-h)                                         # Help for create
    --icon: string@[airplane application art-supplies bankers-box brown-briefcase brown-gate buildings cabin castle circle-of-dots coffee color-wheel curtained-window document doughnut fence galaxy gears globe green-backpack green-gem handshake heart-with-monitor house id-card jet large-ship luggage plant porthole puzzle rainbow record round-door sandals scales screwdriver shop tall-window treasure-chest vault-door vehicle wallet wrench]  # Set the vault icon
    name: string@none                                  # Name
]

# Get details about a vault
export extern "op vault get" [
    --account: string@op-account              # Select the account to execute the command by account shorthand, sign-in address, account ID, or user ID. For a list of available accounts, run 'op account list'. Can be set as the OP_ACCOUNT environment variable
    --cache                                   # Store and use cached information. Caching is enabled by default on UNIX-like systems. Caching is not available on Windows. Options: true, false. Can also be set with the OP_CACHE environment variable. (default true)
    --config: directory                       # Use this configuration directory
    --debug                                   # Enable debug mode. Can also be enabled by setting the OP_DEBUG environment variable to true
    --encoding: string@[UTF-8 SHIFT_JIS gbk]  # Use this character encoding type. Default: UTF-8. Supported: SHIFT_JIS, gbk
    --format: string@[human-readable json]    # Use this output format. Can be 'human-readable' or 'json'. Can be set as the OP_FORMAT environment variable. (default "human-readable")
    --iso-timestamps                          # Format timestamps according to ISO 8601 / RFC 3339. Can be set as the OP_ISO_TIMESTAMPS environment variable
    --no-color                                # Print output without color
    --session: string@none                    # Authenticate with this session token. 1Password CLI outputs session tokens for successful 'op signin' commands when 1Password app integration is not enabled
    --version(-v)                             # Version for op
    --help(-h)                                # Help for get
    vaults?: string@op-vault                  # [{ <vaultName> | <vaultID> | - }]
]

# Edit a vault's name, description, icon, or Travel Mode status
export extern "op vault edit" [
    --account: string@op-account              # Select the account to execute the command by account shorthand, sign-in address, account ID, or user ID. For a list of available accounts, run 'op account list'. Can be set as the OP_ACCOUNT environment variable
    --cache                                   # Store and use cached information. Caching is enabled by default on UNIX-like systems. Caching is not available on Windows. Options: true, false. Can also be set with the OP_CACHE environment variable. (default true)
    --config: directory                       # Use this configuration directory
    --debug                                   # Enable debug mode. Can also be enabled by setting the OP_DEBUG environment variable to true
    --encoding: string@[UTF-8 SHIFT_JIS gbk]  # Use this character encoding type. Default: UTF-8. Supported: SHIFT_JIS, gbk
    --format: string@[human-readable json]    # Use this output format. Can be 'human-readable' or 'json'. Can be set as the OP_FORMAT environment variable. (default "human-readable")
    --iso-timestamps                          # Format timestamps according to ISO 8601 / RFC 3339. Can be set as the OP_ISO_TIMESTAMPS environment variable
    --no-color                                # Print output without color
    --session: string@none                    # Authenticate with this session token. 1Password CLI outputs session tokens for successful 'op signin' commands when 1Password app integration is not enabled
    --version(-v)                             # Version for op
    --description: string@none                # Change the vault's description
    --help(-h)                                # Help for edit
    --icon: string@[airplane application art-supplies bankers-box brown-briefcase brown-gate buildings cabin castle circle-of-dots coffee color-wheel curtained-window document doughnut fence galaxy gears globe green-backpack green-gem handshake heart-with-monitor house id-card jet large-ship luggage plant porthole puzzle rainbow record round-door sandals scales screwdriver shop tall-window treasure-chest vault-door vehicle wallet wrench]  # Change the vault's icon
    --name: string@none                       # Change the vault's name
    --travel-mode: string@[on off]            # Turn Travel Mode on or off for the vault. Only vaults with Travel Mode enabled are accessible while a user has Travel Mode turned on. (default off)
    vaults?: string@op-vault                  # [{ <vaultName> | <vaultID> | - }]
]

# Remove a vault
export extern "op vault delete" [
    --account: string@op-account              # Select the account to execute the command by account shorthand, sign-in address, account ID, or user ID. For a list of available accounts, run 'op account list'. Can be set as the OP_ACCOUNT environment variable
    --cache                                   # Store and use cached information. Caching is enabled by default on UNIX-like systems. Caching is not available on Windows. Options: true, false. Can also be set with the OP_CACHE environment variable. (default true)
    --config: directory                       # Use this configuration directory
    --debug                                   # Enable debug mode. Can also be enabled by setting the OP_DEBUG environment variable to true
    --encoding: string@[UTF-8 SHIFT_JIS gbk]  # Use this character encoding type. Default: UTF-8. Supported: SHIFT_JIS, gbk
    --format: string@[human-readable json]    # Use this output format. Can be 'human-readable' or 'json'. Can be set as the OP_FORMAT environment variable. (default "human-readable")
    --iso-timestamps                          # Format timestamps according to ISO 8601 / RFC 3339. Can be set as the OP_ISO_TIMESTAMPS environment variable
    --no-color                                # Print output without color
    --session: string@none                    # Authenticate with this session token. 1Password CLI outputs session tokens for successful 'op signin' commands when 1Password app integration is not enabled
    --version(-v)                             # Version for op
    --help(-h)                                # Help for delete
    vaults?: string@op-vault                  # [{ <vaultName> | <vaultID> | - }]
]

# List all vaults in the account
export extern "op vault list" [
    --account: string@op-account                # Select the account to execute the command by account shorthand, sign-in address, account ID, or user ID. For a list of available accounts, run 'op account list'. Can be set as the OP_ACCOUNT environment variable
    --cache                                     # Store and use cached information. Caching is enabled by default on UNIX-like systems. Caching is not available on Windows. Options: true, false. Can also be set with the OP_CACHE environment variable. (default true)
    --config: directory                         # Use this configuration directory
    --debug                                     # Enable debug mode. Can also be enabled by setting the OP_DEBUG environment variable to true
    --encoding: string@[UTF-8 SHIFT_JIS gbk]    # Use this character encoding type. Default: UTF-8. Supported: SHIFT_JIS, gbk
    --format: string@[human-readable json]      # Use this output format. Can be 'human-readable' or 'json'. Can be set as the OP_FORMAT environment variable. (default "human-readable")
    --iso-timestamps                            # Format timestamps according to ISO 8601 / RFC 3339. Can be set as the OP_ISO_TIMESTAMPS environment variable
    --no-color                                  # Print output without color
    --session: string@none                      # Authenticate with this session token. 1Password CLI outputs session tokens for successful 'op signin' commands when 1Password app integration is not enabled
    --version(-v)                               # Version for op
    (
        --group: string@op-group                # List vaults a group has access to
        | --user: string@op-user                # List vaults that a given user has access to
    )?
    --help(-h)                                  # Help for list
    --permission: list<string@$op_permissions>  # List only vaults that the specified user/group has this permission for
]

# Manage group vault access
export extern "op vault group" [
    --account: string@op-account              # Select the account to execute the command by account shorthand, sign-in address, account ID, or user ID. For a list of available accounts, run 'op account list'. Can be set as the OP_ACCOUNT environment variable
    --cache                                   # Store and use cached information. Caching is enabled by default on UNIX-like systems. Caching is not available on Windows. Options: true, false. Can also be set with the OP_CACHE environment variable. (default true)
    --config: directory                       # Use this configuration directory
    --debug                                   # Enable debug mode. Can also be enabled by setting the OP_DEBUG environment variable to true
    --encoding: string@[UTF-8 SHIFT_JIS gbk]  # Use this character encoding type. Default: UTF-8. Supported: SHIFT_JIS, gbk
    --format: string@[human-readable json]    # Use this output format. Can be 'human-readable' or 'json'. Can be set as the OP_FORMAT environment variable. (default "human-readable")
    --iso-timestamps                          # Format timestamps according to ISO 8601 / RFC 3339. Can be set as the OP_ISO_TIMESTAMPS environment variable
    --no-color                                # Print output without color
    --session: string@none                    # Authenticate with this session token. 1Password CLI outputs session tokens for successful 'op signin' commands when 1Password app integration is not enabled
    --version(-v)                             # Version for op
    --help(-h)                                # Help for group
]

# Grant a group permissions to a vault
export extern "op vault group grant" [
    --account: string@op-account                 # Select the account to execute the command by account shorthand, sign-in address, account ID, or user ID. For a list of available accounts, run 'op account list'. Can be set as the OP_ACCOUNT environment variable
    --cache                                      # Store and use cached information. Caching is enabled by default on UNIX-like systems. Caching is not available on Windows. Options: true, false. Can also be set with the OP_CACHE environment variable. (default true)
    --config: directory                          # Use this configuration directory
    --debug                                      # Enable debug mode. Can also be enabled by setting the OP_DEBUG environment variable to true
    --encoding: string@[UTF-8 SHIFT_JIS gbk]     # Use this character encoding type. Default: UTF-8. Supported: SHIFT_JIS, gbk
    --format: string@[human-readable json]       # Use this output format. Can be 'human-readable' or 'json'. Can be set as the OP_FORMAT environment variable. (default "human-readable")
    --iso-timestamps                             # Format timestamps according to ISO 8601 / RFC 3339. Can be set as the OP_ISO_TIMESTAMPS environment variable
    --no-color                                   # Print output without color
    --session: string@none                       # Authenticate with this session token. 1Password CLI outputs session tokens for successful 'op signin' commands when 1Password app integration is not enabled
    --version(-v)                                # Version for op
    --group: string@op-group                     # The group to receive access
    --help(-h)                                   # Help for grant
    --no-input                                   # Do not prompt for input on interactive terminal
    --permissions: list<string@$op_permissions>  # The permissions to grant to the group
    --vault: string@op-vault                     # The vault to grant group permissions to
]

# Revoke a portion or the entire access of a group to a vault
export extern "op vault group revoke" [
    --account: string@op-account                 # Select the account to execute the command by account shorthand, sign-in address, account ID, or user ID. For a list of available accounts, run 'op account list'. Can be set as the OP_ACCOUNT environment variable
    --cache                                      # Store and use cached information. Caching is enabled by default on UNIX-like systems. Caching is not available on Windows. Options: true, false. Can also be set with the OP_CACHE environment variable. (default true)
    --config: directory                          # Use this configuration directory
    --debug                                      # Enable debug mode. Can also be enabled by setting the OP_DEBUG environment variable to true
    --encoding: string@[UTF-8 SHIFT_JIS gbk]     # Use this character encoding type. Default: UTF-8. Supported: SHIFT_JIS, gbk
    --format: string@[human-readable json]       # Use this output format. Can be 'human-readable' or 'json'. Can be set as the OP_FORMAT environment variable. (default "human-readable")
    --iso-timestamps                             # Format timestamps according to ISO 8601 / RFC 3339. Can be set as the OP_ISO_TIMESTAMPS environment variable
    --no-color                                   # Print output without color
    --session: string@none                       # Authenticate with this session token. 1Password CLI outputs session tokens for successful 'op signin' commands when 1Password app integration is not enabled
    --version(-v)                                # Version for op
    --group: string@op-group                     # The group to revoke access from
    --help(-h)                                   # Help for revoke
    --no-input                                   # Do not prompt for input on interactive terminal
    --permissions: list<string@$op_permissions>  # The permissions to revoke from the group
    --vault: string@op-vault                     # The vault to revoke access to
]

# List all the groups that have access to the given vault
export extern "op vault group list" [
    --account: string@op-account              # Select the account to execute the command by account shorthand, sign-in address, account ID, or user ID. For a list of available accounts, run 'op account list'. Can be set as the OP_ACCOUNT environment variable
    --cache                                   # Store and use cached information. Caching is enabled by default on UNIX-like systems. Caching is not available on Windows. Options: true, false. Can also be set with the OP_CACHE environment variable. (default true)
    --config: directory                       # Use this configuration directory
    --debug                                   # Enable debug mode. Can also be enabled by setting the OP_DEBUG environment variable to true
    --encoding: string@[UTF-8 SHIFT_JIS gbk]  # Use this character encoding type. Default: UTF-8. Supported: SHIFT_JIS, gbk
    --format: string@[human-readable json]    # Use this output format. Can be 'human-readable' or 'json'. Can be set as the OP_FORMAT environment variable. (default "human-readable")
    --iso-timestamps                          # Format timestamps according to ISO 8601 / RFC 3339. Can be set as the OP_ISO_TIMESTAMPS environment variable
    --no-color                                # Print output without color
    --session: string@none                    # Authenticate with this session token. 1Password CLI outputs session tokens for successful 'op signin' commands when 1Password app integration is not enabled
    --version(-v)                             # Version for op
    --help(-h)                                # Help for list
    vault?: string@op-vault                   # The vault
]

# Manage user vault access
export extern "op vault user" [
    --account: string@op-account              # Select the account to execute the command by account shorthand, sign-in address, account ID, or user ID. For a list of available accounts, run 'op account list'. Can be set as the OP_ACCOUNT environment variable
    --cache                                   # Store and use cached information. Caching is enabled by default on UNIX-like systems. Caching is not available on Windows. Options: true, false. Can also be set with the OP_CACHE environment variable. (default true)
    --config: directory                       # Use this configuration directory
    --debug                                   # Enable debug mode. Can also be enabled by setting the OP_DEBUG environment variable to true
    --encoding: string@[UTF-8 SHIFT_JIS gbk]  # Use this character encoding type. Default: UTF-8. Supported: SHIFT_JIS, gbk
    --format: string@[human-readable json]    # Use this output format. Can be 'human-readable' or 'json'. Can be set as the OP_FORMAT environment variable. (default "human-readable")
    --iso-timestamps                          # Format timestamps according to ISO 8601 / RFC 3339. Can be set as the OP_ISO_TIMESTAMPS environment variable
    --no-color                                # Print output without color
    --session: string@none                    # Authenticate with this session token. 1Password CLI outputs session tokens for successful 'op signin' commands when 1Password app integration is not enabled
    --version(-v)                             # Version for op
    --help(-h)                                # Help for user
]

# Grant a user access to a vault
export extern "op vault user grant" [
    --account: string@op-account                 # Select the account to execute the command by account shorthand, sign-in address, account ID, or user ID. For a list of available accounts, run 'op account list'. Can be set as the OP_ACCOUNT environment variable
    --cache                                      # Store and use cached information. Caching is enabled by default on UNIX-like systems. Caching is not available on Windows. Options: true, false. Can also be set with the OP_CACHE environment variable. (default true)
    --config: directory                          # Use this configuration directory
    --debug                                      # Enable debug mode. Can also be enabled by setting the OP_DEBUG environment variable to true
    --encoding: string@[UTF-8 SHIFT_JIS gbk]     # Use this character encoding type. Default: UTF-8. Supported: SHIFT_JIS, gbk
    --format: string@[human-readable json]       # Use this output format. Can be 'human-readable' or 'json'. Can be set as the OP_FORMAT environment variable. (default "human-readable")
    --iso-timestamps                             # Format timestamps according to ISO 8601 / RFC 3339. Can be set as the OP_ISO_TIMESTAMPS environment variable
    --no-color                                   # Print output without color
    --session: string@none                       # Authenticate with this session token. 1Password CLI outputs session tokens for successful 'op signin' commands when 1Password app integration is not enabled
    --version(-v)                                # Version for op
    --help(-h)                                   # Help for grant
    --no-input                                   # Do not prompt for input on interactive terminal
    --permissions: list<string@$op_permissions>  # The permissions to grant to the user
    --user: string@op-user                       # The user to receive access
    --vault: string@op-vault                     # The vault to grant access to
]

# Revoke a portion or the entire access of a user to a vault
export extern "op vault user revoke" [
    --account: string@op-account                 # Select the account to execute the command by account shorthand, sign-in address, account ID, or user ID. For a list of available accounts, run 'op account list'. Can be set as the OP_ACCOUNT environment variable
    --cache                                      # Store and use cached information. Caching is enabled by default on UNIX-like systems. Caching is not available on Windows. Options: true, false. Can also be set with the OP_CACHE environment variable. (default true)
    --config: directory                          # Use this configuration directory
    --debug                                      # Enable debug mode. Can also be enabled by setting the OP_DEBUG environment variable to true
    --encoding: string@[UTF-8 SHIFT_JIS gbk]     # Use this character encoding type. Default: UTF-8. Supported: SHIFT_JIS, gbk
    --format: string@[human-readable json]       # Use this output format. Can be 'human-readable' or 'json'. Can be set as the OP_FORMAT environment variable. (default "human-readable")
    --iso-timestamps                             # Format timestamps according to ISO 8601 / RFC 3339. Can be set as the OP_ISO_TIMESTAMPS environment variable
    --no-color                                   # Print output without color
    --session: string@none                       # Authenticate with this session token. 1Password CLI outputs session tokens for successful 'op signin' commands when 1Password app integration is not enabled
    --version(-v)                                # Version for op
    --help                                       # Help for revoke
    --no-input                                   # Do not prompt for input on interactive terminal
    --permissions: list<string@$op_permissions>  # The permissions to revoke from the user
    --user: string@op-user                       # The user to revoke access from
    --vault: string@op-vault                     # The vault to revoke access to
]

# List all users with access to the vault and their permissions
export extern "op vault user list" [
    --account: string@op-account              # Select the account to execute the command by account shorthand, sign-in address, account ID, or user ID. For a list of available accounts, run 'op account list'. Can be set as the OP_ACCOUNT environment variable
    --cache                                   # Store and use cached information. Caching is enabled by default on UNIX-like systems. Caching is not available on Windows. Options: true, false. Can also be set with the OP_CACHE environment variable. (default true)
    --config: directory                       # Use this configuration directory
    --debug                                   # Enable debug mode. Can also be enabled by setting the OP_DEBUG environment variable to true
    --encoding: string@[UTF-8 SHIFT_JIS gbk]  # Use this character encoding type. Default: UTF-8. Supported: SHIFT_JIS, gbk
    --format: string@[human-readable json]    # Use this output format. Can be 'human-readable' or 'json'. Can be set as the OP_FORMAT environment variable. (default "human-readable")
    --iso-timestamps                          # Format timestamps according to ISO 8601 / RFC 3339. Can be set as the OP_ISO_TIMESTAMPS environment variable
    --no-color                                # Print output without color
    --session: string@none                    # Authenticate with this session token. 1Password CLI outputs session tokens for successful 'op signin' commands when 1Password app integration is not enabled
    --version(-v)                             # Version for op
    --help(-h)                                # Help for list
    vault: string@op-vault                    # The vault
]
# export alias "vault user ls" = op vault user list

# Generate shell completion information
export extern "op completion" [
    --account: string@op-account              # Select the account to execute the command by account shorthand, sign-in address, account ID, or user ID. For a list of available accounts, run 'op account list'. Can be set as the OP_ACCOUNT environment variable
    --cache                                   # Store and use cached information. Caching is enabled by default on UNIX-like systems. Caching is not available on Windows. Options: true, false. Can also be set with the OP_CACHE environment variable. (default true)
    --config: directory                       # Use this configuration directory
    --debug                                   # Enable debug mode. Can also be enabled by setting the OP_DEBUG environment variable to true
    --encoding: string@[UTF-8 SHIFT_JIS gbk]  # Use this character encoding type. Default: UTF-8. Supported: SHIFT_JIS, gbk
    --format: string@[human-readable json]    # Use this output format. Can be 'human-readable' or 'json'. Can be set as the OP_FORMAT environment variable. (default "human-readable")
    --iso-timestamps                          # Format timestamps according to ISO 8601 / RFC 3339. Can be set as the OP_ISO_TIMESTAMPS environment variable
    --no-color                                # Print output without color
    --session: string@none                    # Authenticate with this session token. 1Password CLI outputs session tokens for successful 'op signin' commands when 1Password app integration is not enabled
    --version(-v)                             # Version for op
    --help(-h)                                # Help for completion
    shell: string@[bash zsh fish powershell]  # The shell
]

# Inject secrets into a config file
export extern "op inject" [
    --account: string@op-account               # Select the account to execute the command by account shorthand, sign-in address, account ID, or user ID. For a list of available accounts, run 'op account list'. Can be set as the OP_ACCOUNT environment variable
    --cache                                    # Store and use cached information. Caching is enabled by default on UNIX-like systems. Caching is not available on Windows. Options: true, false. Can also be set with the OP_CACHE environment variable. (default true)
    --config: directory                        # Use this configuration directory
    --debug                                    # Enable debug mode. Can also be enabled by setting the OP_DEBUG environment variable to true
    --encoding: string@[UTF-8 SHIFT_JIS gbk]   # Use this character encoding type. Default: UTF-8. Supported: SHIFT_JIS, gbk
    --format: string@[human-readable json]     # Use this output format. Can be 'human-readable' or 'json'. Can be set as the OP_FORMAT environment variable. (default "human-readable")
    --iso-timestamps                           # Format timestamps according to ISO 8601 / RFC 3339. Can be set as the OP_ISO_TIMESTAMPS environment variable
    --no-color                                 # Print output without color
    --session: string@none                     # Authenticate with this session token. 1Password CLI outputs session tokens for successful 'op signin' commands when 1Password app integration is not enabled
    --version(-v)                              # Version for op
    --file-mode: string@[0600 0640 0644 0400]  # Set filemode for the output file. It is ignored without the --out-file flag. (default 0600)
    --force(-f)                                # Do not prompt for confirmation
    --help(-h)                                 # Help for inject
    --in-file(-i): path                        # The filename of a template file to inject
    --out-file(-o): path                       # Write the injected template to a file instead of stdout
]

# Read a secret reference
export extern "op read" [
    --account: string@op-account               # Select the account to execute the command by account shorthand, sign-in address, account ID, or user ID. For a list of available accounts, run 'op account list'. Can be set as the OP_ACCOUNT environment variable
    --cache                                    # Store and use cached information. Caching is enabled by default on UNIX-like systems. Caching is not available on Windows. Options: true, false. Can also be set with the OP_CACHE environment variable. (default true)
    --config: directory                        # Use this configuration directory
    --debug                                    # Enable debug mode. Can also be enabled by setting the OP_DEBUG environment variable to true
    --encoding: string@[UTF-8 SHIFT_JIS gbk]   # Use this character encoding type. Default: UTF-8. Supported: SHIFT_JIS, gbk
    --format: string@[human-readable json]     # Use this output format. Can be 'human-readable' or 'json'. Can be set as the OP_FORMAT environment variable. (default "human-readable")
    --iso-timestamps                           # Format timestamps according to ISO 8601 / RFC 3339. Can be set as the OP_ISO_TIMESTAMPS environment variable
    --no-color                                 # Print output without color
    --session: string@none                     # Authenticate with this session token. 1Password CLI outputs session tokens for successful 'op signin' commands when 1Password app integration is not enabled
    --version(-v)                              # Version for op
    --file-mode: string@[0600 0640 0644 0400]  # Set filemode for the output file. It is ignored without the --out-file flag. (default 0600)
    --force(-f)                                # Do not prompt for confirmation
    --help(-h)                                 # Help for read
    --no-newline(-n)                           # Do not print a new line after the secret
    --out-file(-o): path                       # Write the secret to a file instead of stdout
    reference: op-reference                    # The secret reference: op://VAULT/ITEM/FIELD
]

# Pass secrets as environment variables to a process
export extern "op run" [
    --account: string@op-account              # Select the account to execute the command by account shorthand, sign-in address, account ID, or user ID. For a list of available accounts, run 'op account list'. Can be set as the OP_ACCOUNT environment variable
    --cache                                   # Store and use cached information. Caching is enabled by default on UNIX-like systems. Caching is not available on Windows. Options: true, false. Can also be set with the OP_CACHE environment variable. (default true)
    --config: directory                       # Use this configuration directory
    --debug                                   # Enable debug mode. Can also be enabled by setting the OP_DEBUG environment variable to true
    --encoding: string@[UTF-8 SHIFT_JIS gbk]  # Use this character encoding type. Default: UTF-8. Supported: SHIFT_JIS, gbk
    --format: string@[human-readable json]    # Use this output format. Can be 'human-readable' or 'json'. Can be set as the OP_FORMAT environment variable. (default "human-readable")
    --iso-timestamps                          # Format timestamps according to ISO 8601 / RFC 3339. Can be set as the OP_ISO_TIMESTAMPS environment variable
    --no-color                                # Print output without color
    --session: string@none                    # Authenticate with this session token. 1Password CLI outputs session tokens for successful 'op signin' commands when 1Password app integration is not enabled
    --version(-v)                             # Version for op
    --env-file: path                          # Enable Dotenv integration with specific Dotenv files to parse. For example: --env-file=.env
    --help(-h)                                # Help for run
    --no-masking                              # Disable masking of secrets on stdout and stderr
    ...command: string@command                # The command to run
]

# Sign in to a 1Password account
export extern "op signin" [
    --account: string@op-account              # Select the account to execute the command by account shorthand, sign-in address, account ID, or user ID. For a list of available accounts, run 'op account list'. Can be set as the OP_ACCOUNT environment variable
    --cache                                   # Store and use cached information. Caching is enabled by default on UNIX-like systems. Caching is not available on Windows. Options: true, false. Can also be set with the OP_CACHE environment variable. (default true)
    --config: directory                       # Use this configuration directory
    --debug                                   # Enable debug mode. Can also be enabled by setting the OP_DEBUG environment variable to true
    --encoding: string@[UTF-8 SHIFT_JIS gbk]  # Use this character encoding type. Default: UTF-8. Supported: SHIFT_JIS, gbk
    --format: string@[human-readable json]    # Use this output format. Can be 'human-readable' or 'json'. Can be set as the OP_FORMAT environment variable. (default "human-readable")
    --iso-timestamps                          # Format timestamps according to ISO 8601 / RFC 3339. Can be set as the OP_ISO_TIMESTAMPS environment variable
    --no-color                                # Print output without color
    --session: string@none                    # Authenticate with this session token. 1Password CLI outputs session tokens for successful 'op signin' commands when 1Password app integration is not enabled
    --version(-v)                             # Version for op
    (
        --force(-f)                           # Ignore warnings and print raw output from this command
        | --raw                               # Only return the session token
    )?
    --help(-h)                                # Help for signin
]

# Sign out of a 1Password account
export extern "op signout" [
    --account: string@op-account              # Select the account to execute the command by account shorthand, sign-in address, account ID, or user ID. For a list of available accounts, run 'op account list'. Can be set as the OP_ACCOUNT environment variable
    --cache                                   # Store and use cached information. Caching is enabled by default on UNIX-like systems. Caching is not available on Windows. Options: true, false. Can also be set with the OP_CACHE environment variable. (default true)
    --config: directory                       # Use this configuration directory
    --debug                                   # Enable debug mode. Can also be enabled by setting the OP_DEBUG environment variable to true
    --encoding: string@[UTF-8 SHIFT_JIS gbk]  # Use this character encoding type. Default: UTF-8. Supported: SHIFT_JIS, gbk
    --format: string@[human-readable json]    # Use this output format. Can be 'human-readable' or 'json'. Can be set as the OP_FORMAT environment variable. (default "human-readable")
    --iso-timestamps                          # Format timestamps according to ISO 8601 / RFC 3339. Can be set as the OP_ISO_TIMESTAMPS environment variable
    --no-color                                # Print output without color
    --session: string@none                    # Authenticate with this session token. 1Password CLI outputs session tokens for successful 'op signin' commands when 1Password app integration is not enabled
    --version(-v)                             # Version for op
    --all                                     # Sign out of all signed-in accounts
    --forget                                  # Remove the details for a 1Password account from this device
    --help(-h)                                # Help for signout
]

# Check for and download updates.
export extern "op update" [
    --account: string@op-account              # Select the account to execute the command by account shorthand, sign-in address, account ID, or user ID. For a list of available accounts, run 'op account list'. Can be set as the OP_ACCOUNT environment variable
    --cache                                   # Store and use cached information. Caching is enabled by default on UNIX-like systems. Caching is not available on Windows. Options: true, false. Can also be set with the OP_CACHE environment variable. (default true)
    --config: directory                       # Use this configuration directory
    --debug                                   # Enable debug mode. Can also be enabled by setting the OP_DEBUG environment variable to true
    --encoding: string@[UTF-8 SHIFT_JIS gbk]  # Use this character encoding type. Default: UTF-8. Supported: SHIFT_JIS, gbk
    --format: string@[human-readable json]    # Use this output format. Can be 'human-readable' or 'json'. Can be set as the OP_FORMAT environment variable. (default "human-readable")
    --iso-timestamps                          # Format timestamps according to ISO 8601 / RFC 3339. Can be set as the OP_ISO_TIMESTAMPS environment variable
    --no-color                                # Print output without color
    --session: string@none                    # Authenticate with this session token. 1Password CLI outputs session tokens for successful 'op signin' commands when 1Password app integration is not enabled
    --version(-v)                             # Version for op
    --channel: string@[stable beta]           # Look for updates from a specific channel. allowed: stable, beta
    --directory: path                         # Download the update to this ''path''
    --help(-h)                                # Help for update
]

# Get information about a signed-in account
export extern "op whoami" [
    --account: string@op-account              # Select the account to execute the command by account shorthand, sign-in address, account ID, or user ID. For a list of available accounts, run 'op account list'. Can be set as the OP_ACCOUNT environment variable
    --cache                                   # Store and use cached information. Caching is enabled by default on UNIX-like systems. Caching is not available on Windows. Options: true, false. Can also be set with the OP_CACHE environment variable. (default true)
    --config: directory                       # Use this configuration directory
    --debug                                   # Enable debug mode. Can also be enabled by setting the OP_DEBUG environment variable to true
    --encoding: string@[UTF-8 SHIFT_JIS gbk]  # Use this character encoding type. Default: UTF-8. Supported: SHIFT_JIS, gbk
    --format: string@[human-readable json]    # Use this output format. Can be 'human-readable' or 'json'. Can be set as the OP_FORMAT environment variable. (default "human-readable")
    --iso-timestamps                          # Format timestamps according to ISO 8601 / RFC 3339. Can be set as the OP_ISO_TIMESTAMPS environment variable
    --no-color                                # Print output without color
    --session: string@none                    # Authenticate with this session token. 1Password CLI outputs session tokens for successful 'op signin' commands when 1Password app integration is not enabled
    --version(-v)                             # Version for op
    --help(-h)                                # Help for whoami
]
