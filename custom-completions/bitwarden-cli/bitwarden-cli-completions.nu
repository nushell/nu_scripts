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

const BW_LIST_OBJECTS = {
    items: "Vault items"
    folders: "Folders"
    collections: "Collections"
    org-collections: "Collections of an organization (--organizationid)"
    org-members: "Members of an organization (--organizationid)"
    organizations: "Organizations"
}

const BW_GET_OBJECTS = {
    item: "An item, as JSON"
    username: "The username of a login"
    password: "The password of a login"
    uri: "The first URI of a login"
    totp: "The current TOTP code of a login"
    notes: "The notes of an item"
    exposed: "How often the password of a login appears in data breaches"
    attachment: "An attachment of an item (--itemid)"
    folder: "A folder"
    collection: "A collection"
    org-collection: "A collection of an organization (--organizationid)"
    organization: "An organization"
    template: "A JSON template for create and edit"
    fingerprint: "The fingerprint phrase of a user (me: yours)"
    send: "A Send"
}

const BW_CREATE_OBJECTS = {
    item: "An item"
    attachment: "An attachment (--file, --itemid)"
    folder: "A folder"
    org-collection: "A collection of an organization (--organizationid)"
}

const BW_EDIT_OBJECTS = {
    item: "An item"
    item-collections: "The collections of an item"
    folder: "A folder"
    org-collection: "A collection of an organization (--organizationid)"
}

const BW_DELETE_OBJECTS = {
    item: "An item (to the trash, unless --permanent)"
    attachment: "An attachment (--itemid)"
    folder: "A folder"
    org-collection: "A collection of an organization (--organizationid)"
}

# The objects `bw get template` describes.
const BW_TEMPLATES = [[value description];
    [item "An item"]
    [item.field "A custom field"]
    [item.login "A login"]
    [item.login.uri "A login URI"]
    [item.card "A card"]
    [item.identity "An identity"]
    [item.securenote "A secure note"]
    [item.sshkey "An SSH key"]
    [folder "A folder"]
    [collection "A collection"]
    [item-collections "The collections of an item"]
    [org-collection "A collection of an organization"]
]

const BW_SEND_TEMPLATES = {
    "send.text": "A text Send"
    "send.file": "A file Send"
}

const BW_LOGIN_METHODS = {
    '0': "Authenticator app (TOTP)"
    '1': "Email verification code"
    '3': "YubiKey OTP"
}

const BW_EXPORT_FORMATS = {
    csv: "CSV (default)"
    json: "JSON"
    encrypted_json: "Encrypted JSON (with your account key, or --password)"
    zip: "A ZIP file with the attachments"
}

# The formats `bw import` reads (`bw import --formats`).
const BW_IMPORT_FORMATS = {
    "1password1pif": "1Password (1pif)"
    "1password1pux": "1Password (1pux)"
    "1passwordmaccsv": "1Password 6 and 7 Mac (csv)"
    "1passwordwincsv": "1Password 6 and 7 Windows (csv)"
    arccsv: "Arc Browser (csv)"
    ascendocsv: "Ascendo DataVault (csv)"
    avastcsv: "Avast Passwords (csv)"
    avastjson: "Avast Passwords (json)"
    aviracsv: "Avira (csv)"
    bitwardencsv: "Bitwarden (csv)"
    bitwardenjson: "Bitwarden (json)"
    blackberrycsv: "BlackBerry Password Keeper (csv)"
    blurcsv: "Blur (csv)"
    bravecsv: "Brave (csv)"
    buttercupcsv: "Buttercup (csv)"
    chromecsv: "Chrome (csv)"
    clipperzhtml: "Clipperz (html)"
    codebookcsv: "Codebook (csv)"
    dashlanecsv: "Dashlane (csv)"
    dashlanejson: "Dashlane (json)"
    delineacsv: "Delinea Secret Server (csv)"
    delineaxml: "Delinea Secret Server (xml)"
    edgecsv: "Microsoft Edge (csv)"
    encryptrcsv: "Encryptr (csv)"
    enpasscsv: "Enpass (csv)"
    enpassjson: "Enpass (json)"
    firefoxcsv: "Firefox (csv)"
    fsecurefsk: "F-Secure KEY (fsk)"
    gnomejson: "GNOME Passwords and Keys / Seahorse (json)"
    kasperskytxt: "Kaspersky Password Manager (txt)"
    keepass2xml: "KeePass 2 (xml)"
    keepasskdbx: "KeePass 2 (kdbx)"
    keepassxcsv: "KeePassX (csv)"
    keeper: "Keeper (csv/json)"
    keepercsv: "Keeper (csv)"
    keeperjson: "Keeper (json)"
    lastpasscsv: "LastPass (csv)"
    logmeoncecsv: "LogMeOnce (csv)"
    meldiumcsv: "Meldium (csv)"
    msecurecsv: "mSecure (csv)"
    mykicsv: "Myki (csv)"
    netwrixpasswordsecure: "Netwrix Password Secure (csv)"
    nordpasscsv: "NordPass (csv)"
    operacsv: "Opera (csv)"
    padlockcsv: "Padlock (csv)"
    passboltcsv: "Passbolt (csv)"
    passkeepcsv: "PassKeep (csv)"
    passkyjson: "Passky (json)"
    passmanjson: "Passman (json)"
    passpackcsv: "Passpack (csv)"
    passwordagentcsv: "Password Agent (csv)"
    passwordbossjson: "Password Boss (json)"
    passworddepot17xml: "Password Depot 17 (xml)"
    passworddragonxml: "Password Dragon (xml)"
    passwordwallettxt: "PasswordWallet (txt)"
    passwordxpcsv: "PasswordXP (csv)"
    protonpass: "Proton Pass (zip/json)"
    psonojson: "Psono (json)"
    pwsafexml: "Password Safe (xml)"
    remembearcsv: "RememBear (csv)"
    roboformcsv: "RoboForm (csv)"
    safaricsv: "Safari and macOS Passwords (csv)"
    safeincloudxml: "SafeInCloud (xml)"
    saferpasscsv: "SaferPass (csv)"
    securesafecsv: "SecureSafe (csv)"
    splashidcsv: "SplashID (csv)"
    stickypasswordxml: "Sticky Password (xml)"
    truekeycsv: "True Key (csv)"
    upmcsv: "Universal Password Manager (csv)"
    vivaldicsv: "Vivaldi (csv)"
    yoticsv: "Yoti (csv)"
    zohovaultcsv: "Zoho Vault (csv)"
}

