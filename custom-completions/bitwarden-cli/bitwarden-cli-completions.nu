# Completions for the Bitwarden CLI (bw; flags from `bw --help` and https://bitwarden.com/help/cli/),
# in the completion language.
# Load with `use bitwarden-cli-completions.nu *`.

# --- Sources --------------------------------------------------------------------------------------

# Runs a read-only bw command on the unlocked vault and parses its JSON; [] when bw is missing,
# logged out or locked. bw never prompts (--nointeraction), and without a session key
# (BW_SESSION, or `bw --session`) it is not started at all.
def bw-vault [args: list<string>, session?: string]: nothing -> any {
    let key = $session | default ($env.BW_SESSION? | default '')
    if $key == '' { return [] }
    let out = try { ^bw ...$args --nointeraction --session $key | complete } catch { return [] }
    if $out.exit_code != 0 { return [] }
    try { $out.stdout | from json } catch { [] }
}

const BW_ITEM_TYPES = {'1': Login, '2': 'Secure note', '3': Card, '4': Identity, '5': 'SSH key'}

const BW_LIST_OBJECTS = [[value description];
    [items "Vault items"]
    [folders "Folders"]
    [collections "Collections"]
    [org-collections "Collections of an organization (--organizationid)"]
    [org-members "Members of an organization (--organizationid)"]
    [organizations "Organizations"]
]

const BW_GET_OBJECTS = [[value description];
    [item "An item, as JSON"]
    [username "The username of a login"]
    [password "The password of a login"]
    [uri "The first URI of a login"]
    [totp "The current TOTP code of a login"]
    [notes "The notes of an item"]
    [exposed "How often the password of a login appears in data breaches"]
    [attachment "An attachment of an item (--itemid)"]
    [folder "A folder"]
    [collection "A collection"]
    [org-collection "A collection of an organization (--organizationid)"]
    [organization "An organization"]
    [template "A JSON template for create and edit"]
    [fingerprint "The fingerprint phrase of a user (me: yours)"]
    [send "A Send"]
]

const BW_CREATE_OBJECTS = [[value description];
    [item "An item"]
    [attachment "An attachment (--file, --itemid)"]
    [folder "A folder"]
    [org-collection "A collection of an organization (--organizationid)"]
]

const BW_EDIT_OBJECTS = [[value description];
    [item "An item"]
    [item-collections "The collections of an item"]
    [folder "A folder"]
    [org-collection "A collection of an organization (--organizationid)"]
]

const BW_DELETE_OBJECTS = [[value description];
    [item "An item (to the trash, unless --permanent)"]
    [attachment "An attachment (--itemid)"]
    [folder "A folder"]
    [org-collection "A collection of an organization (--organizationid)"]
]

# The objects `bw get template` describes.
const BW_TEMPLATES = [[value description];
    [item "An item"]
    [item.field "A custom field"]
    [item.login "A login"]
    [item.login.uri "A login URI"]
    [item.card "A card"]
    [item.identity "An identity"]
    [item.securenote "A secure note"]
    [folder "A folder"]
    [collection "A collection"]
    [item-collections "The collections of an item"]
    [org-collection "A collection of an organization"]
]

const BW_SEND_TEMPLATES = [[value description];
    [send.text "A text Send"]
    [send.file "A file Send"]
]

const BW_LOGIN_METHODS = [[value description];
    ['0' "Authenticator app"]
    ['1' "Email"]
    ['3' "YubiKey OTP"]
]

const BW_EXPORT_FORMATS = [[value description];
    [csv "CSV (default)"]
    [json "JSON"]
    [encrypted_json "Encrypted JSON (with your account key, or --password)"]
    [zip "A ZIP file with the attachments"]
]

const BW_ORGANIZATION_FILTERS = [[value description];
    ["null" "Not in an organization"]
    [notnull "In any organization"]
]

# The items of the vault, described by name, username and type.
@refresh 30sec
def bw-items [--session: string]: nothing -> table<value: string, description: string> {
    bw-vault [list items] $session | each {|item|
        let user = $item.login?.username? | default ''
        let kind = $BW_ITEM_TYPES | get -o ($item.type | into string) | default Item
        let name = [$item.name $user] | where $it != '' | str join ' · '
        {value: $item.id, description: $"($name) \(($kind))"}
    }
}

