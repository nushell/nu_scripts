# Completions for himalaya (v3.0), written in the completion language.
#
# himalaya (https://github.com/pimalaya/himalaya) is the Pimalaya CLI email client across IMAP,
# JMAP, Gmail, Microsoft Graph, Maildir, mbox, pimdir, SMTP, and ManageSieve. Accounts and custom
# mailbox aliases complete live from `--config(-c)` / `$HIMALAYA_CONFIG` /
# `~/.config/himalaya/config.toml`.

const HIMALAYA_BACKENDS = {
    auto: "Pick the first configured backend supporting the command"
    imap: "IMAP storage backend"
    jmap: "JMAP storage/submission backend"
    gmail: "Gmail REST API backend"
    msgraph: "Microsoft Graph Mail API backend"
    maildir: "Local Maildir storage backend"
    mbox: "Local mbox storage backend"
    pimdir: "Local replicated pimdir store backend"
    smtp: "SMTP outgoing submission backend"
    sieve: "ManageSieve filtering backend"
}

const HIMALAYA_LOG_LEVELS = {
    off: "Disable logging"
    error: "Log errors only"
    warn: "Log warnings and errors"
    info: "Log informational messages and above"
    debug: "Log debug messages and above"
    trace: "Log verbose trace output"
}

const HIMALAYA_FLAGS = {
    seen: "The message has been read (\\Seen)"
    answered: "The message has been replied to (\\Answered)"
    flagged: "The message is marked for attention (\\Flagged)"
    draft: "The message is an unsent draft (\\Draft)"
    important: "The message is marked important (RFC 8457)"
    junk: "The message is junk / spam ($Junk)"
}

const HIMALAYA_MAILDIR_FLAGS = {
    draft: "D: unsent draft"
    flagged: "F: marked for attention"
    passed: "P: resent or forwarded"
    replied: "R: replied to"
    seen: "S: read"
    trashed: "T: marked for deletion"
}

const HIMALAYA_MBOX_FLAGS = {
    seen: "Status R: read"
    old: "Status O: no longer recent"
    answered: "X-Status A: replied to"
    flagged: "X-Status F: marked for attention"
    draft: "X-Status T: unsent draft"
    deleted: "X-Status D: marked for deletion"
}

const HIMALAYA_SEARCH_SORT = {
    newest-first: "Order by Date header, newest first"
    oldest-first: "Order by Date header, oldest first"
    title: "Order by Subject, A to Z"
    sender: "Order by sender address, A to Z"
    relevance: "Order by best text match first"
}

const HIMALAYA_QUERY_TERMS = {
    "from:": "Match sender name, address, or @domain"
    "to:": "Match To recipient"
    "cc:": "Match Cc recipient"
    "bcc:": "Match Bcc recipient"
    "with:": "Match any of From, To, Cc, or Bcc"
    "subject:": "Match Subject header"
    "body:": "Match text body"
    "date:": "Match date or range (YYYY-MM-DD, today, 5h, a..b)"
    "mid:": "Match RFC 5322 Message-ID"
    "tag:": "Match custom keyword flag"
    "is:unread": "Messages not marked seen"
    "is:read": "Messages marked seen"
    "is:flagged": "Messages marked flagged"
    "is:answered": "Messages marked answered"
    "is:draft": "Messages marked draft"
    "has:attachment": "Messages carrying an attachment"
    or: "Logical disjunction between terms"
    not: "Negate the following search term"
}

const HIMALAYA_POSTING_STYLES = {
    top: "Place written body above the quoted source body"
    bottom: "Place quoted source body above the written body"
    none: "Omit the quoted source body"
}

const HIMALAYA_SHELLS = {
    bash: "Bash completion script"
    elvish: "Elvish completion script"
    fish: "fish completion script"
    powershell: "PowerShell completion script"
    zsh: "Zsh completion script"
}

const HIMALAYA_MAILBOX_ROLES = {
    inbox: "Primary incoming mail folder"
    sent: "Sent messages folder"
    drafts: "Unsent draft messages folder"
    trash: "Deleted messages folder"
    archive: "Archived messages folder"
    junk: "Spam / junk messages folder"
    flagged: "Starred / flagged messages folder"
    important: "Important messages folder"
}

const HIMALAYA_IMAP_SORT_KEYS = {
    date: "Sent timestamp (Date header)"
    arrival: "Server internal arrival timestamp"
    from: "First From address"
    to: "First To address"
    cc: "First Cc address"
    subject: "Normalized Subject header"
    size: "Message size in octets"
}

const HIMALAYA_IMAP_THREAD_ALGOS = {
    references: "Thread by References and In-Reply-To headers"
    orderedsubject: "Group by Subject, ordered by date"
}

const HIMALAYA_IMAP_STORE_ACTIONS = {
    add: "Add flags (+FLAGS)"
    remove: "Remove flags (-FLAGS)"
    set: "Replace flags (FLAGS)"
}

const HIMALAYA_JMAP_EMAIL_SORT = {
    received-at: "Server receivedAt timestamp"
    sent-at: "Header sentAt timestamp"
    size: "Message size in octets"
    from: "First From address"
    to: "First To address"
    subject: "Subject line"
    has-attachment: "Attachment presence"
}

const HIMALAYA_JMAP_MBOX_SORT = {
    name: "Mailbox name"
    sort-order: "Server-defined sortOrder"
    parent-id: "Parent mailbox identifier"
}

const HIMALAYA_JMAP_ROLES = {
    inbox: "Incoming mail"
    archive: "Archived mail"
    drafts: "Draft mail"
    flagged: "Flagged mail"
    important: "Important mail"
    junk: "Junk mail"
    sent: "Sent mail"
    subscribed: "Subscribed feeds"
    trash: "Deleted mail"
}

const HIMALAYA_JMAP_UNDO_STATUS = {
    pending: "Not sent yet, still cancelable"
    final: "Sent, no longer cancelable"
    canceled: "Canceled before sending"
}