const BW_ORGANIZATION_FILTERS = {
    "null": "Not in an organization"
    notnull: "In any organization"
}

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

# --- bw -------------------------------------------------------------------------------------------

# Print help or the version.
export extern bw [
    (
        --help(-h)       # Display help for the command
        | --version(-v)  # Output the version number
    )
]

# The Bitwarden password manager CLI.
@global [--pretty --raw --response --cleanexit --quiet --nointeraction --session --help]
export extern bw [
    --pretty  # Format JSON output, indented with two spaces
    --raw  # Return raw output instead of a descriptive message
    --response  # Return the response output as JSON
    --cleanexit  # Exit with 0 unless an error is thrown
    --quiet  # Do not write anything to stdout
    --nointeraction  # Do not prompt for interactive input
    --session: string  # The session key to use instead of BW_SESSION
    --help(-h)  # Display help for the command
]

# --- bw: account and session ----------------------------------------------------------------------

# Log in to a user account.
@at-most-one [--sso --apikey]
@at-most-one [--passwordenv --passwordfile]
export extern "bw login" [
    email?: string  # The email address of the account
    password?: string  # The master password
    --method: string@$BW_LOGIN_METHODS  # The two-step login method
    --code: string  # The two-step login code
    --sso?: string  # Log in with single sign-on, optionally with the organization's identifier
    --apikey  # Log in with an API key
    --passwordenv: string@env  # The environment variable that holds the master password
    --passwordfile: path  # A file whose first line is the master password
    --check  # Check whether you are logged in
]

# Log out of the account.
export extern "bw logout" []

# Lock the vault and destroy the active session keys.
export extern "bw lock" []

# Unlock the vault and print a new session key (older keys stop working).
@at-most-one [--passwordenv --passwordfile]
export extern "bw unlock" [
    password?: string  # The master password
    --check  # Check whether the vault is unlocked
    --passwordenv: string@env  # The environment variable that holds the master password
    --passwordfile: path  # A file whose first line is the master password
]

# Pull the latest vault data from the server.
export extern "bw sync" [
    --force(-f)  # Force a full sync
    --last  # Print the date of the last sync
]

# Show the server, the last sync, the user and the vault status (unauthenticated, locked, unlocked).
export extern "bw status" []

# Configure the CLI.
export extern "bw config" [
    setting: string@[server]  # The setting (server: the URL of a self-hosted installation)
    value?: string  # Its new value (none: print it)
    --web-vault: string  # A web vault URL that differs from the base URL
    --api: string  # An API URL that differs from the base URL
    --identity: string  # An identity URL that differs from the base URL
    --icons: string  # An icons service URL that differs from the base URL
    --notifications: string  # A notifications URL that differs from the base URL
    --events: string  # An events URL that differs from the base URL
    --key-connector: string  # The URL of your Key Connector server
]

# Start a RESTful API web server.
export extern "bw serve" [
    --hostname: string  # The hostname to bind to (default: localhost; all: no binding)
    --port: int  # The port to listen on (default: 8087)
    --disable-origin-protection  # Allow requests with an Origin header (exposes you to CSRF attacks)
]