# The items in the trash.
@refresh 30sec
def bw-trash [--session: string]: nothing -> table<value: string, description: string> {
    bw-vault [list items --trash] $session | each {|item| {value: $item.id, description: $item.name} }
}

# The folders; `null` is "No folder".
@refresh 30sec
def bw-folders [--session: string]: nothing -> table<value: string, description: string> {
    bw-vault [list folders] $session | each {|folder| {value: ($folder.id | default 'null'), description: $folder.name} }
}

# The collections, with their organization (which narrows them to --organizationid).
@refresh 30sec
def bw-collections [--session: string]: nothing -> table<value: string, description: string, organizationid: string> {
    bw-vault [list collections] $session
    | each {|c| {value: $c.id, description: $c.name, organizationid: $c.organizationId} }
}

# The organizations.
@refresh 30sec
def bw-organizations [--session: string]: nothing -> table<value: string, description: string> {
    bw-vault [list organizations] $session | each {|org| {value: $org.id, description: $org.name} }
}

# The attachments of the item --itemid names.
@refresh 30sec
def bw-attachments [--itemid: string, --session: string]: nothing -> table<value: string, description: string> {
    if ($itemid | is-empty) { return [] }
    bw-vault [get item $itemid] $session | get -o attachments | default []
    | each {|a| {value: $a.id, description: $"($a.fileName) \(($a.sizeName? | default ''))"} }
}

# The Sends you own.
@refresh 30sec
def bw-sends [--session: string]: nothing -> table<value: string, description: string> {
    bw-vault [send list] $session | each {|send|
        let kind = if $send.type == 1 { 'file' } else { 'text' }
        {value: $send.id, description: $"($send.name) \(($kind))"}
    }
}

# The id of a `bw get`, `edit` or `delete` object: what the objects of that kind are.
@refresh 30sec
def bw-object-ids [--object: string, --itemid: string, --session: string]: nothing -> table<value: string, description: string> {
    match $object {
        item | username | password | uri | totp | notes | exposed | item-collections => (bw-items --session $session)
        attachment => (bw-attachments --itemid $itemid --session $session)
        folder => (bw-folders --session $session | where value != 'null')
        collection | org-collection => (bw-collections --session $session)
        organization => (bw-organizations --session $session)
        send => (bw-sends --session $session)
        template => $BW_TEMPLATES
        fingerprint => [{value: me, description: 'Your own fingerprint phrase'}]
        _ => []
    }
}

# The id of a `bw edit` object (edit has no attachments, so no --itemid).
@refresh 30sec
def bw-edit-ids [--object: string, --session: string]: nothing -> table<value: string, description: string> {
    bw-object-ids --object $object --session $session
}

# The formats `bw import` reads (`bw import --formats`, which needs an unlocked vault).
@refresh once
def bw-import-formats [--session: string]: nothing -> table<value: string> {
    let key = $session | default ($env.BW_SESSION? | default '')
    if $key == '' { return [] }
    let out = try { ^bw import --formats --nointeraction --session $key | complete } catch { return [] }
    if $out.exit_code != 0 { return [] }
    $out.stdout | lines | str trim | str replace --regex '^[-*]\s*' '' | where $it =~ '^[a-z0-9_]+$' | wrap value
}

# An organization id, or `null` (none) / `notnull` (any), for the filters of `bw list`.
type bw-organization-filter = string@bw-organizations | string@$BW_ORGANIZATION_FILTERS

# --- bw -------------------------------------------------------------------------------------------

# Help or version instead of a command.
export extern bw [
    (
        --help(-h)  # Display help for the command
        | --version(-v)  # Output the version number
    )
]

# The Bitwarden password manager CLI.
export extern bw [
    --pretty  # Format JSON output, indented with two spaces
    --raw  # Return raw output instead of a descriptive message
    --response  # Return the response output as JSON
    --cleanexit  # Exit with 0 unless an error is thrown
    --quiet  # Do not write anything to stdout
    --nointeraction  # Do not prompt for interactive input
    --session: string@none  # The session key to use instead of BW_SESSION
]