const HIMALAYA_GMAIL_METHODS = {
    get: "HTTP GET request"
    post: "HTTP POST request"
    put: "HTTP PUT request"
    patch: "HTTP PATCH request"
    delete: "HTTP DELETE request"
}

const HIMALAYA_GMAIL_FORMATS = {
    metadata: "Headers only (narrowed by --header)"
    minimal: "Identifiers and labels only"
    full: "Parsed headers, MIME tree, and bodies"
    raw: "Raw base64url RFC 5322 message"
}

const HIMALAYA_GMAIL_HISTORY_TYPES = {
    messageAdded: "A message arrived in the mailbox"
    messageDeleted: "A message left the mailbox"
    labelAdded: "A label was added to a message"
    labelRemoved: "A label was removed from a message"
}

const HIMALAYA_GMAIL_DISPOSITIONS = {
    leaveInInbox: "Leave in inbox, unread"
    archive: "Archive message"
    trash: "Move message to trash"
    markRead: "Leave in inbox, marked read"
}

const HIMALAYA_GMAIL_EXPUNGE = {
    archive: "Archive expunged IMAP messages"
    trash: "Move expunged IMAP messages to trash"
    deleteForever: "Permanently delete expunged IMAP messages"
}

const HIMALAYA_GMAIL_POP_WINDOWS = {
    disabled: "Disable POP access"
    fromNowOn: "Expose mail arriving from now on"
    allMail: "Expose all mail"
}

const HIMALAYA_MSGRAPH_METHODS = {
    get: "HTTP GET request"
    post: "HTTP POST request"
    patch: "HTTP PATCH request"
    delete: "HTTP DELETE request"
}

const HIMALAYA_MSGRAPH_IMPORTANCE = {
    low: "Below normal importance"
    normal: "Normal importance"
    high: "High importance"
}

const HIMALAYA_MAILDIR_SUBDIRS = {
    new: "Freshly delivered mail (no flags)"
    cur: " Maildir cur/ directory (retains flags)"
}

const HIMALAYA_PIMDIR_INTENTS = {
    "mail.submit": "Outgoing mail submission"
    "collection.create": "Mailbox creation"
    "collection.rename": "Mailbox rename"
    "collection.delete": "Mailbox deletion"
}

const HIMALAYA_SMTP_NOTIFY = {
    never: "Never send delivery status notifications"
    success: "Notify on successful delivery"
    failure: "Notify on delivery failure"
    delay: "Notify when delivery is delayed"
}

const HIMALAYA_SMTP_RET = {
    full: "Return the full message in bounce notifications"
    hdrs: "Return only message headers in bounce notifications"
}

# Resolve candidate Himalaya config.toml paths from `--config(-c)`, `$HIMALAYA_CONFIG`, or XDG defaults.
def himalaya-config-files [config_arg: any]: nothing -> list<string> {
    let explicit = if $config_arg == null {
        []
    } else if (($config_arg | describe) | str starts-with "list") {
        $config_arg | each {|p| $p | into string | path expand }
    } else {
        [$config_arg | into string | path expand]
    }
    if not ($explicit | is-empty) {
        return ($explicit | where {|p| $p | path exists })
    }
    let env_cfg = if ($env.HIMALAYA_CONFIG? | default "") != "" {
        [($env.HIMALAYA_CONFIG | path expand)]
    } else { [] }
    let xdg_base = if ($env.XDG_CONFIG_HOME? | default "") != "" {
        $env.XDG_CONFIG_HOME
    } else {
        $nu.home-dir | path join ".config"
    }
    let defaults = [
        ($xdg_base | path join "himalaya" "config.toml")
        ($nu.home-dir | path join ".config" "himalaya" "config.toml")
        ($nu.home-dir | path join ".himalayarc")
    ]
    ($env_cfg | append $defaults | uniq | where {|p| $p | path exists })
}

# Discover `[accounts.*]` from Himalaya's TOML configuration file(s).
def himalaya-accounts [--config: any]: nothing -> table<account: string, description: string> {
    himalaya-config-files $config
    | each {|file|
        try {
            let doc = (open --raw $file | from toml)
            let accs = ($doc.accounts? | default {})
            $accs | transpose name cfg | each {|row|
                let email = ($row.cfg.email? | default "")
                let dname = ($row.cfg."display-name"? | default "")
                let is_def = ($row.cfg.default? | default false)
                let cols = ($row.cfg | columns)
                let backends = ([imap jmap gmail msgraph maildir mbox pimdir smtp sieve] | where {|b| $b in $cols })
                let parts = (
                    [(if $dname != "" { $dname } else { null }) (if $email != "" { $"<($email)>" } else { null }) (if not ($backends | is-empty) { $"[($backends | str join ',')]"} else { null }) (if $is_def { "(default)" } else { null })]
                    | compact
                )
                let desc = if ($parts | is-empty) { "Himalaya account" } else { $parts | str join " " }
                {account: $row.name, description: $desc}
            }
        } catch { [] }
    }
    | flatten
    | uniq-by account
}

# Discover configured mailbox aliases for the selected account alongside standard roles.
def himalaya-mailboxes [--config: any, --account: string]: nothing -> table<mailbox: string, description: string> {
    let custom = (
        himalaya-config-files $config
        | each {|file|
            try {
                let doc = (open --raw $file | from toml)
                let global_aliases = ($doc.mailbox?.alias? | default ($doc.mailbox?.aliases? | default {}))
                let accs = ($doc.accounts? | default {})
                let acc_name = ($account | default "")
                let chosen_cfg = if $acc_name != "" and ($acc_name in ($accs | columns)) {
                    $accs | get $acc_name
                } else {
                    let def_rows = ($accs | transpose name cfg | where {|r| $r.cfg.default? == true })
                    if not ($def_rows | is-empty) { $def_rows.0.cfg } else { {} }
                }
                let acc_aliases = ($chosen_cfg.mailbox?.alias? | default ($chosen_cfg.mailbox?.aliases? | default {}))
                ($global_aliases | merge $acc_aliases)
                | transpose alias target
                | each {|r| {mailbox: $r.alias, description: $"Alias for ($r.target)"} }
            } catch { [] }
        }
        | flatten
    )
    let roles = ($HIMALAYA_MAILBOX_ROLES | transpose mailbox description)
    ($custom | append $roles | uniq-by mailbox)
}