# Check for a newer version and print where to download it.
export extern "bw update" []

# Print the version of the Bitwarden SDK.
export extern "bw sdk-version" []

# Print the shell completion script.
export extern "bw completion" [
    --shell: string@[zsh]  # The shell
]

# --- bw: tools ------------------------------------------------------------------------------------

# Generate a password (default -uln --length 14).
export extern "bw generate" [
    --uppercase(-u)  # Include uppercase characters
    --lowercase(-l)  # Include lowercase characters
    --number(-n)  # Include numbers
    --special(-s)  # Include special characters
    --length: int  # The length (at least 5)
    --minNumber: int  # The least number of numbers
    --minSpecial: int  # The least number of special characters
    --ambiguous  # Avoid ambiguous characters
]

# Generate a passphrase.
export extern "bw generate" [
    (--passphrase(-p))  # Generate a passphrase
    --words: int  # The number of words (at least 3)
    --separator: string@[space empty -]  # The word separator
    --capitalize(-c)  # Capitalize the words
    --includeNumber  # Include a number
]

# Base64-encode stdin (to make the encodedJson of create and edit).
export extern "bw encode" []

# --- bw: the vault --------------------------------------------------------------------------------

# List objects of the vault, as a JSON array.
@example "Search and display items from Bitwarden vault" "bw list items --search <github>"
export extern "bw list" [
    object: string@$BW_LIST_OBJECTS  # What to list
    --search: string  # Only the objects matching this search
    --url: string  # Only the logins matching this URL
    --folderid: string@bw-folders  # Only the items in this folder (null: in none)
    --collectionid: string@bw-collections  # Only the items in this collection
    --organizationid: string@bw-organizations | string@$BW_ORGANIZATION_FILTERS  # Only the items or collections of this organization (null: none, notnull: any)
    --trash  # Only the items in the trash
    --archived  # Only the archived items
]

# Get an object of the vault.
@example "Display a particular item from Bitwarden vault" "bw get item <github>"
export extern "bw get" [
    object: string@$BW_GET_OBJECTS  # What to get
    id: string@bw-object-ids  # Its id, or a search term
    --itemid: string@bw-items  # The item of the attachment
    --output: path  # The file or directory to save the attachment to
    --organizationid: string@bw-organizations  # The organization of an organization object
]

# Create an object in the vault.
export extern "bw create" [
    object: string@$BW_CREATE_OBJECTS  # What to create
    encodedJson?: string  # The object as base64-encoded JSON (or from stdin)
    --file: path  # The file to attach
    --itemid: string@bw-items  # The item to attach the file to
    --organizationid: string@bw-organizations  # The organization of an organization object
]

# Edit an object of the vault.
export extern "bw edit" [
    object: string@$BW_EDIT_OBJECTS  # What to edit
    id: string@bw-edit-ids  # Its id
    encodedJson?: string  # The new object as base64-encoded JSON (or from stdin)
    --organizationid: string@bw-organizations  # The organization of an organization object
]

# Delete an object from the vault.
export extern "bw delete" [
    object: string@$BW_DELETE_OBJECTS  # What to delete
    id: string@bw-object-ids  # Its id
    --itemid: string@bw-items  # The item of the attachment
    --organizationid: string@bw-organizations  # The organization of an organization object
    --permanent(-p)  # Delete the item for good instead of moving it to the trash
]

# Restore an item from the trash or the archive.
export extern "bw restore" [
    object: string@[item]  # What to restore
    id: string@bw-trash  # The item
]

# Archive an item.
export extern "bw archive" [
    object: string@[item]  # What to archive
    id: string@bw-items  # The item
]

# Move an item to an organization.
export extern "bw move" [
    id: string@bw-items  # The item
    organizationId: string@bw-organizations  # The organization
    encodedJson?: string  # The collection ids, as a base64-encoded JSON array (or from stdin)
]

# Move an item to an organization (deprecated: use bw move).
export extern "bw share" [
    id: string@bw-items  # The item
    organizationId: string@bw-organizations  # The organization
    encodedJson?: string  # The collection ids, as a base64-encoded JSON array (or from stdin)
]

# Confirm a member of an organization.
export extern "bw confirm" [
    object: string@[org-member]  # What to confirm
    id: string  # The id of the member
    --organizationid: string@bw-organizations  # The organization
]

# List the formats bw import reads.
export extern "bw import" [
    (--formats)  # List the formats
]

# Import vault data from a file.
@at-most-one [--passwordenv --passwordfile]
export extern "bw import" [
    format?: string@$BW_IMPORT_FORMATS  # The format of the file
    input?: path  # The file to import
    --organizationid: string@bw-organizations  # Import into this organization
    --keyfile: path  # The key file of a KeePass (kdbx) database
    --passwordenv: string@env  # The environment variable that holds the file's password
    --passwordfile: path  # A file whose first line is the file's password
]

