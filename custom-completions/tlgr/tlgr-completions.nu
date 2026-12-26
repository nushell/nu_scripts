# Completions for tlgr, a daemon-backed Telegram CLI, written in the completion language.
#
# Account aliases complete from `$TLGR_HOME/accounts.json` (or `~/.tlgr/accounts.json`) and cached
# peers from `~/.tlgr/accounts/<account>/peers.json`; session files and API credentials are never
# read. Every `--*-env` secret flag completes environment variable names.

# Resolve the active tlgr home directory (`$TLGR_HOME` or `~/.tlgr`).
def tlgr-home-dir []: nothing -> string {
    let env_home = ($env.TLGR_HOME? | default "" | str trim)
    if $env_home != "" {
        $env_home | path expand
    } else {
        $nu.home-dir | path join ".tlgr"
    }
}

# Discover configured Telegram account aliases from `accounts.json` (read-only, never touching sessions).
def tlgr-accounts []: nothing -> table<account: string, description: string> {
    let acc_file = (tlgr-home-dir | path join "accounts.json")
    if not ($acc_file | path exists) {
        return []
    }
    try {
        let doc = (open --raw $acc_file | from json)
        let active = ($doc.active? | default "")
        let accs = ($doc.accounts? | default {})
        $accs
        | transpose alias info
        | each {|row|
            let uname = ($row.info.username? | default "")
            let fname = ($row.info.first_name? | default "")
            let state = ($row.info.health?.state? | default "unknown")
            let is_act = ($row.alias == $active)
            let who = if $uname != "" {
                $"@($uname)"
            } else if $fname != "" {
                $fname
            } else {
                ""
            }
            let parts = (
                [(if $who != "" { $who } else { null }) $"[($state)]" (if $is_act { "(active)" } else { null })]
                | compact
            )
            {account: $row.alias, description: ($parts | str join " ")}
        }
    } catch { [] }
}

# Discover cached Telegram peers (`@username`) for the selected or active account alongside `me` and `saved`.
def tlgr-peers [--account: any]: nothing -> table<peer: string, description: string> {
    let builtins = [
        {peer: "me", description: "Saved Messages (your own Telegram account)"}
        {peer: "saved", description: "Saved Messages alias"}
    ]
    let base = (tlgr-home-dir)
    let explicit = if $account == null {
        ""
    } else if (($account | describe) | str starts-with "list") {
        if ($account | is-empty) { "" } else { $account | last | into string | str trim }
    } else {
        $account | into string | str trim
    }
    let env_acc = ($env.TLGR_ACCOUNT? | default "" | str trim)
    let chosen = if $explicit != "" {
        $explicit
    } else if $env_acc != "" {
        $env_acc
    } else {
        let acc_file = ($base | path join "accounts.json")
        if ($acc_file | path exists) {
            try { (open --raw $acc_file | from json).active? | default "" } catch { "" }
        } else { "" }
    }
    if ($chosen == "") or ($chosen | str contains "/") or ($chosen | str contains "..") {
        return $builtins
    }
    let peers_file = ($base | path join "accounts" $chosen "peers.json")
    if not ($peers_file | path exists) {
        return $builtins
    }
    let cached = try {
        let doc = (open --raw $peers_file | from json)
        ($doc.peers? | default [])
        | where {|p| ($p.username? | default "") != "" }
        | each {|p|
            let kind = ($p.kind? | default "peer")
            {peer: $"@($p.username)", description: $"Cached ($kind) in account ($chosen)"}
        }
    } catch { [] }
    ($builtins | append $cached | uniq-by peer)
}

type tlgr-account = string@tlgr-accounts.account | string
type tlgr-peer = string@tlgr-peers.peer | string

# Paging options of the commands that list
type tlgr-page-flags = (
    --limit(-n): int # Maximum items to return
    --cursor: string # Pagination continuation token
    --all # Walk every available page
)

# Full Telegram account control CLI with daemon-backed operations and webhook event push
@global
@at-most-one [--json --plain]
export extern tlgr [
    --json # Output structured JSON to stdout
    --plain # Output stable TSV lines for shell piping
    --account(-a): tlgr-account # Account alias to use (overrides TLGR_ACCOUNT)
    --enable-commands: string # Comma-separated allowlist of permitted operation IDs
    --results-only # In JSON mode, emit only the primary result without the envelope
    --select: string # Project comma-separated fields out of the result (dot paths supported)
    --columns: string # Override displayed columns in human or plain output
    --wide # Disable column truncation in human table output
    --no-header # Omit the table header row
    --dry-run # Preview mutating or destructive operations without executing
    --yes(-y) # Skip interactive confirmation prompts for destructive commands
    --force # Skip interactive confirmation prompts for destructive commands
    --no-input # Never prompt interactively; fail instead (CI/agent mode)
    --flood-wait-max: int # Maximum seconds to auto-sleep on Telegram FloodWait rate limits
    --timeout: float # Client-side request timeout in seconds
    --no-daemon-restart # Never restart the background daemon automatically
    --verbose(-v) # Enable verbose diagnostic logging to stderr
    --version # Show tlgr version and exit
    --help(-h) # Show command-line help and exit
]

# Run many JSONL operations sequentially in one process
export extern "tlgr batch" [
    source?: path # Input JSONL file path, or '-' for stdin
    --stop-on-error # Stop at the first line that fails
    -n # Dry-run every operation line without executing
]