# Mailbox alias, standard role, or backend mailbox name.
type himalaya-mailbox = string@himalaya-mailboxes.mailbox | string

# pimdir SEARCH query term or free-form search word.
type himalaya-query-word = string@$HIMALAYA_QUERY_TERMS | string

# Shared composer options across `message compose`, `reply`, and `forward`.
type himalaya-compose-flags = (
    --from: string                                # Sender address override
    --to(-t)*: string                             # Recipient address(es)
    --cc*: string                                 # Carbon-copy recipient address(es)
    --bcc*: string                                # Blind carbon-copy recipient address(es)
    --subject(-s): string                         # Message subject line
    (--body: string | --body-file: path)?         # Inline body text or path to body file
    --attach*: path                               # File(s) to attach
    (--signature: string | --signature-file: path)? # Inline signature or path to signature file
    (--save: himalaya-mailbox | --no-save)?       # Save to a mailbox or skip saving a sent copy
    --send                                        # Send the composed message immediately
)

# Shared IMAP search criteria flags across `imap search`, `imap sort`, and `imap thread`.
type himalaya-imap-criteria = (
    --header*: (name: string, text: string)  # Match messages whose header NAME contains TEXT
    --from: string                           # Match From header substring
    --to: string                             # Match To header substring
    --cc: string                             # Match Cc header substring
    --bcc: string                            # Match Bcc header substring
    --subject: string                        # Match Subject header substring
    --body: string                           # Match body substring
    --text: string                           # Match headers or body substring
    --before: string                         # Match received before YYYY-MM-DD
    --since: string                          # Match received since YYYY-MM-DD
    --on: string                             # Match received on YYYY-MM-DD
    --larger: int                            # Match larger than BYTES
    --smaller: int                           # Match smaller than BYTES
    --seen                                   # Match \Seen messages
    --unseen                                 # Match messages without \Seen
    --flagged                                # Match \Flagged messages
    --unflagged                              # Match messages without \Flagged
    --answered                               # Match \Answered messages
    --unanswered                             # Match messages without \Answered
    --deleted                                # Match \Deleted messages
    --undeleted                              # Match messages without \Deleted
    --draft                                  # Match \Draft messages
    --undraft                                # Match messages without \Draft
    --new                                    # Match \Recent and unseen messages
    --old                                    # Match messages without \Recent
    --recent                                 # Match \Recent messages
)

# CLI to manage emails across IMAP, JMAP, Gmail, Graph, Maildir, mbox, pimdir, SMTP, and Sieve.
@global
@prefix
export extern himalaya [
    --config(-c)*: path                        # Override configuration file path(s) (repeatable)
    --account(-a): string@himalaya-accounts.account | string  # Select an account from config.toml
    --backend(-b): string@$HIMALAYA_BACKENDS   # Pin unified commands to a specific backend
    --json                                     # Format output and errors as JSON
    --log-level(--log): string@$HIMALAYA_LOG_LEVELS  # Filter log output by level
    --log-file: path                           # Append log output to a file instead of stderr
    --version(-V)                              # Print version and build features
    --help(-h)                                 # Print help
]

# Inspect and validate accounts declared in the TOML configuration.
export extern "himalaya account" []

# List all accounts declared in the configuration.
export extern "himalaya account list(ls)" []

# Open and validate every configured backend connection for the account.
export extern "himalaya account check" []

# List unified API capabilities served by the account and their backend support level.
export extern "himalaya account capability(capabilities caps)" []

# Manage mailboxes using the unified API.
export extern "himalaya mailbox(mailboxes)" []

# List the mailboxes of the active account.
export extern "himalaya mailbox list(ls)" [
    --counts  # Include unread/total message counts for each mailbox
]

# Create a new mailbox at the top level or under `--parent`.
export extern "himalaya mailbox create(new)" [
    name: string                # New mailbox name (one hierarchy level)
    --parent: himalaya-mailbox  # Parent mailbox name, alias, role, or id
]

# Rename an existing mailbox while keeping its parent.
export extern "himalaya mailbox rename(mv)" [
    mailbox: himalaya-mailbox  # Mailbox to rename
    name: string               # New mailbox name (one hierarchy level)
]

# Delete a mailbox and the messages it holds.
export extern "himalaya mailbox delete(rm)" [
    mailbox: himalaya-mailbox  # Mailbox to delete
]

# List and search message envelopes using the unified API.
export extern "himalaya envelope(envelopes)" []

# List the envelopes of a mailbox, most recent first.
@at-most-one [--page --page-token]
export extern "himalaya envelope list(ls)" [
    --mailbox(-m): himalaya-mailbox  # Mailbox name, alias, role, or id (defaults to inbox)
    --page(-p): int                  # 1-based page number
    --page-size(-s): int             # Maximum envelopes per page
    --page-token: string             # Cursor token returned by a previous page
    --recipient(-r)                  # Display recipients instead of senders
    --has-attachment                 # Probe whether each envelope carries an attachment
]

# Search envelopes in a mailbox with the pimdir SEARCH query language.
@at-most-one [--page --page-token]
export extern "himalaya envelope search(sr)" [
    --mailbox(-m): himalaya-mailbox         # Mailbox name, alias, role, or id
    --page(-p): int                         # 1-based page number
    --page-size(-s): int                    # Maximum envelopes per page
    --page-token: string                    # Cursor token returned by a previous page
    --recipient(-r)                         # Display recipients instead of senders
    --has-attachment                        # Probe whether each envelope carries an attachment
    --sort: string@$HIMALAYA_SEARCH_SORT    # Sort order for matching envelopes
    ...query: himalaya-query-word           # Search terms (`from:alice`, `is:unread`, `date:5h`, ...)
]