# --- bw: account and session ----------------------------------------------------------------------

# Log in to a user account.
@at-most-one [--sso --apikey]
@at-most-one [--passwordenv --passwordfile]
export extern "bw login" [
    email?: string@none  # The email address of the account
    password?: string@none  # The master password
    --method: string@$BW_LOGIN_METHODS  # The two-step login method
    --code: string@none  # The two-step login code
    --sso[=]: string@none  # Log in with single sign-on (=IDENTIFIER: the organization's identifier)
    --apikey  # Log in with an API key
    --passwordenv: string@env  # The environment variable that holds the master password
    --passwordfile: path  # A file whose first line is the master password
    --check  # Check whether you are logged in
    --raw  # Only print the session key
    --help(-h)  # Display help for the command
]

# Log out of the account.
export extern "bw logout" [
    --help(-h)  # Display help for the command
]

# Lock the vault and destroy the active session keys.
export extern "bw lock" [
    --help(-h)  # Display help for the command
]

# Unlock the vault and print a new session key (older keys stop working).
@at-most-one [--passwordenv --passwordfile]
export extern "bw unlock" [
    password?: string@none  # The master password
    --check  # Check whether the vault is unlocked
    --passwordenv: string@env  # The environment variable that holds the master password
    --passwordfile: path  # A file whose first line is the master password
    --raw  # Only print the session key
    --help(-h)  # Display help for the command
]

# Pull the latest vault data from the server.
export extern "bw sync" [
    --force(-f)  # Force a full sync
    --last  # Print the date of the last sync
    --help(-h)  # Display help for the command
]

# Show the server, the last sync, the user and the vault status (unauthenticated, locked, unlocked).
export extern "bw status" [
    --help(-h)  # Display help for the command
]

# Configure the CLI.
export extern "bw config" [
    setting: string@[server]  # The setting (server: the URL of a self-hosted installation)
    value?: string@none  # Its new value (none: print it)
    --web-vault: string@none  # A web vault URL that differs from the base URL
    --api: string@none  # An API URL that differs from the base URL
    --identity: string@none  # An identity URL that differs from the base URL
    --icons: string@none  # An icons service URL that differs from the base URL
    --notifications: string@none  # A notifications URL that differs from the base URL
    --events: string@none  # An events URL that differs from the base URL
    --key-connector: string@none  # The URL of your Key Connector server
    --help(-h)  # Display help for the command
]

# Start a RESTful API web server.
export extern "bw serve" [
    --hostname: string@none  # The hostname to bind to (default: localhost; all: no binding)
    --port: int@none  # The port to listen on (default: 8087)
    --disable-origin-protection  # Allow requests with an Origin header (exposes you to CSRF attacks)
    --help(-h)  # Display help for the command
]

# Check for a newer version and print where to download it.
export extern "bw update" [
    --help(-h)  # Display help for the command
]

# Print the version of the Bitwarden SDK.
export extern "bw sdk-version" [
    --help(-h)  # Display help for the command
]

# Print the shell completion script.
export extern "bw completion" [
    --shell: string@[zsh]  # The shell
    --help(-h)  # Display help for the command
]

# --- bw: tools ------------------------------------------------------------------------------------

# Generate a password (default -uln --length 14).
export extern "bw generate" [
    --uppercase(-u)  # Include uppercase characters
    --lowercase(-l)  # Include lowercase characters
    --number(-n)  # Include numbers
    --special(-s)  # Include special characters
    --length: int@none  # The length (at least 5)
    --minNumber: int@none  # The least number of numbers
    --minSpecial: int@none  # The least number of special characters
    --ambiguous  # Avoid ambiguous characters
    --help(-h)  # Display help for the command
]

# Generate a passphrase.
export extern "bw generate" [
    (--passphrase(-p))  # Generate a passphrase
    --words: int@none  # The number of words (at least 3)
    --separator: string@[space empty -]  # The word separator
    --capitalize(-c)  # Capitalize the words
    --includeNumber  # Include a number
    --help(-h)  # Display help for the command
]