# Export the vault to a CSV, JSON or ZIP file.
export extern "bw export" [
    --output: path  # The file or directory to write (with --raw and none: stdout)
    --format: string@$BW_EXPORT_FORMATS  # The file format (default: csv)
    --password: string  # Encrypt encrypted_json with this password instead of your account key
    --organizationid: string@bw-organizations  # Export this organization's vault
]

# Report on the vault's passwords.
export extern "bw report" [
    report: string@[password-health]  # The report
    --no-check-exposed  # Don't check the passwords against known breaches
]

# --- bw send --------------------------------------------------------------------------------------

# Create a file Send, or work with Sends through the subcommands.
@at-most-one [--password --emails]
export extern "bw send" [
    data: path  # The file to send
    (--file(-f))  # The data is the path of a file
    --deleteInDays(-d): int  # Delete the Send after this many days (default: 7)
    --password: string  # A password needed to access the Send
    --emails: list<string>  # The email addresses that may access the Send
    --maxAccessCount(-a): int  # The most times the Send may be accessed
    --name(-n): string  # The name (default: the file name)
    --notes: string  # Notes for the Send
    --fullObject  # Print the whole Send object, not only its URL
]

# Create a text Send, or work with Sends through the subcommands.
@at-most-one [--password --emails]
export extern "bw send" [
    data?: string  # The text to send (or from stdin)
    --deleteInDays(-d): int  # Delete the Send after this many days (default: 7)
    --password: string  # A password needed to access the Send
    --emails: list<string>  # The email addresses that may access the Send
    --maxAccessCount(-a): int  # The most times the Send may be accessed
    --hidden  # Hide the text in the web vault by default
    --name(-n): string  # The name (default: a GUID)
    --notes: string  # Notes for the Send
    --fullObject  # Print the whole Send object, not only its URL
]

# List the Sends you own.
export extern "bw send list" []

# Print a JSON template of a Send.
export extern "bw send template" [
    object: string@$BW_SEND_TEMPLATES  # The kind of Send
]

# Get a Send you own.
@at-most-one [--text --output]
export extern "bw send get" [
    id: string@bw-sends  # Its id, or a search term
    --text  # Print the text of a text Send
    --output: path  # The file or directory to save a file Send to
]

# Create a Send from JSON (options in the JSON take precedence).
@at-most-one [--file --text]
export extern "bw send create" [
    encodedJson?: string  # The Send as JSON (or from stdin)
    --file: path  # The file to send
    --text: string  # The text to send
    --hidden  # Hide the text by default (with --text)
]

# Edit a Send (a file Send's file cannot change).
export extern "bw send edit" [
    encodedJson?: string  # The new Send as JSON (or from stdin)
    --itemid: string@bw-sends  # The Send to edit, overriding the id in the JSON
]

# Remove the password of a Send.
export extern "bw send remove-password" [
    id: string@bw-sends  # The Send
]

# Delete a Send.
export extern "bw send delete" [
    id: string@bw-sends  # The Send
]

# Access a Send from its URL.
@at-most-one [--password --passwordenv --passwordfile]
export extern "bw send receive" [
    url: string  # The URL of the Send
    --password: string  # The password of the Send
    --passwordenv: string@env  # The environment variable that holds the password
    --passwordfile: path  # A file whose first line is the password
    --obj  # Print the Send's JSON object instead of its content
    --output: path  # The file to save a file Send to
]

# Access a Send from its URL.
@at-most-one [--password --passwordenv --passwordfile]
export extern "bw receive" [
    url: string  # The URL of the Send
    --password: string  # The password of the Send
    --passwordenv: string@env  # The environment variable that holds the password
    --passwordfile: path  # A file whose first line is the password
    --obj  # Print the Send's JSON object instead of its content
    --output: path  # The file to save a file Send to
]

# --- bw device-approval ---------------------------------------------------------------------------

# Approve or deny the devices that ask to log in with an organization's single sign-on.
export extern "bw device-approval" []

# List the pending device approval requests.
export extern "bw device-approval list" [
    --organizationid: string@bw-organizations  # The organization
]

# Approve a device approval request.
export extern "bw device-approval approve" [
    request: string  # The id of the request
    --organizationid: string@bw-organizations  # The organization
]

# Approve every pending device approval request.
export extern "bw device-approval approve-all" [
    --organizationid: string@bw-organizations  # The organization
]

# Deny a device approval request.
export extern "bw device-approval deny" [
    request: string  # The id of the request
    --organizationid: string@bw-organizations  # The organization
]

# Deny every pending device approval request.
export extern "bw device-approval deny-all" [
    --organizationid: string@bw-organizations  # The organization
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