# Manage message flags using the unified API.
export extern "himalaya flag(flags)" []

# Add flags to one or more messages while keeping existing flags.
export extern "himalaya flag add" [
    --mailbox(-m): himalaya-mailbox          # Mailbox holding the messages
    (--flag(-f)*: string@$HIMALAYA_FLAGS)    # Flag(s) to add (repeatable)
    ...message_ids: string                   # Message identifier(s)
]

# Replace the entire flag set on one or more messages.
export extern "himalaya flag set" [
    --mailbox(-m): himalaya-mailbox          # Mailbox holding the messages
    (--flag(-f)*: string@$HIMALAYA_FLAGS)    # Replacement flag(s) (repeatable)
    ...message_ids: string                   # Message identifier(s)
]

# Remove flags from one or more messages while keeping unmentioned flags.
export extern "himalaya flag remove(rm)" [
    --mailbox(-m): himalaya-mailbox          # Mailbox holding the messages
    (--flag(-f)*: string@$HIMALAYA_FLAGS)    # Flag(s) to remove (repeatable)
    ...message_ids: string                   # Message identifier(s)
]

# Read, compose, reply, forward, send, save, copy, move, and delete messages.
export extern "himalaya message(msg messages)" []

# Fetch a message from a mailbox and print its headers and MIME parts.
export extern "himalaya message read" [
    id: string                       # Message identifier
    --mailbox(-m): himalaya-mailbox  # Mailbox holding the message
    --raw                            # Output raw RFC 5322 bytes
    --seen                           # Mark the message as seen
]

# Parse and render a local RFC 5322 `.eml` file or stdin without an account.
export extern "himalaya message parse" [
    path?: path                             # Path to `.eml` file (`-` or omit for stdin)
    (--part: string | --section: string)?   # Output decoded bytes of one part ID or IMAP section
]

# Build a new RFC 5322 message from flags, then print, save, or send it.
@requires [--no-save] [--send]
export extern "himalaya message compose(write new)" [
    ...himalaya-compose-flags
]

# Build a reply to a fetched message, then print, save, or send it.
@requires [--no-save] [--send]
export extern "himalaya message reply" [
    id: string                                          # Source message identifier
    --mailbox(-m): himalaya-mailbox                     # Mailbox holding the source message
    --all(-A)                                           # Reply to all recipients
    --posting-style(-P): string@$HIMALAYA_POSTING_STYLES # Quote placement (`top`, `bottom`, `none`)
    --quote-headline(-Q): string                        # Headline placed above quoted body
    ...himalaya-compose-flags
]

# Build a forward of a fetched message, then print, save, or send it.
@requires [--no-save] [--send]
export extern "himalaya message forward(fwd)" [
    id: string                                          # Source message identifier
    --mailbox(-m): himalaya-mailbox                     # Mailbox holding the source message
    --no-attachments                                    # Exclude original attachments from forward
    --posting-style(-P): string@$HIMALAYA_POSTING_STYLES # Quote placement (`top`, `bottom`, `none`)
    --quote-headline(-Q): string                        # Headline placed above quoted body
    ...himalaya-compose-flags
]

# Send a raw RFC 5322 message from a file, inline text, or stdin.
export extern "himalaya message send" [
    (--save: himalaya-mailbox | --no-save)?  # Save sent copy to mailbox or keep no copy
    ...message: path                         # Message file path or raw RFC 5322 content
]

# Append a raw RFC 5322 message to a mailbox.
export extern "himalaya message add(save)" [
    (--mailbox(-m): himalaya-mailbox)     # Destination mailbox name, alias, or role
    --flag(-f)*: string@$HIMALAYA_FLAGS   # Flag(s) to set on the stored message
    --send                                # Send the message before appending it
    ...message: path                      # Message file path or raw RFC 5322 content
]

# Copy messages between two mailboxes of the active account.
export extern "himalaya message copy(cp)" [
    --from(-f): himalaya-mailbox      # Source mailbox (defaults to inbox)
    (--to(-t): himalaya-mailbox)      # Destination mailbox
    ...message_ids: string            # Message identifier(s) to copy
]

# Move messages between two mailboxes of the active account.
export extern "himalaya message move(mv)" [
    --from(-f): himalaya-mailbox      # Source mailbox (defaults to inbox)
    (--to(-t): himalaya-mailbox)      # Destination mailbox
    ...message_ids: string            # Message identifier(s) to move
]

# Move messages to trash, or permanently delete them if already in trash.
export extern "himalaya message delete(rm remove)" [
    --mailbox(-m): himalaya-mailbox  # Mailbox holding the messages
    ...message_ids: string           # Message identifier(s) to delete
]

# List and download message MIME attachments using the unified API.
export extern "himalaya attachment(attachments)" []

# List attachment parts of a message.
export extern "himalaya attachment list(ls)" [
    --mailbox(-m): himalaya-mailbox  # Mailbox holding the message
    --inline(-i)                     # Include `Content-Disposition: inline` parts
    message_id: string               # Message identifier
]

# Download attachment parts of a message to disk or stdout.
export extern "himalaya attachment download(dl)" [
    --mailbox(-m): himalaya-mailbox      # Mailbox holding the message
    --inline(-i)                         # Include `Content-Disposition: inline` parts
    (--dir(-d): directory | --stdout)?   # Destination directory or write single part to stdout
    message_id: string                   # Message identifier
    ...attachment_ids: string            # Part IDs to download (all attachments when omitted)
]

# Manage account vacation / out-of-office auto-reply.
export extern "himalaya vacation" []

# Show current vacation auto-reply status and message.
export extern "himalaya vacation get" []