# Base64-encode stdin (to make the encodedJson of create and edit).
export extern "bw encode" [
    --help(-h)  # Display help for the command
]

# --- bw: the vault --------------------------------------------------------------------------------

# List objects of the vault, as a JSON array.
export extern "bw list" [
    object: string@$BW_LIST_OBJECTS  # What to list
    --search: string@none  # Only the objects matching this search
    --url: string@none  # Only the logins matching this URL
    --folderid: string@bw-folders  # Only the items in this folder (null: in none)
    --collectionid: string@bw-collections  # Only the items in this collection
    --organizationid: bw-organization-filter  # Only the items or collections of this organization (null: none, notnull: any)
    --trash  # Only the items in the trash
    --archived  # Only the archived items
    --help(-h)  # Display help for the command
]

# Get an object of the vault.
export extern "bw get" [
    object: string@$BW_GET_OBJECTS  # What to get
    id: string@bw-object-ids  # Its id, or a search term
    --itemid: string@bw-items  # The item of the attachment
    --output: path  # The file or directory to save the attachment to
    --organizationid: string@bw-organizations  # The organization of an organization object
    --help(-h)  # Display help for the command
]

# Create an object in the vault.
export extern "bw create" [
    object: string@$BW_CREATE_OBJECTS  # What to create
    encodedJson?: string@none  # The object as base64-encoded JSON (or from stdin)
    --file: path  # The file to attach
    --itemid: string@bw-items  # The item to attach the file to
    --organizationid: string@bw-organizations  # The organization of an organization object
    --help(-h)  # Display help for the command
]

# Edit an object of the vault.
export extern "bw edit" [
    object: string@$BW_EDIT_OBJECTS  # What to edit
    id: string@bw-edit-ids  # Its id
    encodedJson?: string@none  # The new object as base64-encoded JSON (or from stdin)
    --organizationid: string@bw-organizations  # The organization of an organization object
    --help(-h)  # Display help for the command
]

# Delete an object from the vault.
export extern "bw delete" [
    object: string@$BW_DELETE_OBJECTS  # What to delete
    id: string@bw-object-ids  # Its id
    --itemid: string@bw-items  # The item of the attachment
    --organizationid: string@bw-organizations  # The organization of an organization object
    --permanent(-p)  # Delete the item for good instead of moving it to the trash
    --help(-h)  # Display help for the command
]

# Restore an item from the trash or the archive.
export extern "bw restore" [
    object: string@[item]  # What to restore
    id: string@bw-trash  # The item
    --help(-h)  # Display help for the command
]

# Archive an item.
export extern "bw archive" [
    object: string@[item]  # What to archive
    id: string@bw-items  # The item
    --help(-h)  # Display help for the command
]

# Move an item to an organization.
export extern "bw move" [
    id: string@bw-items  # The item
    organizationId: string@bw-organizations  # The organization
    encodedJson?: string@none  # The collection ids, as a base64-encoded JSON array (or from stdin)
    --help(-h)  # Display help for the command
]

# Move an item to an organization (deprecated: use bw move).
export extern "bw share" [
    id: string@bw-items  # The item
    organizationId: string@bw-organizations  # The organization
    encodedJson?: string@none  # The collection ids, as a base64-encoded JSON array (or from stdin)
    --help(-h)  # Display help for the command
]

# Confirm a member of an organization.
export extern "bw confirm" [
    object: string@[org-member]  # What to confirm
    id: string@none  # The id of the member
    --organizationid: string@bw-organizations  # The organization
    --help(-h)  # Display help for the command
]

# List the formats bw import reads.
export extern "bw import" [
    (--formats)  # List the formats
]

# Import vault data from a file.
@at-most-one [--passwordenv --passwordfile]
export extern "bw import" [
    format?: string@bw-import-formats  # The format of the file
    input?: path  # The file to import
    --organizationid: string@bw-organizations  # Import into this organization
    --keyfile: path  # The key file of a KeePass (kdbx) database
    --passwordenv: string@env  # The environment variable that holds the file's password
    --passwordfile: path  # A file whose first line is the file's password
    --help(-h)  # Display help for the command
]