# Add and authenticate an account (phone, bot token, or QR)
export extern "tlgr account add" [
    phone?: string # Omit with --bot or --qr.
    --alias: tlgr-account # Local name for the account.
    --bot # Log in as a bot with a token instead.
    --token-env: string@env # Read token from this environment variable
    --token-stdin # Read token from standard input
    --token-file: path # Read token from this file
    --qr # Use QR login instead of a phone code.
    --api-id: int # api_id for this account.
    --api-hash-env: string@env # Read api hash from this environment variable
    --api-hash-stdin # Read api hash from standard input
    --api-hash-file: path # Read api hash from this file
    --test-dc # Use the Telegram test DCs.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Add and authenticate an account (phone, bot token, or QR)
export extern "tlgr login" [
    phone?: string # Omit with --bot or --qr.
    --alias: tlgr-account # Local name for the account.
    --bot # Log in as a bot with a token instead.
    --token-env: string@env # Read token from this environment variable
    --token-stdin # Read token from standard input
    --token-file: path # Read token from this file
    --qr # Use QR login instead of a phone code.
    --api-id: int # api_id for this account.
    --api-hash-env: string@env # Read api hash from this environment variable
    --api-hash-stdin # Read api hash from standard input
    --api-hash-file: path # Read api hash from this file
    --test-dc # Use the Telegram test DCs.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Health-check the stored authorization: authorized, revoked, banned or frozen
export extern "tlgr account check" [
    account?: tlgr-account # One account; omit to check every one.
    ...tlgr-page-flags
]

# Delete this Telegram account permanently
export extern "tlgr account delete" [
    --password-env: string@env # Read password from this environment variable
    --password-stdin # Read password from standard input
    --password-file: path # Read password from this file
    --reason: string # Reason string sent to the server.
    --confirm-phone: string # Retype the account's number — required.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Tell the server this device is locked so push arrives without content
export extern "tlgr account device-locked set" [
    period?: string # How long the device stays locked.
    --unlock # Report the device as unlocked.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Show, set or change the login / recovery email and confirm it
export extern "tlgr account email set" [
    email?: string # The address to write.
    --password-env: string@env # Read password from this environment variable
    --password-stdin # Read password from standard input
    --password-file: path # Read password from this file
    --show # Only print the current addresses/patterns.
    --kind: string@[recovery login] # Which email to write.
    --code: string # Confirmation code from the address.
    --resend # Resend the pending confirmation code.
    --cancel # Cancel the pending email change.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Export an account's authorization as a session file or StringSession
export extern "tlgr account export" [
    account?: tlgr-account # Which account.
    --format: string@[string file] # Output form.
    --out: path # Write here at 0600.
    --stdout # Print the credential to stdout — it is a bearer token.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Import an existing Telethon session (file or StringSession)
export extern "tlgr account import" [
    source_arg: path # A .session file, or '-' for a StringSession.
    --alias: tlgr-account # Local name for the account.
    --string # Treat the input as a StringSession.
    --api-id: int # api_id the session was made with.
    --api-hash-env: string@env # Read api hash from this environment variable
    --api-hash-stdin # Read api hash from standard input
    --api-hash-file: path # Read api hash from this file
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Show the active account: user, phone, dc, session file and state
export extern "tlgr account info" [
    account?: tlgr-account # Which account.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# List the accounts configured in this installation
export extern "tlgr account list" [
    ...tlgr-page-flags
]

# List the accounts configured in this installation
export extern "tlgr accounts" [
    ...tlgr-page-flags
]

# Log out: revoke the authorization on the server and drop the session
export extern "tlgr account logout" [
    account?: tlgr-account # Which account.
    --keep-local # Keep the (now invalid) session file.
    --keep-token # Keep the future_auth_token for a code-less re-login.
    --no-keep-token # Keep the future_auth_token for a code-less re-login.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Log out: revoke the authorization on the server and drop the session
export extern "tlgr logout" [
    account?: tlgr-account # Which account.
    --keep-local # Keep the (now invalid) session file.
    --keep-token # Keep the future_auth_token for a code-less re-login.
    --no-keep-token # Keep the future_auth_token for a code-less re-login.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Delete a passkey
export extern "tlgr account passkey delete" [
    id: string # The passkey to delete.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# List passkeys registered on the account
export extern "tlgr account passkey list" [
    ...tlgr-page-flags
]

# Change the cloud password and/or its hint
export extern "tlgr account password change" [
    --password-env: string@env # Read password from this environment variable
    --password-stdin # Read password from standard input
    --password-file: path # Read password from this file
    --new-password-env: string@env # Read new password from this environment variable
    --new-password-stdin # Read new password from standard input
    --new-password-file: path # Read new password from this file
    --hint: string # New hint (can be changed on its own).
    --keep-passport # Acknowledge that Passport data is dropped when it cannot be re-encrypted.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# 2-step verification status, and with the password the recovery address
export extern "tlgr account password get" [
    --password-env: string@env # Read password from this environment variable
    --password-stdin # Read password from standard input
    --password-file: path # Read password from this file
    --verify # Check the supplied password against the server.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Turn off 2-step verification
export extern "tlgr account password remove" [
    --password-env: string@env # Read password from this environment variable
    --password-stdin # Read password from standard input
    --password-file: path # Read password from this file
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Request a password reset without the recovery email, or cancel a pending one
export extern "tlgr account password reset" [
    --cancel # Decline the pending reset.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Turn on 2-step verification (cloud password, hint, recovery email)
export extern "tlgr account password set" [
    --new-password-env: string@env # Read new password from this environment variable
    --new-password-stdin # Read new password from standard input
    --new-password-file: path # Read new password from this file
    --hint: string # Password hint (visible at login).
    --email: string # Recovery email; the server then wants a code.
    --code: string # Confirmation code for --email.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Issue a temporary password for payment confirmations
export extern "tlgr account password temp" [
    --password-env: string@env # Read password from this environment variable
    --password-stdin # Read password from standard input
    --password-file: path # Read password from this file
    --period: string # Validity window.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Change the account's phone number, or confirm a tg://confirmphone action
export extern "tlgr account phone set" [
    phone?: string # New number; omit when submitting a code.
    --code: string # Code that arrived at the number.
    --code-hash: string # Override the hash the first step returned.
    --confirm-hash: string # Hash from a tg://confirmphone link.
    --resend # Resend the code.
    --cancel # Cancel the pending code.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Remove an account from this machine (local only unless --logout)
export extern "tlgr account remove" [
    account: tlgr-account # Which account.
    --logout # Also revoke the authorization on the server.
    --no-server-logout # Also revoke the authorization on the server.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Rename a configured account (its local label)
export extern "tlgr account rename" [
    account: tlgr-account # The alias to rename.
    name: string # Its new local label.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Approve another device's QR login from this account
export extern "tlgr account session accept-qr" [
    link: string # tg://login?token=… (paste it, or pipe from zbarimg).
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Confirm an unconfirmed new login ('Yes, it's me')
export extern "tlgr account session confirm" [
    hash: string # The unconfirmed session.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# List active sessions (Devices), or show one in detail
export extern "tlgr account session list" [
    hash?: string # One session hash, or 'current'.
    --unconfirmed # Only sessions still awaiting 'Yes, it's me'.
    --pending-password # Only incomplete logins (password_pending).
    --bots # Also list connected business bots.
    ...tlgr-page-flags
]

# Change per-session permissions, or the account-wide inactive-session TTL
export extern "tlgr account session set" [
    hash?: string # Omit to change account-wide settings only.
    --calls: string@[on off] # Let this session accept incoming calls.
    --secret-chats: string@[on off] # Let this session accept secret chats.
    --auto-terminate: string # Account-wide: terminate sessions inactive this long (1-366 days).
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Terminate one session, several, or every session but this one
export extern "tlgr account session terminate" [
    ...hash: string # Sessions to terminate.
    --all-others # Log out every session except this one.
    --deny # 'It wasn't me': terminate and print the password advice.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Peer-to-Peer Login Program (SMS jobs): status, join, leave
export extern "tlgr account smsjobs set" [
    --join # Join the Peer-to-Peer Login Program.
    --leave # Leave it.
    --allow-international # Accept international jobs.
    --no-allow-international # Accept international jobs.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Pending server suggestions and promoted chats, and dismissing them
export extern "tlgr account suggestion list" [
    --dismiss: string # Dismiss this suggestion.
    --chat: tlgr-peer # Dismiss a per-chat suggestion.
    --hide-promo: tlgr-peer # Hide the promoted dialog.
    ...tlgr-page-flags
]

# Telegram support contact, FAQ/privacy links and the invite text
export extern "tlgr account support get" [
    user?: tlgr-peer # Support accounts only.
    --info # Read the support note on USER.
    --set: string # Write the support note.
    --set-note: string # Write the support note.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Make another configured account the default for later commands
export extern "tlgr account switch" [
    account: tlgr-account # The alias to make default.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Refresh cached entities, dialogs and update state for an account
export extern "tlgr account sync" [
    --full # Re-walk every dialog, not an incremental pass.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Show the self-destruct timer (delete my account if I am away for N months)
export extern "tlgr account ttl get" [
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Set the self-destruct timer (30-730 days)
export extern "tlgr account ttl set" [
    value: string # 30-730 days, or a preset: 1m 3m 6m 12m 18m 24m.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Websites and bots you are logged into with Telegram Login
export extern "tlgr account website list" [
    ...tlgr-page-flags
]

# Disconnect one website, or all of them
export extern "tlgr account website revoke" [
    ...hash: string # Websites to disconnect.
    --all # Disconnect every website.
    --block-bot # Also block the bot behind the login.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Report what this build can do, cannot do, and will not do
export extern "tlgr agent capabilities" [
    --section: string@[protocol policy gates events limits] # Restrict the report.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Print the shell completion script for bash, zsh or fish
export extern "tlgr agent completion" [
    shell: string # bash, zsh or fish.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Print the shell completion script for bash, zsh or fish
export extern "tlgr completion" [
    shell: string # bash, zsh or fish.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Print the stable exit codes, and the RPC error to exit-code mapping
export extern "tlgr agent exit-codes" [
    --errors # Also print the RPC error to exit-code mapping.
    --search: string # Filter the error table.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Print the stable exit codes, and the RPC error to exit-code mapping
export extern "tlgr exit-codes" [
    --errors # Also print the RPC error to exit-code mapping.
    --search: string # Filter the error table.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Report feature-parity coverage against the Telegram catalog
export extern "tlgr agent parity" [
    --domain: string # Only this catalog domain.
    --priority: string@[P0 P1 P2 P3] # Only this priority.
    --uncovered # List the uncovered ids and why they are uncovered.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Print machine-readable schemas: commands, events, config keys, errors
export extern "tlgr agent schema" [
    ...path: string # A schema kind (`commands`, `events`, `all`, ...), or a command path such as `message send`
    --include-hidden # Include hidden commands and flags.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Print machine-readable schemas: commands, events, config keys, errors
export extern "tlgr schema" [
    ...path: string # A schema kind (`commands`, `events`, `all`, ...), or a command path such as `message send`
    --include-hidden # Include hidden commands and flags.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# One-screen health summary: account, connection, sync lag, daemon, floods
export extern "tlgr agent status" [
    --check # Exit non-zero when anything is unhealthy.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# One-screen health summary: account, connection, sync lag, daemon, floods
export extern "tlgr status" [
    --check # Exit non-zero when anything is unhealthy.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Report the active account, daemon health and client identity
export extern "tlgr agent whoami" [
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Append the autologin token to a telegram.org URL
export extern "tlgr auth autologin-url get" [
    url: string # A telegram.org URL to sign into.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Read login codes Telegram delivered to this session, and burn leaked ones
export extern "tlgr auth code list" [
    --wait # Block until a fresh code arrives.
    --wait-timeout: string # Give up waiting after this long.
    --limit: int # How many service messages to scan.
    --invalidate*: string # Invalidate these codes (repeatable).
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Set, verify or reset the login email the server demands during login
export extern "tlgr auth login-email set" [
    email?: string # Address to attach; omit with --code/--reset.
    --alias: tlgr-account # Which pending login.
    --code: string # Verification code from the address.
    --google-token: string # Google id-token instead of a code.
    --apple-token: string # Apple id-token instead of a code.
    --reset # Start auth.resetLoginEmail for an address you cannot read.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Log in by QR code: print the tg://login token and wait for approval
export extern "tlgr auth qr" [
    --alias: tlgr-account # Account alias to create.
    --password-env: string@env # Read password from this environment variable
    --password-stdin # Read password from standard input
    --password-file: path # Read password from this file
    --api-id: int # api_id for this account.
    --api-hash-env: string@env # Read api hash from this environment variable
    --api-hash-stdin # Read api hash from standard input
    --api-hash-file: path # Read api hash from this file
    --url-only # Print only the tg://login URL (pipe it into qrencode).
    --wait: string # Give up after this long.
    --test-dc # Use the Telegram test DCs.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Recover a forgotten cloud password through the recovery email
export extern "tlgr auth recover" [
    --code: string # Recovery code from the email; omit to request one.
    --alias: tlgr-account # Which pending login (when logged out).
    --check-only # Validate the code without consuming it.
    --new-password-env: string@env # Read new password from this environment variable
    --new-password-stdin # Read new password from standard input
    --new-password-file: path # Read new password from this file
    --hint: string # Hint for the new password.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Resend the pending login code by the next method, or cancel it
export extern "tlgr auth resend-code" [
    --alias: tlgr-account # Which pending login.
    --phone: string # Override the pending login state.
    --code-hash: string # Override the stored hash.
    --reason: string # Device-verification failure reason for the server.
    --cancel # Cancel the pending code instead.
    --report-missing # Also call auth.reportMissingCode (needs --mnc).
    --mnc: string # Mobile network code for --report-missing.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Delete an account you can no longer log into (last resort)
export extern "tlgr auth reset-account" [
    --alias: tlgr-account # Which pending login.
    --reason: string # Free-text reason sent to the server.
    --status # Only report a pending reset and its remaining wait.
    --confirm-phone: string # Retype the number — required.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Start a phone login: ask Telegram to send a login code
export extern "tlgr auth send-code" [
    phone: string # The number to log in with.
    --alias: tlgr-account # Account alias to create or resume (default: the last 6 digits).
    --api-id: int # api_id; else TLGR_API_ID, then the config.
    --api-hash-env: string@env # Read api hash from this environment variable
    --api-hash-stdin # Read api hash from standard input
    --api-hash-file: path # Read api hash from this file
    --current-number # codeSettings.current_number: this device owns it.
    --allow-missed-call # Permit a missed-call code (read the caller id).
    --allow-flashcall # Permit a flash-call code; you type the number.
    --no-future-tokens # Do not offer stored tokens; force a real code.
    --recaptcha-token: string # A reCAPTCHA token you solved.
    --test-dc # Log in against the Telegram test DCs.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Register a new account for a phone whose code was already verified
export extern "tlgr auth sign-up" [
    --first-name: string # Required.
    --last-name: string # Optional.
    --alias: tlgr-account # Which pending login.
    --accept-tos # Accept the Terms of Service returned by auth.signIn.
    --no-joined-notifications # Do not tell contacts that you joined.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Show, accept or decline the Terms of Service
export extern "tlgr auth tos" [
    --accept # Accept the pending Terms of Service.
    --decline # Decline — this deletes the account.
    --delete-account # Acknowledge that declining deletes the account.
    --confirm-age: int # Confirm your age when asked.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Finish a pending login: submit the code and, if asked, the password
export extern "tlgr auth verify-code" [
    code?: string # Digits, an SMS word/phrase, or a t.me/login/<code> link. '-' reads stdin.
    --alias: tlgr-account # Which pending login to finish.
    --password-env: string@env # Read password from this environment variable
    --password-stdin # Read password from standard input
    --password-file: path # Read password from this file
    --phone: string # Override the pending login state.
    --code-hash: string # Override the stored phone_code_hash.
    --email-code: string # Login-email code instead of a phone code.
    --google-token: string # Google id-token for the login email.
    --apple-token: string # Apple id-token for the login email.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Boost a channel or group with my Premium slots
export extern "tlgr boost add" [
    chat: tlgr-peer # Chat to boost.
    --slots*: int # Slot ids to spend; default: the free ones.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Boost status of a chat, or the boost-level feature table
export extern "tlgr boost get" [
    chat?: tlgr-peer # Chat to inspect.
    --features # Print what each boost level unlocks.
    --level: int # With --features: one level.
    --kind: string # With --features and no chat.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# List boosters of a chat, one user's boosts, or my own boost slots
export extern "tlgr boost list" [
    chat?: tlgr-peer # Chat whose boosters to list.
    --user: tlgr-peer # Only the boosts this user applied.
    --gifts # Only gift and giveaway boosts.
    --mine # My own boost slots across every chat.
    ...tlgr-page-flags
]

# Show who may use a managed bot
export extern "tlgr bot access get" [
    bot: tlgr-peer # The managed bot.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Restrict or open who may use a managed bot
export extern "tlgr bot access set" [
    bot: tlgr-peer # The managed bot.
    --restricted # Only the listed peers may use the bot.
    --open # Anyone may use the bot.
    --add*: tlgr-peer # Peers to allow.
    --remove*: tlgr-peer # Peers to disallow.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# List the sponsored messages shown inside a bot chat
export extern "tlgr bot ad list" [
    bot?: tlgr-peer # The bot chat.
    --search: string # Sponsored chats a search for QUERY would show.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Mark a sponsored message as seen, or as clicked
export extern "tlgr bot ad read" [
    random_id: string # random_id from `bot ad list`.
    --click # Also record a click.
    --media # The click was on the ad's media.
    --fullscreen # The click was in fullscreen.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Report a sponsored message in a bot chat
export extern "tlgr bot ad report" [
    random_id: string # random_id from `bot ad list`.
    --option: string # Option from the previous step.
    --comment: string # Free-text comment.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Join a bot's affiliate program and get my referral link
export extern "tlgr bot affiliate join" [
    bot: tlgr-peer # The bot's program to join.
    --send-as: tlgr-peer # Join as me, a bot or a channel.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# List affiliate programs I joined, or ones on offer
export extern "tlgr bot affiliate list" [
    --suggested # Browse mini apps with an open program.
    --send-as: tlgr-peer # Act as me, a bot or a channel.
    --bot: tlgr-peer # Only the program connected to this bot.
    --by: string@[revenue date] # Sort order for --suggested.
    ...tlgr-page-flags
]

# Revoke one of my affiliate links
export extern "tlgr bot affiliate revoke" [
    link: string # The referral link to revoke.
    --send-as: tlgr-peer # Peer the link belongs to.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Create or raise my bot's affiliate program
export extern "tlgr bot affiliate set" [
    bot: tlgr-peer # The bot I own.
    --commission-permille: int # Commission in permille.
    --duration-months: int # Program duration; omit for unlimited.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# End my bot's affiliate program
export extern "tlgr bot affiliate unset" [
    bot: tlgr-peer # The bot I own.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Answer a pending bot query
export extern "tlgr bot answer" [
    kind: string # callback|inline|shipping|precheckout|guest|webapp|webhook.
    query_id: string # Query id being answered.
    --text: string # callback: toast or alert text.
    --alert # callback: show a modal alert.
    --url: string # callback: deep link.
    --cache-time: int # Seconds clients may cache it.
    --results: path # inline|guest|webapp: JSON results.
    --next-offset: string # inline: offset for the next page.
    --gallery # inline: render results as a grid.
    --private # inline: cache per user.
    --switch-pm: string # inline: a button above them.
    --switch-webview: string # inline: mini-app button.
    --options: path # shipping: JSON shipping options.
    --ok # shipping|precheckout: accept.
    --error: string # shipping|precheckout: rejection.
    --data: string # webhook: JSON payload.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Call an arbitrary Bot-API method through the MTProto session
export extern "tlgr bot api send" [
    method: string # Bot-API method name.
    --params: string # JSON parameters.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# List the bots in my attachment and side menus
export extern "tlgr bot attach list" [
    --bot: tlgr-peer # Inspect one bot's entry.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Install or remove a bot from the attachment menu
export extern "tlgr bot attach toggle" [
    bot: tlgr-peer # The bot.
    state: string # on = install, off = remove.
    --allow-write # CONSENT: also let the bot message me.
    --accept-tos # Required when the bot needs a side-menu disclaimer.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# List a bot's slash commands
export extern "tlgr bot command list" [
    bot?: tlgr-peer # The bot.
    --chat: tlgr-peer # Every bot's commands in this chat.
    --scope: string@[default users chats chat-admins peer peer-admins peer-user] # Bot-side scope to read back (bot session).
    --peer: tlgr-peer # Peer for a peer* scope.
    --user: tlgr-peer # User for the peer-user scope.
    --lang: string # Language code.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Send a slash command to a bot
export extern "tlgr bot command send" [
    bot: tlgr-peer # The bot addressed.
    command: string # The command, with or without '/'.
    ...args: string # Arguments appended after it.
    --chat: tlgr-peer # Send it in this chat instead.
    --guest # Address the bot in guest mode by mentioning it.
    --topic: string # Forum topic id.
    --reply-to: string # Reply to this message.
    --silent # Send without a notification.
    --business-connection: string # Send as a business account (bot session).
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Set or clear my bot's command list for one scope
export extern "tlgr bot command set" [
    commands?: string # 'start:Start,help:Show help'.
    --scope: string@[default users chats chat-admins peer peer-admins peer-user] # Command scope.
    --peer: tlgr-peer # Peer for a peer* scope.
    --user: tlgr-peer # User for the peer-user scope.
    --lang: string # Language code.
    --file: path # Read the list from a JSON file.
    --clear # Reset the list for this scope.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Show a business connection my bot is acting through
export extern "tlgr bot connection get" [
    connection_id: string # Business connection id.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Run another tlgr command on behalf of a business account
export extern "tlgr bot connection invoke" [
    connection_id: string # Business connection id.
    ...command: string # The tlgr command to wrap.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Create a managed bot without BotFather
export extern "tlgr bot create" [
    --name: string # Display name.
    --username: string # Username (must end in 'bot').
    --manager: tlgr-peer # Manager bot that owns the token.
    --about: string # Short about text.
    --check-only # Only report whether the username is free.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Set the admin rights clients pre-tick for my bot
export extern "tlgr bot default-rights set" [
    --group: string # '+'-joined rights for groups.
    --channel: string # '+'-joined rights for channels.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Edit my bot's name, about text, description and photo
export extern "tlgr bot edit" [
    bot: tlgr-peer # The bot I own.
    --name: string # Display name.
    --about: string # Short about text (profile).
    --description: string # Long description shown in an empty chat.
    --lang: string # Language these values apply to.
    --photo: path # Profile photo or video.
    --video # Treat --photo as a video.
    --video-start: float # Video cover timestamp.
    --remove-photo # Delete the current profile photo.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Delete or dismiss an ephemeral bot message
export extern "tlgr bot ephemeral delete" [
    chat: tlgr-peer # Chat it lives in.
    ...id: int # Ephemeral message ids.
    --receiver: tlgr-peer # Whose copy is deleted (bot side).
    --dismiss # Only clear it locally.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Send an ephemeral ('only you can see this') bot message
export extern "tlgr bot ephemeral send" [
    chat: tlgr-peer # Chat it lives in.
    text: string # Message text, or a /command.
    --bot: tlgr-peer # Bot the conversation belongs to.
    --receiver: tlgr-peer # Who alone will see it (bot side).
    --reply-to: int # Ephemeral message being replied to.
    --query-id: string # Guest/callback query this answers.
    --keyboard: path # JSON keyboard.
    --rich-file: path # Send a rich body.
    --anchor # Pin it to the triggering message.
    --welcome # Store it as a welcome template.
    --edit: int # Edit this ephemeral message instead.
    --parse: string@[md html none] # Text formatting.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Show emoji-dice game parameters
export extern "tlgr bot game get" [
    --emoji: string # Dice emoji this report is about.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Send an HTML5 game to a chat
export extern "tlgr bot game send" [
    bot: tlgr-peer # The bot that owns the game.
    short_name: string # Game short name.
    --chat: tlgr-peer # Destination chat.
    --reply-to: string # Reply to this message.
    --silent # Send without a notification.
    --schedule: string # Schedule the send.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Show a bot's profile card
export extern "tlgr bot get" [
    bot: tlgr-peer # @username, id or t.me link.
    --lang: string # Localized description (owner view).
    --access # Also fetch managed-bot access settings.
    --refresh # Re-resolve the username instead of trusting the cache.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Convert between MTProto peer ids and Bot-API chat ids
export extern "tlgr bot id get" [
    chat: tlgr-peer # @username, MTProto id or Bot-API id.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# List bots I own, similar bots, popular mini apps or my recent bots
export extern "tlgr bot list" [
    --owned # Bots I own or administer (default).
    --no-owned # Bots I own or administer (default).
    --similar-to: tlgr-peer # Bots recommended next to this bot.
    --popular-apps # The Mini App store list.
    --recent # Frequently-used bots (top peers).
    --kind: string@[pm inline app guest] # Top-peer category for --recent.
    ...tlgr-page-flags
]

# Show a bot's menu button
export extern "tlgr bot menu get" [
    bot?: tlgr-peer # The bot.
    --user: tlgr-peer # Per-user override (bot session).
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Set my bot's menu button
export extern "tlgr bot menu set" [
    --commands # Show the commands list.
    --webapp # Open a mini app.
    --default # Reset to the default.
    --text: string # Button label.
    --url: string # Mini app URL.
    --user: tlgr-peer # Apply to this user only.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Show what a bot may do to me
export extern "tlgr bot permission get" [
    bot: tlgr-peer # The bot.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Allow or revoke a bot permission
export extern "tlgr bot permission set" [
    bot: tlgr-peer # The bot.
    key: string # message or emoji-status.
    state: string # on to grant, off to revoke.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Press a button on a message
export extern "tlgr bot press" [
    chat: tlgr-peer # Chat holding the message.
    msg_id?: string # Message id.
    --button: string # '<row>,<col>', '<n>' or the button's exact text.
    --data: string # Address a callback button by its payload.
    --rich-button: int # Button in a layer-229 rich message.
    --ephemeral: int # Button on an ephemeral bot message.
    --webapp-req: string # Answer a mini app's peer request.
    --password-env: string@env # Read password from this environment variable
    --password-stdin # Read password from standard input
    --password-file: path # Read password from this file
    --share-phone # CONSENT: send my phone number to the bot.
    --share-geo: string # CONSENT: send this location.
    --peers*: tlgr-peer # CONSENT: peers to share (repeatable).
    --create-bot # Answer a create-bot request by creating one.
    --name: string # Managed-bot name for --create-bot.
    --username: string # Managed-bot username for --create-bot.
    --poll: string # CONSENT: poll 'Question?:A,B,C'.
    --quiz # Make the --poll a quiz.
    --correct: int # 0-based correct answer for a quiz.
    --switch-to: tlgr-peer # Chat to run a switch-inline query in.
    --business-connection: string # Press as a business account (bot session).
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Add a preview media to my bot's mini-app gallery
export extern "tlgr bot preview add" [
    bot: tlgr-peer # The bot I own.
    file: path # Image or video.
    --lang: string # Language code.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Delete preview media from my bot's gallery
export extern "tlgr bot preview delete" [
    bot: tlgr-peer # The bot I own.
    --index*: int # Positions to delete.
    --lang: string # Language code.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Replace one preview media, or reorder the gallery
export extern "tlgr bot preview edit" [
    bot: tlgr-peer # The bot I own.
    --index: int # Position to replace.
    --file: path # New media for --index.
    --order: string # New order for the whole gallery.
    --lang: string # Language code.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# List a bot's mini-app preview media
export extern "tlgr bot preview list" [
    bot: tlgr-peer # The bot.
    --lang: string # Language code.
    --owner # Owner view, including per-language sets.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# List the bot queries the daemon is holding
export extern "tlgr bot query list" [
    --kind: string@[callback inline inline-send shipping precheckout guest webapp webhook] # Filter by query kind.
    --since: string # Only newer than this.
    --resolve-message # Also fetch a callback's source message.
    --no-resolve-message # Also fetch a callback's source message.
    ...tlgr-page-flags
]

# Turn frequently-used-bot suggestions on or off
export extern "tlgr bot recent set" [
    state?: string # on|off for the whole feature.
    --forget: tlgr-peer # Reset the rating of one bot.
    --forget-all # Reset the whole category.
    --kind: string@[pm inline app guest] # Category the reset applies to.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Report a bot or a mini app
export extern "tlgr bot report" [
    bot: tlgr-peer # The bot or mini app owner.
    --app: string # Report a mini app by short name.
    --message: string # Report one message.
    --ephemeral: int # Report an ephemeral message.
    --option: string # Option from the previous step.
    --comment: string # Free-text comment.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Show a game's high-score table
export extern "tlgr bot score list" [
    chat?: tlgr-peer # Chat holding the game.
    msg_id?: string # Game message.
    --inline-id: string # Inline message id.
    --user: tlgr-peer # Centre the table on this user.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Report a game score for a user
export extern "tlgr bot score set" [
    chat?: tlgr-peer # Chat holding the game.
    msg_id?: string # Game message.
    --inline-id: string # Inline message id.
    --user: tlgr-peer # The player.
    --score: int # New score.
    --edit-message # Also update the game message.
    --allow-lower # Allow the score to decrease (force).
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Start a bot, with a deep-link parameter or inside a group
export extern "tlgr bot start" [
    bot: tlgr-peer # The bot to start.
    --param: string # Hidden start parameter.
    --referrer: string # Referral/affiliate start parameter.
    --chat: tlgr-peer # Start the bot inside this group.
    --channel: tlgr-peer # Add the bot to this channel.
    --admin: string # '+'-joined admin rights to grant.
    --add # Add the bot to the chat if it is not a member.
    --restart # Unblock the bot before starting it.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Stop and block a bot
export extern "tlgr bot stop" [
    bot: tlgr-peer # The bot to block.
    --delete-chat # Also delete the chat history.
    --report # Report the bot as spam while blocking.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Stream a live draft into a chat
export extern "tlgr bot stream send" [
    chat: tlgr-peer # Destination chat.
    --draft-id: int # Draft random_id.
    --text: string # Next text chunk.
    --rich-file: path # Next chunk, rich.
    --file: path # Read chunks from a file, one per line.
    --topic: string # Forum topic id.
    --can-stop # Let the user stop the generation.
    --keep-on-stop # Keep the partial answer if the user stops it.
    --stop # End the stream.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Export a managed bot's API token
export extern "tlgr bot token export" [
    bot: tlgr-peer # The managed bot.
    --revoke # Invalidate the old token and issue a new one.
    --out: path # Write it here, mode 0600.
    --show # Print the token; it is redacted by default.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Complete a seamless login and print the authorized URL
export extern "tlgr bot url-auth accept" [
    target: string # Chat holding the button, or the OAuth deep link.
    --msg-id: string # Message id for a button.
    --button-id: int # Button id from the reply markup.
    --write-allowed # CONSENT: let the linked bot message me.
    --share-phone # CONSENT: give the site my phone number.
    --match-code: string # The emoji shown on the login page.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Refuse a seamless-login request
export extern "tlgr bot url-auth decline" [
    url: string # The OAuth deep link to decline.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Inspect a seamless-login request without accepting it
export extern "tlgr bot url-auth get" [
    target: string # Chat holding the button, or the OAuth deep link.
    --msg-id: string # Message id for a button.
    --button-id: int # Button id from the reply markup.
    --in-app-origin: string # Origin of a mini-app request.
    --check-code: string # Pre-validate this emoji match code.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Check whether a bot username is available
export extern "tlgr bot username check" [
    username: string # Candidate username.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Enable, disable and reorder my bot's usernames
export extern "tlgr bot username set" [
    bot: tlgr-peer # The bot I own.
    --enable*: string # Usernames to activate.
    --disable*: string # Usernames to deactivate.
    --order: string # New display order.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Show a peer's third-party verification badge
export extern "tlgr bot verification get" [
    chat: tlgr-peer # User, bot or channel.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Verify or unverify a peer with my verifier bot
export extern "tlgr bot verification set" [
    chat: tlgr-peer # Peer to verify.
    --bot: tlgr-peer # My verifier bot.
    --description: string # Custom badge description.
    --remove # Remove the verification.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Delete one or all of a chat's bot welcome messages
export extern "tlgr bot welcome delete" [
    chat: tlgr-peer # The chat.
    ...id: int # Welcome message ids.
    --all # Delete every welcome message.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# List a chat's bot welcome-message templates
export extern "tlgr bot welcome list" [
    chat: tlgr-peer # The chat.
    ...tlgr-page-flags
]

# Add or edit a chat's bot welcome message
export extern "tlgr bot welcome set" [
    chat: tlgr-peer # The chat.
    text: string # Welcome text.
    --id: int # Edit this one instead.
    --keyboard: path # JSON keyboard.
    --parse: string@[md html none] # Text formatting.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# List chatbots connected to my account (and inspect one connection)
export extern "tlgr business bot list" [
    --connection: string # Bot side: inspect one business connection.
    ...tlgr-page-flags
]

# Connect, re-scope, confirm or disconnect a business chatbot
export extern "tlgr business bot set" [
    bot: tlgr-peer # The bot to connect.
    --reply-to # Right: reply to messages.
    --read # Right: read messages.
    --delete-sent # Right: delete messages it sent.
    --delete-received # Right: delete messages it received.
    --edit-name # Right: edit my name.
    --edit-bio # Right: edit my bio.
    --edit-username # Right: edit my username.
    --edit-photo # Right: edit my profile photo.
    --manage-gifts # Right: view and manage gifts and Stars.
    --transfer-stars # Right: transfer Stars to the bot.
    --manage-stories # Right: manage stories.
    --contacts # Recipients: contacts.
    --non-contacts # Recipients: non-contacts.
    --existing-chats # Recipients: existing chats.
    --new-chats # Recipients: new chats.
    --users: string # Explicit recipient users.
    --exclude-users: string # Users to exclude.
    --exclude # Invert the selection.
    --confirm # Activate a pending connection.
    --disconnect # Remove the bot.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Pause, resume or exclude the connected bot in one chat
export extern "tlgr business bot toggle" [
    chat: tlgr-peer # The chat to change.
    --resume # Un-pause the bot in this chat.
    --remove # Remove the bot from this chat entirely.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Show my Telegram Business configuration
export extern "tlgr business get" [
    --timezones # Also print the timezone ids `business set --tz` takes.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# List my business chat links, or resolve someone's link
export extern "tlgr business link list" [
    --slug: string # Resolve one link, including other people's.
    ...tlgr-page-flags
]

# Create, edit or delete a business chat link
export extern "tlgr business link set" [
    slug?: string # Omit to create a new link.
    --text: string # Prefilled message.
    --title: string # Link title.
    --parse: string@[none markdown md html] # md | html | none.
    --entities: string # Explicit entities.
    --delete # Delete the link.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Configure the greeting message or the away message
export extern "tlgr business message set" [
    kind: string # greeting or away.
    --shortcut: string # Quick-reply shortcut to send.
    --schedule: string # away: always | outside-hours | custom.
    --since: string # custom schedule start.
    --until: string # custom schedule end.
    --offline-only # away: only send while I am offline.
    --no-activity-days: int # greeting: silence after N quiet days.
    --contacts # Include contacts.
    --non-contacts # Include non-contacts.
    --existing-chats # Include existing chats.
    --new-chats # Include new chats.
    --users: string # Explicit recipient users.
    --exclude # Treat the selection as an exclusion.
    --exclude-users: string # away: users to exclude.
    --off # Disable this message.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Add a message to a quick-reply shortcut (creating the shortcut if needed)
export extern "tlgr business reply add" [
    shortcut: string # Shortcut name (created if new).
    --text: string # Message text.
    --file*: path # Attach a file (repeatable).
    --parse: string@[none markdown md html] # md | html | none.
    --copy-from: string # Copy an existing message into the shortcut.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Delete a quick-reply shortcut, or single messages inside it
export extern "tlgr business reply delete" [
    shortcut: string # The shortcut to delete from.
    ...msg_id: int # Messages to delete.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Edit a quick-reply message, rename a shortcut or reorder the shortcut list
export extern "tlgr business reply edit" [
    shortcut?: string # The shortcut to edit.
    msg_id?: int # A message inside it.
    --text: string # New message text.
    --parse: string@[none markdown md html] # md | html | none.
    --rename: string # New shortcut name.
    --order: string # Every shortcut, in the wanted order.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# List quick-reply shortcuts, or the messages inside one
export extern "tlgr business reply list" [
    shortcut?: string # Show the messages inside one shortcut.
    ...tlgr-page-flags
]

# Send a quick reply into a private chat
export extern "tlgr business reply send" [
    chat: tlgr-peer # Private chat to send to.
    shortcut: string # The shortcut to send.
    --only: string # Only these message ids from the shortcut.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Set opening hours, business location and chat intro
export extern "tlgr business set" [
    --tz: string # Timezone id from `business get --timezones`.
    --open*: string # Repeatable: 'mon 09:00-18:00'.
    --clear-hours # Remove the opening hours.
    --address: string # Business address (<= 96 chars).
    --lat: float # Latitude.
    --lon: float # Longitude.
    --clear-location # Remove the location.
    --intro-title: string # Chat intro title.
    --intro-text: string # Chat intro description.
    --intro-sticker: string # Sticker as <set>/<index> or <set>/<emoji>.
    --clear-intro # Revert to the random default intro.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Price a Stars transfer from a business account to its bot
export extern "tlgr business stars transfer" [
    bot: tlgr-peer # The connected bot.
    --amount: int # Stars to transfer.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Answer an incoming call (signalling only), or just mark it received
export extern "tlgr call accept" [
    call: string # Call id, or id:access_hash.
    --ack-only # Only mark the call received (busy-lock), do not answer.
    --no-ack # Skip the implicit receivedCall so several calls may ring.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# VoIP configuration: tgcalls blob, ringing timeouts, DH parameters, call limits
export extern "tlgr call config get" [
    --timeouts # Include the ringing timeouts.
    --no-timeouts # Include the ringing timeouts.
    --dh # Include the DH parameters and their verdict.
    --raw # Include the tgcalls blob verbatim.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Upload call debug information or a call log file
export extern "tlgr call debug upload" [
    call: string # Call id, or id:access_hash.
    --json-file: path # tgcalls debug JSON to upload.
    --log-file: path # Whole log file to upload.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Refuse an incoming call, optionally with a text reply
export extern "tlgr call decline" [
    call: string # Call id, or id:access_hash.
    --reason: string@[missed busy] # Discard reason sent to the caller.
    --reply: string # Also send this message to the caller.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Hang up an active call
export extern "tlgr call end" [
    call: string # Call id, or id:access_hash.
    --reason: string@[hangup disconnect busy missed] # Discard reason.
    --duration: int # Measured duration in seconds.
    --connection-id: int # tgcalls connection id, if bridged.
    --video # Report that video was on at the end.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# State of a call, including the key verification indices
export extern "tlgr call get" [
    call: string # Call id, or id:access_hash.
    --fingerprint # Derive the key verification indices.
    --no-fingerprint # Derive the key verification indices.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Upgrade a 1:1 call into a conference and pull the other side in
export extern "tlgr call invite" [
    call: string # Call id, or id:access_hash.
    ...user: tlgr-peer # Who to add.
    --params-json: path # tgcalls join payload.
    --public-key: string # Your int256 E2E public key.
    --block: path # Pre-built e2e.chain block.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Delete call log entries, or the whole call log
export extern "tlgr call log delete" [
    ...id: string # Rows as `call log list` prints them.
    --revoke # Delete for both sides.
    --history # Delete the whole call log instead of named rows.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# The Calls tab: every voice, video, group and conference call
export extern "tlgr call log list" [
    --missed # Missed calls only (the server filter).
    --with: tlgr-peer # Only calls with this peer.
    --video # Video calls only (filtered locally).
    --since: string # Lower date bound.
    --until: string # Upper date bound.
    ...tlgr-page-flags
]

# Rate call quality and report specific problems
export extern "tlgr call rate" [
    call: string # Call id, or id:access_hash.
    rating: int # 1 to 5 stars.
    --comment: string # Free-text comment.
    --problem*: string # Problem to report; repeat for several.
    --user-initiative # The user rated unprompted.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Relay a tgcalls signalling packet to the peer (bridge plumbing)
export extern "tlgr call signal" [
    call: string # Call id, or id:access_hash.
    --data: string # Opaque packet to send, base64.
    --file: path # Read the packet from a file.
    --follow # Keep streaming inbound signalling packets.
    --idle-timeout: int # Give up after silence.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Ring a user, voice or video — signalling only, no audio
export extern "tlgr call start" [
    user?: tlgr-peer # Who to ring.
    --video # Ring as a video call.
    --from-message: string # Redial the peer of a call log row, or a shared contact card.
    --check # Only report whether the peer can be called. Nothing rings.
    --wait # Block until the call is answered or discarded.
    --wait-timeout: int # Cap on --wait.
    --auto-discard: int # Hang up automatically after this long; 0 leaves the call ringing.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Stream call signalling: incoming rings, state changes, conference invitations
export extern "tlgr call watch" [
    --auto-ack # Send receivedCall for each incoming call (busy-lock).
    --conference # Also emit conference invitations.
    --no-conference # Also emit conference invitations.
    --idle-timeout: int # Give up after silence.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Read or dismiss the action bar of a chat (the anti-spam info box)
export extern "tlgr chat action-bar get" [
    chat: tlgr-peer # Chat.
    --hide # Dismiss the bar.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Recent actions (the admin log)
export extern "tlgr chat admin-log list" [
    chat: tlgr-peer # Group or channel.
    --filter: string # Comma-separated event classes; default all.
    --admin*: tlgr-peer # Only these admins.
    --search(-s): string # Free-text query.
    --min-id: int # Stop at this event id.
    ...tlgr-page-flags
]

# Report an anti-spam deletion as a false positive
export extern "tlgr chat admin-log report" [
    chat: tlgr-peer # Supergroup.
    msg_id: string # The wrongly deleted message.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Dismiss an administrator
export extern "tlgr chat admin demote" [
    chat: tlgr-peer # Group or channel.
    user: tlgr-peer # Who to dismiss.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# List administrators with their rights and ranks
export extern "tlgr chat admin list" [
    chat: tlgr-peer # Group or channel.
    --rights # Expand each admin's mask into right names.
    --no-rights # Expand each admin's mask into right names.
    ...tlgr-page-flags
]

# Promote a member to admin, or change an existing admin's rights and rank
export extern "tlgr chat admin promote" [
    chat: tlgr-peer # Group or channel.
    user: tlgr-peer # Who to promote.
    --rights: string # The whole mask, comma-separated.
    --grant: string # Add these to the current mask.
    --revoke: string # Remove these from the current mask.
    --all # Grant every right you hold yourself.
    --none # Empty mask (the same as `chat admin demote`).
    --except: string # With --all: withhold these.
    --rank: string # Custom title, max 16 chars.
    --anonymous # Shorthand for the `anonymous` right.
    --no-anonymous # Shorthand for the `anonymous` right.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Affiliate (Star referral) bots connected to a channel, plus suggestions
export extern "tlgr chat affiliate list" [
    chat: tlgr-peer # The channel.
    --suggested # Suggested affiliate bots instead of the connected ones.
    ...tlgr-page-flags
]

# Connect or disconnect an affiliate bot for a channel
export extern "tlgr chat affiliate set" [
    chat: tlgr-peer # The channel.
    bot: tlgr-peer # The affiliate bot.
    --off # Revoke the affiliate link instead.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Move chats to the archive, or back out of it
export extern "tlgr chat archive" [
    ...chat: tlgr-peer # Chats to archive.
    --undo # Unarchive (folder 0) instead.
    --dismiss-bar # Also hide the 'auto-archived' action bar.
    --from-file: path # Peers from a file, '-' for stdin.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Chat-list archive rules for new and archived chats
export extern "tlgr chat autoarchive set" [
    --auto: string@[on off] # Auto-archive and mute new non-contacts.
    --keep-unmuted: string@[on off] # Keep unmuted chats in the archive.
    --keep-folders: string@[on off] # Keep archived chats that belong to a folder.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Aggregate unread badge and the chat-list limits behind it
export extern "tlgr chat badge get" [
    --folder: string # Scope the badge to a folder.
    --include-muted # Count muted chats toward the badge.
    --count: string@[chats messages] # Count chats or messages.
    --limits # Also report the chat-list limits.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# What did I miss: every unread chat with its recent messages
export extern "tlgr chat catchup" [
    --type: string@[user bot group channel] # Filter by peer kind.
    --folder: string # Restrict to a folder / archive / main.
    --limit-chats: int # Max unread chats to include.
    --per-chat: int # Max messages per chat.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# What did I miss: every unread chat with its recent messages
export extern "tlgr catchup" [
    --type: string@[user bot group channel] # Filter by peer kind.
    --folder: string # Restrict to a folder / archive / main.
    --limit-chats: int # Max unread chats to include.
    --per-chat: int # Max messages per chat.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Clear a chat's history — for me, for both sides, or a date range
export extern "tlgr chat clear" [
    chat: tlgr-peer # Chat to clear.
    --for-both # Also delete for the other side (revoke).
    --max-id: string # Only up to this id.
    --since: string # Range start (private chats only).
    --until: string # Range end (private chats only).
    --saved-peer: tlgr-peer # Clear a Saved-Messages sublist.
    --topic: string # Clear one forum topic.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Ban a member from a whole community
export extern "tlgr chat community ban" [
    community: tlgr-peer # The community.
    user: tlgr-peer # Who to ban.
    --off # Unban instead.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Create a Community (a hub grouping several chats)
export extern "tlgr chat community create" [
    title: string # The community's title.
    --about: string # Description.
    --hidden # Do not show the community publicly.
    --peer*: tlgr-peer # Seed it with this chat.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# List my communities, a community's chats, or its pending link requests
export extern "tlgr chat community list" [
    community?: tlgr-peer # One community.
    --requests # Pending link requests instead of chats.
    --user: tlgr-peer # Which of its chats this member joined.
    --collapse: string # Collapse it in the chat list.
    --mute: string # Community-wide notify settings.
    ...tlgr-page-flags
]

# Add, hide, remove a chat in a community, or answer a link request
export extern "tlgr chat community set" [
    community: tlgr-peer # The community.
    chat: tlgr-peer # The chat to link.
    state?: string # visible | hidden | removed.
    --approve # Approve this chat's link request.
    --deny # Reject this chat's link request.
    --all # Answer every pending request.
    --collapsed: string # Collapse it in my dialog list.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Convert a basic group to a supergroup, or a supergroup to a gigagroup
export extern "tlgr chat convert" [
    chat: tlgr-peer # The chat to convert.
    target: string # supergroup (from a basic group) or gigagroup.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Create a basic group, supergroup, broadcast channel or forum
export extern "tlgr chat create" [
    title: string # The chat's title.
    --type: string@[group supergroup channel forum] # Peer shape. `group` is the legacy basic group.
    --about: string # Description.
    --members*: tlgr-peer # Seed members.
    --photo: path # Set the photo afterwards.
    --username: string # Claim a public username afterwards.
    --ttl: string # Auto-delete timer at creation.
    --geo: string # Create a location-based group.
    --address: string # Street address that goes with --geo.
    --tabs # With --type forum: the tabbed topic UI.
    --for-import # Destination for a history import (see `chat import`).
    --forward-history: int # Basic groups: history new members see.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Delete a chat: for me, for both sides, or for everyone
export extern "tlgr chat delete" [
    chat: tlgr-peer # Chat to delete.
    --for-both # Private chat / basic group: delete for the other side too.
    --for-everyone # Owner only: destroy the group or channel itself.
    --for-me # Leave it and wipe only my copy of the history.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Ban a user from a channel's direct messages
export extern "tlgr chat direct ban" [
    channel: tlgr-peer # The channel.
    user: tlgr-peer # Who to ban from the DMs.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Browse a channel's direct-message conversations
export extern "tlgr chat direct list" [
    channel: tlgr-peer # The channel.
    ...tlgr-page-flags
]

# Unban a user from a channel's direct messages
export extern "tlgr chat direct unban" [
    channel: tlgr-peer # The channel.
    user: tlgr-peer # Who to ban from the DMs.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Groups eligible to become a channel's discussion group
export extern "tlgr chat discussion list" [
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Link a discussion group to a channel
export extern "tlgr chat discussion set" [
    channel: tlgr-peer # The broadcast.
    group: tlgr-peer # The discussion group.
    --unhide-prehistory # Make the group's prehistory visible first.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Unlink a channel's discussion group
export extern "tlgr chat discussion unset" [
    channel: tlgr-peer # The broadcast.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Edit a group/channel profile: title, about, location, colors, emoji status, tab
export extern "tlgr chat edit" [
    chat: tlgr-peer # Group or channel.
    --title: string # New title.
    --about: string # New description, max 255 chars.
    --geo: string # Geogroup location; `off` clears it.
    --address: string # Street address.
    --color: string # Message accent palette id, or `off`.
    --color-emoji: string # Background emoji for --color.
    --profile-color: string # Profile palette id, or `off`.
    --profile-color-emoji: string # Background emoji for --profile-color.
    --emoji-status: string # Emoji status, or `off`.
    --emoji-status-until: string # Expiry for --emoji-status.
    --main-tab: string@[posts gifts media files music voice links gifs] # Default profile tab (channels.setMainProfileTab).
    --palettes # Do not edit: print the palettes and the level each needs.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Full info for one chat: dialog record, settings, notify, ttl, theme
export extern "tlgr chat get" [
    chat: tlgr-peer # Chat to describe.
    --full # Also fetch getFullUser / getFullChat / getFullChannel.
    --dialog # Include the dialog record.
    --no-dialog # Include the dialog record.
    --refresh # Bypass the 60 s server-side *Full cache.
    --field: string # Emit one field only (scripting).
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Import a chat history exported from another messenger
export extern "tlgr chat import" [
    chat: tlgr-peer # Where to import into.
    export_arg: path # Exported .txt from the other app.
    --media-dir: path # Attachments the export names.
    --check # Only report whether the import would be accepted.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Create an invite link (expiring, limited, approval-gated or paid)
export extern "tlgr chat invite create" [
    chat: tlgr-peer # Group or channel.
    --title: string # Label shown to admins.
    --expires: string # Expiry, as a duration or a timestamp.
    --limit: int # Maximum joins; excludes --request-approval.
    --request-approval # Joins land in the approval queue instead.
    --subscription-stars: int # Paid link: Stars per 30-day period.
    --replace-primary # Revoke and replace the permanent link.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Delete a revoked invite link, or every revoked link of an admin
export extern "tlgr chat invite delete" [
    chat: tlgr-peer # Group or channel.
    link?: string # The revoked link to delete.
    --revoked # Delete every revoked link instead.
    --admin: tlgr-peer # With --revoked: whose links to purge.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Edit an invite link
export extern "tlgr chat invite edit" [
    chat: tlgr-peer # Group or channel.
    link: string # The invite link to edit.
    --title: string # New label.
    --expires: string # New expiry; `off` clears it.
    --limit: int # New usage limit; 0 clears it.
    --request-approval # Turn the approval queue on or off.
    --no-request-approval # Turn the approval queue on or off.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Inspect one invite link, the primary link, or preview a link you were given
export extern "tlgr chat invite get" [
    target: tlgr-peer # A chat, or an invite link.
    link?: string # With a chat: which link.
    --qr # Also render the link as an ASCII QR code.
    --png: path # Write the QR code to a PNG.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# List a chat's invite links (active, revoked, or grouped by admin)
export extern "tlgr chat invite list" [
    chat: tlgr-peer # Group or channel.
    --admin: tlgr-peer # Whose links to list; defaults to me.
    --revoked # Revoked links instead of active ones.
    --by-admin # One row per admin with their link counts instead.
    ...tlgr-page-flags
]

# Read a private channel through an invite peek, without joining
export extern "tlgr chat invite open" [
    link: tlgr-peer # The invite link.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Revoke an invite link
export extern "tlgr chat invite revoke" [
    chat: tlgr-peer # Group or channel.
    link: string # The invite link to revoke.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Join a public group/channel, or a private one by invite link
export extern "tlgr chat join" [
    target: tlgr-peer # A public chat, or an invite link.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Leave groups and channels
export extern "tlgr chat leave" [
    ...chat: tlgr-peer # Chats to leave.
    --delete-history # Also delete my copy of the history.
    --remove-from-folders # Strip the peer from every chat folder.
    --common-with: tlgr-peer # Leave every group shared with.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# List dialogs with folder, type, unread, pinned and search filters
export extern "tlgr chat list" [
    --folder: string # main | archive | all | folder id | folder name.
    --type: string@[user bot group supergroup channel forum saved self] # Filter by peer kind.
    --unread # Only chats with unread messages or a mark.
    --unread-mark # Only chats carrying the manual unread mark.
    --with-mentions # Only chats with unread mentions.
    --with-reactions # Only chats with unread reactions.
    --with-join-requests # Only chats with pending join requests.
    --with-drafts # Only chats with a saved draft.
    --pinned # Only pinned dialogs, in pinned order.
    --muted # Only muted chats.
    --unmuted # Only unmuted chats.
    --search(-s): string # Match title or username.
    --inactive # The groups/channels you have not opened for longest.
    --scope: string@[dialogs admined-public inactive left] # What to list instead of the dialog list.
    --common-with: tlgr-peer # Chats shared with this user.
    --by-location # With --scope admined-public: geogroups.
    --check-limit # With --scope admined-public: report the limit instead.
    --for-personal # With --scope admined-public: personal-channel candidates.
    --sort: string@[default date unread name pinned] # Ordering.
    ...tlgr-page-flags
]

# List dialogs with folder, type, unread, pinned and search filters
export extern "tlgr chats" [
    --folder: string # main | archive | all | folder id | folder name.
    --type: string@[user bot group supergroup channel forum saved self] # Filter by peer kind.
    --unread # Only chats with unread messages or a mark.
    --unread-mark # Only chats carrying the manual unread mark.
    --with-mentions # Only chats with unread mentions.
    --with-reactions # Only chats with unread reactions.
    --with-join-requests # Only chats with pending join requests.
    --with-drafts # Only chats with a saved draft.
    --pinned # Only pinned dialogs, in pinned order.
    --muted # Only muted chats.
    --unmuted # Only unmuted chats.
    --search(-s): string # Match title or username.
    --inactive # The groups/channels you have not opened for longest.
    --scope: string@[dialogs admined-public inactive left] # What to list instead of the dialog list.
    --common-with: tlgr-peer # Chats shared with this user.
    --by-location # With --scope admined-public: geogroups.
    --check-limit # With --scope admined-public: report the limit instead.
    --for-personal # With --scope admined-public: personal-channel candidates.
    --sort: string@[default date unread name pinned] # Ordering.
    ...tlgr-page-flags
]

# List dialogs with folder, type, unread, pinned and search filters
export extern "tlgr inbox" [
    --folder: string # main | archive | all | folder id | folder name.
    --type: string@[user bot group supergroup channel forum saved self] # Filter by peer kind.
    --unread # Only chats with unread messages or a mark.
    --unread-mark # Only chats carrying the manual unread mark.
    --with-mentions # Only chats with unread mentions.
    --with-reactions # Only chats with unread reactions.
    --with-join-requests # Only chats with pending join requests.
    --with-drafts # Only chats with a saved draft.
    --pinned # Only pinned dialogs, in pinned order.
    --muted # Only muted chats.
    --unmuted # Only unmuted chats.
    --search(-s): string # Match title or username.
    --inactive # The groups/channels you have not opened for longest.
    --scope: string@[dialogs admined-public inactive left] # What to list instead of the dialog list.
    --common-with: tlgr-peer # Chats shared with this user.
    --by-location # With --scope admined-public: geogroups.
    --check-limit # With --scope admined-public: report the limit instead.
    --for-personal # With --scope admined-public: personal-channel candidates.
    --sort: string@[default date unread name pinned] # Ordering.
    ...tlgr-page-flags
]

# Add members to a group or channel
export extern "tlgr chat member add" [
    chat: tlgr-peer # Group or channel.
    ...user: tlgr-peer # Who to add.
    --forward-history: int # Basic groups: past messages the member sees.
    --invite-link-fallback # DM the invite link to anyone who could not be added.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Ban a member, optionally purging and reporting them in one step
export extern "tlgr chat member ban" [
    chat: tlgr-peer # Group or channel.
    ...user: tlgr-peer # Who to ban.
    --until: string # Ban expiry; 0, under 30s or over 366d = forever.
    --purge # Delete everything they ever sent here.
    --messages*: int # Also delete these message ids.
    --report # Report the messages as spam too.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Delete every message one member ever sent
export extern "tlgr chat member delete-history" [
    chat: tlgr-peer # Supergroup or channel.
    user: tlgr-peer # Whose messages to delete.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Edit a member's custom rank and paid-message exception
export extern "tlgr chat member edit" [
    chat: tlgr-peer # Group or channel.
    user: tlgr-peer # The member.
    --rank: string # Custom title, max 16 chars.
    --free-messages # Let this user message the channel without paying Stars.
    --no-free-messages # Let this user message the channel without paying Stars.
    --refund # With --free-messages: refund the Stars already paid.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# One member's status, rights, rank, join date and inviter
export extern "tlgr chat member get" [
    chat: tlgr-peer # Group or channel.
    user: tlgr-peer # The member.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# List members with the participant filters the API offers
export extern "tlgr chat member list" [
    chat: tlgr-peer # Group or channel.
    --filter: string@[recent admins bots contacts kicked banned restricted mentions] # Which participant list. kicked = removed, restricted = still in the chat.
    --search(-s): string # Server-side name query.
    --topic: string # With --filter mentions: one topic.
    --via-link: string # Only people who joined through this invite link.
    --subscription-expired # With --via-link: lapsed paid subscribers.
    --bots # Shorthand for --filter bots.
    --admins # Shorthand for --filter admins (v1).
    ...tlgr-page-flags
]

# List members with the participant filters the API offers
export extern "tlgr chat members" [
    chat: tlgr-peer # Group or channel.
    --filter: string@[recent admins bots contacts kicked banned restricted mentions] # Which participant list. kicked = removed, restricted = still in the chat.
    --search(-s): string # Server-side name query.
    --topic: string # With --filter mentions: one topic.
    --via-link: string # Only people who joined through this invite link.
    --subscription-expired # With --via-link: lapsed paid subscribers.
    --bots # Shorthand for --filter bots.
    --admins # Shorthand for --filter admins (v1).
    ...tlgr-page-flags
]

# Remove (kick) a member; they can rejoin
export extern "tlgr chat member remove" [
    chat: tlgr-peer # Group or channel.
    ...user: tlgr-peer # Who to remove.
    --purge # Delete everything they ever sent here.
    --messages*: int # Also delete these message ids.
    --report # Report the messages as spam too.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Report a member (and optionally their messages) as spam
export extern "tlgr chat member report" [
    chat: tlgr-peer # Supergroup or channel.
    user: tlgr-peer # Who to report.
    --messages*: int # Message ids to attach to the report.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Restrict what one member may do, with an expiry
export extern "tlgr chat member restrict" [
    chat: tlgr-peer # Supergroup.
    user: tlgr-peer # The member.
    --deny: string # Rights to take away, comma-separated.
    --allow: string # Rights to give back, comma-separated.
    --none # Read-only: deny everything but view-messages.
    --all # Allow everything.
    --clear # Drop the mask; fall back to the chat default.
    --replace # Treat --deny/--allow as the whole mask, not a patch.
    --until: string # When the restriction lapses.
    --purge # Also delete everything they sent.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Lift a ban or a restriction
export extern "tlgr chat member unban" [
    chat: tlgr-peer # Group or channel.
    ...user: tlgr-peer # Who to unban.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Unread mentions, reactions or poll votes of a chat
export extern "tlgr chat mention list" [
    chat: tlgr-peer # Chat to look in.
    --kind: string@[mention reaction poll-vote] # Which unread queue to list.
    --topic: string # Restrict to a topic.
    --saved-peer: tlgr-peer # Restrict to a saved sublist.
    --read # Mark the listed items read afterwards.
    ...tlgr-page-flags
]

# Mute or unmute chats, for a duration or forever
export extern "tlgr chat mute" [
    ...chat: tlgr-peer # Chats to mute.
    --for: int # Mute for 1h | 8h | 2d.
    --until: string # Mute until an absolute time.
    --off # Unmute, keeping the other notify fields.
    --stories # Mute the peer's stories instead.
    --folder: string # Apply to every chat of a folder.
    --topic: string # A forum topic.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Show a chat's notification settings, exception and effective value
export extern "tlgr chat notify get" [
    chat: tlgr-peer # Chat to describe.
    --topic: string # A forum topic.
    --effective # Merge the scope default under the exception.
    --no-effective # Merge the scope default under the exception.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Set one chat's notification exception
export extern "tlgr chat notify set" [
    chat: tlgr-peer # Chat to change.
    --preview: string@[on off default] # Message preview in notifications.
    --silent: string@[on off default] # Deliver without a sound.
    --sound: string # none | default | <ringtone id> | local:<name>.
    --stories-mute: string@[on off default] # Mute this peer's stories.
    --stories-hide-sender: string@[on off default] # Hide the sender on story alerts.
    --gifts: string@[on off] # Star-gift notifications for a channel you admin.
    --topic: string # A forum topic.
    --reset # Drop the exception and inherit the scope default.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Open a chat like a human: recent history AND a read receipt
export extern "tlgr chat open" [
    chat: tlgr-peer # Chat to open.
    --no-read # Peek: fetch the history and emit no read receipt.
    --topic: string # Only this forum topic.
    --increment-views # Also count a view on channel posts.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Show the chat-wide default permissions (what every member may do)
export extern "tlgr chat permission get" [
    chat: tlgr-peer # Group or channel.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Print the canonical right vocabulary (admin mask, member mask, layer support)
export extern "tlgr chat permission list" [
    --mask: string@[admin member all] # Which vocabulary to print.
    --chat: tlgr-peer # Also mark what you may grant here.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Set the chat-wide default permissions
export extern "tlgr chat permission set" [
    chat: tlgr-peer # Group or channel.
    --allow: string # Rights every member may use.
    --deny: string # Rights no member may use.
    --all # Allow everything (empty banned mask).
    --none # Deny everything except view-messages.
    --replace # Treat --allow/--deny as the whole mask, not a patch.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Remove the group/channel photo
export extern "tlgr chat photo delete" [
    chat: tlgr-peer # Group or channel.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Set the group/channel photo (still, video or emoji avatar)
export extern "tlgr chat photo set" [
    chat: tlgr-peer # Group or channel.
    file?: path # The still image.
    --video: path # Animated avatar.
    --video-start: float # Still frame from --video.
    --emoji-markup: int # Build the avatar from an emoji.
    --emoji-bg: string # Background palette for --emoji-markup.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Pin or unpin dialogs, or rewrite the whole pinned order
export extern "tlgr chat pin" [
    ...chat: tlgr-peer # Chats to pin.
    --unpin # Remove the pin instead.
    --folder: string # Pin inside a chat folder, or main|archive.
    --order # Treat the arguments as the complete pinned order.
    --saved-peer: tlgr-peer # Pin a Saved-Messages sublist.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Harvest the senders that posted in a chat over a message window
export extern "tlgr chat poster list" [
    chat: tlgr-peer # Chat to harvest.
    --since: string # Scan window start.
    --until: string # Scan window end.
    --min-messages: int # Drop senders below this count.
    --max-messages: int # How much history to walk.
    --before-id: string # Start the walk below this message id (resume from next_before_id).
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Harvest the senders that posted in a chat over a message window
export extern "tlgr chat posters" [
    chat: tlgr-peer # Chat to harvest.
    --since: string # Scan window start.
    --until: string # Scan window end.
    --min-messages: int # Drop senders below this count.
    --max-messages: int # How much history to walk.
    --before-id: string # Start the walk below this message id (resume from next_before_id).
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Chat-list top rows: pending suggestions, birthday bar, PSA promo
export extern "tlgr chat promo list" [
    --dismiss: string # Dismiss one suggestion key.
    --hide-promo # Hide the promoted / PSA dialog.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Send a read receipt for chats, a thread, or a whole folder
export extern "tlgr chat read" [
    ...chat: tlgr-peer # Chats to read.
    --up-to: string # Read up to this message id.
    --mentions # Also clear unread mentions.
    --reactions # Also clear unread reactions.
    --polls # Also clear unread poll votes.
    --topic: string # Advance a comment thread instead.
    --saved-peer: tlgr-peer # A Saved-Messages sublist.
    --folder: string # Read every chat of a folder instead.
    --type: string@[user bot group channel] # With --folder: peer kind.
    --from-file: path # Peers from a file, '-' for stdin.
    --continue-on-error # Keep going and report per-peer results.
    --no-continue-on-error # Keep going and report per-peer results.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Report a chat, a user or specific messages
export extern "tlgr chat report" [
    chat: tlgr-peer # Chat to report.
    --messages*: string # Message ids to report.
    --option: string # Option bytes from the previous step.
    --comment: string # Free text when the tree asks.
    --spam # One-shot action-bar report instead of the tree.
    --reason: string@[spam violence porn child-abuse geo-irrelevant fake copyright drugs personal-details other] # Legacy account.reportPeer reason.
    --block # Block the peer afterwards.
    --delete # Delete the chat afterwards.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Approve join requests
export extern "tlgr chat request approve" [
    chat: tlgr-peer # Group or channel.
    ...user: tlgr-peer # Which requesters.
    --all # Answer every pending request.
    --link: string # With --all: only this invite link.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Decline join requests
export extern "tlgr chat request deny" [
    chat: tlgr-peer # Group or channel.
    ...user: tlgr-peer # Which requesters.
    --all # Answer every pending request.
    --link: string # With --all: only this invite link.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# List pending join requests
export extern "tlgr chat request list" [
    chat: tlgr-peer # Group or channel.
    --link: string # Only requests from this invite link.
    --search(-s): string # Filter by name.
    --approve*: tlgr-peer # Approve one requester.
    --decline*: tlgr-peer # Decline one requester.
    --approve-all # Approve every pending request.
    --decline-all # Decline every pending request.
    --community # Target a layer-229 community's peer-link requests.
    ...tlgr-page-flags
]

# Stars / TON revenue of a channel (and per-user paid-message revenue)
export extern "tlgr chat revenue get" [
    chat: tlgr-peer # Channel.
    --ton # TON (ad) revenue instead of Stars.
    --since: tlgr-peer # Stars earned from this user's messages.
    --dark # Dark colour set in the graph specs.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Stars / TON transaction history of a channel
export extern "tlgr chat revenue list" [
    chat: tlgr-peer # Channel.
    --ton # TON transactions instead of Stars.
    --in # Incoming only.
    --out # Outgoing only.
    --ascending # Oldest first.
    --subscription: string # Only this subscription's rows.
    ...tlgr-page-flags
]

# Saved-Messages sublists and channel direct-message topics
export extern "tlgr chat saved list" [
    --in: tlgr-peer # me/saved, or a monoforum channel.
    --pinned # Only pinned sublists, in order.
    --unread # Only sublists with unread messages.
    ...tlgr-page-flags
]

# Discard a secret chat, optionally deleting it or reporting spam
export extern "tlgr chat secret discard" [
    id: int # Secret chat id.
    --delete-history # Also delete the history.
    --report-spam # Report it as spam.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Secret chats this session holds, with state and key fingerprint
export extern "tlgr chat secret list" [
    --requests # Only incoming, not-yet-accepted requests.
    --fingerprint # Include the key fingerprint.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Send into a secret chat, set its timer, ack or show typing
export extern "tlgr chat secret send" [
    id: int # Secret chat id.
    text?: string # What to send.
    --ttl: int # Self-destruct timer.
    --read # Acknowledge up to now.
    --typing # Show the typing indicator.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Start a secret chat with a user, or accept an incoming request
export extern "tlgr chat secret start" [
    user?: tlgr-peer # Who to start it with.
    --accept: int # Accept this incoming secret chat.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Peers I may post as in this chat
export extern "tlgr chat send-as list" [
    chat: tlgr-peer # Group or channel.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Set the default peer I post as in this chat
export extern "tlgr chat send-as set" [
    chat: tlgr-peer # Group or channel.
    peer: tlgr-peer # Who to post as.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Per-dialog switches: content sharing, forum view mode, send-as
export extern "tlgr chat set" [
    chat: tlgr-peer # Chat.
    --sharing: string@[on off] # Allow forwarding and saving from this chat.
    --request-msg: string # The message that asked.
    --view-as: string@[topics messages] # Show a forum as topics or one list.
    --send-as: tlgr-peer # Default identity to post as.
    --send-as-list # List the identities you may post as and stop.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Print every administrable policy toggle with its current value
export extern "tlgr chat setting get" [
    chat: tlgr-peer # Group or channel.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Change group/channel policy toggles (the Manage screen)
export extern "tlgr chat setting set" [
    chat: tlgr-peer # Group or channel.
    --slow-mode: string # Seconds between messages, or off.
    --prehistory: string@[visible hidden] # History visibility for new members.
    --join-to-send: string # Require joining before sending.
    --join-request: string # Require approval to join.
    --guard-bot: tlgr-peer # Bot that handles the queue.
    --apply-to-links # Apply --join-request to existing invite links too.
    --protect: string # Restrict saving and forwarding.
    --noforwards: string # Restrict saving and forwarding.
    --antispam: string # Aggressive anti-spam.
    --hidden-members: string # Hide the member list from non-admins.
    --signatures: string # Sign channel posts.
    --signature-profiles: string # Link signatures to profiles.
    --forum: string # Enable or disable Topics.
    --forum-tabs: string@[tabs list] # Tabbed vs list topic UI.
    --view-as: string@[messages topics] # My own view preference for this forum.
    --autotranslate: string # Channel auto-translation.
    --ads: string # `off` disables sponsored messages.
    --reactions: string # Allowed reactions.
    --allow-custom-reactions: string # With --reactions all.
    --reactions-limit: int # Max distinct reactions per message.
    --paid-reactions: string # Enable Stars reactions.
    --sticker-set: string # Group sticker set short name.
    --emoji-set: string # Group custom-emoji pack short name.
    --paid-messages: string # Stars per incoming message.
    --direct-messages: string # Enable the channel's direct messages.
    --gift-notifications: string # Star-gift notices in the channel.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Channels similar to this one (or global recommendations)
export extern "tlgr chat similar list" [
    chat?: tlgr-peer # Channel, or omit for mine.
    --bots # Bots similar to this bot instead.
    ...tlgr-page-flags
]

# Sponsored messages the server wants shown in this channel
export extern "tlgr chat sponsored list" [
    chat: tlgr-peer # Channel.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Report a sponsored message
export extern "tlgr chat sponsored report" [
    chat: tlgr-peer # Channel.
    random_id: string # The opaque id from `chat sponsored list`.
    --option: string # Server-provided option for the next step.
    --comment: string # Free-text comment.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Channel, supergroup, post, story or poll statistics
export extern "tlgr chat stats get" [
    chat: tlgr-peer # Channel or supergroup.
    --message: string # Per-post statistics.
    --story: int # Story statistics.
    --poll: string # Poll vote statistics.
    --dark # Ask for the dark colour set in the specs.
    --graph: string # Resolve one async graph token.
    --zoom: int # With --graph: zoom into x.
    --load-graphs # Resolve every async graph before printing.
    --out: path # Write graph specs to files.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Public forwards (reposts) of a post or a story
export extern "tlgr chat stats list" [
    chat: tlgr-peer # Channel.
    --message: string # Public forwards of a post.
    --story: int # Public forwards of a story.
    ...tlgr-page-flags
]

# Approve a post suggested to a channel
export extern "tlgr chat suggested-post approve" [
    channel: tlgr-peer # The channel.
    msg_id: string # The suggested post.
    --at: string # Publish then instead of when proposed.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Reject a post suggested to a channel
export extern "tlgr chat suggested-post deny" [
    channel: tlgr-peer # The channel.
    msg_id: string # The suggested post.
    --comment: string # Reason sent back to the author.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Dismiss a server-suggested admin action
export extern "tlgr chat suggestion delete" [
    chat: tlgr-peer # Group or channel.
    key: string # The suggestion key to dismiss.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# List the chat themes available
export extern "tlgr chat theme list" [
    --gifts # Collectible gift themes instead of emoji ones.
    ...tlgr-page-flags
]

# Set or remove the theme of one chat
export extern "tlgr chat theme set" [
    chat: tlgr-peer # Chat.
    --emoji: string # Emoji theme from `chat theme list`.
    --gift: string # Collectible gift theme slug.
    --unset # Remove the per-chat theme.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Close a topic
export extern "tlgr chat topic close" [
    chat: tlgr-peer # Forum supergroup.
    topic: string # Topic id.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Create a topic
export extern "tlgr chat topic create" [
    chat: tlgr-peer # Forum supergroup.
    title: string # Topic title.
    --icon-emoji: string # Custom-emoji icon (document id).
    --icon-color: int # Icon colour; immutable afterwards.
    --send-as: tlgr-peer # Post the creation notice as this peer.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Delete a topic and all its messages
export extern "tlgr chat topic delete" [
    chat: tlgr-peer # Forum supergroup.
    topic: string # Topic id.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Rename a topic or change its icon
export extern "tlgr chat topic edit" [
    chat: tlgr-peer # Forum supergroup.
    topic: string # Topic id.
    --title: string # New title.
    --icon-emoji: string # New custom-emoji icon.
    --no-icon # Drop the custom emoji icon.
    --closed # Close or reopen in the same call.
    --no-closed # Close or reopen in the same call.
    --hidden # Hide or show (General only).
    --no-hidden # Hide or show (General only).
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Get one or more topics by id
export extern "tlgr chat topic get" [
    chat: tlgr-peer # Forum supergroup.
    ...topic: string # Topic ids.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Hide the General topic
export extern "tlgr chat topic hide" [
    chat: tlgr-peer # Forum supergroup.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# List or search a forum's topics
export extern "tlgr chat topic list" [
    chat: tlgr-peer # Forum supergroup.
    --search(-s): string # Title query.
    --closed # Only closed topics.
    --hidden # Only hidden topics.
    --pinned # Only pinned topics.
    ...tlgr-page-flags
]

# Mute a topic
export extern "tlgr chat topic mute" [
    chat: tlgr-peer # Forum supergroup.
    topic: string # Topic id.
    duration?: string # How long; omit to mute forever.
    --silent # Deliver without a sound instead of muting.
    --no-silent # Deliver without a sound instead of muting.
    --previews # Show message text in notifications.
    --no-previews # Show message text in notifications.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Pin topics (pass several ids to set the pinned order)
export extern "tlgr chat topic pin" [
    chat: tlgr-peer # Forum supergroup.
    ...topic: string # Topic ids.
    --reorder # Treat the ids as the complete pinned order.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Mark a topic read, including its mentions and reactions
export extern "tlgr chat topic read" [
    chat: tlgr-peer # Forum supergroup.
    topic: string # Topic id.
    --max-id: int # Read up to this message id; 0 means everything.
    --mentions # Also clear the unread-mentions badge.
    --reactions # Also clear the unread-reactions badge.
    --list # Do not read: list the unread mentions/reactions instead.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Reopen a closed topic
export extern "tlgr chat topic reopen" [
    chat: tlgr-peer # Forum supergroup.
    topic: string # Topic id.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Show the General topic again
export extern "tlgr chat topic unhide" [
    chat: tlgr-peer # Forum supergroup.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Unmute a topic
export extern "tlgr chat topic unmute" [
    chat: tlgr-peer # Forum supergroup.
    topic: string # Topic id.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Unpin a topic
export extern "tlgr chat topic unpin" [
    chat: tlgr-peer # Forum supergroup.
    ...topic: string # Topic ids.
    --all # Unpin every pinned topic.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Transfer ownership of a group or channel (2FA)
export extern "tlgr chat transfer" [
    chat: tlgr-peer # Group or channel.
    user: tlgr-peer # The new owner.
    --password-env: string@env # Read password from this environment variable
    --password-stdin # Read password from standard input
    --password-file: path # Read password from this file
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Turn Telegram's translation bar on or off for a chat
export extern "tlgr chat translate" [
    chat: tlgr-peer # Chat.
    state: string # on | off.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Set or show a chat's auto-delete timer
export extern "tlgr chat ttl set" [
    chat: tlgr-peer # Chat.
    period?: string # 1d | 1w | 1m | seconds | off; omit to show.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Send or cancel a chat action (typing, recording, uploading)
export extern "tlgr chat typing" [
    chat: tlgr-peer # Chat to type in.
    --action: string@[typing cancel record-audio record-video record-round upload-photo upload-video upload-document upload-audio location contact sticker game history-import speaking] # Which action to broadcast.
    --cancel # Alias for --action cancel.
    --duration: float # Keep it alive this long.
    --progress: int # Percent, for the upload actions.
    --topic: string # A forum topic.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Mark a chat unread again — the undo for an accidental read receipt
export extern "tlgr chat unread" [
    chat: tlgr-peer # Chat to mark unread.
    --clear # Clear the mark instead of setting it.
    --saved-peer: tlgr-peer # A monoforum topic instead.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Check a username: availability, owner, and Fragment collectible info
export extern "tlgr chat username get" [
    username: string # The name to check.
    --chat: tlgr-peer # Check it for this existing peer.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Set the public link, or the display order of the additional usernames
export extern "tlgr chat username set" [
    chat: tlgr-peer # Group or channel.
    username?: string # The public link to claim.
    --order: string # Set the display order of the usernames.
    --upgrade # Migrate a basic group to a supergroup first, if needed.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Activate or deactivate one additional username
export extern "tlgr chat username toggle" [
    chat: tlgr-peer # Group or channel.
    username: string # The additional username.
    state: string # Activate or deactivate it.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Make a group/channel private by clearing its username(s)
export extern "tlgr chat username unset" [
    chat: tlgr-peer # Group or channel.
    --all # Deactivate every username; collectibles stay reserved.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Attach or remove a third-party (bot) verification badge
export extern "tlgr chat verification set" [
    chat: tlgr-peer # The peer to badge.
    --bot: tlgr-peer # Your bot with verifier_settings.
    --description: string # Custom description for the badge.
    --off # Remove the badge instead.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Set, apply, revert or remove the wallpaper of one chat
export extern "tlgr chat wallpaper set" [
    chat: tlgr-peer # Chat.
    --slug: string # Wallpaper slug from the gallery.
    --file: path # Upload a local image.
    --color: string # Solid or gradient fill, '#rrggbb'.
    --blur # Blur the background.
    --intensity: int # Pattern intensity, -100..100.
    --for-both # Apply on the other side too (Premium).
    --from-message: string # Accept a suggested wallpaper.
    --revert # Restore my previous wallpaper.
    --unset # Remove the chat wallpaper.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Delete one or all welcome messages
export extern "tlgr chat welcome delete" [
    chat: tlgr-peer # Group or channel.
    id?: int # Which welcome message.
    --all # Delete every welcome message.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# List a group/channel's welcome messages
export extern "tlgr chat welcome list" [
    chat: tlgr-peer # Group or channel.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Add or edit a welcome message
export extern "tlgr chat welcome set" [
    chat: tlgr-peer # Group or channel.
    text?: string # The message.
    --id: int # Edit this welcome message instead of adding.
    --file*: path # Attach media.
    --parse: string@[none markdown md html] # Markup of the text: md, html or none.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Read the conference's E2E blockchain
export extern "tlgr conference chain list" [
    call: string # A call link, slug or id:access_hash.
    --subchain: int # 0 = group state, 1 = broadcasts.
    --tip # Only the latest block.
    --offset: int # Start at this height; -1 is the tip.
    ...tlgr-page-flags
]

# Create a call link (a conference call not tied to any chat)
export extern "tlgr conference create" [
    --join # Also join it — needs the E2E material.
    --public-key: string # Your int256 E2E public key.
    --block: path # Initial e2e.chain block for subchain 0.
    --params-json: path # tgcalls join payload.
    --muted # Join muted.
    --unmuted # Join muted.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Decline a conference invitation, or stop ringing somebody you invited
export extern "tlgr conference decline" [
    msg_id: int # The invitation service message id.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Inspect a conference by link, slug, id or invitation message
export extern "tlgr conference get" [
    call: string # A call link, a slug, id:access_hash, or msg:<id>.
    --qr # Also return the link as QR payload text.
    --limits # Include the conference size and message caps.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Ring somebody into a conference, falling back to sending them the link
export extern "tlgr conference invite" [
    call: string # A call link, slug or id:access_hash.
    ...user: tlgr-peer # Who to ring.
    --video # Ring them as a video call.
    --fallback-link # Report the link for users who cannot be invited.
    --no-fallback-link # Report the link for users who cannot be invited.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Join a conference call (requires E2E material tlgr cannot generate)
export extern "tlgr conference join" [
    call: string # A call link, slug, id or msg:<id>.
    --public-key: string # Your int256 E2E public key.
    --block: path # Join block built on the current tip.
    --params-json: path # tgcalls join payload.
    --muted # Join muted.
    --unmuted # Join muted.
    --video-stopped # Join with video off.
    --no-video-stopped # Join with video off.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Remove conference participants, or prune the ones that already left
export extern "tlgr conference remove" [
    call: string # A call link, slug or id:access_hash.
    ...user: tlgr-peer # Who to remove.
    --left-only # Prune participants that already dropped off.
    --block: path # Removal block that rotates the key.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Revoke a conference's call link
export extern "tlgr conference revoke" [
    call: string # A call link, slug or id:access_hash.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Send an E2E-encrypted in-call message, or a key-verification broadcast
export extern "tlgr conference send" [
    call: string # A call link, slug or id:access_hash.
    --encrypted-blob: path # Pre-encrypted payload.
    --broadcast-block: path # Serialized e2e.chain broadcast block for subchain 1.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Read the client (app) configuration (help.getAppConfig)
export extern "tlgr config app get" [
    prefix?: string # Dotted key or prefix to filter.
    --frozen # Print only the account-freeze fields.
    --config # Also include help.getConfig.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# List or look up countries, phone prefixes and number patterns
export extern "tlgr config country list" [
    --code: string # One country by ISO code.
    --search: string # Match on country name.
    --phone: string # Classify a number: country, prefix, validity.
    --lang: string # Language for the localised names.
    ...tlgr-page-flags
]

# Read one local configuration key
export extern "tlgr config get" [
    key: string
    --source # Also report which file and section the value came from.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Read one of the server's flat informational endpoints
export extern "tlgr config info get" [
    value?: string # The tg:// link for deep-link, the query for emoji-keywords.
    --topic: string@[support invite-text premium-promo peer-colors timezones languages cdn recent-links emoji-keywords deep-link] # Which endpoint to read.
    --lang: string # Language where the endpoint takes one.
    --search: string # Filter the returned list.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Create the default configuration files
export extern "tlgr config init" [
    --overwrite # Replace files that already exist.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# List every documented configuration key with its type and default
export extern "tlgr config keys" [
    --section: string # Only this section.
    --search: string # Substring match on key or help.
    ...tlgr-page-flags
]

# Show the effective local configuration
export extern "tlgr config list" [
    --section: string # Only this section.
    --defaults # Include keys still at their default value.
    ...tlgr-page-flags
]

# Print the paths of the configuration, jobs, webhook, session and log files
export extern "tlgr config path" [
    --file: string@[config jobs webhook sessions logs dead-letter socket pid secrets] # Print just one path.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Show (or hide) the promoted / PSA chat the server pins to the dialog list
export extern "tlgr config promo get" [
    --hide # Hide the current promo dialog.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Read the MTProto server configuration (help.getConfig)
export extern "tlgr config server get" [
    --key*: string # Print one field (repeatable).
    --dc-options # Include the dc_options array.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Write one local configuration key
export extern "tlgr config set" [
    key: string
    value: string
    --apply # Ask a running daemon to adopt the change now.
    --no-apply # Ask a running daemon to adopt the change now.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Remove a local configuration key (revert to its default)
export extern "tlgr config unset" [
    key: string
    --apply # Ask a running daemon to adopt the change now.
    --no-apply # Ask a running daemon to adopt the change now.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Validate the configuration, jobs and webhook files
export extern "tlgr config validate" [
    --strict # Treat warnings (unknown keys) as errors.
    --file: string@[config jobs webhook] # Only validate one file.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Add a contact — by user, by phone, or from a contact card in a message
export extern "tlgr contact add" [
    user?: tlgr-peer # @username, id or +phone.
    name?: string # v1 spelling of --first-name [--last-name].
    --first-name: string # Mandatory for a new contact.
    --last-name: string
    --phone: string # Attach a phone number.
    --share-phone # Grant them a phone-number privacy exception.
    --note: string # Private annotation on the contact.
    --from-message: string # Take the contact card of that message.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Contacts whose birthday is today or within a day
export extern "tlgr contact birthday list" [
    --window: int # Days around today to include.
    ...tlgr-page-flags
]

# The blocklist, or the separate story blocklist
export extern "tlgr contact blocked list" [
    --stories # The story blocklist instead (my_stories_from).
    ...tlgr-page-flags
]

# Replace the whole blocklist atomically
export extern "tlgr contact blocked set" [
    ...user: tlgr-peer # The complete new list.
    --stories # Operate on the story blocklist.
    --from-file: path # Read the peer list from a file.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# List your close friends
export extern "tlgr contact close-friends list" [
    ...tlgr-page-flags
]

# Read or edit the close-friends list
export extern "tlgr contact close-friends set" [
    ...user: tlgr-peer # The complete new list.
    --add*: tlgr-peer # Read-modify-write add.
    --remove*: tlgr-peer # Read-modify-write remove.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Bulk-import a phonebook from vCard or CSV
export extern "tlgr contact import" [
    file: path # file.vcf | file.csv
    --batch-size: int # Contacts per call.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Contacts who joined Telegram, and the 'X joined' notification switch
export extern "tlgr contact joined list" [
    --since: string # Only sign-ups after this date.
    --notify: string@[on off] # Turn the 'contact joined' notification on or off.
    --max-chats: int # Cap the dialog scan.
    ...tlgr-page-flags
]

# The contact list, with sorting, status, story state and export formats
export extern "tlgr contact list" [
    --sort: string@[name first-name last-name last-seen added] # Ordering.
    --with-status # Merge contacts.getStatuses into every row.
    --with-stories # Add has_unseen_stories per contact.
    --mutual-only # Only mutual contacts.
    --close-friends-only # Only close friends.
    --unregistered # Saved numbers with no Telegram account (takeout).
    --ids-only # Cheap drift check: contacts.getContactIDs only.
    --export: string@[vcard csv json] # Write the list out instead.
    --out: path # Destination file for --export.
    ...tlgr-page-flags
]

# The contact list, with sorting, status, story state and export formats
export extern "tlgr contacts" [
    --sort: string@[name first-name last-name last-seen added] # Ordering.
    --with-status # Merge contacts.getStatuses into every row.
    --with-stories # Add has_unseen_stories per contact.
    --mutual-only # Only mutual contacts.
    --close-friends-only # Only close friends.
    --unregistered # Saved numbers with no Telegram account (takeout).
    --ids-only # Cheap drift check: contacts.getContactIDs only.
    --export: string@[vcard csv json] # Write the list out instead.
    --out: path # Destination file for --export.
    ...tlgr-page-flags
]

# Set or clear the private note attached to a contact
export extern "tlgr contact note set" [
    user: tlgr-peer # Which contact.
    text?: string # The note.
    --clear # Delete the note.
    --parse: string@[md html none] # Markup of the note.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Delete contacts, by user or by phone number
export extern "tlgr contact remove" [
    ...user: tlgr-peer # Contacts to delete.
    --phone*: string # Delete a phonebook entry by number.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Change the locally visible name of a contact
export extern "tlgr contact rename" [
    user: tlgr-peer # Who to rename.
    --first-name: string
    --last-name: string
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Every phone number this account ever uploaded, including non-Telegram ones
export extern "tlgr contact saved list" [
    --invite-text # Also print the localized invite copy.
    ...tlgr-page-flags
]

# Search contacts, known peers and global public usernames
export extern "tlgr contact search" [
    query: string # What to look for.
    --mine-only # Only contacts and known peers.
    --global-only # Only public username matches.
    --broadcasts # Restrict to channels.
    --bots # Restrict to bots.
    --type: string@[user bot group channel] # Kind filter.
    --with-sponsored # Also request sponsored peers (off by default).
    --recent # List the recently searched peers instead.
    --forget: tlgr-peer # Drop one entry and reset its rating.
    --clear-recent # Forget the whole history.
    --with-tme-urls # With --recent: include help.getRecentMeUrls.
    ...tlgr-page-flags
]

# Send someone's contact card into a chat
export extern "tlgr contact share" [
    user: tlgr-peer # Whose card to send.
    --to: tlgr-peer # Destination chat.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Share my phone number with someone who added me as a contact
export extern "tlgr contact share-phone" [
    user: tlgr-peer # Who to share it with.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Online / last-seen status of every contact in one call
export extern "tlgr contact status list" [
    --online-only # Only contacts online right now.
    --since: string # Only statuses newer than this.
    ...tlgr-page-flags
]

# Two-way sync of a local phonebook file with the server contact list
export extern "tlgr contact sync" [
    file: path # The phonebook to sync from.
    --delete-missing # Delete server contacts absent from the file.
    --apply # Actually apply the diff (the default is to print it).
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Frequent contacts / top peers by category
export extern "tlgr contact top list" [
    --category*: string
    ...tlgr-page-flags
]

# Enable/disable frequent-contact collection, or reset one peer's rating
export extern "tlgr contact top set" [
    state?: string # on | off
    --reset: tlgr-peer # Zero this peer's rating instead.
    --category: string # Category for --reset.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Permanently discard dead-lettered events
export extern "tlgr daemon dead-letter delete" [
    --source: string@[webhook job all] # Restrict by consumer.
    --id*: string # Only these entries (repeatable).
    --until: string # Only entries older than this.
    --every # Discard everything.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# List events that could not be delivered
export extern "tlgr daemon dead-letter list" [
    --source: string@[webhook job all] # Which consumer failed.
    --since: string # Only entries after this time.
    --events: string # Filter by event type.
    ...tlgr-page-flags
]

# Re-deliver dead-lettered events
export extern "tlgr daemon dead-letter send" [
    --source: string@[webhook job all] # Which consumer to re-drive.
    --id*: string # Only these entries (repeatable).
    --since: string # Only entries after this.
    --keep-on-success # Do not remove entries that deliver.
    --url: string # Deliver to this URL instead.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Clear remembered rate-limit deadlines and reset the circuit breaker
export extern "tlgr daemon flood clear" [
    --method: string # Only this request type.
    --chat: tlgr-peer # Only this peer.
    --every # Clear every remembered deadline for the account.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# List active rate-limit deadlines
export extern "tlgr daemon flood list" [
    --include-expired # Also show deadlines that have already passed.
    ...tlgr-page-flags
]

# Install the daemon as a user service (auto-start, restart on crash)
export extern "tlgr daemon install" [
    --supervisor: string@[auto launchd systemd] # Which service manager to install into.
    --keep-alive # Restart the daemon on crash.
    --no-keep-alive # Restart the daemon on crash.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# View or follow the daemon log
export extern "tlgr daemon logs" [
    --follow(-f) # Follow the log as it is written.
    --lines: int
    --level: string@[debug info warning error] # Minimum level to show.
    --for-account: tlgr-account # Only lines tagged with this account.
    --grep: string # Substring filter.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Force a reconnect (and catch-up) for one or every account
export extern "tlgr daemon reconnect" [
    --reset-proxy # Rebuild the client with the currently selected proxy.
    --catch-up # Fetch the difference after reconnecting.
    --no-catch-up # Fetch the difference after reconnecting.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Restart the daemon
export extern "tlgr daemon restart" [
    --grace: int # Drain period before SIGKILL.
    --wait: int # How long to wait for ready.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Flush update state and the entity cache to the session file now
export extern "tlgr daemon save-state" [
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Start the update-receiving daemon
export extern "tlgr daemon start" [
    --foreground # Run in the foreground instead of forking.
    --connect*: tlgr-account # Only connect these accounts (repeatable).
    --catch-up # Load the persisted pts/qts/seq and fetch the difference before dispatching.
    --no-catch-up # Load the persisted pts/qts/seq and fetch the difference before dispatching.
    --idle-timeout: int # 0 disables the idle stop.
    --wait: int # How long to wait for ready.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Show daemon and per-account connection health
export extern "tlgr daemon status" [
    --check # Exit 11 when the daemon or any account is unhealthy.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Stop the daemon
export extern "tlgr daemon stop" [
    --grace: int # Drain period before SIGKILL.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Remove the daemon service
export extern "tlgr daemon uninstall" [
    --stop # Also stop a running daemon.
    --no-stop # Also stop a running daemon.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Clear one draft or every draft
export extern "tlgr draft clear" [
    chat?: tlgr-peer # Chat.
    --all # Clear every draft.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# List drafts across chats
export extern "tlgr draft list" [
    --chat: tlgr-peer # Only this chat's draft.
    ...tlgr-page-flags
]

# Leave a draft in a chat without sending it
export extern "tlgr draft set" [
    chat: tlgr-peer # Chat to leave it in.
    text?: string # Draft body; '-' reads stdin.
    --parse: string@[md html none] # Formatting of TEXT.
    --entities: string # Explicit entities.
    --stdin # Read the draft from stdin.
    --reply-to: string # Draft reply target.
    --quote: string # Quoted fragment.
    --topic: string # Draft inside a topic.
    --saved-peer: tlgr-peer # Draft inside a saved dialog.
    --no-preview # Disable the link preview.
    --preview-url: string # Preview this URL.
    --preview-above # invert_media.
    --effect: string # Keep a message effect on the draft.
    --rich-markdown: path # Store a rich body (layer 229).
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Resolve custom emoji ids to their documents
export extern "tlgr emoji get" [
    ...emoji_id: int # Custom emoji document ids.
    --download: path # Download the documents into here.
    --convert: string@[png json none] # Post-process downloads: TGS to Lottie JSON.
    --from-message: string # Take every id used in this message.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Server-provided emoji groups and default lists used by the pickers
export extern "tlgr emoji list" [
    --kind: string@[groups sticker-groups status-groups profile-photo-groups default-profile-photo default-group-photo default-background] # Which server-provided list.
    --resolve # Also resolve the returned ids to documents.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Find emoji by keyword, or custom emoji matching an emoji
export extern "tlgr emoji search" [
    query: string # A keyword, or an emoji with --custom.
    --lang*: string # Keyword languages to search.
    --custom # Custom emoji suggestions for the query emoji.
    --sync # Refresh the cached keyword database before searching.
    --suggest-url # Print the login URL for suggesting new keywords.
    ...tlgr-page-flags
]

# Decode a raw TL update or an encrypted push payload into an event
export extern "tlgr events decode" [
    input?: string # A file, or '-' for stdin: a JSON TL object, or a base64 push payload.
    --push # The input is a Telegram push-notification payload.
    --key-env: string@env # Read key from this environment variable
    --key-stdin # Read key from standard input
    --key-file: path # Read key from this file
    --raw # Print the decoded TL object instead of the tlgr envelope.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Show one event type: payload, source constructors, sequence box, example
export extern "tlgr events get" [
    type_arg: string # An event type name, or a `raw:Constructor`.
    --example # Include a synthetic example envelope.
    --no-example # Include a synthetic example envelope.
    --json-schema # Emit the payload as a JSON Schema object.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# List the event types tlgr can emit, with their source constructors
export extern "tlgr events list" [
    --group: string # Only this family.
    --raw # One row per raw TL update constructor instead of per type.
    --available # Only types this build can actually receive (hides bot-only and layer-229).
    --search: string # Substring match on type, constructor or summary.
    ...tlgr-page-flags
]

# Replay buffered events from the daemon's ring buffer without following
export extern "tlgr events replay" [
    --since: int # First seq (exclusive). Default: the whole buffer.
    --until: int # Stop at this seq (inclusive).
    --events: string # Filter the replay.
    --exclude: string # Subtract these types.
    --chat*: tlgr-peer # Only this chat.
    --webhook # Re-deliver the range to the configured webhook, not to stdout.
    --difference # Rebuild a range older than the buffer with updates.getDifference.
    ...tlgr-page-flags
]

# Stream live events from the daemon as newline-delimited JSON
export extern "tlgr events watch" [
    --events: string # Types, groups, `raw:Constructor` names or `all`, comma-separated. See `tlgr events list`.
    --exclude: string # Subtract these after --events is applied.
    --chat*: tlgr-peer # Only events about this chat.
    --sender*: tlgr-peer # Only events from this user.
    --topic: int # Only events inside this forum topic.
    --since: int # Replay from this seq (exclusive) before following.
    --follow # Keep streaming after the replay is drained.
    --no-follow # Keep streaming after the replay is drained.
    --max-events: int # Stop after this many events.
    --raw # Emit only the raw TL update instead of the envelope.
    --with-raw # Include the raw TL update beside the payload.
    --heartbeat: int # Idle keepalive; 0 disables.
    --on-lag: string@[drop block fail] # Falling behind: drop the oldest and report it, take a much larger queue, or stop with exit 13.
    --follow-for: int # Close the stream after this.
    --print-cursor # Emit a final frame carrying the resume seq.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Stream live events from the daemon as newline-delimited JSON
export extern "tlgr watch" [
    --events: string # Types, groups, `raw:Constructor` names or `all`, comma-separated. See `tlgr events list`.
    --exclude: string # Subtract these after --events is applied.
    --chat*: tlgr-peer # Only events about this chat.
    --sender*: tlgr-peer # Only events from this user.
    --topic: int # Only events inside this forum topic.
    --since: int # Replay from this seq (exclusive) before following.
    --follow # Keep streaming after the replay is drained.
    --no-follow # Keep streaming after the replay is drained.
    --max-events: int # Stop after this many events.
    --raw # Emit only the raw TL update instead of the envelope.
    --with-raw # Include the raw TL update beside the payload.
    --heartbeat: int # Idle keepalive; 0 disables.
    --on-lag: string@[drop block fail] # Falling behind: drop the oldest and report it, take a much larger queue, or stop with exit 13.
    --follow-for: int # Close the stream after this.
    --print-cursor # Emit a final frame carrying the resume seq.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Export personal info: profile, photos, sessions, stories, contacts, left channels
export extern "tlgr export account download" [
    --out: path # Output directory.
    --photos # Profile photos.
    --sessions # Sessions and websites.
    --stories # Story archive.
    --contacts # Contacts and top peers.
    --left-channels # Channels I left.
    --everything # All of the above.
    --no-everything # All of the above.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Close the takeout session
export extern "tlgr export end" [
    --failed # Report the export as unsuccessful (success=false).
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Export chat history inside the takeout session
export extern "tlgr export message download" [
    --out: path # Output directory.
    --chat*: tlgr-peer # Only these chats (repeatable).
    --since: string # Only after this.
    --until: string # Only before this.
    --files # Also download media.
    --per-chat: int # Messages per chat.
    ...tlgr-page-flags
]

# Open a Telegram data-export (takeout) session
export extern "tlgr export start" [
    --contacts # Include contacts.
    --messages # Include private-chat history.
    --users # Include private chats.
    --chats # Include basic groups.
    --megagroups # Include supergroups.
    --channels # Include channels.
    --bots # Include bot chats.
    --files # Include media files.
    --max-file-size: int # file_max_size, declared up front and unchangeable afterwards.
    --wait # Report TAKEOUT_INIT_DELAY as a wait instead of failing.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Show the active takeout session and its message ranges
export extern "tlgr export status" [
    --ranges # Include messages.getSplitRanges output.
    --no-ranges # Include messages.getSplitRanges output.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Add chats to a folder
export extern "tlgr folder add" [
    folder: string # Folder id or name.
    ...chat: tlgr-peer # Chats to add.
    --pin # Add to the pinned list instead.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Create a chat folder
export extern "tlgr folder create" [
    title: string # Folder title.
    --emoji: string # Folder icon.
    --no-title-animation # Do not animate custom emoji in the title.
    --color: string # Tag colour 0-6, or 'none' (Premium).
    --contacts # Include every contact.
    --non-contacts # Include non-contacts.
    --groups # Include groups.
    --channels # Include channels.
    --bots # Include bots.
    --exclude-muted # Drop muted chats.
    --exclude-read # Drop fully read chats.
    --exclude-archived # Drop archived chats.
    --include*: tlgr-peer # Always include.
    --exclude*: tlgr-peer # Always exclude.
    --pin*: tlgr-peer # Pin inside the folder.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Delete a chat folder
export extern "tlgr folder delete" [
    folder: string # Folder id or name.
    --leave-chats: string # none (default) | suggested | all | a comma-separated chat list.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Edit a chat folder
export extern "tlgr folder edit" [
    folder: string # Folder id or name.
    --title: string # New title.
    --emoji: string # Folder icon.
    --no-title-animation # Animate custom emoji in the title.
    --no-no-title-animation # Animate custom emoji in the title.
    --color: string # Tag colour 0-6, or 'none' (Premium).
    --contacts # Include every contact.
    --no-contacts # Include every contact.
    --non-contacts # Include non-contacts.
    --no-non-contacts # Include non-contacts.
    --groups # Include groups.
    --no-groups # Include groups.
    --channels # Include channels.
    --no-channels # Include channels.
    --bots # Include bots.
    --no-bots # Include bots.
    --exclude-muted # Drop muted chats.
    --no-exclude-muted # Drop muted chats.
    --exclude-read # Drop read chats.
    --no-exclude-read # Drop read chats.
    --exclude-archived # Drop archived chats.
    --no-exclude-archived # Drop archived chats.
    --add*: tlgr-peer # Add a chat.
    --include*: tlgr-peer # Add a chat.
    --remove*: tlgr-peer # Remove a chat.
    --exclude*: tlgr-peer # Always exclude.
    --pin*: tlgr-peer # Pin inside the folder.
    --clear-include # Empty the include list.
    --clear-exclude # Empty the exclude list.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Preview and join a shared folder link
export extern "tlgr folder join" [
    link: string # t.me/addlist/<slug>, or a bare slug.
    --chats*: tlgr-peer # Which offered chats to join.
    --all-chats # Join every offered chat.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# List chat folders in display order
export extern "tlgr folder list" [
    --with-counts # Evaluate each folder over the dialog list.
    --tags: string@[on off] # Turn folder tags on or off account-wide.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Remove chats from a folder
export extern "tlgr folder remove" [
    folder: string # Folder id or name.
    ...chat: tlgr-peer # Chats to remove.
    --exclude # Also exclude, so a type flag cannot pull it back in.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Set the display order of chat folders
export extern "tlgr folder reorder" [
    ...folder: string # Folders in the order you want them.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Revoke a folder share link
export extern "tlgr folder share delete" [
    folder: string # Folder id or name.
    slug: string # The link to revoke.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# List a folder's shareable invite links
export extern "tlgr folder share list" [
    folder: string # Folder id or name.
    ...tlgr-page-flags
]

# Create or edit a folder's shareable invite link
export extern "tlgr folder share set" [
    folder: string # Folder id or name.
    --slug: string # Edit this link instead of creating one.
    --title: string # Link title.
    --chats*: tlgr-peer # Chats the link carries.
    --all-eligible # Every chat of the folder that may be shared.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# List the chat folders Telegram suggests, and add one
export extern "tlgr folder suggested list" [
    --add: string # Add the suggested folder with this title.
    ...tlgr-page-flags
]

# New chats the owner added to a shared folder
export extern "tlgr folder update list" [
    folder: string # Shared folder id or name.
    --join: string # all | a comma-separated chat list.
    --dismiss # Hide the update badge.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Save a GIF
export extern "tlgr gif add" [
    chat?: tlgr-peer # Chat holding the animation.
    ...msg_id: string # Message ids.
    --file-id: string # Save media already on Telegram.
    --file: path # Upload an animation and save it.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Your saved GIFs
export extern "tlgr gif list" [
    --download: path # Download every saved GIF into here.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Remove a GIF from the saved list
export extern "tlgr gif remove" [
    ...gif: string # Document id, or the index `gif list` printed.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Search GIFs through the inline GIF bot
export extern "tlgr gif search" [
    query: string # What to search for.
    --bot: tlgr-peer # Inline bot to query.
    --chat: tlgr-peer # Query in this chat's context.
    ...tlgr-page-flags
]

# Send a saved GIF or a GIF search result
export extern "tlgr gif send" [
    chat: tlgr-peer # Where to send it.
    gif?: string # Document id, or a saved-list index.
    --search: string # Send from a fresh inline search.
    --pick: int # Which search result to send (1-based).
    --bot: tlgr-peer # Inline bot for --search.
    --hide-via # Hide the 'via @gif' attribution where allowed.
    --caption: string # Caption text.
    --reply-to: string # Reply to this message.
    --topic: string # Forum topic id.
    --silent # Send without a notification sound.
    --schedule: string # Send later.
    --save # Also add the sent GIF to the saved list.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Auction state, bid ladder and my position
export extern "tlgr gift auction get" [
    auction: string # A gift id or a collectible slug.
    --with-position # Estimate my position in the ladder.
    --watch # Keep the subscription alive and stream updates.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Gift auctions: the ones I am bidding in, and the gifts I won
export extern "tlgr gift auction list" [
    --won # Gifts I acquired in auctions.
    --gift-id: int # With --won: only this gift type.
    ...tlgr-page-flags
]

# Browse the gifts on sale
export extern "tlgr gift catalog" [
    --until: tlgr-peer # Annotate each gift with can_send.
    --limited # Only limited-supply gifts.
    --available # Hide sold-out gifts.
    --refresh # Ignore the cached hash.
    ...tlgr-page-flags
]

# Create a gift collection
export extern "tlgr gift collection create" [
    chat: tlgr-peer # Whose profile.
    title: string # The collection's name.
    ...refs: string # Gifts to put in it.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Delete a gift collection (the gifts stay)
export extern "tlgr gift collection delete" [
    chat: tlgr-peer # Whose profile.
    id: int # The collection to delete.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Rename a collection, add or remove gifts, or reorder either level
export extern "tlgr gift collection edit" [
    chat: tlgr-peer # Whose profile.
    id?: int # Collection id; omit with --order-collections.
    --title: string # New title.
    --add: string # Gifts to add.
    --remove: string # Gifts to remove.
    --order: string # New order of the gifts inside it.
    --order-collections: string # New order of the collections.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Gift collections on a profile
export extern "tlgr gift collection list" [
    chat?: tlgr-peer # Whose profile; default me.
    --refresh # Ignore the cached hash.
    ...tlgr-page-flags
]

# Convert a received gift back into Stars
export extern "tlgr gift convert" [
    ref: string # The gift to convert.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Craft (combine) collectible gifts
export extern "tlgr gift craft" [
    ...ref: string # The gifts to melt down.
    --candidates: int # List my gifts usable to craft this one.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Details of one owned gift, including every time gate
export extern "tlgr gift get" [
    ref: string # msg:<id>, <peer>:<saved_id>, or a slug.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Gifts received by a profile (mine or someone else's)
export extern "tlgr gift list" [
    chat?: tlgr-peer # Whose profile; default me.
    --collection: int # Only this collection.
    --sort: string # date | value.
    --exclude-unsaved # Hide gifts not displayed on the profile.
    --exclude-unique # Hide collectibles.
    --exclude-hosted # Hide TON-hosted collectibles.
    --only-unique # Only collectibles.
    ...tlgr-page-flags
]

# Decline an offer to buy my collectible (accepting sells an asset and is refused)
export extern "tlgr gift offer approve" [
    chat: tlgr-peer # Where the offer arrived.
    msg_id: string # The offer message.
    --deny # Decline the offer (always free).
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Browse the collectible marketplace for one gift
export extern "tlgr gift resale list" [
    gift_id: int # The gift type to browse.
    --sort: string # price | num | date.
    --ton-only # Only TON listings.
    --stars-only # Only Stars listings.
    --attr*: string # Filter by model/pattern/backdrop.
    ...tlgr-page-flags
]

# Put one of my collectibles up for sale, or take it off the market
export extern "tlgr gift resale set" [
    ref: string # My collectible.
    --stars: int # Asking price in Stars.
    --ton: int # Asking price in nanotons.
    --unlist # Take it off the market.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Profile display state of a gift: show/hide, pin, or wear it as my emoji status
export extern "tlgr gift set" [
    ...ref: string # Gift references.
    --peer: tlgr-peer # Profile the gift lives on.
    --save # Display it on the profile.
    --unsave # Hide it from the profile.
    --pin # Pin it to the top of the profile.
    --unpin # Unpin it.
    --pin-order: string # Replace the whole pinned set, in this order.
    --wear # Wear the collectible as my emoji status.
    --wear-off # Stop wearing it.
    --until: string # Wear until this time.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Transfer a collectible gift to another peer (free transfers only)
export extern "tlgr gift transfer" [
    ref: string # The collectible to transfer.
    chat: tlgr-peer # Who to transfer it to.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Look up a collectible by link or slug, with the valuation it carries
export extern "tlgr gift unique get" [
    slug: string # A slug or a t.me/nft/ link.
    --value # Include the valuation the gift carries.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Upgrade a gift into a collectible (free/prepaid path only)
export extern "tlgr gift upgrade" [
    ref: string # The gift to upgrade.
    --keep-original-details # Keep the sender and message on it.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Possible collectible variants of a gift, and a preview of an upgrade
export extern "tlgr gift variant list" [
    gift_id: int # The gift type.
    --preview # Sample attributes an upgrade could produce.
    --craft-only # Only variants reachable by crafting.
    ...tlgr-page-flags
]

# Redeem a gift code (activates the Premium subscription it carries)
export extern "tlgr giveaway code apply" [
    slug: string # The code, or a t.me/giftcode link.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Check a gift code / t.me/giftcode link before using it
export extern "tlgr giveaway code check" [
    slug: string # The code, or a t.me/giftcode link.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Giveaway status and results: am I eligible, did I win, who won
export extern "tlgr giveaway get" [
    chat: tlgr-peer # The giveaway's channel.
    msg_id: string # The giveaway message.
    --winners # Resolve the winner list from the results message.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Join a giveaway by boosting the channel
export extern "tlgr giveaway join" [
    chat: tlgr-peer # The channel to boost.
    --slots*: int # Which of my boost slots to use.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Prepaid giveaways available on a channel, and the gift codes I received
export extern "tlgr giveaway list" [
    chat?: tlgr-peer # The channel to inspect.
    --prepaid # Prepaid giveaways bought for this channel.
    --no-prepaid # Prepaid giveaways bought for this channel.
    --codes # My received giveaway gift codes (the inbox side).
    ...tlgr-page-flags
]

# Launch a giveaway that was already paid for (prepaid)
export extern "tlgr giveaway start" [
    chat: tlgr-peer # The channel.
    prepaid_id: int # From `giveaway list <chat>`.
    --winners: int # Number of winners.
    --until: string # Draw date.
    --only-new # Only subscribers who joined after the start.
    --public-winners # Show the winner list when it ends.
    --countries: string # ISO-2 codes, comma separated.
    --also-chat*: string # Another channel a participant must join.
    --prize: string # Prize description.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Edit a message sent through inline mode
export extern "tlgr inline edit" [
    inline_msg_id: string # Inline message id as dc:id:access_hash.
    --text: string # New text.
    --media: path # New media.
    --buttons: path # New keyboard, as JSON.
    --parse: string@[md html none] # Text formatting.
    --no-preview # Disable the link preview.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Inspect a prepared inline message from a mini app
export extern "tlgr inline prepared get" [
    bot: tlgr-peer # The mini app's bot.
    id: string # Prepared message id from the app.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Save a prepared inline message for a user
export extern "tlgr inline prepared save" [
    --user: tlgr-peer # Who will be able to share it.
    --result: path # JSON inline result.
    --peer-types*: string # Chat types the picker may offer (repeatable).
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Send a prepared inline message shared from a mini app
export extern "tlgr inline prepared send" [
    bot: tlgr-peer # The mini app's bot.
    id: string # Prepared message id from the app.
    --chat: tlgr-peer # Destination chat.
    --reply-to: string # Reply to this message.
    --silent # Send without a notification.
    --hide-via # Drop the 'via @bot' header.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Query an inline bot and list its results
export extern "tlgr inline query" [
    bot: tlgr-peer # The inline bot.
    query?: string # Query text; empty is valid.
    --chat: tlgr-peer # Chat the query is made from.
    --offset: string # Opaque next_offset from a page.
    --lat: float # Latitude for geo bots.
    --lon: float # Longitude for geo bots.
    --accuracy: int # Location accuracy radius in metres.
    ...tlgr-page-flags
]

# Search the built-in inline bots for GIFs, venues or images
export extern "tlgr inline search" [
    kind: string # gif, venue or image.
    query?: string # Search text.
    --chat: tlgr-peer # Chat the search is made from.
    --lat: float # Latitude (venue).
    --lon: float # Longitude (venue).
    --offset: string # Opaque next_offset.
    ...tlgr-page-flags
]

# Send a chosen inline result to a chat
export extern "tlgr inline send" [
    bot: tlgr-peer # The inline bot.
    query?: string # Query to re-run for --pick.
    --chat: tlgr-peer # Destination chat.
    --pick: string # Result to send: index or result id.
    --query-id: string # query_id from a previous `inline query`.
    --result-id: string # Result id belonging to --query-id.
    --hide-via # Drop the 'via @bot' header.
    --clear-draft # Clear the chat draft.
    --background # Send in the background.
    --quick-reply: string # Store it in a Business quick reply.
    --reply-to: string # Reply to this message.
    --quote: string # Quoted fragment of the reply target.
    --topic: string # Forum topic id.
    --silent # Send without a notification.
    --schedule: string # Schedule the send.
    --send-as: tlgr-peer # Send as this peer.
    --paid-stars: int # Agree to pay N Stars for a paid-message peer.
    --business-connection: string # Send as a business account (bot session).
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Add a gateway job
export extern "tlgr job add" [
    --name: string # Job name.
    --from-file: string # Read one job (or a jobs list) from YAML/JSON.
    --for-account: tlgr-account # Account the job runs on.
    --events: string # Event types the job subscribes to.
    --filter*: string # Filter entry (repeatable).
    --action*: string # Action entry, e.g. 'reply:hello' (repeatable).
    --processor*: string # Processor entry (repeatable).
    --knob*: string # Job-level action default: delay, percent, presence, on_takeover, dry_run.
    --enabled # Initial state.
    --disabled # Initial state.
    --edit # Open jobs.yaml in $EDITOR instead (the v1 behaviour).
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Disable a job without removing it
export extern "tlgr job disable" [
    name: string
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Enable a disabled job
export extern "tlgr job enable" [
    name: string
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Show one job's resolved pipeline (filters, processors, actions) and counters
export extern "tlgr job get" [
    name: string
    --explain # Annotate each filter with the registry entry it resolves to.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# List gateway jobs and their state
export extern "tlgr job list" [
    --enabled-only # Hide disabled jobs.
    ...tlgr-page-flags
]

# Cancel pending job actions by id, chat, job, or all
export extern "tlgr job queue cancel" [
    ...ids: string # Pending action id(s).
    --chat: string # Everything pending in this chat.
    --job: string # Everything this job has.
    --all # Every pending action on every account.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# List pending job actions (delayed, paced or held by quiet hours)
export extern "tlgr job queue list" [
    --job: string # Only this job.
    --chat: string # Only this chat (@name or marked id).
    --action: string # Only this action (react, read, ...).
    ...tlgr-page-flags
]

# List pending job actions (delayed, paced or held by quiet hours) (default group action)
export extern "tlgr job queue" []

# Hot-reload jobs.yaml without restarting the daemon
export extern "tlgr job reload" [
    --validate-only # Parse and report without swapping the pipeline.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Remove a job
export extern "tlgr job remove" [
    name: string
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Dry-run a job's filters against real or synthetic events
export extern "tlgr job test" [
    name: string
    --event: string # Synthesise an event of this type instead.
    --since: int # Replay buffered events from this seq.
    --chat: tlgr-peer # Restrict the replay.
    --from-file: string # Feed envelopes from NDJSON.
    --run-actions # Actually execute the actions instead of reporting them.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Update a live location (position, heading, proximity radius)
export extern "tlgr location live edit" [
    chat: tlgr-peer # Chat.
    msg_id: string # The live message.
    lat?: float # Latitude.
    lon?: float # Longitude.
    --heading: int # Direction arrow.
    --proximity: int # Proximity-alert radius.
    --accuracy: int # accuracy_radius.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Live locations shared in a chat
export extern "tlgr location live list" [
    chat?: tlgr-peer # Chat.
    --mine # Only my own active shares.
    ...tlgr-page-flags
]

# Start sharing a live location
export extern "tlgr location live start" [
    chat: tlgr-peer # Where to share it.
    lat: float # Latitude.
    lon: float # Longitude.
    --silent # Send without a notification sound.
    --schedule: string # Send later; 'online' means when the recipient is next online.
    --repeat: string@[daily weekly biweekly monthly quarterly halfyearly yearly] # Repeating schedule (Premium).
    --topic: string # Send inside a forum topic.
    --send-as: tlgr-peer # Post as a channel or anonymously.
    --effect: string # Animated message effect (private chats).
    --protect # noforwards: block forwarding and saving.
    --noforwards # noforwards: block forwarding and saving.
    --paid-stars: int # Agree to pay N Stars per message.
    --quick-reply: string # Send through a business quick reply.
    --typing: float # Show a typing action first.
    --typing-auto # Type for a duration estimated from the text length.
    --period: string # How long to share (GUI: 15m/1h/8h).
    --heading: int # Movement direction, 1-360.
    --proximity: int # Proximity-alert radius.
    --accuracy: int # accuracy_radius.
    --follow: string # Keep updating from this source (a daemon job).
    --reply-to: string # Reply to this message.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Stop sharing a live location
export extern "tlgr location live stop" [
    chat?: tlgr-peer # Chat.
    msg_id?: string # Which share.
    --every # Stop every live share in that chat.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# People and groups near a point
export extern "tlgr location nearby list" [
    lat: float # Latitude.
    lon: float # Longitude.
    --accuracy: int # accuracy_radius.
    --publish: string # Make myself visible for this long.
    --background # Background refresh, without a visible listing.
    --unpublish # Stop sharing (self_expires=0).
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Render the map thumbnail for a location message
export extern "tlgr location preview" [
    chat: tlgr-peer # Chat.
    msg_id: string # Location message id.
    --out: path # Write the PNG here.
    --stdout # Return the image base64 instead.
    --zoom: int # 13-20.
    --size: string # 16-1024 per side.
    --scale: int # Pixel density 1-3.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Search nearby places (venue provider inline bot)
export extern "tlgr location search" [
    lat: float # Latitude.
    lon: float # Longitude.
    query?: string # What to look for.
    --chat: tlgr-peer # Peer context for the inline query.
    --provider: string # Override config.venue_search_username.
    ...tlgr-page-flags
]

# Send a static location
export extern "tlgr location send" [
    chat: tlgr-peer # Where to send it.
    lat: float # Latitude.
    lon: float # Longitude.
    --silent # Send without a notification sound.
    --schedule: string # Send later; 'online' means when the recipient is next online.
    --repeat: string@[daily weekly biweekly monthly quarterly halfyearly yearly] # Repeating schedule (Premium).
    --topic: string # Send inside a forum topic.
    --send-as: tlgr-peer # Post as a channel or anonymously.
    --effect: string # Animated message effect (private chats).
    --protect # noforwards: block forwarding and saving.
    --noforwards # noforwards: block forwarding and saving.
    --paid-stars: int # Agree to pay N Stars per message.
    --quick-reply: string # Send through a business quick reply.
    --typing: float # Show a typing action first.
    --typing-auto # Type for a duration estimated from the text length.
    --accuracy: int # accuracy_radius.
    --reply-to: string # Reply to this message.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Send a venue / place
export extern "tlgr location venue send" [
    chat: tlgr-peer # Where to send it.
    lat: float # Latitude.
    lon: float # Longitude.
    --silent # Send without a notification sound.
    --schedule: string # Send later; 'online' means when the recipient is next online.
    --repeat: string@[daily weekly biweekly monthly quarterly halfyearly yearly] # Repeating schedule (Premium).
    --topic: string # Send inside a forum topic.
    --send-as: tlgr-peer # Post as a channel or anonymously.
    --effect: string # Animated message effect (private chats).
    --protect # noforwards: block forwarding and saving.
    --noforwards # noforwards: block forwarding and saving.
    --paid-stars: int # Agree to pay N Stars per message.
    --quick-reply: string # Send through a business quick reply.
    --typing: float # Show a typing action first.
    --typing-auto # Type for a duration estimated from the text length.
    --title: string # Venue name.
    --address: string # Street address.
    --provider: string # Venue provider.
    --venue-id: string # Provider venue id.
    --venue-type: string # Provider venue category.
    --reply-to: string # Reply to this message.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Read the cloud auto-download presets
export extern "tlgr media auto-download get" [
    --preset: string@[low medium high] # Show one preset instead of all three.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Write the cloud auto-download presets
export extern "tlgr media auto-download set" [
    --preset: string@[low medium high] # Which preset to write.
    --disabled # Turn auto-download off for this preset.
    --enabled # Turn auto-download off for this preset.
    --photo-max: string # Photo cap.
    --video-max: string # Video cap.
    --file-max: string # File cap.
    --preload-large-video # Preload big videos.
    --no-preload-large-video # Preload big videos.
    --preload-next-audio # Preload the next track.
    --no-preload-next-audio # Preload the next track.
    --preload-stories # Preload stories.
    --no-preload-stories # Preload stories.
    --less-call-data # Use less data for calls.
    --no-less-call-data # Use less data for calls.
    --reset # Restore the server defaults.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Read the cloud save-to-gallery rules
export extern "tlgr media auto-save get" [
    --chat: tlgr-peer # Show the exception for one chat.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Write the cloud save-to-gallery rules
export extern "tlgr media auto-save set" [
    --scope: string@[users groups channels] # Which category to write.
    --chat: tlgr-peer # Write an exception for one chat.
    --photos # Auto-save photos.
    --no-photos # Auto-save photos.
    --videos # Auto-save videos.
    --no-videos # Auto-save videos.
    --video-max: string # Video size cap.
    --clear-exceptions # Delete every per-chat exception.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Download media from messages, profile photos, stories or a file id
export extern "tlgr media download" [
    chat?: tlgr-peer # Chat holding the media.
    ...msg_id: string # Message ids, or `-`.
    --out: path # Write to this exact file.
    --out-dir: path # Write into this directory.
    --stdout # Spool the bytes and report the path (see the note).
    --play: string # Refused: the daemon spawns no players.
    --name-template: string # Naming pattern for --out-dir.
    --skip-existing # Skip when the target exists at the right size.
    --overwrite # Overwrite instead of uniquifying the name.
    --album # Also fetch the message's album siblings.
    --all # Every item in the chat matching --type/--from/--since.
    --max: int # Cap the items fetched with --all.
    --type: string # Media filter for --all.
    --from: tlgr-peer # Only media sent by this user.
    --since: string # Only after this time.
    --until: string # Only before this time.
    --thumb: string # Fetch a thumbnail: stripped, vector, or a type.
    --quality: string # Pick an alt_documents transcode.
    --range: string # Byte range (`0-1M`, `5M-`).
    --resume # Continue from the .part sidecar.
    --no-resume # Continue from the .part sidecar.
    --verify # Check the bytes against upload.getFileHashes.
    --connections: int # Parallel ranged readers.
    --part-size: int # Request size in KB.
    --background # Hand the transfer to the daemon and print a job id.
    --read # Mark the media consumed afterwards (irreversible).
    --profile: tlgr-peer # Download a peer's avatar.
    --small # Small avatar variant.
    --story: string # Download a story's media.
    --file-id: string # Download by portable file id.
    --web: string # Fetch a web document through Telegram.
    --map: string # Fetch a static map preview.
    --zoom: int # Map zoom.
    --size: string # Map/thumb size.
    --allow-protected # Download content the chat marks as protected (noforwards).
    --no-cdn # Debug: read from the master DC.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Download media from messages, profile photos, stories or a file id
export extern "tlgr dl" [
    chat?: tlgr-peer # Chat holding the media.
    ...msg_id: string # Message ids, or `-`.
    --out: path # Write to this exact file.
    --out-dir: path # Write into this directory.
    --stdout # Spool the bytes and report the path (see the note).
    --play: string # Refused: the daemon spawns no players.
    --name-template: string # Naming pattern for --out-dir.
    --skip-existing # Skip when the target exists at the right size.
    --overwrite # Overwrite instead of uniquifying the name.
    --album # Also fetch the message's album siblings.
    --all # Every item in the chat matching --type/--from/--since.
    --max: int # Cap the items fetched with --all.
    --type: string # Media filter for --all.
    --from: tlgr-peer # Only media sent by this user.
    --since: string # Only after this time.
    --until: string # Only before this time.
    --thumb: string # Fetch a thumbnail: stripped, vector, or a type.
    --quality: string # Pick an alt_documents transcode.
    --range: string # Byte range (`0-1M`, `5M-`).
    --resume # Continue from the .part sidecar.
    --no-resume # Continue from the .part sidecar.
    --verify # Check the bytes against upload.getFileHashes.
    --connections: int # Parallel ranged readers.
    --part-size: int # Request size in KB.
    --background # Hand the transfer to the daemon and print a job id.
    --read # Mark the media consumed afterwards (irreversible).
    --profile: tlgr-peer # Download a peer's avatar.
    --small # Small avatar variant.
    --story: string # Download a story's media.
    --file-id: string # Download by portable file id.
    --web: string # Fetch a web document through Telegram.
    --map: string # Fetch a static map preview.
    --zoom: int # Map zoom.
    --size: string # Map/thumb size.
    --allow-protected # Download content the chat marks as protected (noforwards).
    --no-cdn # Debug: read from the master DC.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Replace the media, caption or media flags of a sent message
export extern "tlgr media edit" [
    chat: tlgr-peer # Chat.
    msg_id: string # Message to edit.
    --file: path # Replace with a new upload.
    --file-id: string # Replace with media already on Telegram.
    --url: string # Replace with server-fetched media.
    --send-as-kind: string@[auto photo file video gif audio] # Kind for the replacement.
    --caption: string # New caption; `-` reads stdin.
    --parse: string@[md html none] # Caption parse mode.
    --entities: string # Explicit entities.
    --caption-above # Move the caption above or below the media.
    --caption-below # Move the caption above or below the media.
    --spoiler # Toggle the blur without re-uploading.
    --no-spoiler # Toggle the blur without re-uploading.
    --ttl: int # Change the timer.
    --cover: string # Change the video cover.
    --start-at: int # Video start offset.
    --paid-stars: int # Re-price an already-posted paid post.
    --thumb: path # New thumbnail.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Archive a chat's media to disk with a resumable ledger
export extern "tlgr media export" [
    chat: tlgr-peer # Chat to archive.
    --out-dir: path # Destination root.
    --type*: string # Which shared-media tabs to walk.
    --from: tlgr-peer # Only media from this sender.
    --since: string # Start of the window.
    --until: string # End of the window.
    --name-template: string # Output naming pattern.
    --manifest: path # JSONL manifest path.
    --skip-existing # Resume: skip what the ledger already has.
    --no-skip-existing # Resume: skip what the ledger already has.
    --dedupe # Write each document once and link duplicates.
    --no-dedupe # Write each document once and link duplicates.
    --max-size: string # Skip items larger than this.
    --max: int # Stop after N items.
    --connections: int # Parallel readers per file.
    --jobs: int # Concurrent files.
    --background # Run in the daemon and return a job id.
    --no-background # Run in the daemon and return a job id.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Resolve a portable file id, refreshing its expired file reference
export extern "tlgr media file-id get" [
    file_id: string # The portable file id.
    --source: string # Where to re-harvest the reference: `chat:msg-id`, `set:<short-name>` or `gif`.
    --out: path # Also download the media.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Everything a message's media declares, without downloading a byte
export extern "tlgr media get" [
    chat: tlgr-peer # Chat holding the media.
    msg_id: string # Message id.
    --sizes # List every size/thumbnail variant.
    --qualities # List the alt_documents video transcodes.
    --stickers # List sticker sets baked into the photo/video.
    --ads # List sponsored inserts (listed only, never viewed).
    --refresh # Re-fetch the message so ids and paid state are current.
    --no-refresh # Re-fetch the message so ids and paid state are current.
    --album # Report every sibling sharing grouped_id.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Server-side media limits for this account
export extern "tlgr media limit get" [
    --refresh # Bypass the cached help.getAppConfig hash.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Shared media of a chat, one media type at a time
export extern "tlgr media list" [
    chat: tlgr-peer # Chat to read.
    --type: string # Which shared-media tab.
    --query(-q): string # Server-side search over name and caption.
    --since: string # Only at/after this time.
    --until: string # Only before this time.
    --topic: string # Restrict to a forum topic.
    --counts # Per-type counters instead of items.
    --calendar # Per-day counts and jump ids instead of items.
    --month: string # Month for --calendar.
    --ids-only # Bare message ids, to pipe into another command.
    --positions # Sparse scrollbar positions.
    ...tlgr-page-flags
]

# Paid-media posts and their unlock state
export extern "tlgr media paid list" [
    chat: tlgr-peer # Channel to read.
    --msg-id*: string # Refresh these posts' state.
    --unlocked # Only posts already unlocked.
    --locked # Only posts still behind the paywall.
    --since: string # Only at/after this time.
    --until: string # Only before this time.
    ...tlgr-page-flags
]

# Mark media consumed: voice played, view-once opened, track listened
export extern "tlgr media read" [
    chat: tlgr-peer # Chat.
    ...msg_id: string # Message ids.
    --listened: int # Report an audio play duration.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Search media across every chat
export extern "tlgr media search" [
    query?: string # Text to find.
    --type: string@[photo video media file link music voice gif] # Content-type tab.
    --since: string # Only at/after this time.
    --until: string # Only before this time.
    --sent # Only your own recently-sent media (one capped page).
    --source: string@[any saved chats inline] # Music picker source.
    --bot: tlgr-peer # Inline bot for --source inline.
    --folder: int # Restrict to a chat folder.
    --broadcasts-only # Only channels.
    ...tlgr-page-flags
]

# Whether 18+ media is shown, and whether that can be changed here
export extern "tlgr media sensitive get" [
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Show or hide 18+ media
export extern "tlgr media sensitive set" [
    state: string # on or off.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Delete cached downloads
export extern "tlgr media storage clear" [
    --older-than: int # Only files older than this.
    --type*: string # Only these kinds.
    --chat: string # Only this chat's directory.
    --keep-days: int # Persist a keep-media TTL in days.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Disk usage of tlgr's downloads and cache
export extern "tlgr media storage get" [
    --by-chat # Break the total down per chat.
    --by-type # Break the total down per media type.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Active and recent uploads and downloads
export extern "tlgr media transfer list" [
    --active # Only running transfers.
    --failed # Only failed transfers.
    --watch # Follow progress until every listed transfer settles.
    ...tlgr-page-flags
]

# Restart a failed or cancelled transfer
export extern "tlgr media transfer retry" [
    ...job_id: string # Transfers to restart.
    --all # Retry every failed transfer.
    --from-scratch # Ignore the partial file and start at byte 0.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Stop an in-flight upload or download
export extern "tlgr media transfer stop" [
    ...job_id: string # Transfers to stop.
    --all # Cancel every running transfer.
    --keep-partial # Keep the .part file for --resume.
    --discard-partial # Keep the .part file for --resume.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Send files as photo, video, document, audio, voice, round video or GIF
export extern "tlgr media upload" [
    chat: tlgr-peer # Where to send it.
    ...path: path # Files; `-` is stdin.
    --silent # Send without a notification sound.
    --schedule: string # Send later; 'online' means when the recipient is next online.
    --repeat: string@[daily weekly biweekly monthly quarterly halfyearly yearly] # Repeating schedule (Premium).
    --topic: string # Send inside a forum topic.
    --send-as: tlgr-peer # Post as a channel or anonymously.
    --effect: string # Animated message effect (private chats).
    --protect # noforwards: block forwarding and saving.
    --noforwards # noforwards: block forwarding and saving.
    --paid-stars: int # Agree to pay N Stars per message.
    --quick-reply: string # Send through a business quick reply.
    --typing: float # Show a typing action first.
    --typing-auto # Type for a duration estimated from the text length.
    --send-as-kind: string@[auto photo file video gif audio voice round sticker] # Force the media kind instead of sniffing it.
    --album # Group 2..10 items into one message group.
    --no-album # Group 2..10 items into one message group.
    --name: string # Override the remote file name.
    --mime: string # Override the MIME type.
    --url: string # Let Telegram fetch the media itself.
    --fetch-local # With --url: download locally first, then upload.
    --file-id: string # Re-send media already on Telegram.
    --from-message: string # Re-send an existing message's media.
    --dice: string # Send an animated dice instead of a file.
    --thumb: string # Cover thumbnail; `auto` extracts a frame.
    --cover: string # Video cover photo.
    --start-at: int # Video start offset.
    --duration: int # Explicit duration.
    --width: int # Explicit width.
    --height: int # Explicit height.
    --streaming # Mark the video streamable.
    --no-streaming # Mark the video streamable.
    --no-sound # Silent MP4 that must stay a video, not become a GIF.
    --title: string # Audio title.
    --performer: string # Audio performer.
    --waveform: string@[auto none] # Voice-note waveform.
    --spoiler # Blur until tapped.
    --ttl: int # Self-destruct timer.
    --once # View-once / play-once.
    --quality: string@[high standard] # Original bytes, or downscale first.
    --live-video: path # Companion Live Photo video.
    --attached-sticker*: string # Sticker already composited in (<set>/<n>).
    --dedupe # Ask the server for the file by hash and skip the upload.
    --no-send # Upload only, and print the reusable file id.
    --part-size: int # Upload part size in KB.
    --connections: int # Parallel part uploaders.
    --progress # Emit progress onto the event bus while uploading.
    --background # Upload inside the daemon and print a job id.
    --no-action # Do not broadcast the 'sending a photo…' chat action.
    --wait # Wait for server-side video conversion to finish.
    --caption*: string # Caption; repeat once per album item.
    --caption-file: path # Caption from a file.
    --parse: string@[md html none] # Caption parse mode.
    --entities: string # Explicit entities.
    --caption-above # Render the caption above the media.
    --reply-to: string # Reply to this message.
    --quote: string # Quoted fragment of the reply target.
    --clear-draft # Clear the chat draft on success.
    --no-clear-draft # Clear the chat draft on success.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Send files as photo, video, document, audio, voice, round video or GIF
export extern "tlgr up" [
    chat: tlgr-peer # Where to send it.
    ...path: path # Files; `-` is stdin.
    --silent # Send without a notification sound.
    --schedule: string # Send later; 'online' means when the recipient is next online.
    --repeat: string@[daily weekly biweekly monthly quarterly halfyearly yearly] # Repeating schedule (Premium).
    --topic: string # Send inside a forum topic.
    --send-as: tlgr-peer # Post as a channel or anonymously.
    --effect: string # Animated message effect (private chats).
    --protect # noforwards: block forwarding and saving.
    --noforwards # noforwards: block forwarding and saving.
    --paid-stars: int # Agree to pay N Stars per message.
    --quick-reply: string # Send through a business quick reply.
    --typing: float # Show a typing action first.
    --typing-auto # Type for a duration estimated from the text length.
    --send-as-kind: string@[auto photo file video gif audio voice round sticker] # Force the media kind instead of sniffing it.
    --album # Group 2..10 items into one message group.
    --no-album # Group 2..10 items into one message group.
    --name: string # Override the remote file name.
    --mime: string # Override the MIME type.
    --url: string # Let Telegram fetch the media itself.
    --fetch-local # With --url: download locally first, then upload.
    --file-id: string # Re-send media already on Telegram.
    --from-message: string # Re-send an existing message's media.
    --dice: string # Send an animated dice instead of a file.
    --thumb: string # Cover thumbnail; `auto` extracts a frame.
    --cover: string # Video cover photo.
    --start-at: int # Video start offset.
    --duration: int # Explicit duration.
    --width: int # Explicit width.
    --height: int # Explicit height.
    --streaming # Mark the video streamable.
    --no-streaming # Mark the video streamable.
    --no-sound # Silent MP4 that must stay a video, not become a GIF.
    --title: string # Audio title.
    --performer: string # Audio performer.
    --waveform: string@[auto none] # Voice-note waveform.
    --spoiler # Blur until tapped.
    --ttl: int # Self-destruct timer.
    --once # View-once / play-once.
    --quality: string@[high standard] # Original bytes, or downscale first.
    --live-video: path # Companion Live Photo video.
    --attached-sticker*: string # Sticker already composited in (<set>/<n>).
    --dedupe # Ask the server for the file by hash and skip the upload.
    --no-send # Upload only, and print the reusable file id.
    --part-size: int # Upload part size in KB.
    --connections: int # Parallel part uploaders.
    --progress # Emit progress onto the event bus while uploading.
    --background # Upload inside the daemon and print a job id.
    --no-action # Do not broadcast the 'sending a photo…' chat action.
    --wait # Wait for server-side video conversion to finish.
    --caption*: string # Caption; repeat once per album item.
    --caption-file: path # Caption from a file.
    --parse: string@[md html none] # Caption parse mode.
    --entities: string # Explicit entities.
    --caption-above # Render the caption above the media.
    --reply-to: string # Reply to this message.
    --quote: string # Quoted fragment of the reply target.
    --clear-draft # Clear the chat draft on success.
    --no-clear-draft # Clear the chat draft on success.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# One wallpaper by slug or t.me/bg link
export extern "tlgr media wallpaper get" [
    wallpaper: string # Slug, or a https://t.me/bg/<slug> link.
    --out: path # Download the image.
    --link # Print only the shareable link.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Wallpapers available to this account
export extern "tlgr media wallpaper list" [
    --saved # Only the ones saved to the account.
    --default # Only the preinstalled gallery.
    --patterns # Only pattern and fill wallpapers.
    ...tlgr-page-flags
]

# Remove a wallpaper from the saved list
export extern "tlgr media wallpaper remove" [
    ...wallpaper: string # Slugs or links to unsave.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Make a wallpaper the account default
export extern "tlgr media wallpaper set" [
    wallpaper?: string # Slug or link; omit for a colour fill.
    --blur # Apply blurred.
    --motion # Apply with parallax motion.
    --intensity: int # Pattern intensity, -100..100.
    --colors*: string # 1-4 hex fill colours.
    --save-only # Add to the saved list without installing it.
    --reset # Restore the server's default list.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Upload a custom wallpaper image or pattern
export extern "tlgr media wallpaper upload" [
    path: path # Image to upload.
    --pattern # Treat the image as a tintable pattern.
    --colors*: string # 1-4 hex fill colours.
    --blur # Store blurred.
    --motion # Store with parallax motion.
    --intensity: int # Pattern intensity.
    --for-chat # Upload for use as a per-chat wallpaper.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Stream incoming media events and optionally auto-download them
export extern "tlgr media watch" [
    ...chat: tlgr-peer # Chats to watch.
    --type*: string # Media kinds to report.
    --download: path # Auto-download matching media there.
    --max-size: string # Skip auto-download above this size.
    --use-cloud-settings # Honour the account's auto-download preset.
    --from: tlgr-peer # Only media from this sender.
    --min-duration: int # Only longer audio/video.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Rewrite text with Telegram's AI
export extern "tlgr message compose" [
    text?: string # Text to rewrite; '-' reads stdin.
    --stdin # Read from stdin.
    --proofread # Fix grammar and spelling.
    --translate: string # Translate into this language.
    --tone: string # Rewrite in this tone.
    --emojify # Add emoji.
    --rich: path # Compose a rich body.
    --diff: string@[unified inline json] # Shape of the proofreading diff.
    --send-to: tlgr-peer # Send the result instead of printing.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Delete messages for me or for everyone
export extern "tlgr message delete" [
    chat: tlgr-peer # Chat.
    ...msg_id: string # Ids or ranges (100-120).
    --for-everyone # Revoke for everyone (the default for own messages).
    --no-for-everyone # Revoke for everyone (the default for own messages).
    --for-me # Delete only from my own history.
    --from: tlgr-peer # Every message this member sent.
    --ban # With --from: also ban the member.
    --report-spam # With --from: report as spam.
    --scheduled # Delete scheduled messages instead.
    --revert # Revert an ephemeral message.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Delete messages for me or for everyone
export extern "tlgr msg delete" [
    chat: tlgr-peer # Chat.
    ...msg_id: string # Ids or ranges (100-120).
    --for-everyone # Revoke for everyone (the default for own messages).
    --no-for-everyone # Revoke for everyone (the default for own messages).
    --for-me # Delete only from my own history.
    --from: tlgr-peer # Every message this member sent.
    --ban # With --from: also ban the member.
    --report-spam # With --from: report as spam.
    --scheduled # Delete scheduled messages instead.
    --revert # Revert an ephemeral message.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Which dice emoji exist and what counts as a win
export extern "tlgr message dice list" [
    --stake # Also return the staked-dice game state.
    --refresh # Re-read help.getAppConfig.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Edit a message's text, caption, media or schedule
export extern "tlgr message edit" [
    chat: tlgr-peer # Chat.
    msg_id: string # Message id or link.
    text?: string # New text.
    --parse: string@[md html none] # Formatting of TEXT.
    --entities: string # Explicit entities.
    --caption: string # New media caption.
    --caption-above # invert_media.
    --file: path # Replace the media.
    --no-preview # Drop the link preview.
    --preview-url: string # Change the previewed URL.
    --preview-above # invert_media.
    --schedule: string # Reschedule a scheduled message.
    --repeat: string # Change the repeat period (Premium).
    --toggle-task: int # Flip a checkbox in a rich message.
    --rich-markdown: path # Replace the rich body.
    --check # Report whether this message is still editable and stop.
    --typing: float # Type for N seconds first.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Edit a message's text, caption, media or schedule
export extern "tlgr msg edit" [
    chat: tlgr-peer # Chat.
    msg_id: string # Message id or link.
    text?: string # New text.
    --parse: string@[md html none] # Formatting of TEXT.
    --entities: string # Explicit entities.
    --caption: string # New media caption.
    --caption-above # invert_media.
    --file: path # Replace the media.
    --no-preview # Drop the link preview.
    --preview-url: string # Change the previewed URL.
    --preview-above # invert_media.
    --schedule: string # Reschedule a scheduled message.
    --repeat: string # Change the repeat period (Premium).
    --toggle-task: int # Flip a checkbox in a rich message.
    --rich-markdown: path # Replace the rich body.
    --check # Report whether this message is still editable and stop.
    --typing: float # Type for N seconds first.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Browse the animated message effects
export extern "tlgr message effect list" [
    --premium-only # Only effects that require Premium.
    --refresh # Ignore the cached hash.
    ...tlgr-page-flags
]

# Parse or inspect formatted text and its entities
export extern "tlgr message entity list" [
    text?: string # Text to parse; '-' reads stdin.
    --parse: string@[md html none] # Dialect to parse.
    --stdin # Read from stdin.
    --offset-units: string@[utf16 codepoint byte] # Units for the emitted offsets.
    --render: string@[md html text] # Render an entity vector back to text.
    --entities: string # Entities to render.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Read, set or remove a message's fact-check
export extern "tlgr message fact-check set" [
    chat: tlgr-peer # Chat.
    msg_id: string # Message id.
    --set: string # Fact-check text.
    --parse: string@[md html none] # Formatting of --set.
    --clear # Remove the fact-check.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Forward or copy messages to one or many chats
export extern "tlgr message forward" [
    chat: tlgr-peer # Source chat.
    ...msg_id: string # Ids or ranges.
    --silent # Send without a notification sound.
    --schedule: string # Send later; 'online' means when the recipient is next online.
    --repeat: string@[daily weekly biweekly monthly quarterly halfyearly yearly] # Repeating schedule (Premium).
    --topic: string # Send inside a forum topic.
    --send-as: tlgr-peer # Post as a channel or anonymously.
    --effect: string # Animated message effect (private chats).
    --protect # noforwards: block forwarding and saving.
    --noforwards # noforwards: block forwarding and saving.
    --paid-stars: int # Agree to pay N Stars per message.
    --quick-reply: string # Send through a business quick reply.
    --typing: float # Show a typing action first.
    --typing-auto # Type for a duration estimated from the text length.
    --to*: tlgr-peer # Destination; repeatable.
    --no-author # drop_author: hide the sender.
    --no-captions # drop_media_captions.
    --as-copy # Re-send as a new message, not a forward.
    --comment: string # Send this alongside the forward.
    --video-at: int # Start at a video timestamp.
    --with-score # Keep a game's scoreboard.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Forward or copy messages to one or many chats
export extern "tlgr msg forward" [
    chat: tlgr-peer # Source chat.
    ...msg_id: string # Ids or ranges.
    --silent # Send without a notification sound.
    --schedule: string # Send later; 'online' means when the recipient is next online.
    --repeat: string@[daily weekly biweekly monthly quarterly halfyearly yearly] # Repeating schedule (Premium).
    --topic: string # Send inside a forum topic.
    --send-as: tlgr-peer # Post as a channel or anonymously.
    --effect: string # Animated message effect (private chats).
    --protect # noforwards: block forwarding and saving.
    --noforwards # noforwards: block forwarding and saving.
    --paid-stars: int # Agree to pay N Stars per message.
    --quick-reply: string # Send through a business quick reply.
    --typing: float # Show a typing action first.
    --typing-auto # Type for a duration estimated from the text length.
    --to*: tlgr-peer # Destination; repeatable.
    --no-author # drop_author: hide the sender.
    --no-captions # drop_media_captions.
    --as-copy # Re-send as a new message, not a forward.
    --comment: string # Send this alongside the forward.
    --video-at: int # Start at a video timestamp.
    --with-score # Keep a game's scoreboard.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# A game's high-score table
export extern "tlgr message game get" [
    chat: tlgr-peer # Chat.
    msg_id: string # Game message id.
    --user: tlgr-peer # Only this player.
    --url # Print the HTML5 game URL.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Send a bot game into a chat
export extern "tlgr message game send" [
    chat: tlgr-peer # Chat.
    --bot: tlgr-peer # Bot that owns the game.
    --short-name: string # Game short name.
    --via-inline # Relay the game through an inline query (the user-account path).
    --no-via-inline # Relay the game through an inline query (the user-account path).
    --reply-to: string # Reply to this id.
    --silent # No notification.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Get one message with its full metadata
export extern "tlgr message get" [
    chat: tlgr-peer # Chat the message is in.
    msg_id: string # Message id or link.
    --full # Include restriction reasons and raw media.
    --with-reply # Also resolve the replied-to message.
    --context: int # Also return N messages around it.
    --format: string@[md html text json] # Render the text with its entities.
    --rich # Fetch the layer-229 rich body.
    --vcard-out: path # Write an attached contact card.
    --raw # Include the raw TL object.
    --scheduled # Read from the scheduled drawer.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Get one message with its full metadata
export extern "tlgr msg get" [
    chat: tlgr-peer # Chat the message is in.
    msg_id: string # Message id or link.
    --full # Include restriction reasons and raw media.
    --with-reply # Also resolve the replied-to message.
    --context: int # Also return N messages around it.
    --format: string@[md html text json] # Render the text with its entities.
    --rich # Fetch the layer-229 rich body.
    --vcard-out: path # Write an attached contact card.
    --raw # Include the raw TL object.
    --scheduled # Read from the scheduled drawer.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Build a t.me link to a message
export extern "tlgr message link" [
    chat: tlgr-peer # Chat.
    msg_id: string # Message id.
    --topic # Link into the comment thread.
    --comment: int # Link to a specific comment.
    --single # Link to this message only (?single).
    --embed # Embeddable link (?embed=1).
    --at: int # Media timestamp.
    --poll-option: int # Preselect a poll option.
    --task: int # Link to a checklist task.
    --public # Prefer the @username form.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Read a chat's message history
export extern "tlgr message list" [
    chat: tlgr-peer # Chat to read.
    --since: string # Only messages after this time.
    --until: string # Only messages before this time.
    --before-id: string # Older than this id (offset_id).
    --after-id: string # Newer than this id (min_id).
    --around: string # Centre the page on this id.
    --ids*: string # Fetch exactly these ids or ranges.
    --date: string # Jump to the first message of a date.
    --reverse # Oldest first.
    --topic: string # Only this topic / thread.
    --type: string # Media filter; 'pinned' is the pin list.
    --unread # Only messages after the unread divider.
    --scheduled # List the whole scheduled drawer, by send time.
    --saved-peer: tlgr-peer # In Saved Messages: one origin.
    --personal-channel: tlgr-peer # A profile's channel posts.
    --delivery # Annotate own messages with sent/delivered/read state.
    --sender # Include sender info and admin rank.
    --media # Include media metadata.
    --no-media # Include media metadata.
    --reactions # Include reactions.
    --no-reactions # Include reactions.
    --entities # Include entities.
    --no-entities # Include entities.
    ...tlgr-page-flags
]

# Read a chat's message history
export extern "tlgr msg list" [
    chat: tlgr-peer # Chat to read.
    --since: string # Only messages after this time.
    --until: string # Only messages before this time.
    --before-id: string # Older than this id (offset_id).
    --after-id: string # Newer than this id (min_id).
    --around: string # Centre the page on this id.
    --ids*: string # Fetch exactly these ids or ranges.
    --date: string # Jump to the first message of a date.
    --reverse # Oldest first.
    --topic: string # Only this topic / thread.
    --type: string # Media filter; 'pinned' is the pin list.
    --unread # Only messages after the unread divider.
    --scheduled # List the whole scheduled drawer, by send time.
    --saved-peer: tlgr-peer # In Saved Messages: one origin.
    --personal-channel: tlgr-peer # A profile's channel posts.
    --delivery # Annotate own messages with sent/delivered/read state.
    --sender # Include sender info and admin rank.
    --media # Include media metadata.
    --no-media # Include media metadata.
    --reactions # Include reactions.
    --no-reactions # Include reactions.
    --entities # Include entities.
    --no-entities # Include entities.
    ...tlgr-page-flags
]

# Per-user paid-message settings and the Stars they earned
export extern "tlgr message paid set" [
    user?: tlgr-peer # User.
    --exempt # Let this user message me for free.
    --charge # Re-enable the per-message fee.
    --refund # With --exempt: refund the Stars paid.
    --revenue # Report Stars earned from paid messages.
    --channel: tlgr-peer # Scope --revenue to a channel.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Pin a message in a chat
export extern "tlgr message pin" [
    chat: tlgr-peer # Chat.
    msg_id: string # Message id or link.
    --notify # Notify members (a pin is silent by default).
    --both-sides # Also pin on the other side of a private chat.
    --topic: string # Pin inside a forum topic.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Pin a message in a chat
export extern "tlgr msg pin" [
    chat: tlgr-peer # Chat.
    msg_id: string # Message id or link.
    --notify # Notify members (a pin is silent by default).
    --both-sides # Also pin on the other side of a private chat.
    --topic: string # Pin inside a forum topic.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Fetch the link preview Telegram would attach to a URL
export extern "tlgr message preview" [
    url: string # URL to preview.
    --refresh # Bypass the cached webpage hash.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Mark a chat, thread, mentions or media contents as read
export extern "tlgr message read" [
    chat: tlgr-peer # Chat to mark read.
    --up-to: string # Read up to this id (default: latest).
    --topic: string # Read one forum topic.
    --direct-to: tlgr-peer # Read one monoforum topic.
    --saved-peer: tlgr-peer # Read one saved dialog.
    --contents*: string # Mark voice notes / round videos as listened.
    --mentions # Mark all unread mentions as read.
    --reactions # Mark all unread reactions as read.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Mark a chat, thread, mentions or media contents as read
export extern "tlgr msg read" [
    chat: tlgr-peer # Chat to mark read.
    --up-to: string # Read up to this id (default: latest).
    --topic: string # Read one forum topic.
    --direct-to: tlgr-peer # Read one monoforum topic.
    --saved-peer: tlgr-peer # Read one saved dialog.
    --contents*: string # Mark voice notes / round videos as listened.
    --mentions # Mark all unread mentions as read.
    --reactions # Mark all unread reactions as read.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Who read this message, and when
export extern "tlgr message read-receipt list" [
    chat: tlgr-peer # Chat.
    msg_id: string # Message id.
    --users # Resolve reader ids to user objects.
    --no-users # Resolve reader ids to user objects.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Report messages for abuse
export extern "tlgr message report" [
    chat: tlgr-peer # Chat.
    ...msg_id: string # Message ids.
    --option*: string # Report-option key; repeatable.
    --comment: string # Free-text comment.
    --list-options # Return the report menu instead of reporting.
    --from: tlgr-peer # Report a member as spam.
    --not-spam # Report an anti-spam false positive.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Send scheduled messages now
export extern "tlgr message scheduled send" [
    chat: tlgr-peer # Chat.
    ...msg_id: string # Scheduled message ids.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Search messages inside one chat
export extern "tlgr message search" [
    chat: tlgr-peer # Chat to search.
    query?: string # Text to find.
    --from: tlgr-peer # Only from this sender.
    --type: string # Media filter.
    --since: string # Only after this time.
    --until: string # Only before this time.
    --topic: string # Restrict to a topic.
    --min-id: int # Only ids above this.
    --max-id: int # Only ids below this.
    --reverse # Oldest first.
    --ids*: string # Restrict to these ids.
    --saved-peer: tlgr-peer # One Saved-Messages dialog.
    --tag*: string # Saved-Messages reaction tag (Premium).
    --hashtag: string # Shorthand for '#tag'.
    --count # Return per-filter counters instead of messages.
    --calendar # Return the message calendar.
    --position: int # Where this id sits in the filtered set.
    --regex: string # Client-side regex over the scan.
    --scan: int # How many messages --regex may scan.
    --scheduled # Search the scheduled drawer.
    ...tlgr-page-flags
]

# Search messages inside one chat
export extern "tlgr msg search" [
    chat: tlgr-peer # Chat to search.
    query?: string # Text to find.
    --from: tlgr-peer # Only from this sender.
    --type: string # Media filter.
    --since: string # Only after this time.
    --until: string # Only before this time.
    --topic: string # Restrict to a topic.
    --min-id: int # Only ids above this.
    --max-id: int # Only ids below this.
    --reverse # Oldest first.
    --ids*: string # Restrict to these ids.
    --saved-peer: tlgr-peer # One Saved-Messages dialog.
    --tag*: string # Saved-Messages reaction tag (Premium).
    --hashtag: string # Shorthand for '#tag'.
    --count # Return per-filter counters instead of messages.
    --calendar # Return the message calendar.
    --position: int # Where this id sits in the filtered set.
    --regex: string # Client-side regex over the scan.
    --scan: int # How many messages --regex may scan.
    --scheduled # Search the scheduled drawer.
    ...tlgr-page-flags
]

# Send a message to a chat
export extern "tlgr message send" [
    chat: tlgr-peer # Target chat or user.
    text?: string # Message text; '-' reads stdin.
    --silent # Send without a notification sound.
    --schedule: string # Send later; 'online' means when the recipient is next online.
    --repeat: string@[daily weekly biweekly monthly quarterly halfyearly yearly] # Repeating schedule (Premium).
    --topic: string # Send inside a forum topic.
    --send-as: tlgr-peer # Post as a channel or anonymously.
    --effect: string # Animated message effect (private chats).
    --protect # noforwards: block forwarding and saving.
    --noforwards # noforwards: block forwarding and saving.
    --paid-stars: int # Agree to pay N Stars per message.
    --quick-reply: string # Send through a business quick reply.
    --typing: float # Show a typing action first.
    --typing-auto # Type for a duration estimated from the text length.
    --parse: string@[md html none] # Formatting of TEXT/--caption.
    --entities: string # Explicit entity vector (UTF-16).
    --stdin # Read the body from stdin.
    --reply-to: string # Reply to this message.
    --reply-in: tlgr-peer # Chat --reply-to belongs to.
    --quote: string # Quote this exact substring of the replied message.
    --quote-offset: int # UTF-16 offset of --quote.
    --reply-task: int # Reply to a checklist task id.
    --reply-poll-option: int # Reply to a poll option index.
    --reply-to-story: int # Reply to a story of CHAT.
    --direct-to: tlgr-peer # Answer in a monoforum topic.
    --comment-to: int # Comment on a channel post.
    --clear-draft # Clear the chat draft on send.
    --no-clear-draft # Clear the chat draft on send.
    --split # Split text longer than the limit.
    --split-at: int # Split threshold.
    --as-file # Send the text as a .txt document.
    --filename: string # Filename for --as-file/stdin.
    --file*: string # Attach a file; repeat for an album.
    --caption: string # Caption for the attached media.
    --caption-above # invert_media.
    --spoiler # Hide the media behind a spoiler.
    --ttl: int # Self-destruct timer.
    --sticker: string # Send a sticker.
    --gif: string # Send a GIF/animation.
    --voice: path # Send as a voice note.
    --video-note: path # Send a round video.
    --dice: string # Send an animated dice/darts/slot.
    --contact: tlgr-peer # Send a contact card for a user.
    --contact-phone: string # Contact card phone.
    --contact-first: string # Contact first name.
    --contact-last: string # Contact last name.
    --vcard: path # vCard payload.
    --location: string # Attach a static location.
    --poll: string # Attach a poll.
    --no-preview # Disable the link preview.
    --preview-url: string # Preview this URL.
    --preview-large # force_large_media.
    --preview-small # force_small_media.
    --preview-above # Preview above the text.
    --invert-media # Alias of --preview-above/--caption-above.
    --rich-markdown: path # Send a rich body (Markdown).
    --rich-html: path # Send a rich body (HTML).
    --screenshot # Send a screenshot-taken service notification.
    --suggest # Offer this as a suggested post.
    --price-stars: int # Stars asked for the suggested post.
    --price-ton: int # TON asked for the suggested post.
    --publish-at: string # Requested publication time.
    --wait-slowmode # Wait out slow mode instead of failing.
    --random-id: int # Explicit random_id so a retry is deduplicated.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Send a message to a chat
export extern "tlgr msg send" [
    chat: tlgr-peer # Target chat or user.
    text?: string # Message text; '-' reads stdin.
    --silent # Send without a notification sound.
    --schedule: string # Send later; 'online' means when the recipient is next online.
    --repeat: string@[daily weekly biweekly monthly quarterly halfyearly yearly] # Repeating schedule (Premium).
    --topic: string # Send inside a forum topic.
    --send-as: tlgr-peer # Post as a channel or anonymously.
    --effect: string # Animated message effect (private chats).
    --protect # noforwards: block forwarding and saving.
    --noforwards # noforwards: block forwarding and saving.
    --paid-stars: int # Agree to pay N Stars per message.
    --quick-reply: string # Send through a business quick reply.
    --typing: float # Show a typing action first.
    --typing-auto # Type for a duration estimated from the text length.
    --parse: string@[md html none] # Formatting of TEXT/--caption.
    --entities: string # Explicit entity vector (UTF-16).
    --stdin # Read the body from stdin.
    --reply-to: string # Reply to this message.
    --reply-in: tlgr-peer # Chat --reply-to belongs to.
    --quote: string # Quote this exact substring of the replied message.
    --quote-offset: int # UTF-16 offset of --quote.
    --reply-task: int # Reply to a checklist task id.
    --reply-poll-option: int # Reply to a poll option index.
    --reply-to-story: int # Reply to a story of CHAT.
    --direct-to: tlgr-peer # Answer in a monoforum topic.
    --comment-to: int # Comment on a channel post.
    --clear-draft # Clear the chat draft on send.
    --no-clear-draft # Clear the chat draft on send.
    --split # Split text longer than the limit.
    --split-at: int # Split threshold.
    --as-file # Send the text as a .txt document.
    --filename: string # Filename for --as-file/stdin.
    --file*: string # Attach a file; repeat for an album.
    --caption: string # Caption for the attached media.
    --caption-above # invert_media.
    --spoiler # Hide the media behind a spoiler.
    --ttl: int # Self-destruct timer.
    --sticker: string # Send a sticker.
    --gif: string # Send a GIF/animation.
    --voice: path # Send as a voice note.
    --video-note: path # Send a round video.
    --dice: string # Send an animated dice/darts/slot.
    --contact: tlgr-peer # Send a contact card for a user.
    --contact-phone: string # Contact card phone.
    --contact-first: string # Contact first name.
    --contact-last: string # Contact last name.
    --vcard: path # vCard payload.
    --location: string # Attach a static location.
    --poll: string # Attach a poll.
    --no-preview # Disable the link preview.
    --preview-url: string # Preview this URL.
    --preview-large # force_large_media.
    --preview-small # force_small_media.
    --preview-above # Preview above the text.
    --invert-media # Alias of --preview-above/--caption-above.
    --rich-markdown: path # Send a rich body (Markdown).
    --rich-html: path # Send a rich body (HTML).
    --screenshot # Send a screenshot-taken service notification.
    --suggest # Offer this as a suggested post.
    --price-stars: int # Stars asked for the suggested post.
    --price-ton: int # TON asked for the suggested post.
    --publish-at: string # Requested publication time.
    --wait-slowmode # Wait out slow mode instead of failing.
    --random-id: int # Explicit random_id so a retry is deduplicated.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Send a message to a chat
export extern "tlgr send" [
    chat: tlgr-peer # Target chat or user.
    text?: string # Message text; '-' reads stdin.
    --silent # Send without a notification sound.
    --schedule: string # Send later; 'online' means when the recipient is next online.
    --repeat: string@[daily weekly biweekly monthly quarterly halfyearly yearly] # Repeating schedule (Premium).
    --topic: string # Send inside a forum topic.
    --send-as: tlgr-peer # Post as a channel or anonymously.
    --effect: string # Animated message effect (private chats).
    --protect # noforwards: block forwarding and saving.
    --noforwards # noforwards: block forwarding and saving.
    --paid-stars: int # Agree to pay N Stars per message.
    --quick-reply: string # Send through a business quick reply.
    --typing: float # Show a typing action first.
    --typing-auto # Type for a duration estimated from the text length.
    --parse: string@[md html none] # Formatting of TEXT/--caption.
    --entities: string # Explicit entity vector (UTF-16).
    --stdin # Read the body from stdin.
    --reply-to: string # Reply to this message.
    --reply-in: tlgr-peer # Chat --reply-to belongs to.
    --quote: string # Quote this exact substring of the replied message.
    --quote-offset: int # UTF-16 offset of --quote.
    --reply-task: int # Reply to a checklist task id.
    --reply-poll-option: int # Reply to a poll option index.
    --reply-to-story: int # Reply to a story of CHAT.
    --direct-to: tlgr-peer # Answer in a monoforum topic.
    --comment-to: int # Comment on a channel post.
    --clear-draft # Clear the chat draft on send.
    --no-clear-draft # Clear the chat draft on send.
    --split # Split text longer than the limit.
    --split-at: int # Split threshold.
    --as-file # Send the text as a .txt document.
    --filename: string # Filename for --as-file/stdin.
    --file*: string # Attach a file; repeat for an album.
    --caption: string # Caption for the attached media.
    --caption-above # invert_media.
    --spoiler # Hide the media behind a spoiler.
    --ttl: int # Self-destruct timer.
    --sticker: string # Send a sticker.
    --gif: string # Send a GIF/animation.
    --voice: path # Send as a voice note.
    --video-note: path # Send a round video.
    --dice: string # Send an animated dice/darts/slot.
    --contact: tlgr-peer # Send a contact card for a user.
    --contact-phone: string # Contact card phone.
    --contact-first: string # Contact first name.
    --contact-last: string # Contact last name.
    --vcard: path # vCard payload.
    --location: string # Attach a static location.
    --poll: string # Attach a poll.
    --no-preview # Disable the link preview.
    --preview-url: string # Preview this URL.
    --preview-large # force_large_media.
    --preview-small # force_small_media.
    --preview-above # Preview above the text.
    --invert-media # Alias of --preview-above/--caption-above.
    --rich-markdown: path # Send a rich body (Markdown).
    --rich-html: path # Send a rich body (HTML).
    --screenshot # Send a screenshot-taken service notification.
    --suggest # Offer this as a suggested post.
    --price-stars: int # Stars asked for the suggested post.
    --price-ton: int # TON asked for the suggested post.
    --publish-at: string # Requested publication time.
    --wait-slowmode # Wait out slow mode instead of failing.
    --random-id: int # Explicit random_id so a retry is deduplicated.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Hide sponsored messages for my account or my channel
export extern "tlgr message sponsored hide" [
    state?: string # on = hide ads.
    --chat: tlgr-peer # Disable ads in this channel instead.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# List the sponsored messages a chat would show
export extern "tlgr message sponsored list" [
    chat: tlgr-peer # Channel or bot chat.
    --mark-viewed # Also report the impressions.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Report or click through a sponsored message
export extern "tlgr message sponsored report" [
    chat: tlgr-peer # Chat the ad appeared in.
    random_id: string # Ad id from `sponsored list`.
    --option: string # Report-option key from the menu.
    --click # Report a click instead of a report.
    --media # With --click: the click was on the media.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Approve a suggested post
export extern "tlgr message suggested approve" [
    chat: tlgr-peer # Channel.
    msg_id: string # Suggested post id.
    --publish-at: string # Publish then, not now.
    --price-stars: int # Counter-offer in Stars.
    --price-ton: int # Counter-offer in TON.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Decline a suggested post
export extern "tlgr message suggested deny" [
    chat: tlgr-peer # Channel.
    msg_id: string # Suggested post id.
    --comment: string # Reason sent back to the author.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Change your own pending suggested post
export extern "tlgr message suggested edit" [
    chat: tlgr-peer # Channel.
    msg_id: string # My suggested post.
    --text: string # New text.
    --price-stars: int # New asking price in Stars.
    --price-ton: int # New asking price in TON.
    --publish-at: string # New requested publication time.
    --add-offer # Attach a new offer to an already-sent post.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Summarize a long message with AI
export extern "tlgr message summarize" [
    chat: tlgr-peer # Chat.
    msg_id: string # Message id.
    --lang: string # Summarize into this language.
    --to: string # Summarize into this language.
    --tone: string # Composition tone.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Disable comments on a single channel post
export extern "tlgr message thread disable" [
    chat: tlgr-peer # Channel.
    msg_id: string # Post id.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# List the replies of a thread or the comments under a post
export extern "tlgr message thread list" [
    chat: tlgr-peer # Channel or group.
    root_id: string # Post or thread root.
    --reverse # Oldest first.
    --around: string # Centre on a comment.
    --resolve # Resolve the post into its discussion thread first.
    --no-resolve # Resolve the post into its discussion thread first.
    ...tlgr-page-flags
]

# Delete a composition tone you authored
export extern "tlgr message tone delete" [
    slug: string # Tone I authored.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Show one composition tone and preview it
export extern "tlgr message tone get" [
    slug: string # Tone slug.
    --example: int # Generate N example rewrites.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# List AI composition tones
export extern "tlgr message tone list" [
    --installed # Only tones I installed.
    --mine # Only tones I authored.
    --refresh # Ignore the cached hash.
    ...tlgr-page-flags
]

# Create, edit or install a composition tone
export extern "tlgr message tone set" [
    slug?: string # Existing tone; omit with --new.
    --new # Create a new tone.
    --title: string # Tone title.
    --prompt: string # Tone prompt.
    --emoji-id: int # Custom emoji icon (Premium).
    --credit-me # Show me as the author.
    --install # Install a shared tone.
    --uninstall # Uninstall it.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Transcribe a voice note or round video
export extern "tlgr message transcribe" [
    chat: tlgr-peer # Chat.
    msg_id: string # Voice or round video.
    --rate: string@[good bad] # Rate a transcription already produced.
    --wait # Poll until the transcription is final.
    --no-wait # Poll until the transcription is final.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Translate messages or text into a target language
export extern "tlgr message translate" [
    chat?: tlgr-peer # Chat.
    ...msg_id: string # Message ids.
    --lang: string # Target language code.
    --to: string # Target language code.
    --text: string # Translate this text instead.
    --rich # Translate a layer-229 rich body.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Unpin one message or every pinned message
export extern "tlgr message unpin" [
    chat: tlgr-peer # Chat.
    msg_id?: string # Message id; omit with --all.
    --all # Unpin everything.
    --topic: string # Only this forum topic.
    --direct-to: tlgr-peer # Only this monoforum topic.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Views and forwards counters for channel posts
export extern "tlgr message view get" [
    chat: tlgr-peer # Channel.
    ...msg_id: string # Post ids or ranges.
    --increment # Actually register a view (off by default).
    --listened-seconds: int # Report real audio playback seconds.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# List Telegram data centres and their endpoints
export extern "tlgr net dc list" [
    --ipv6 # Only IPv6 endpoints.
    --media-only # Only media endpoints.
    --cdn # Only CDN endpoints.
    --test # List the test data centres instead of production.
    --resolve # Fetch the config over DNS/HTTPS when every DC is unreachable.
    ...tlgr-page-flags
]

# Ask the server which data centre is nearest
export extern "tlgr net dc nearest" [
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Measure round-trip latency to the current data centre
export extern "tlgr net ping" [
    --probes: int
    --via: string@[nearest-dc get-state] # Which RPC to time.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Show the connection: DC, transport, proxy, latency, layer, clock offset
export extern "tlgr net status" [
    --ping # Measure latency as part of it.
    --no-ping # Measure latency as part of it.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Report bytes sent/received and requests per account
export extern "tlgr net usage get" [
    --reset # Zero the counters after reporting.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Drop per-chat notification overrides so the chats follow their scope default
export extern "tlgr notify exception clear" [
    ...chat: tlgr-peer # Chats to reset.
    --every # Clear every exception in --scope.
    --scope: string # Scope for --every.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# List chats whose notification settings differ from their scope default
export extern "tlgr notify exception list" [
    --scope: string # private | groups | channels.
    --compare-sound # Count a differing sound as an exception.
    --compare-stories # Count differing story settings as an exception.
    ...tlgr-page-flags
]

# Read notification settings for a scope, chat, topic, reactions or contact-joined
export extern "tlgr notify get" [
    target: string # private | groups | channels | stories | reactions | contact-joined | <chat>
    --topic: int # A forum topic id.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Reset every notification setting (scopes and per-chat) to Telegram's defaults
export extern "tlgr notify reset" [
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# List saved notification sounds
export extern "tlgr notify ringtone list" [
    ...tlgr-page-flags
]

# Upload a notification sound, save a voice message as one, or remove one
export extern "tlgr notify ringtone set" [
    file?: path # MP3 or OGG/OPUS to upload.
    --from-message: string # Save a voice message as a ringtone.
    --remove: string # Document id of a saved ringtone.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Change notification settings for a scope, chat, topic, reactions or contact-joined
export extern "tlgr notify set" [
    target: string # private | groups | channels | stories | reactions | contact-joined | <chat>
    --mute: string # Mute for this long, or 'forever'.
    --unmute # Unmute (mute_until = 0).
    --preview: string # Message text in notifications.
    --sound: string # default | none | local:<title> | ringtone:<id>.
    --topic: int # A forum topic id.
    --stories-mute: string # Mute this peer's stories.
    --stories-hide-sender: string # Hide the author on story alerts.
    --stories-sound: string # Sound for story alerts.
    --messages: string # reactions: contacts|all|off for message reactions.
    --stories: string # reactions: story-reaction alerts.
    --poll-votes: string # reactions: poll-vote alerts.
    --on # contact-joined: enable the notification.
    --off # contact-joined: disable the notification.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Authorize a service with Telegram Passport (not supported: see the help)
export extern "tlgr passport authorize" [
    bot: tlgr-peer # The service's bot.
    --password-env: string@env # Read password from this environment variable
    --password-stdin # Read password from standard input
    --password-file: path # Read password from this file
    --scope: string # Scope JSON from the service.
    --public-key: path # The service's RSA key (PEM).
    --values: string # Which stored value satisfies each type.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Delete stored Passport documents
export extern "tlgr passport delete" [
    ...type_arg: string # Document types to delete.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Show what a service is asking for through Telegram Passport
export extern "tlgr passport form get" [
    bot?: tlgr-peer # The service's bot.
    --scope: string # Scope JSON from the link.
    --public-key: path # The service's RSA key (PEM).
    --nonce: string # Nonce from the request.
    --country-language: string # Only look up a country's native-name tag.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# List the Telegram Passport documents stored on my account
export extern "tlgr passport list" [
    --type*: string # Restrict to these document types (repeatable).
    --decrypt # Attempt to decrypt the values (needs the crypto stack).
    ...tlgr-page-flags
]

# Verify an extra phone number or email
export extern "tlgr passport verify" [
    --phone: string # Phone number to verify.
    --email: string # Email address to verify.
    --code: string # Code that arrived; omit to request one.
    --code-hash: string # The hash the first call returned (--phone only).
    --purpose: string@[passport login-setup login-change] # EmailVerifyPurpose.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Look up the issuing bank of a card BIN
export extern "tlgr payment card get" [
    number: string # Card number or BIN.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Read an invoice's checkout form without paying
export extern "tlgr payment form get" [
    --message: string # Invoice message with a Pay button.
    --slug: string # Invoice deep-link slug.
    --stars: int # Stars top-up form for N Stars.
    --chat-invite: string # Star-subscription invite hash.
    --business-transfer: string # Business → bot Stars transfer.
    --theme: path # JSON theme params.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Clear my saved shipping information and saved cards
export extern "tlgr payment info delete" [
    --credentials # Forget saved cards.
    --info # Forget saved shipping/contact info.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Show my saved order information and saved cards
export extern "tlgr payment info get" [
    --clear # Clear the selected parts.
    --credentials # Select saved cards.
    --shipping # Select saved shipping info.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Create an invoice deep link
export extern "tlgr payment invoice export" [
    --title: string # Invoice title.
    --description: string # Invoice description.
    --currency: string # ISO currency, or XTR for Stars.
    --prices: string # Price components.
    --payload: string # Opaque bot payload.
    --provider: string # Payment provider token (fiat).
    --provider-data: string # Provider JSON.
    --photo: string # Invoice photo URL.
    --subscription-period: string # Recurring period (Stars only).
    --tip-max: int # Maximum tip the buyer may add.
    --suggested-tips: string # Suggested tip amounts.
    --need*: string # name|phone|email|shipping (repeatable).
    --flexible # Price depends on the shipping option.
    --recurring-terms: string # Terms URL for a recurring one.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Send an invoice message to a user
export extern "tlgr payment invoice send" [
    user: tlgr-peer # Recipient (private only).
    --title: string # Invoice title.
    --description: string # Invoice description.
    --currency: string # ISO currency, or XTR for Stars.
    --prices: string # Price components.
    --payload: string # Opaque bot payload.
    --provider: string # Payment provider token (fiat).
    --provider-data: string # Provider JSON.
    --photo: string # Invoice photo URL.
    --extended-media: path # Paid media behind the invoice.
    --need*: string # name|phone|email|shipping (repeatable).
    --flexible # Price depends on the shipping option.
    --silent # Send without a notification.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Show a payment receipt
export extern "tlgr payment receipt get" [
    chat: tlgr-peer # Chat holding the service message.
    msg_id: string # Service message id.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# List my Telegram Star subscriptions
export extern "tlgr payment subscription list" [
    --missing-balance # Only ones that will lapse for lack of Stars.
    ...tlgr-page-flags
]

# Turn a Star subscription's auto-renewal on or off
export extern "tlgr payment subscription set" [
    subscription_id?: string # My subscription id.
    --auto-renew: string@[on off] # Resume or cancel auto-renewal.
    --user: tlgr-peer # Bot side: the subscriber.
    --charge-id: string # Bot side: provider charge id.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Stop a poll so the results are final
export extern "tlgr poll close" [
    chat: tlgr-peer # Chat.
    msg_id: string # Poll message id.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Create a poll or quiz with every option the GUI exposes
export extern "tlgr poll create" [
    chat: tlgr-peer # Where to post it.
    question: string # The question.
    ...options: string # Answers, in order.
    --silent # Send without a notification sound.
    --schedule: string # Send later; 'online' means when the recipient is next online.
    --repeat: string@[daily weekly biweekly monthly quarterly halfyearly yearly] # Repeating schedule (Premium).
    --topic: string # Send inside a forum topic.
    --send-as: tlgr-peer # Post as a channel or anonymously.
    --effect: string # Animated message effect (private chats).
    --protect # noforwards: block forwarding and saving.
    --noforwards # noforwards: block forwarding and saving.
    --paid-stars: int # Agree to pay N Stars per message.
    --quick-reply: string # Send through a business quick reply.
    --typing: float # Show a typing action first.
    --typing-auto # Type for a duration estimated from the text length.
    --description: string # Poll description (layer 229).
    --multiple # Allow multiple answers.
    --public-voters # Everyone can see who voted.
    --quiz # Quiz mode.
    --correct: int # Correct option index (quiz).
    --explanation: string # Quiz solution text.
    --explanation-file: path # Media on the solution.
    --no-revote # Disallow changing a vote.
    --allow-adding-options # Voters may add answers (open answers).
    --shuffle # Shuffle answer order per viewer.
    --subscribers-only # Only channel subscribers may vote.
    --countries: string # Restrict voting to these.
    --duration: string # Auto-close after this long.
    --close-at: string # Auto-close then.
    --hide-results # Hide results until the poll closes.
    --media: string # Media attached to the poll.
    --option-media*: string # Media on one answer.
    --parse: string@[none markdown md html] # md|html|none for every text.
    --reply-to: string # Reply to this message.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Poll state and results, with the reason voting is blocked
export extern "tlgr poll get" [
    chat: tlgr-peer # Chat.
    msg_id: string # Poll message id.
    --hash: int # Last seen poll hash for a cheap not-modified reply.
    --with-recent-voters # Resolve the recent-voter peers.
    --follow # Wait for the poll to close, then report.
    --interval: string # Refresh interval for --follow.
    --follow-for: string # Give up following after this long.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Add an answer to an open-answer poll
export extern "tlgr poll option add" [
    chat: tlgr-peer # Chat.
    msg_id: string # Poll message id.
    text: string # The answer to add.
    --media: path # Media on the new option.
    --parse: string@[none markdown md html] # md|html|none.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Delete an answer from an open-answer poll
export extern "tlgr poll option remove" [
    chat: tlgr-peer # Chat.
    msg_id: string # Poll message id.
    option: int # Option index to delete.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Poll vote statistics graph (channel admins)
export extern "tlgr poll stats get" [
    chat: tlgr-peer # Channel.
    msg_id: string # Poll message id.
    --dark # Dark-theme graph.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Polls in a chat with votes I have not read yet
export extern "tlgr poll unread list" [
    chat: tlgr-peer # Chat.
    --topic: string # Only this forum topic.
    --read-all # Mark every poll vote as read.
    ...tlgr-page-flags
]

# Vote in a poll, or retract your vote
export extern "tlgr poll vote" [
    chat: tlgr-peer # Chat.
    msg_id: string # Poll message id.
    ...options: int # Option indices.
    --retract # Retract the vote (empty vector).
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Who voted, per option (public polls)
export extern "tlgr poll voter list" [
    chat: tlgr-peer # Chat.
    msg_id: string # Poll message id.
    --option: int # Only this option index.
    ...tlgr-page-flags
]

# My boost slots, or the boosts applied to a channel I administer
export extern "tlgr premium boost list" [
    channel?: tlgr-peer # Omit for my own slots.
    --gifts # Only gift and giveaway boosts.
    --of-user: tlgr-peer # Narrow to one booster.
    ...tlgr-page-flags
]

# Premium features, promo text and the default/premium limit table
export extern "tlgr premium feature list" [
    --limits # Only the *_limit_default/_premium table.
    --boost-levels # The boost-level unlock table from appConfig.
    --channel: tlgr-peer # Show this channel's boost level.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Premium gift price options (Stars and fiat), for a user or a channel giveaway
export extern "tlgr premium gift list" [
    --boost-peer: tlgr-peer # Options tied to boosting a channel.
    --single # Only options for a single recipient.
    --all-options # Only options for a single recipient.
    ...tlgr-page-flags
]

# Price gifting Telegram Premium to a user (tlgr reads the form, never signs it)
export extern "tlgr premium gift send" [
    user: tlgr-peer # Who to gift Premium to.
    --months: int # Subscription length.
    --message: string # Note attached to the gift.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Check a Premium gift code, and optionally redeem it
export extern "tlgr premium giftcode get" [
    slug: string # The gift code, or a t.me/giftcode link.
    --redeem # Apply the code to this account (free).
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# My Telegram Premium status (and how to buy it, which tlgr never does)
export extern "tlgr premium status" [
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# List blocked users (and the separate story-only block list)
export extern "tlgr privacy blocked list" [
    --stories # The 'blocked from my stories' list instead.
    ...tlgr-page-flags
]

# Block or unblock a user or bot (also the story-only block list)
export extern "tlgr privacy blocked set" [
    ...peer: tlgr-peer # Who to block.
    --unblock # Remove the block instead of adding it.
    --stories # Only block them from seeing my stories.
    --replace-with: string # Replace the whole list at once.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Read one privacy setting, or all of them
export extern "tlgr privacy get" [
    key?: string # One key; omit for every key.
    --resolve # Resolve exception ids to names.
    --no-resolve # Resolve exception ids to names.
    ...tlgr-page-flags
]

# Read the global privacy settings (read time, archiving, paid messages, gifts)
export extern "tlgr privacy global get" [
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Change global privacy settings (one flag at a time; tlgr read-modify-writes)
export extern "tlgr privacy global set" [
    --hide-read-marks: string # Hide when I read messages.
    --archive-new-noncontacts: string # Archive+mute unknown senders.
    --require-premium-to-message: string # Premium non-contacts only.
    --paid-messages-price: int # Stars per message; 0 turns it off.
    --keep-archived-unmuted: string # Unmuted archived chats stay put.
    --keep-archived-folders: string # Folder chats stay archived.
    --display-gifts-button: string # Gift button in private chats.
    --disallow-gifts: string # Gift categories to refuse.
    --allow-gifts: string # Gift categories to accept again.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Stars earned from paid messages sent by a user
export extern "tlgr privacy revenue get" [
    user: tlgr-peer # Who paid me.
    --parent-peer: string # Business or channel parent peer.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Change a privacy setting: a base rule plus optional exception lists
export extern "tlgr privacy set" [
    key: string # The privacy key to change.
    rule?: string # everybody|contacts|close-friends|nobody…
    --allow: string # Replace the 'always allow' list.
    --disallow: string # Replace the 'never allow' list.
    --add-allow: string # Append to the allow list.
    --add-disallow: string # Append to the deny list.
    --remove: string # Drop these from both lists.
    --clear-exceptions # Send only the base rule.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# List public channels I administer that can be shown on my profile
export extern "tlgr profile channel list" [
    ...tlgr-page-flags
]

# List the name and profile colour palettes
export extern "tlgr profile color list" [
    --profile # Profile-page palettes instead of name/message palettes.
    --emojis # Also list the default background emojis.
    ...tlgr-page-flags
]

# Set my message accent colour, profile colour, or a collectible palette
export extern "tlgr profile color set" [
    color: string # Palette id, collectible:<slug|id>, or 'none'.
    --profile # Change the profile-page colour, not the message colour.
    --emoji: string # Background custom-emoji document id.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Show my own profile (bio, birthday, business, gifts and colours included)
export extern "tlgr profile get" [
    --full # Also fetch users.getFullUser (bio, birthday, counters).
    --no-full # Also fetch users.getFullUser (bio, birthday, counters).
    --refresh # Force the userFull fetch even with --no-full.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# My public link and QR code, and Fragment details for a username or phone
export extern "tlgr profile link" [
    target?: string # @username or +888…; default me.
    --qr # Render a unicode-block QR of the link.
    --out: path # Write a PNG QR instead.
    --collectible # Fetch Fragment purchase date and price.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# List the music shown on a profile
export extern "tlgr profile music list" [
    --user: tlgr-peer # Whose profile music (default: me).
    ...tlgr-page-flags
]

# Delete profile photos
export extern "tlgr profile photo delete" [
    ...photo_id: string # Photos to delete.
    --current # Delete the current photo; the previous one is promoted.
    --every # Delete every profile photo.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# List (and optionally download) my profile photos
export extern "tlgr profile photo list" [
    --download: path # Download the listed photos here.
    ...tlgr-page-flags
]

# Set my profile photo from a file, a video, an older photo or a custom emoji
export extern "tlgr profile photo set" [
    file?: path # Image or video to upload.
    --video # Treat the file as an animated avatar.
    --start-ts: float # Cover frame of a video avatar.
    --photo-id: string # Re-use a photo from `photo list`.
    --emoji: string # Build the avatar from a custom emoji.
    --colors: string # Background gradient for --emoji.
    --sticker-set: string # Sticker markup instead of a custom emoji.
    --fallback # Set the public fallback photo instead of the main one.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Go online or offline (account.updateStatus)
export extern "tlgr profile presence set" [
    state: string # online or offline.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Browse emoji-status suggestions (recent, default, themed groups, collectibles)
export extern "tlgr profile status list" [
    --recent # Recently used statuses.
    --default # Telegram's default set.
    --collectible # Collectible gift statuses you may wear.
    --groups # The category chips.
    --clear-recent # Clear the recent list.
    ...tlgr-page-flags
]

# Set or clear my emoji status (including a collectible gift)
export extern "tlgr profile status set" [
    emoji?: string # Document id, collectible:<id>, or 'none'.
    --until: string # Expire the status.
    --clear # Remove the status.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Edit my profile: names, bio, birthday, personal channel, photo
export extern "tlgr profile update" [
    --first-name: string # First name.
    --last-name: string # Last name ('' clears it).
    --bio: string # About text.
    --birthday: string # DD-MM, DD-MM-YYYY, or 'none'.
    --channel: string # Personal channel to show; 'none' unlinks.
    --photo: path # Shortcut for photo set.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# List my usernames, including Fragment collectibles
export extern "tlgr profile username list" [
    ...tlgr-page-flags
]

# Set, check, clear, activate/deactivate or reorder my usernames
export extern "tlgr profile username set" [
    name?: string # The username to act on.
    --check # Only test availability.
    --clear # Remove the main username.
    --on # Activate a collectible username.
    --off # Deactivate a collectible username.
    --order: string # Comma-separated: every active username, in order.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Upload/install my chat wallpaper, or reset the saved wallpaper list
export extern "tlgr profile wallpaper set" [
    source_arg?: string # Image file, or a wallpaper slug.
    --blur # wallPaperSettings.blur.
    --motion # wallPaperSettings.motion.
    --intensity: int # Pattern intensity.
    --colors: string # Up to four gradient colours.
    --for-chat # Upload it for use as a per-chat wallpaper.
    --save # Only add it to the saved list, do not install it.
    --reset # Wipe the saved wallpaper list.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Save a proxy
export extern "tlgr proxy add" [
    link?: string # tg://proxy?… or https://t.me/proxy?…
    --type: string@[socks5 http mtproxy] # Proxy kind.
    --host: string
    --port: int
    --user: string # SOCKS5/HTTP username.
    --password-env: string@env # Read password from this environment variable
    --password-stdin # Read password from standard input
    --password-file: path # Read password from this file
    --secret-env: string@env # Read secret from this environment variable
    --secret-stdin # Read secret from standard input
    --secret-file: path # Read secret from this file
    --name: string
    --rdns # Resolve hostnames through the proxy.
    --no-rdns # Resolve hostnames through the proxy.
    --set # Make it the active proxy immediately (reconnects).
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Print a saved proxy as a shareable tg:// link
export extern "tlgr proxy link" [
    id: string
    --form: string@[tg "t.me"] # Link flavour.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# List saved proxies
export extern "tlgr proxy list" [
    --type: string@[socks5 http mtproxy] # Filter by kind.
    --active-only # Only the proxy currently in use.
    ...tlgr-page-flags
]

# Delete a saved proxy
export extern "tlgr proxy remove" [
    id: string
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Choose the proxy the daemon connects through
export extern "tlgr proxy set" [
    id: string # A saved id, `none` for a direct connection, or `system`.
    --reconnect # Reconnect now rather than on the next start.
    --no-reconnect # Reconnect now rather than on the next start.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Probe a proxy and measure its latency
export extern "tlgr proxy test" [
    id?: string
    --every # Test every saved proxy.
    --probe-timeout: int
    --reorder # Rewrite the failover order by measured latency.
    ...tlgr-page-flags
]

# React to a message with one or more unicode or custom emoji
export extern "tlgr reaction add" [
    chat: tlgr-peer # Chat.
    msg_id: string # Message id or link.
    ...emoji: string # Reactions; omit to clear them all.
    --custom*: int # Custom (Premium) emoji id; repeatable.
    --big # Play the big animation.
    --recent # Remember it as recently used.
    --replace # Send exactly this set instead of adding to mine.
    --send-as: tlgr-peer # Paid reactions only.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# React to a message with one or more unicode or custom emoji
export extern "tlgr message react" [
    chat: tlgr-peer # Chat.
    msg_id: string # Message id or link.
    ...emoji: string # Reactions; omit to clear them all.
    --custom*: int # Custom (Premium) emoji id; repeatable.
    --big # Play the big animation.
    --recent # Remember it as recently used.
    --replace # Send exactly this set instead of adding to mine.
    --send-as: tlgr-peer # Paid reactions only.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# React to a message with one or more unicode or custom emoji
export extern "tlgr msg react" [
    chat: tlgr-peer # Chat.
    msg_id: string # Message id or link.
    ...emoji: string # Reactions; omit to clear them all.
    --custom*: int # Custom (Premium) emoji id; repeatable.
    --big # Play the big animation.
    --recent # Remember it as recently used.
    --replace # Send exactly this set instead of adding to mine.
    --send-as: tlgr-peer # Paid reactions only.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# The reaction catalogue: standard, featured, or my recently used
export extern "tlgr reaction catalog" [
    --top # Featured / top reactions.
    --recent # My recently used reactions.
    --forget # Clear the recently-used list.
    --refresh # Ignore the cached hash.
    ...tlgr-page-flags
]

# Which reactions a chat (or one message) allows
export extern "tlgr reaction chat get" [
    chat: tlgr-peer # Chat.
    --msg-id: string # Narrow to one message.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Restrict which reactions a chat allows, cap them, enable Star reactions
export extern "tlgr reaction chat set" [
    chat: tlgr-peer # Chat.
    --every # Allow every reaction.
    --none # Disable reactions.
    --some: string # Allow exactly this set.
    --allow-custom # Allow custom-emoji reactions.
    --max-unique: int # Cap unique reactions per message.
    --paid: string@[on off] # Star (paid) reactions on a channel.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Show the quick (double-tap) reaction
export extern "tlgr reaction default get" [
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Set the quick (double-tap) reaction
export extern "tlgr reaction default set" [
    emoji?: string # The reaction to make default.
    --custom: int # Use a custom emoji (Premium).
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Reaction counts on one or many messages
export extern "tlgr reaction list" [
    chat: tlgr-peer # Chat.
    ...msg_id: string # One or more message ids.
    --top-senders # Include the Star-reaction leaderboard.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Send a Star (paid) reaction to a channel post
export extern "tlgr reaction pay" [
    chat: tlgr-peer # Channel.
    msg_id: string # Post id.
    --stars: int # How many Stars to send.
    --anonymous # Hide my name on the leaderboard.
    --send-as: tlgr-peer # Pay as my channel.
    --senders # List the peers I may pay as, instead of paying.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Default privacy of my paid reactions
export extern "tlgr reaction privacy get" [
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Change the privacy of paid reactions, including ones already sent
export extern "tlgr reaction privacy set" [
    mode: string # default | anonymous | peer.
    --chat: tlgr-peer # The post's chat.
    --msg-id: string # The post itself.
    --send-as: tlgr-peer # Attribute them to this channel.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Delete a member's reactions on one message or across a chat
export extern "tlgr reaction purge" [
    chat: tlgr-peer # Chat.
    user: tlgr-peer # Whose reactions.
    --msg: string # Only this message.
    --every # Every reaction this member left in the chat.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Remove one of my reactions, or all of them
export extern "tlgr reaction remove" [
    chat: tlgr-peer # Chat.
    msg_id: string # Message id or link.
    emoji?: string # Which one; omit for all of mine.
    --custom: int # Remove this custom-emoji reaction.
    --every # Remove every reaction of mine.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Report a reaction, optionally blocking the member who left it
export extern "tlgr reaction report" [
    chat: tlgr-peer # Chat.
    msg_id: string # The post.
    user: tlgr-peer # Who reacted.
    --ban # Also block them from replying.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Saved Messages reaction tags (and the suggested ones)
export extern "tlgr reaction tag list" [
    --peer: tlgr-peer # Tags used inside one saved dialog.
    --suggested # Default/suggested tag reactions.
    --refresh # Ignore the cached hash.
    --rename: string # Name or rename a tag.
    --clear-title: string # Drop a tag's name.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Name or rename a Saved Messages tag
export extern "tlgr reaction tag set" [
    emoji: string # The tag reaction.
    title?: string # The name to give it.
    --custom: int # A custom-emoji tag.
    --clear # Remove the name.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Unread reactions in a chat, and optionally mark them read
export extern "tlgr reaction unread list" [
    chat: tlgr-peer # Chat.
    --topic: string # Only this forum topic.
    --direct-to: tlgr-peer # Only this monoforum topic.
    --read-all # Mark every unread reaction as read.
    ...tlgr-page-flags
]

# Who reacted to a message, per emoji
export extern "tlgr reaction user list" [
    chat: tlgr-peer # Chat.
    msg_id: string # Message id.
    --emoji: string # Only this reaction.
    --custom: int # Only this custom-emoji reaction.
    ...tlgr-page-flags
]

# Inspect, refresh or purge the local peer database
export extern "tlgr resolve cache get" [
    --type: string@[user bot group channel] # Only entries of this kind.
    --refresh*: tlgr-peer # Re-fetch these peers.
    --purge # Drop cached entries (never the session auth key).
    --stale: string # Only entries older than this.
    ...tlgr-page-flags
]

# Normalise any t.me / tg:// link into a typed JSON object
export extern "tlgr resolve link" [
    url: string # Any t.me / tg:// link, or a bare slug.
    --no-network # Classify from the URL only; resolve nothing.
    --open # Perform the follow-up read for the classified kind.
    --draft: tlgr-peer # Save the carried text as a draft here.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Resolve any peer reference to a normalised peer object
export extern "tlgr resolve peer" [
    ...ref: string # @username, id, marked id, +phone, link, me.
    --from-chat: tlgr-peer # Context chat for a `min` peer.
    --from-message: string # Message id in --from-chat.
    --ids: string@[mtproto botapi] # Also emit the id in the other id space.
    --cache-only # Never hit the network.
    ...tlgr-page-flags
]

# Resolve a phone number to a user without adding a contact
export extern "tlgr resolve phone" [
    phone: string # +countrycode number.
    --offline # Format and validate only; perform no RPC.
    --countries # Dump the country/prefix/format table.
    --lang: string # Language for the table.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Resolve a public @username to a peer
export extern "tlgr resolve username" [
    username: string # With or without the @.
    --referer: string # Attribute the resolution to a referrer.
    --type: string@[user bot group channel] # Fail unless the result is of this kind.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Search messages across every chat
export extern "tlgr search global" [
    query?: string # What to look for.
    --type: string # Media filter, as `message search`.
    --only: string@[user group channel] # Scope to one kind of chat.
    --community: tlgr-peer # Scope to one community (layer 229).
    --folder: int # Scope to a chat folder.
    --archived # Search the archive folder.
    --since: string # Only after this time.
    --until: string # Only before this time.
    --missed # With --type call: only missed calls.
    --sent-media # Search my own recently sent documents instead.
    ...tlgr-page-flags
]

# Search a hashtag or cashtag, in a chat or across public posts
export extern "tlgr search hashtag" [
    tag?: string # The hashtag or cashtag.
    --chat: tlgr-peer # Search this chat only.
    --public # Global public-post search (channels.searchPosts).
    --stories # Search public stories instead.
    --recent # List recently searched hashtags instead of searching.
    --forget: string # Remove a recent hashtag, or all.
    ...tlgr-page-flags
]

# Full-text search across all public channel posts
export extern "tlgr search post" [
    query: string # What to look for.
    --quota # Report the free searches left and the Star price.
    --pay-stars: int # Agree to spend N Stars on this search.
    ...tlgr-page-flags
]

# Save-to-gallery rules for incoming media (per scope or per chat)
export extern "tlgr settings autosave set" [
    --scope: string # users | chats | broadcasts.
    --peer: string # Set an exception for one chat instead.
    --photos: string # Auto-save photos.
    --videos: string # Auto-save videos.
    --max-size: string # Largest video to auto-save (100M).
    --clear-exceptions # Drop every per-chat exception.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Read cloud-synced account settings (one key or all of them)
export extern "tlgr settings get" [
    key?: string # One key; omit for every key.
    --peer: string # Target peer for per-peer keys.
    ...tlgr-page-flags
]

# List interface languages available on the server
export extern "tlgr settings language list" [
    --pack: string # lang_pack id (android/tdesktop/ios; '' generic).
    --code: string # Fetch one language, custom slugs included.
    ...tlgr-page-flags
]

# Change a cloud-synced account setting
export extern "tlgr settings set" [
    key: string # The setting to change.
    ...value: string # Value(s) for the key.
    --apply-to-existing # auto-delete: rewrite every chat's TTL too.
    --peer: string # Target peer for per-peer keys.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Publish or edit a cloud theme you own
export extern "tlgr settings theme create" [
    title?: string # Theme title.
    --slug: string # Public slug; an existing one edits it.
    --file: path # Theme file to upload.
    --base: string # classic | day | night | tinted | arctic.
    --accent: string # Accent colour, #RRGGBB.
    --outbox-accent: string # Outgoing accent colour.
    --message-colors: string # Message gradient colours.
    --wallpaper: string # Wallpaper for the theme settings.
    --dark # Mark the settings vector as the dark variant.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Install / save / remove a cloud theme for this account
export extern "tlgr settings theme install" [
    slug: string # The theme to install or save.
    --dark # Install it as the dark theme.
    --save # Also add it to the saved list.
    --no-save # Also add it to the saved list.
    --remove # Remove it from the saved list instead.
    --format: string # Theming engine identifier.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# List cloud themes (installed, one by slug, or the collectible-gift themes)
export extern "tlgr settings theme list" [
    --slug: string # One theme (a t.me/addtheme link works).
    --gift # Collectible-gift chat themes instead.
    --format: string # Theming engine identifier.
    ...tlgr-page-flags
]

# Remove a per-peer/per-URL exception or a single suggestion
export extern "tlgr settings unset" [
    key: string # top-peers | browser-exception | autosave | saved-tag.
    value?: string # Peer, URL or emoji to forget.
    --category: string # top-peers: which rating to reset.
    --every # Clear every exception for that key.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# My Telegram Stars balance (and the TON balance with --ton)
export extern "tlgr stars balance get" [
    --ton # The TON balance instead (amounts are nanotons).
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Star rating badge (level and progress)
export extern "tlgr stars rating get" [
    --user: tlgr-peer # Whose rating (default: me).
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Star / ad revenue statistics for a channel or bot I own
export extern "tlgr stars revenue get" [
    chat: tlgr-peer # A channel or bot I own.
    --ton # TON revenue instead of Stars.
    --dark # Dark-theme graph tokens.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# My Star subscriptions
export extern "tlgr stars subscription list" [
    --missing-balance # Only the ones about to lapse for want of Stars.
    ...tlgr-page-flags
]

# Report whether a lapsed Star subscription can be re-joined (tlgr does not charge)
export extern "tlgr stars subscription refulfill" [
    id: string # The subscription id.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Star (or TON) transaction history
export extern "tlgr stars transaction list" [
    --in # Incoming only.
    --out # Outgoing only.
    --ton # The TON ledger instead of the Stars one.
    --peer: tlgr-peer # Transactions with one bot or channel.
    --subscription: string # Only one subscription's charges.
    --ascending # Oldest first.
    --id: string # Fetch specific transactions by id.
    ...tlgr-page-flags
]

# Get the Fragment URL for withdrawing revenue, or for buying ads with Stars
export extern "tlgr stars url get" [
    chat: tlgr-peer # The channel or bot.
    --password-env: string@env # Read password from this environment variable
    --password-stdin # Read password from standard input
    --password-file: path # Read password from this file
    --ads # The ads-account URL instead of a withdrawal URL.
    --amount: int # Amount to withdraw.
    --ton # Withdraw TON instead of Stars.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Add a sticker to favourites
export extern "tlgr sticker fave add" [
    ...sticker: string # <set>/<index> or <set>/<emoji>.
    --from-message: string # Take the sticker from this message.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Favourite stickers
export extern "tlgr sticker fave list" [
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Remove a sticker from favourites
export extern "tlgr sticker fave remove" [
    ...sticker: string # <set>/<index> or <set>/<emoji>.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Add or replace a sticker in a pack you created
export extern "tlgr sticker pack add" [
    pack: string # A pack you created.
    file?: path # Sticker file.
    --emoji: string # Emoji for the new sticker.
    --keywords*: string # Search keywords.
    --mask: string # Mask placement.
    --position: int # Insert at this 0-based position.
    --replace: string # Replace this sticker instead.
    --file-id: string # Use media already on Telegram.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Create your own sticker, mask or custom-emoji pack
export extern "tlgr sticker pack create" [
    short_name?: string # URL name; omit to have one suggested.
    --title: string # Display title.
    --type: string@[sticker mask emoji] # Pack kind.
    --add*: string # A sticker to seed the pack with.
    --manifest: path # JSON manifest of files and emoji.
    --convert # Convert inputs to the required format first.
    --no-convert # Convert inputs to the required format first.
    --thumb: path # Pack thumbnail.
    --text-color # Emoji packs: render in the message text colour.
    --software: string # Creating-software tag.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Delete a pack you created
export extern "tlgr sticker pack delete" [
    pack: string # A pack you created.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Change a pack's title or thumbnail, or one sticker's emoji, keywords or position
export extern "tlgr sticker pack edit" [
    pack: string # A pack you created.
    --title: string # New display title.
    --thumb: path # New pack thumbnail.
    --thumb-sticker: string # Use a pack sticker as thumb.
    --no-thumb # Drop the custom thumbnail.
    --sticker: string # Select one sticker in the pack.
    --emoji: string # New emoji for --sticker.
    --keywords*: string # New keywords for --sticker.
    --mask: string # Mask placement for --sticker.
    --position: int # Move --sticker to this position.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Sticker sets you created
export extern "tlgr sticker pack list" [
    ...tlgr-page-flags
]

# Remove a sticker from a pack you created
export extern "tlgr sticker pack remove" [
    pack: string # A pack you created.
    ...sticker: string # Index, emoji or <set>/<index>.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Recently used stickers
export extern "tlgr sticker recent list" [
    --masks # The recently used masks list instead.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Forget one recent sticker, or clear the list
export extern "tlgr sticker recent remove" [
    ...sticker: string # <set>/<index> or <set>/<emoji>.
    --masks # Operate on the recent masks list.
    --all # Clear the whole list.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Search individual stickers by words or emoji
export extern "tlgr sticker search" [
    query?: string # Free text, or an emoji.
    --emoji*: string # Emoji to match (repeatable).
    --custom # Search custom emoji documents instead of stickers.
    --lang*: string # Language codes.
    --source: string@[server installed all] # Where to look.
    --special: string@[greeting premium] # Fetch a server special list.
    ...tlgr-page-flags
]

# Install a sticker, mask or emoji set
export extern "tlgr sticker set add" [
    ...set: string # Short names, links or <id>:<hash>.
    --archived # Install straight into the archived shelf.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Move installed sets to the archived shelf
export extern "tlgr sticker set archive" [
    ...set: string # Sets to archive.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# One sticker set with all its stickers, emoji map and keywords
export extern "tlgr sticker set get" [
    set?: string # Short name, t.me link, or <id>:<hash>.
    --from-message: string # Take the set from a message's sticker.
    --system: string # A system set: dice:EMOJI, animated-emoji, topic-icons, default-statuses…
    --download: path # Download every sticker into here.
    --thumb # Also download the set thumbnail.
    --effects # Also download premium effect videos.
    --convert: string@[png json none] # Post-process downloads: TGS to Lottie JSON.
    --link # Print only the shareable set link.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Installed, archived or featured sticker, mask or emoji sets
export extern "tlgr sticker set list" [
    --type: string@[sticker mask emoji] # Which library.
    --archived # The archived shelf.
    --featured # The trending shelf.
    --old-featured # The long tail behind the trending shelf.
    --mark-read # With --featured: clear the unread badge.
    --unread-only # With --featured: only sets still badged.
    ...tlgr-page-flags
]

# Uninstall a sticker, mask or emoji set
export extern "tlgr sticker set remove" [
    ...set: string # Sets to uninstall.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Set the order of the installed sets
export extern "tlgr sticker set reorder" [
    ...set: string # Full desired order.
    --type: string@[sticker mask emoji] # Which library's order to write.
    --top: string # Move just this set to the front.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Search public sticker or emoji sets by name
export extern "tlgr sticker set search" [
    query: string # Text to find.
    --type: string@[sticker emoji] # Which catalogue.
    --exclude-featured # Skip sets already on the trending shelf.
    ...tlgr-page-flags
]

# Restore archived sets to the panel
export extern "tlgr sticker set unarchive" [
    ...set: string # Sets to restore.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Create a story album
export extern "tlgr story album create" [
    chat: tlgr-peer # Whose profile.
    title: string # Album title (1-12 characters).
    --story*: int # Story to put in it. Repeatable.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Delete an album (the stories stay)
export extern "tlgr story album delete" [
    chat: tlgr-peer # Whose profile.
    album_id: int # Album id.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Rename an album, add/remove stories, or reorder the stories inside it
export extern "tlgr story album edit" [
    chat: tlgr-peer # Whose profile.
    album_id: int # Album id.
    --title: string # New album title (1-12 chars).
    --add*: int # Story to add. Repeatable.
    --remove*: int # Story to remove. Repeatable.
    --order*: int # Full story order inside the album.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# List the story albums on a profile
export extern "tlgr story album list" [
    chat: tlgr-peer # Whose profile.
    --hash: int # Cache hash; unchanged answers `already`.
    ...tlgr-page-flags
]

# Reorder the album chips on the profile
export extern "tlgr story album reorder" [
    chat: tlgr-peer # Whose profile.
    ...album_id: int # Albums, in the new order.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# List the users who never see your stories
export extern "tlgr story blocklist list" [
    ...tlgr-page-flags
]

# Add to, remove from or replace the story blocklist
export extern "tlgr story blocklist set" [
    ...user: tlgr-peer # Users.
    --remove # Remove them from the list instead.
    --replace # Replace the whole list with exactly these users.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Free story slots, limits, Premium gates and the chats you may post to
export extern "tlgr story can-post" [
    --send-as: tlgr-peer # Check this channel instead of you.
    --chats # Also list every chat where you hold post_stories.
    --limits # Include the limit block.
    --no-limits # Include the limit block.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Delete stories permanently
export extern "tlgr story delete" [
    chat: tlgr-peer # Whose stories.
    ...id: string # Story ids, or `10-14` ranges.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Edit a posted story: caption, audience, media, cover frame or areas
export extern "tlgr story edit" [
    chat: tlgr-peer # Whose story.
    id: int # Story id.
    --privacy: string@[everyone contacts close-friends selected] # Audience base rule.
    --allow*: string # Add to the allow list. Repeatable.
    --exclude*: string # Add to the deny list. Repeatable.
    --privacy-preset: string # Reuse [story.privacy_presets].<name>.
    --areas: string # Media areas as the JSON `--areas-out` writes.
    --area-geo*: string # Location pill. Repeatable.
    --area-venue*: string # Venue pill (inline query).
    --area-venue-near: string # Anchor point for the venue query.
    --area-venue-pick: int # Which venue result to use.
    --area-url*: string # Link sticker (Premium).
    --area-reaction*: string # Suggested-reaction bubble.
    --area-post*: string # Channel-post card.
    --area-weather*: string # Weather widget; `auto` resolves it.
    --area-gift*: string # Collectible star-gift area.
    --caption: string # New caption.
    --parse: string@[md html none] # Caption formatting.
    --entities: string # Explicit entities.
    --file: path # Replace the media.
    --cover-ts: float # New cover frame, without re-uploading.
    --music: path # Replace the soundtrack.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Bulk-export stories with their media to disk
export extern "tlgr story export" [
    chat?: tlgr-peer # Whose stories.
    --out: path # Output directory.
    --with-media # Download each story's photo or video.
    --no-media # Download each story's photo or video.
    --jsonl # Also write one JSON object per story.
    --archive # Walk the private archive, not the profile page.
    --profile # Walk the private archive, not the profile page.
    --max-stories: int # Stop after this many stories.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# List peers that have active stories (the stories bar)
export extern "tlgr story feed list" [
    --hidden # The archived stories bar instead.
    --refresh # Re-send the stored state with no `next`.
    --state-file: path # Where the feed state is kept.
    --peers*: tlgr-peer # Only the compact max-id summary.
    --read-state # Emit the login-time read-state bootstrap instead.
    --unread-only # Keep only unread peers.
    ...tlgr-page-flags
]

# Fetch stories in full (media, caption, areas, privacy, link)
export extern "tlgr story get" [
    chat: tlgr-peer # Whose story; a story link works too.
    ...id: string # Story ids.
    --link # Only export the t.me story link.
    --album-link: int # Build the album deep link instead.
    --views # Also fetch fresh view counters.
    --translate: string # Translate the caption.
    --areas-out: path # Write media_areas as JSON.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Hide a peer's stories, or hide the whole stories bar
export extern "tlgr story hide" [
    ...chat: tlgr-peer # Whose stories to hide.
    --all # Collapse the whole stories bar.
    --unhide # Put them back instead (v1's `user hide-stories --unhide`).
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Hide a peer's stories, or hide the whole stories bar
export extern "tlgr user hide-stories" [
    ...chat: tlgr-peer # Whose stories to hide.
    --all # Collapse the whole stories bar.
    --unhide # Put them back instead (v1's `user hide-stories --unhide`).
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# List a peer's stories: active, profile page, archive or one album
export extern "tlgr story list" [
    chat: tlgr-peer # Whose stories.
    --profile # The stories kept on the profile page.
    --archive # The private archive, expired included.
    --album: int # Only this album.
    --offset-id: int # Page from this story id downwards.
    --hydrate # Resolve skipped placeholders.
    --no-hydrate # Resolve skipped placeholders.
    --translate: string # Also translate the captions.
    ...tlgr-page-flags
]

# Info about a peer's live story
export extern "tlgr story live get" [
    chat?: tlgr-peer # Whose live story.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Start a live story (optionally RTMP, so an external encoder supplies the video)
export extern "tlgr story live start" [
    chat?: tlgr-peer # Post as this channel.
    --privacy: string@[everyone contacts close-friends selected] # Audience base rule.
    --allow*: string # Add to the allow list. Repeatable.
    --exclude*: string # Add to the deny list. Repeatable.
    --privacy-preset: string # Reuse [story.privacy_presets].<name>.
    --rtmp # RTMP mode: an external encoder supplies video.
    --caption: string # Live story caption.
    --parse: string@[md html none] # Caption formatting.
    --pin # Keep the recording on the profile page.
    --protect # noforwards.
    --comments: string@[on off] # In-call comment overlay.
    --comment-price: int # Minimum Stars to comment (0 = free).
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Keep stories on the profile page, or pin them to the top
export extern "tlgr story pin" [
    chat: tlgr-peer # Whose stories.
    ...id: string # Story ids.
    --top # Pin to the top of the profile grid instead.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Post one or more stories, with audience, media areas and duration
export extern "tlgr story post" [
    ...file: path # Media to post, one per story.
    --privacy: string@[everyone contacts close-friends selected] # Audience base rule.
    --allow*: string # Add to the allow list. Repeatable.
    --exclude*: string # Add to the deny list. Repeatable.
    --privacy-preset: string # Reuse [story.privacy_presets].<name>.
    --areas: string # Media areas as the JSON `--areas-out` writes.
    --area-geo*: string # Location pill. Repeatable.
    --area-venue*: string # Venue pill (inline query).
    --area-venue-near: string # Anchor point for the venue query.
    --area-venue-pick: int # Which venue result to use.
    --area-url*: string # Link sticker (Premium).
    --area-reaction*: string # Suggested-reaction bubble.
    --area-post*: string # Channel-post card.
    --area-weather*: string # Weather widget; `auto` resolves it.
    --area-gift*: string # Collectible star-gift area.
    --caption: string # Story caption.
    --parse: string@[md html none] # Caption formatting.
    --entities: string # Explicit entities.
    --send-as: tlgr-peer # Post as this channel.
    --period: string@["6h" "12h" "24h" "48h"] # How long it stays active.
    --pin # Keep on my page when it expires.
    --protect # noforwards: block saving/forwarding.
    --album*: int # Add to this album id.
    --music: path # Attach a soundtrack.
    --cover-ts: float # Video cover frame.
    --sticker-doc*: int # Declare a sticker baked into the media.
    --repost: string # Repost somebody else's story.
    --modified # Mark the repost as edited.
    --repost-message: string # 'Repost to story' from a message.
    --as-message # Send the media to chats as ordinary messages instead.
    --until*: tlgr-peer # Destinations for --as-message.
    --no-check # Skip the canSendStory pre-flight.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# React to a story, or remove your reaction
export extern "tlgr story react" [
    chat: tlgr-peer # Whose story.
    id: int # Story id.
    emoji?: string # The reaction to send.
    --remove # Clear the reaction.
    --custom-emoji: int # Custom-emoji document id.
    --recent # Add it to the recent-reactions list.
    --no-recent # Add it to the recent-reactions list.
    --as-message # Send the emoji as an ordinary story reply instead.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Mark a peer's stories as seen (clears the unread ring)
export extern "tlgr story read" [
    chat: tlgr-peer # Whose stories.
    ...id: string # Story ids.
    --max-id: int # Mark everything up to this id.
    --register-view # Also appear in the poster's viewer list.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Reply privately to a story (text, media, voice or sticker)
export extern "tlgr story reply" [
    chat: tlgr-peer # Whose story.
    id: int # Story id.
    text?: string # Reply body; '-' reads stdin.
    --file*: path # Attach a file. Repeatable.
    --voice # Send the file as a voice note.
    --sticker: string # Send a sticker document id.
    --parse: string@[md html none] # Text formatting.
    --entities: string # Explicit entities.
    --silent # Send without a notification.
    --schedule: string # Schedule the reply.
    --paid-stars: int # Agree to the peer's message price.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Report a story
export extern "tlgr story report" [
    chat: tlgr-peer # Whose story.
    ...id: string # Story ids.
    --option: string # Opaque option bytes from the last step.
    --message: string # Free-text comment, when asked for.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Search public stories by hashtag or location
export extern "tlgr story search" [
    --hashtag: string # Hashtag or cashtag, without the #.
    --venue: string # Search by venue area.
    --geo: string # Search by geo area (needs --address).
    --address: string # Address attached to --geo.
    --peer: tlgr-peer # Only this poster.
    ...tlgr-page-flags
]

# Share a story into chats as a story card
export extern "tlgr story share" [
    chat: tlgr-peer # Whose story.
    id: int # Story id.
    --until*: tlgr-peer # Destination chat. Repeatable.
    --to*: tlgr-peer # Destination chat. Repeatable.
    --text: string # Caption to send with the card.
    --silent # Send without a notification.
    --topic: string # Forum topic id.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Story statistics: view/reaction graphs and public reposts
export extern "tlgr story stats get" [
    chat: tlgr-peer # Whose story.
    id: int # Story id.
    --forwards # List the public reposts instead of the graphs.
    --dark # Ask for the dark-theme graph variant.
    --raw # Emit the raw StatsGraph JSON.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Stealth mode: erase recent views and/or hide the next ones
export extern "tlgr story stealth set" [
    --past # Erase your views from the recent window.
    --future # Hide your views for the next window.
    --status # Only report the state and do nothing.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Put a peer's stories back in the main bar
export extern "tlgr story unhide" [
    ...chat: tlgr-peer # Whose stories to hide.
    --all # Collapse the whole stories bar.
    --unhide # Put them back instead (v1's `user hide-stories --unhide`).
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Move stories off the profile page, or clear the pinned-to-top set
export extern "tlgr story unpin" [
    chat: tlgr-peer # Whose stories.
    ...id: string # Story ids.
    --top # Pin to the top of the profile grid instead.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Who saw a story, with their reactions
export extern "tlgr story viewer list" [
    chat: tlgr-peer # Whose story.
    id: int # Story id.
    --contacts # Contacts only.
    --reactions-first # Sort viewers who reacted first.
    --forwards-first # Sort reposts and forwards first.
    --q: string # Server-side name search.
    --reaction: string # Channel stories: only this reaction.
    --csv: path # Also write the rows as CSV.
    --hide-from*: tlgr-peer # Add a viewer to the blocklist.
    ...tlgr-page-flags
]

# Stream story events (new stories, reads, reactions, stealth changes)
export extern "tlgr story watch" [
    --peer*: tlgr-peer # Only events for these peers.
    --since: string # Replay from this point.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Refill a message-id range after a box overflow (differenceTooLong)
export extern "tlgr sync backfill" [
    chat: tlgr-peer
    --from-id: int # Lowest message id (inclusive).
    --to-id: int # Highest message id (inclusive).
    --chunk: int # Ids per request.
    --emit # Emit the refilled messages as events, marked `backfill`.
    ...tlgr-page-flags
]

# Force a difference fetch so nothing missed while offline is lost
export extern "tlgr sync catch-up" [
    --wait # Block until the difference is drained.
    --no-wait # Block until the difference is drained.
    --catch-up-timeout: int # Give up waiting.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Run updates.getDifference / getChannelDifference explicitly (diagnostics)
export extern "tlgr sync difference" [
    --chat: tlgr-peer # Run getChannelDifference for this channel.
    --pts: int # Start from this pts.
    --qts: int # Start from this qts.
    --date: string # Start from this date.
    --depth: int # pts_total_limit (common box) or limit (channel).
    --follow: int # Short-poll the channel for this long, honouring the returned timeout.
    --apply # Feed the result into the daemon's state and event stream.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Throw away the local update state and re-baseline from the server
export extern "tlgr sync reset" [
    --chat*: tlgr-peer # Only reset this channel's pts.
    --all-channels # Reset every per-channel pts, keeping the common box.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Show the update cursors (pts/qts/seq/date) and how far behind the account is
export extern "tlgr sync status" [
    --channels # Include the per-channel pts table.
    --refresh # Also call updates.getState and report the server delta.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Append tasks to an existing checklist
export extern "tlgr todo add" [
    chat: tlgr-peer # Chat.
    msg_id: string # Checklist message id.
    ...tasks: string # Tasks to append.
    --parse: string@[none markdown md html] # md|html|none.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Send a checklist / to-do list
export extern "tlgr todo create" [
    chat: tlgr-peer # Where to post it.
    title: string # The list's title.
    ...tasks: string # The tasks, in order.
    --silent # Send without a notification sound.
    --schedule: string # Send later; 'online' means when the recipient is next online.
    --repeat: string@[daily weekly biweekly monthly quarterly halfyearly yearly] # Repeating schedule (Premium).
    --topic: string # Send inside a forum topic.
    --send-as: tlgr-peer # Post as a channel or anonymously.
    --effect: string # Animated message effect (private chats).
    --protect # noforwards: block forwarding and saving.
    --noforwards # noforwards: block forwarding and saving.
    --paid-stars: int # Agree to pay N Stars per message.
    --quick-reply: string # Send through a business quick reply.
    --typing: float # Show a typing action first.
    --typing-auto # Type for a duration estimated from the text length.
    --others-can-add # Anyone may append tasks.
    --others-can-complete # Anyone may tick tasks.
    --parse: string@[none markdown md html] # md|html|none for title and tasks.
    --reply-to: string # Reply to this message.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Rename a checklist, remove or add tasks, change who may add or tick
export extern "tlgr todo edit" [
    chat: tlgr-peer # Chat.
    msg_id: string # Checklist message id.
    --title: string # New title.
    --add-task*: string # Add a task; repeatable.
    --remove-task*: string # Remove a task id; repeatable.
    --rename-task*: string # Retitle a task; repeatable.
    --others-can-add: string # Who may append.
    --others-can-complete: string # Who may tick.
    --parse: string@[none markdown md html] # md|html|none.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Read a checklist: tasks, who ticked what and when
export extern "tlgr todo get" [
    chat: tlgr-peer # Chat.
    msg_id: string # Checklist message id.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Tick and untick checklist tasks in one call
export extern "tlgr todo toggle" [
    chat: tlgr-peer # Chat.
    msg_id: string # Checklist message id.
    --done*: string # Task ids to tick.
    --undone*: string # Task ids to untick.
    --send-as: tlgr-peer # Tick as a channel or anonymously.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Suggest a birthday to a contact
export extern "tlgr user birthday set" [
    user: tlgr-peer # Who to suggest it to.
    date: string # YYYY-MM-DD or MM-DD.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Block a user, bot or channel — optionally stories-only, with report and cleanup
export extern "tlgr user block" [
    user?: tlgr-peer # User, bot or channel.
    --stories # Story blocklist only: they keep messaging you.
    --report-spam # Report spam first.
    --delete-history # Also delete the chat for BOTH sides.
    --from-replies: int # Block the author of this Replies message.
    --delete-message # With --from-replies: also delete that message.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Can I message this user, and at what price?
export extern "tlgr user can-message" [
    ...user: tlgr-peer # Who to check.
    ...tlgr-page-flags
]

# Groups and channels you share with a user
export extern "tlgr user chat list" [
    user: tlgr-peer # Whose common chats.
    --leave-all # Leave every listed chat.
    ...tlgr-page-flags
]

# Does this account have prior history with this user? (three-valued, never guessed)
export extern "tlgr user dialog-status" [
    user: tlgr-peer # Who to ask about.
    --max-dialogs: int # Cap the fallback dialog scan. Hitting it is indeterminate, never 'no'.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Full profile of a user
export extern "tlgr user get" [
    user: tlgr-peer # @username, id or +phone.
    --full # Add users.getFullUser (bio, note, birthday, business, blocked).
    --no-full # Add users.getFullUser (bio, note, birthday, business, blocked).
    --translate-bio: string # Translate the bio.
    --from-chat: tlgr-peer # Context for a `min` user.
    --from-message: string # Message id in --from-chat.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Build a link to a user (t.me / tg://), or my own temporary profile link
export extern "tlgr user link" [
    user: tlgr-peer # Use `me` with --token.
    --profile # Add ?profile so clients open the profile, not the chat.
    --text: string # Pre-fill a draft (?text=).
    --scheme: string@[tme tg] # Link flavour.
    --token # For `me`: a t.me/contact/<token> link with no username.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Music a user pinned to their profile
export extern "tlgr user music list" [
    user: tlgr-peer # Whose pinned music.
    --download: path # Download into this directory.
    ...tlgr-page-flags
]

# The channel a user pinned to their profile, with its latest posts
export extern "tlgr user personal-channel get" [
    user: tlgr-peer # Whose profile.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# A user's profile-photo history
export extern "tlgr user photo list" [
    user: tlgr-peer # Whose photos.
    --download: path # Download into this directory.
    --big # Prefer the largest size when downloading.
    ...tlgr-page-flags
]

# Set, suggest or reset the personal photo you see for a contact
export extern "tlgr user photo set" [
    user: tlgr-peer # Whose card to change.
    file?: path # Image or video.
    --suggest # Send it as a suggestion instead of applying it locally.
    --video # Upload as a video avatar.
    --reset # Remove the personal photo.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Unblock a user, bot or channel
export extern "tlgr user unblock" [
    user: tlgr-peer # User, bot or channel.
    --stories # Remove from the story blocklist instead.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Start or schedule a video chat, livestream or RTMP stream in a chat
export extern "tlgr vc create" [
    chat: tlgr-peer # Where to start it.
    --title: string # Call title; defaults to the chat name.
    --schedule: string # Schedule it instead of starting.
    --rtmp # RTMP mode: one external encoder publishes all media.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Archive a livestream or live story to disk (stream-mode chunks)
export extern "tlgr vc download" [
    call: string # A chat, id:access_hash or call link.
    --out: path # Output file.
    --quality: int # Video quality: 0 lowest.
    --channel: int # Video channel; omit for audio only.
    --audio-only # Fetch only the audio segments.
    --since: string # Start at the live edge or a timestamp.
    --duration: int # Stop after this much media.
    --scale: int # Segment scale; 0 is 1000ms.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# End a video chat, livestream, live story or conference for everyone
export extern "tlgr vc end" [
    call: string # A chat, id:access_hash or call link.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Everything about a group call: state, recording, limits, stream channels, donors
export extern "tlgr vc get" [
    call: string # A chat, id:access_hash, a call link, or msg:<id>.
    --limits # Add the app-config caps.
    --stream-channels # Add the live stream channels and the live edge.
    --check-sources*: int # Ask which of these sources are still joined.
    --donors # Add Stars donated and top donors.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Peers you may appear as in a call ('Display as' / 'Comment as')
export extern "tlgr vc identity list" [
    chat: tlgr-peer # Chat with the call.
    --comment # The live-story comment-author list instead of join-as.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Invite people into a video chat, adding them to the chat first if needed
export extern "tlgr vc invite" [
    chat: tlgr-peer # Chat with the call.
    ...user: tlgr-peer # Who to invite.
    --add-to-chat # Add non-members to the chat first.
    --link-fallback # Report the link for users who cannot be invited.
    --no-link-fallback # Report the link for users who cannot be invited.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Join a group call — control plane only, no audio is sent or received
export extern "tlgr vc join" [
    call: string # A chat, id:access_hash or call link.
    --send-as: tlgr-peer # Appear as yourself or a channel.
    --remember # Store --send-as as the chat's default.
    --muted # Join muted.
    --unmuted # Join muted.
    --video-stopped # Join with video off.
    --no-video-stopped # Join with video off.
    --invite-hash: string # Speaker link hash: grants can_self_unmute.
    --params-json: path # tgcalls join payload.
    --listen-only # Synthesize a listener payload. Experimental — see the docs.
    --public-key: string # int256 E2E key (conferences).
    --block: path # E2E join block.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Leave a group call (it keeps running for everyone else)
export extern "tlgr vc leave" [
    call: string # A chat, id:access_hash or call link.
    --source: int # SSRC you joined with; 0 for a listener.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Export or revoke the video chat's listener and speaker links
export extern "tlgr vc link" [
    chat: tlgr-peer # Chat with the call.
    --speaker # Link that grants can_self_unmute at join time.
    --revoke # Invalidate every existing speaker and listener link.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Chats with a video chat, livestream or scheduled call running right now
export extern "tlgr vc list" [
    --scheduled # Include chats whose call is only scheduled.
    --no-scheduled # Include chats whose call is only scheduled.
    --empty # Include active calls nobody is in.
    --no-empty # Include active calls nobody is in.
    ...tlgr-page-flags
]

# Delete in-call messages, or every message from one participant
export extern "tlgr vc message delete" [
    call: string # A chat, id:access_hash or call link.
    ...id: int # In-call message ids.
    --from: tlgr-peer # Delete everything this peer said.
    --report-spam # Report the deleted messages as spam.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Mute yourself, force-mute a participant, or silence someone just for you
export extern "tlgr vc mute" [
    call: string # A chat, id:access_hash or call link.
    peer?: tlgr-peer # Whom; omit for yourself.
    --for-me # Mute them only in your own playback (muted_by_you).
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# List the participants of a video chat, livestream, live story or conference
export extern "tlgr vc participant list" [
    call: string # A chat, id:access_hash or call link.
    --user*: tlgr-peer # Only these participants.
    --source*: int # Only the owners of these SSRCs.
    --raised-hands # Only participants asking to speak.
    --video # Only participants publishing video.
    ...tlgr-page-flags
]

# Ask to speak, or clear a raised hand
export extern "tlgr vc raise-hand" [
    call: string # A chat, id:access_hash or call link.
    peer?: tlgr-peer # Whom; omit for yourself.
    --lower # Lower the hand instead of raising it.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Remove a participant from a video chat
export extern "tlgr vc remove" [
    chat: tlgr-peer # Chat with the call.
    peer: tlgr-peer # Who to remove.
    --ban # Ban them from the chat, not just the call.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Get or rotate the RTMP ingest URL and stream key
export extern "tlgr vc rtmp get" [
    chat: tlgr-peer # Chat or channel.
    --live-story # Credentials for the peer's live story.
    --revoke # Rotate the key — this breaks any running encoder.
    --show-key # Print the key instead of masking it.
    --key-file: path # Write the key to a 0600 file.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Send an in-call message or emoji reaction (live-story comments included)
export extern "tlgr vc send" [
    call: string # A chat, id:access_hash or call link.
    text: string # What to say, or the reaction emoji.
    --custom-emoji: int # Send a custom emoji reaction (Premium).
    --send-as: tlgr-peer # Comment as a channel (live stories).
    --remember # Store --send-as as the default.
    --parse: string@[md html none] # Text formatting.
    --stars: int # Donate Stars to highlight it (at least 1).
    --confirm-stars # Required with --stars: it spends real Stars.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Call settings: title, mute-on-join, messages, comment price, reminder, recording
export extern "tlgr vc set" [
    call: string # A chat, id:access_hash or call link.
    --title: string # Rename the call; empty resets it to the chat name.
    --join-muted: string@[on off] # New participants arrive muted.
    --messages: string@[on off] # In-call message/comment overlay.
    --comment-price: int # Minimum Stars to comment; 0 is free.
    --reminder: string@[on off] # Be notified when a scheduled call starts.
    --record: string@[start stop] # Server-side recording.
    --record-title: string # Name for the recording.
    --record-video # Also record video.
    --record-portrait # Portrait video recording.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Start a scheduled video chat now
export extern "tlgr vc start" [
    chat: tlgr-peer # Chat with the call.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Unmute yourself, or allow a force-muted participant to speak
export extern "tlgr vc unmute" [
    call: string # A chat, id:access_hash or call link.
    peer?: tlgr-peer # Whom; omit for yourself.
    --for-me # Undo a mute-for-me on this participant.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Camera and screen-share state in a group call
export extern "tlgr vc video set" [
    call: string # A chat, id:access_hash or call link.
    --on # Announce your camera as running.
    --off # Announce it as stopped.
    --pause # Mark the stream paused.
    --resume # Unpause it.
    --screen # Act on the screen-share connection, not the camera.
    --params-json: path # Payload for --screen --on.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Set a participant's volume
export extern "tlgr vc volume set" [
    call: string # A chat, id:access_hash or call link.
    peer: tlgr-peer # Whose volume.
    percent: int # 0 to 200; 100 is normal.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Stream live call state: participants, mutes, in-call messages, connection changes
export extern "tlgr vc watch" [
    call: string # A chat, id:access_hash or call link.
    --messages # Include in-call messages.
    --no-messages # Include in-call messages.
    --participants # Include participant joins, leaves and mutes.
    --no-participants # Include participant joins, leaves and mutes.
    --idle-timeout: int # Give up after silence.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Check a file download a mini app asked for
export extern "tlgr webapp download" [
    bot: tlgr-peer # The mini app's bot.
    --file-name: string # File name the app proposed.
    --url: string # URL the app proposed.
    --out: path # Where to write it.
    --fetch # Actually download it; checking alone never does.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Show a mini app's manifest
export extern "tlgr webapp get" [
    bot: tlgr-peer # The bot owning the app.
    short_name?: string # Direct-link app short name.
    --button-request: string # Show the peer request behind this id.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Call a mini app's custom method
export extern "tlgr webapp invoke" [
    bot: tlgr-peer # The mini app's bot.
    method: string # Custom method name.
    --params: string # JSON parameters.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Open a mini app and print its signed URL
export extern "tlgr webapp open" [
    bot?: tlgr-peer # The bot.
    --app: string # Direct-link app short name.
    --main # The bot's Main Mini App.
    --attach # Attachment-menu app in --chat.
    --menu # The bot's menu-button app.
    --simple # Simple web view.
    --side-menu # Side-menu app (implies --simple).
    --from-switch-webview # Inline-mode app behind a switch_webview button.
    --join-query-id: string # Guard-bot chat-join app.
    --url: string # Button URL for the app.
    --chat: tlgr-peer # Chat the app is opened from.
    --start-param: string # startapp payload.
    --mode: string@[compact fullscreen] # Requested presentation mode.
    --allow-write # CONSENT: let the bot message me.
    --theme: path # JSON theme params.
    --open-inactive # Open an app Telegram has marked inactive.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Send data from a keyboard-button mini app back to its bot
export extern "tlgr webapp send" [
    bot: tlgr-peer # The mini app's bot.
    --button-text: string # Text of the button that opened the app.
    --data: string # Payload, max 4096 bytes.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Keep an open mini-app session alive
export extern "tlgr webapp watch" [
    bot: tlgr-peer # The mini app's bot.
    --query-id: string # query_id from `webapp open`.
    --chat: tlgr-peer # Chat the app was opened from.
    --interval: string # Prolong interval, e.g. 55s.
    --until: string # Stop after this long.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Show the webhook configuration and delivery health
export extern "tlgr webhook get" [
    --show-secret # Reveal the HMAC secret and bearer token.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Show the webhook configuration and delivery health
export extern "tlgr config webhook" [
    --show-secret # Reveal the HMAC secret and bearer token.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Configure the outbound webhook
export extern "tlgr webhook set" [
    --url: string # Destination URL.
    --enabled # Turn delivery on or off.
    --disabled # Turn delivery on or off.
    --events: string # Event types to push.
    --chat*: tlgr-peer # Only push events about these chats.
    --secret-env: string@env # Read secret from this environment variable
    --secret-stdin # Read secret from standard input
    --secret-file: path # Read secret from this file
    --token-env: string@env # Read token from this environment variable
    --token-stdin # Read token from standard input
    --token-file: path # Read token from this file
    --sign: string@[hmac-sha256 bearer none] # Signature scheme.
    --max-attempts: int # Attempts before dead-lettering.
    --backoff: int # Base of the exponential backoff.
    --request-timeout: int # Per-request timeout.
    --queue: int # Bounded queue depth before the lag policy.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]

# Send a test delivery to the configured URL
export extern "tlgr webhook test" [
    --event: string # Event type to synthesise.
    --seq: int # Replay a real buffered event instead.
    --url: string # Override the configured URL for this test.
    --retry # Use the configured retry policy instead of one attempt.
    -n # Preview destructive or mutating operations without executing (--dry-run)
]