# Update vacation auto-reply state, schedule, subject, or body.
export extern "himalaya vacation set" [
    (--enable | --disable)?                  # Enable or disable the auto-reply
    (--from: string | --no-from)?            # Start date (RFC 3339 or YYYY-MM-DD) or clear
    (--to: string | --no-to)?                # End date (RFC 3339 or YYYY-MM-DD) or clear
    (--subject: string | --no-subject)?      # Reply subject or clear
    (--text: string | --no-text)?            # Plain-text body or clear
    (--html: string | --no-html)?            # HTML body or clear
]

# Start an interactive persistent-connection Himalaya REPL session.
export extern "himalaya repl" []

# Run Himalaya as a Model Context Protocol (MCP) server over stdio.
export extern "himalaya mcp" [
    --allow-write               # Expose tools that modify mailboxes and messages
    --allow-send                # Expose tools that send email or enable vacation replies
    --max-attachment-size: int  # Maximum attachment byte size accepted or returned
]

# Generate shell completion scripts.
export extern "himalaya completion(completions)" [
    --dir(-d): directory              # Write completion scripts into a directory
    ...shells: string@$HIMALAYA_SHELLS # Target shell(s)
]

# Generate roff manual pages.
export extern "himalaya manual(manuals)" [
    --dir(-d): directory  # Write manual pages into a directory
    ...cmds: string       # Command page name(s) (e.g. `himalaya-envelope-list`)
]

# Generate JSON Schemas for `--json` command outputs.
export extern "himalaya json-schema(json-schemas)" [
    --dir(-d): directory  # Write JSON Schema files into a directory
    ...cmds: string       # Command schema key(s)
]

# Direct IMAP protocol commands.
export extern "himalaya imap" []
export extern "himalaya imap id" [--parameter(-p): ...string]
export extern "himalaya imap select" [mailbox: himalaya-mailbox]
export extern "himalaya imap create" [mailbox: string]
export extern "himalaya imap delete" [mailbox: himalaya-mailbox]
export extern "himalaya imap rename" [mailbox: himalaya-mailbox, target: string]
export extern "himalaya imap subscribe" [mailbox: himalaya-mailbox]
export extern "himalaya imap unsubscribe" [mailbox: himalaya-mailbox]
export extern "himalaya imap list" [--all(-A), --reference(-r): string, --pattern(-p): string]
export extern "himalaya imap status" [mailbox: himalaya-mailbox]
export extern "himalaya imap close" []
export extern "himalaya imap unselect" []
export extern "himalaya imap expunge" [mailbox: himalaya-mailbox, --no-select]
export extern "himalaya imap search" [--mailbox(-m): himalaya-mailbox, --no-select, --seq, ...himalaya-imap-criteria]
export extern "himalaya imap sort" [--mailbox(-m): himalaya-mailbox, --no-select, --sort(-S): string@$HIMALAYA_IMAP_SORT_KEYS, --reverse(-r), --seq, ...himalaya-imap-criteria]
export extern "himalaya imap thread" [--mailbox(-m): himalaya-mailbox, --no-select, --algorithm(-A): string@$HIMALAYA_IMAP_THREAD_ALGOS, --seq, ...himalaya-imap-criteria]
export extern "himalaya imap store" [--mailbox(-m): himalaya-mailbox, --no-select, --action: string@$HIMALAYA_IMAP_STORE_ACTIONS, (--flag(-f)*: string), --seq, sequence_set: string]
export extern "himalaya imap flag(flags)" [mailbox: himalaya-mailbox]
export extern "himalaya imap fetch" [--mailbox(-m): himalaya-mailbox, --no-select, --envelope, --structure, --flags, --internal-date, --size, --body, --seq, sequence_set: string]
export extern "himalaya imap append" [mailbox: himalaya-mailbox, --flag(-f)*: string, ...message: path]
export extern "himalaya imap copy" [--mailbox(-m): himalaya-mailbox, --no-select, --seq, sequence_set: string, target: himalaya-mailbox]
export extern "himalaya imap move" [--mailbox(-m): himalaya-mailbox, --no-select, --seq, sequence_set: string, target: himalaya-mailbox]
export extern "himalaya imap raw" [...command: string]