# Export the vault to a CSV, JSON or ZIP file.
export extern "bw export" [
    --output: path  # The file or directory to write (with --raw and none: stdout)
    --format: string@$BW_EXPORT_FORMATS  # The file format (default: csv)
    --password: string@none  # Encrypt encrypted_json with this password instead of your account key
    --organizationid: string@bw-organizations  # Export this organization's vault
    --help(-h)  # Display help for the command
]

# --- bw send --------------------------------------------------------------------------------------

# Create a file Send, or work with Sends through the subcommands.
@at-most-one [--password --emails]
export extern "bw send" [
    data: path  # The file to send
    (--file(-f))  # The data is the path of a file
    --deleteInDays(-d): int@none  # Delete the Send after this many days (default: 7)
    --password: string@none  # A password needed to access the Send
    --emails: list<string@none>  # The email addresses that may access the Send
    --maxAccessCount(-a): int@none  # The most times the Send may be accessed
    --name(-n): string@none  # The name (default: the file name)
    --notes: string@none  # Notes for the Send
    --fullObject  # Print the whole Send object, not only its URL
    --help(-h)  # Display help for the command
]

# Create a text Send, or work with Sends through the subcommands.
@at-most-one [--password --emails]
export extern "bw send" [
    data?: string@none  # The text to send (or from stdin)
    --deleteInDays(-d): int@none  # Delete the Send after this many days (default: 7)
    --password: string@none  # A password needed to access the Send
    --emails: list<string@none>  # The email addresses that may access the Send
    --maxAccessCount(-a): int@none  # The most times the Send may be accessed
    --hidden  # Hide the text in the web vault by default
    --name(-n): string@none  # The name (default: a GUID)
    --notes: string@none  # Notes for the Send
    --fullObject  # Print the whole Send object, not only its URL
    --help(-h)  # Display help for the command
]

# List the Sends you own.
export extern "bw send list" [
    --help(-h)  # Display help for the command
]

# Print a JSON template of a Send.
export extern "bw send template" [
    object: string@$BW_SEND_TEMPLATES  # The kind of Send
    --help(-h)  # Display help for the command
]

# Get a Send you own.
@at-most-one [--text --output]
export extern "bw send get" [
    id: string@bw-sends  # Its id, or a search term
    --text  # Print the text of a text Send
    --output: path  # The file or directory to save a file Send to
    --help(-h)  # Display help for the command
]

# Create a Send from JSON (options in the JSON take precedence).
@at-most-one [--file --text]
export extern "bw send create" [
    encodedJson?: string@none  # The Send as JSON (or from stdin)
    --file: path  # The file to send
    --text: string@none  # The text to send
    --hidden  # Hide the text by default (with --text)
    --help(-h)  # Display help for the command
]

# Edit a Send (a file Send's file cannot change).
export extern "bw send edit" [
    encodedJson?: string@none  # The new Send as JSON (or from stdin)
    --itemid: string@bw-sends  # The Send to edit, overriding the id in the JSON
    --help(-h)  # Display help for the command
]

# Remove the password of a Send.
export extern "bw send remove-password" [
    id: string@bw-sends  # The Send
    --help(-h)  # Display help for the command
]

# Delete a Send.
export extern "bw send delete" [
    id: string@bw-sends  # The Send
    --help(-h)  # Display help for the command
]

# Access a Send from its URL.
@at-most-one [--password --passwordenv --passwordfile]
export extern "bw send receive" [
    url: string@none  # The URL of the Send
    --password: string@none  # The password of the Send
    --passwordenv: string@env  # The environment variable that holds the password
    --passwordfile: path  # A file whose first line is the password
    --obj  # Print the Send's JSON object instead of its content
    --output: path  # The file to save a file Send to
    --help(-h)  # Display help for the command
]

# Access a Send from its URL.
@at-most-one [--password --passwordenv --passwordfile]
export extern "bw receive" [
    url: string@none  # The URL of the Send
    --password: string@none  # The password of the Send
    --passwordenv: string@env  # The environment variable that holds the password
    --passwordfile: path  # A file whose first line is the password
    --obj  # Print the Send's JSON object instead of its content
    --output: path  # The file to save a file Send to
    --help(-h)  # Display help for the command
]