# Direct JMAP protocol commands.
export extern "himalaya jmap" []
export extern "himalaya jmap request" [json: path]
export extern "himalaya jmap query" [--using*: string, ...method_calls: string]
export extern "himalaya jmap mailbox(mbox)" []
export extern "himalaya jmap mailbox get" [...ids: string]
@at-most-one [--role --custom-role]
@at-most-one [--page --page-token]
export extern "himalaya jmap mailbox query" [--parent-id: string, --role: string@$HIMALAYA_JMAP_ROLES, --custom-role: string, --name: string, --subscribed, --has-any-role, --sort: string@$HIMALAYA_JMAP_MBOX_SORT, --desc, --page-size(-s): int, --page(-p): int, --page-token: string]
export extern "himalaya jmap mailbox create(add new)" [name: string, --parent-id: string, --subscribe]
@at-most-one [--role --custom-role]
@at-most-one [--subscribe --unsubscribe]
export extern "himalaya jmap mailbox update" [id: string, --name: string, --parent-id: string, --role: string@$HIMALAYA_JMAP_ROLES, --custom-role: string, --sort-order: int, --subscribe, --unsubscribe]
export extern "himalaya jmap mailbox destroy(delete del remove rm)" [--purge, ...ids: string]
export extern "himalaya jmap email" []
export extern "himalaya jmap email get" [...ids: string]
@at-most-one [--page --page-token]
export extern "himalaya jmap email query" [--mailbox(-m): string, --before: string, --after: string, --min-size: int, --max-size: int, --has-keyword: string, --not-keyword: string, --has-attachment, --text: string, --from: string, --to: string, --subject: string, --body: string, --sort: string@$HIMALAYA_JMAP_EMAIL_SORT, --desc, --page-size(-s): int, --page(-p): int, --page-token: string]
export extern "himalaya jmap email read" [--html, ...ids: string]
export extern "himalaya jmap email update(edit)" [(--add-keyword*: string | --keywords*: string)?, --remove-keyword*: string, (--add-mailbox*: string | --mailboxes*: string)?, --remove-mailbox*: string, ...ids: string]
export extern "himalaya jmap email delete(remove rm)" [...ids: string]
export extern "himalaya jmap email copy" [(--from-account: string), --mailbox-id*: string, ...ids: string]
export extern "himalaya jmap email export" [id: string]
export extern "himalaya jmap email import" [--mailbox-id*: string, --keyword*: string, --received-at: string, --upload-only, ...message: path]
export extern "himalaya jmap email parse" [...blob_ids: string]
export extern "himalaya jmap thread" []
export extern "himalaya jmap thread get" [...ids: string]
export extern "himalaya jmap identity" []
export extern "himalaya jmap identity get(lst list)" [...ids: string]
export extern "himalaya jmap identity create(add new)" [name: string, email: string, --text-signature: string, --html-signature: string]
export extern "himalaya jmap identity update(edit)" [id: string, --name: string, --text-signature: string, --html-signature: string]
export extern "himalaya jmap identity delete(remove rm)" [...ids: string]
export extern "himalaya jmap submission" []
export extern "himalaya jmap submission get" [...ids: string]
@at-most-one [--page --page-token]
export extern "himalaya jmap submission query(lst list)" [--undo-status: string@$HIMALAYA_JMAP_UNDO_STATUS, --before: string, --after: string, --page-size(-s): int, --page(-p): int, --page-token: string]
@requires [--mail-from] [--rcpt-to]
@requires [--rcpt-to] [--mail-from]
export extern "himalaya jmap submission create(send submit)" [email_id: string, (--identity-id: string), --mail-from: string, --rcpt-to*: string]
export extern "himalaya jmap submission cancel" [...ids: string]
export extern "himalaya jmap vacation-response(vacation)" []
export extern "himalaya jmap vacation-response get" []
@at-most-one [--enable --disable]
export extern "himalaya jmap vacation-response set" [--enable, --disable, --from-date: string, --to-date: string, --subject: string, --text-body: string, --html-body: string]

# Direct Gmail REST API commands.
export extern "himalaya gmail" []
export extern "himalaya gmail request" [method: string@$HIMALAYA_GMAIL_METHODS | string, api_path: string, body?: string]
export extern "himalaya gmail profile" []
export extern "himalaya gmail profile get" []
export extern "himalaya gmail labels(label)" []
export extern "himalaya gmail labels list" []
export extern "himalaya gmail labels get" [id: string]
export extern "himalaya gmail labels create" [name: string]
export extern "himalaya gmail labels update" [id: string, name: string]
export extern "himalaya gmail labels delete(del remove rm)" [id: string]
export extern "himalaya gmail messages(msg message)" []
export extern "himalaya gmail messages list" [--query(-q): string, --label(-l)*: string, --max-results(-s): int, --page-token: string, --include-spam-trash]
export extern "himalaya gmail messages get" [id: string, --format: string@$HIMALAYA_GMAIL_FORMATS, --header*: string]
export extern "himalaya gmail messages send" [...message: path]
export extern "himalaya gmail messages import" [--label*: string, ...message: path]
export extern "himalaya gmail messages insert" [--label*: string, ...message: path]
export extern "himalaya gmail messages modify" [id: string, --add-label*: string, --remove-label*: string]
export extern "himalaya gmail messages trash" [id: string]
export extern "himalaya gmail messages untrash" [id: string]
export extern "himalaya gmail messages delete(del remove rm)" [id: string]
export extern "himalaya gmail messages batch-modify" [--add-label*: string, --remove-label*: string, ...ids: string]
export extern "himalaya gmail messages batch-delete" [...ids: string]
export extern "himalaya gmail attachments(attachment)" []
export extern "himalaya gmail attachments get" [message_id: string, id: string, --output(-o): path]
export extern "himalaya gmail drafts(draft)" []
export extern "himalaya gmail drafts list" [--query(-q): string, --max-results(-s): int, --page-token: string, --include-spam-trash]
export extern "himalaya gmail drafts get" [id: string, --format: string@$HIMALAYA_GMAIL_FORMATS]
export extern "himalaya gmail drafts create" [--thread-id: string, ...message: path]
export extern "himalaya gmail drafts update" [id: string, --thread-id: string, ...message: path]
export extern "himalaya gmail drafts send" [id: string]
export extern "himalaya gmail drafts delete(del remove rm)" [id: string]
export extern "himalaya gmail threads(thread)" []
export extern "himalaya gmail threads list" [--query(-q): string, --label(-l)*: string, --max-results(-s): int, --page-token: string, --include-spam-trash]
export extern "himalaya gmail threads get" [id: string, --format: string@$HIMALAYA_GMAIL_FORMATS, --header*: string]
export extern "himalaya gmail threads modify" [id: string, --add-label*: string, --remove-label*: string]
export extern "himalaya gmail threads trash" [id: string]
export extern "himalaya gmail threads untrash" [id: string]
export extern "himalaya gmail threads delete(del remove rm)" [id: string]
export extern "himalaya gmail history" []
export extern "himalaya gmail history list" [(--start-history-id: string), --label-id: string, --history-type*: string@$HIMALAYA_GMAIL_HISTORY_TYPES, --max-results(-s): int, --page-token: string]
export extern "himalaya gmail settings(setting)" []
export extern "himalaya gmail settings vacation" []
export extern "himalaya gmail settings vacation get" []
@at-most-one [--enable --disable]
export extern "himalaya gmail settings vacation set(update)" [--enable, --disable, --subject: string, --body: string, --html: string, --restrict-to-contacts: bool, --restrict-to-domain: bool, --start-time: string, --end-time: string]
export extern "himalaya gmail settings imap" []
export extern "himalaya gmail settings imap get" []
@at-most-one [--enable --disable]
export extern "himalaya gmail settings imap set(update)" [--enable, --disable, --auto-expunge: bool, --expunge-behavior: string@$HIMALAYA_GMAIL_EXPUNGE, --max-folder-size: int]
export extern "himalaya gmail settings pop" []
export extern "himalaya gmail settings pop get" []
export extern "himalaya gmail settings pop set(update)" [--access-window: string@$HIMALAYA_GMAIL_POP_WINDOWS, --disposition: string@$HIMALAYA_GMAIL_DISPOSITIONS]
export extern "himalaya gmail settings language" []
export extern "himalaya gmail settings language get" []
export extern "himalaya gmail settings language set(update)" [(--display-language: string)]
export extern "himalaya gmail settings auto-forwarding(autoforwarding)" []
export extern "himalaya gmail settings auto-forwarding get" []
@at-most-one [--enable --disable]
export extern "himalaya gmail settings auto-forwarding set(update)" [--enable, --disable, --email-address: string, --disposition: string@$HIMALAYA_GMAIL_DISPOSITIONS]
export extern "himalaya gmail settings filters(filter)" []
export extern "himalaya gmail settings filters list" []
export extern "himalaya gmail settings filters get" [id: string]
export extern "himalaya gmail settings filters create" [--from: string, --to: string, --subject: string, --query: string, --negated-query: string, --has-attachment, --add-label*: string, --remove-label*: string, --forward: string]
export extern "himalaya gmail settings filters delete(del remove rm)" [id: string]
export extern "himalaya gmail settings forwarding-addresses(forwarding-address)" []
export extern "himalaya gmail settings forwarding-addresses list" []
export extern "himalaya gmail settings forwarding-addresses get" [email: string]
export extern "himalaya gmail settings forwarding-addresses create" [email: string]
export extern "himalaya gmail settings forwarding-addresses delete(del remove rm)" [email: string]
export extern "himalaya gmail settings delegates(delegate)" []
export extern "himalaya gmail settings delegates list" []
export extern "himalaya gmail settings delegates get" [email: string]
export extern "himalaya gmail settings delegates create" [email: string]
export extern "himalaya gmail settings delegates delete(del remove rm)" [email: string]
export extern "himalaya gmail settings send-as(sendas)" []
export extern "himalaya gmail settings send-as list" []
export extern "himalaya gmail settings send-as get" [email: string]
export extern "himalaya gmail settings send-as create" [email: string, --display-name: string, --reply-to-address: string, --signature: string, --treat-as-alias]
export extern "himalaya gmail settings send-as update" [email: string, --display-name: string, --reply-to-address: string, --signature: string, --treat-as-alias, --patch]
export extern "himalaya gmail settings send-as delete(del remove rm)" [email: string]
export extern "himalaya gmail settings send-as verify" [email: string]

# Direct Microsoft Graph Mail API commands.
export extern "himalaya msgraph" []
export extern "himalaya msgraph request" [method: string@$HIMALAYA_MSGRAPH_METHODS | string, api_path: string, body?: string]
export extern "himalaya msgraph profile" []
export extern "himalaya msgraph profile get" []
export extern "himalaya msgraph mail-folders(folders mail-folder folder)" []
export extern "himalaya msgraph mail-folders list" [(--page-token: string | --top: int --skip: int --select: string --hidden)?]
export extern "himalaya msgraph mail-folders child-folders(children child-folder child)" [id?: string, --top: int, --skip: int, --page-token: string, --select: string, --hidden]
export extern "himalaya msgraph mail-folders get" [id: string]
export extern "himalaya msgraph mail-folders create" [name: string]
export extern "himalaya msgraph mail-folders rename" [id: string, name: string]
export extern "himalaya msgraph mail-folders copy" [id: string, destination: string]
export extern "himalaya msgraph mail-folders move" [id: string, destination: string]
export extern "himalaya msgraph mail-folders delete(del remove rm)" [id: string]
export extern "himalaya msgraph messages(msg message)" []
export extern "himalaya msgraph messages list" [--folder(-f): string, --top: int, --skip: int, --page-token: string, --filter: string, --search: string, --orderby: string, --select: string, --count]
export extern "himalaya msgraph messages get" [id: string, --raw]
export extern "himalaya msgraph messages create" [--folder(-f): string, ...message: path]
@at-most-one [--read --unread]
export extern "himalaya msgraph messages update" [id: string, --read, --unread, --importance: string@$HIMALAYA_MSGRAPH_IMPORTANCE, (--category*: string | --no-categories)?]
export extern "himalaya msgraph messages send" [...message: path]
export extern "himalaya msgraph messages send-draft" [id: string]
export extern "himalaya msgraph messages copy" [id: string, destination: string]
export extern "himalaya msgraph messages move" [id: string, destination: string]
export extern "himalaya msgraph messages delete(del remove rm)" [id: string]
export extern "himalaya msgraph attachments(attachment)" []
export extern "himalaya msgraph attachments list" [message_id: string]
export extern "himalaya msgraph attachments get" [message_id: string, id: string, --output(-o): path]
export extern "himalaya msgraph attachments create" [message_id: string, file_path: path, --name(-n): string, --content-type(-t): string]
export extern "himalaya msgraph attachments delete(del remove rm)" [message_id: string, id: string]

# Direct Maildir commands.
export extern "himalaya maildir" []
export extern "himalaya maildir create" [name: string]
export extern "himalaya maildir rename" [(--maildir(-m): directory), name: string]
export extern "himalaya maildir delete" [(--maildir(-m): directory)]
export extern "himalaya maildir list" []
export extern "himalaya maildir message(msg messages msgs)" []
export extern "himalaya maildir message add(save)" [--maildir(-m): directory, --subdir(-s): string@$HIMALAYA_MAILDIR_SUBDIRS, --flag(-f)*: string@$HIMALAYA_MAILDIR_FLAGS, ...message: path]
export extern "himalaya maildir message copy" [--maildir(-m): directory, (--target(-t): directory), --subdir(-s): string@$HIMALAYA_MAILDIR_SUBDIRS, ...ids: string]
export extern "himalaya maildir message move" [--maildir(-m): directory, (--target(-t): directory), --subdir(-s): string@$HIMALAYA_MAILDIR_SUBDIRS, ...ids: string]
export extern "himalaya maildir flag(flags)" []
export extern "himalaya maildir flag list" [--maildir(-m): directory, id: string]
export extern "himalaya maildir flag add" [--maildir(-m): directory, (--flag(-f)*: string@$HIMALAYA_MAILDIR_FLAGS), ...ids: string]
export extern "himalaya maildir flag set" [--maildir(-m): directory, (--flag(-f)*: string@$HIMALAYA_MAILDIR_FLAGS), ...ids: string]
export extern "himalaya maildir flag remove" [--maildir(-m): directory, (--flag(-f)*: string@$HIMALAYA_MAILDIR_FLAGS), ...ids: string]

# Direct mbox commands.
export extern "himalaya mbox" []
export extern "himalaya mbox create" [name: string]
export extern "himalaya mbox rename" [(--mbox(-m): path), name: string]
export extern "himalaya mbox delete" [(--mbox(-m): path)]
export extern "himalaya mbox list" []
export extern "himalaya mbox message(msg messages msgs)" []
export extern "himalaya mbox message add(save)" [--mbox(-m): path, --flag(-f)*: string@$HIMALAYA_MBOX_FLAGS, ...message: path]
export extern "himalaya mbox message copy" [--mbox(-m): path, (--target(-t): path), ...ids: string]
export extern "himalaya mbox message move" [--mbox(-m): path, (--target(-t): path), ...ids: string]
export extern "himalaya mbox flag(flags)" []
export extern "himalaya mbox flag list" [--mbox(-m): path, id: string]
export extern "himalaya mbox flag add" [--mbox(-m): path, (--flag(-f)*: string@$HIMALAYA_MBOX_FLAGS), ...ids: string]
export extern "himalaya mbox flag set" [--mbox(-m): path, (--flag(-f)*: string@$HIMALAYA_MBOX_FLAGS), ...ids: string]
export extern "himalaya mbox flag remove" [--mbox(-m): path, (--flag(-f)*: string@$HIMALAYA_MBOX_FLAGS), ...ids: string]

# Direct pimdir local-replica commands.
export extern "himalaya pimdir" []
export extern "himalaya pimdir status" []
export extern "himalaya pimdir performer" [capability: string@$HIMALAYA_PIMDIR_INTENTS, source?: string, --clear]
export extern "himalaya pimdir search" [--page-size(-s): int, --page-token: string, --sort: string@$HIMALAYA_SEARCH_SORT, --threads, ...query: himalaya-query-word]
export extern "himalaya pimdir count" [...query: himalaya-query-word]
export extern "himalaya pimdir thread" [id: string]
export extern "himalaya pimdir tag" [(--add*: string | --remove*: string)+, --dry-run, ...query: himalaya-query-word]
export extern "himalaya pimdir queue" []
export extern "himalaya pimdir queue list(ls)" [--mailbox(-m): himalaya-mailbox]
export extern "himalaya pimdir queue show" [row: string]
export extern "himalaya pimdir queue cancel" [row: string, --yes(-y)]
export extern "himalaya pimdir message" []
export extern "himalaya pimdir message add" [(--mailbox(-m): himalaya-mailbox), --flag(-f)*: string@$HIMALAYA_FLAGS, ...message: path]
export extern "himalaya pimdir message send" [(--save: himalaya-mailbox | --no-save)?, ...message: path]
export extern "himalaya pimdir flag" []
export extern "himalaya pimdir flag list" [--mailbox(-m): himalaya-mailbox, id: string]
export extern "himalaya pimdir flag add" [--mailbox(-m): himalaya-mailbox, (--flag(-f)*: string), ...message_ids: string]
export extern "himalaya pimdir flag set" [--mailbox(-m): himalaya-mailbox, (--flag(-f)*: string), ...message_ids: string]
export extern "himalaya pimdir flag remove" [--mailbox(-m): himalaya-mailbox, (--flag(-f)*: string), ...message_ids: string]
export extern "himalaya pimdir mailbox" []
export extern "himalaya pimdir mailbox list" []
export extern "himalaya pimdir mailbox create" [name: string, --parent: himalaya-mailbox]
export extern "himalaya pimdir mailbox rename" [mailbox: himalaya-mailbox, name: string]
export extern "himalaya pimdir mailbox delete" [mailbox: himalaya-mailbox]
export extern "himalaya pimdir attachment" []
export extern "himalaya pimdir attachment list(ls)" [--page-size(-s): int, --page-token: string]
export extern "himalaya pimdir attachment search" [--page-size(-s): int, --page-token: string, ...words: string]

# Direct SMTP commands.
export extern "himalaya smtp" []
export extern "himalaya smtp send" [(--mail-from(-f): string), (--rcpt-to(-t)*: string), --notify: list<string@$HIMALAYA_SMTP_NOTIFY>, --ret: string@$HIMALAYA_SMTP_RET, --envid: string, ...message: path]
export extern "himalaya smtp raw" [...command: string]

# Direct ManageSieve commands.
export extern "himalaya sieve" []
export extern "himalaya sieve capability(capabilities)" []
export extern "himalaya sieve list" []
export extern "himalaya sieve get" [name: string]
export extern "himalaya sieve put" [name: string, --script-file: path, ...script: string]
export extern "himalaya sieve check" [--script-file: path, ...script: string]
export extern "himalaya sieve rename" [name: string, new_name: string]
export extern "himalaya sieve delete" [name: string]
export extern "himalaya sieve activate" [name: string]
export extern "himalaya sieve deactivate" []
export extern "himalaya sieve raw" [...command: string]
