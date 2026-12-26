# Completions for gopass (gopasspw/gopass: main.go & internal/action/{commands.go,pwgen/commands.go,secretservice_linux.go}).

const GOPASS_AUDIT_FORMATS = {
    text: "Human-readable audit report (default)"
    csv: "Comma-separated audit findings"
    html: "Standalone HTML report"
    json: "Structured JSON findings"
}

const GOPASS_CRYPTO = {
    gpgcli: "GnuPG CLI backend (default)"
    age: "age X25519 / SSH encryption backend"
    plain: "Unencrypted plaintext backend (testing only)"
}

const GOPASS_STORAGE = {
    gitfs: "Git-backed filesystem storage (default)"
    fossilfs: "Fossil SCM filesystem storage"
    jjfs: "Jujutsu VCS filesystem storage"
    fs: "Plain filesystem storage without VCS"
}

const GOPASS_GENERATORS = {
    cryptic: "Random character-class password generator (default)"
    memorable: "Pronounceable word-based generator"
    xkcd: "Multi-word Diceware/XKCD passphrase generator"
    external: "External custom generator executable"
}

const GOPASS_XKCD_LANGS = {
    en: "English wordlist (default)"
    de: "German wordlist"
}

const GOPASS_PASSKEY_ALGS = {
    ES256: "ECDSA P-256 with SHA-256 (default)"
    EdDSA: "Ed25519 signature"
    RS256: "RSASSA-PKCS1-v1_5 with SHA-256"
}

const GOPASS_USER_VERIFY = {
    required: "Require user verification"
    preferred: "Prefer user verification when available (default)"
    discouraged: "Do not request user verification"
}

def gopass-root-dir []: nothing -> string {
    if ($env.PASSWORD_STORE_DIR? | is-not-empty) {
        $env.PASSWORD_STORE_DIR
    } else {
        let xdg = ($env.XDG_DATA_HOME? | default ($nu.home-dir | path join ".local" "share"))
        $xdg | path join "gopass" "stores" "root"
    }
}

@refresh 5sec
def gopass-secrets []: nothing -> list<string> {
    let root = (gopass-root-dir)
    if ($root | path exists) {
        try {
            glob $"($root)/**/*.{gpg,age}"
            | each {|f|
                $f | path relative-to $root | str replace --regex '\.(gpg|age)$' ''
            }
            | where not ($it | str starts-with ".")
        } catch { [] }
    } else {
        []
    }
}

@refresh 10sec
def gopass-stores []: nothing -> list<string> {
    let xdg = ($env.XDG_DATA_HOME? | default ($nu.home-dir | path join ".local" "share"))
    let stores_dir = ($xdg | path join "gopass" "stores")
    if ($stores_dir | path exists) {
        try { %ls $stores_dir | where type == dir | get name | path basename } catch { ["root"] }
    } else {
        ["root"]
    }
}

@refresh 10sec
def gopass-templates []: nothing -> list<string> {
    let root = (gopass-root-dir)
    if ($root | path exists) {
        try {
            glob $"($root)/**/.pass-template"
            | each {|f| $f | path dirname | path relative-to $root }
        } catch { [] }
    } else {
        []
    }
}

type gopass-show-flags = (
    --renew-expired     # Prompt for replacement token when reading an expired entry
    --yes(-y)           # Automatically answer yes to confirmation prompts
    --clip(-c)[=]: int  # Copy secret to clipboard (`-c=N` copies 0-indexed line N)
    --alsoclip(-C)      # Copy password to clipboard and still display full entry
    --qr                # Render password as a terminal QR code
    --qrbody            # Render entry body as a terminal QR code
    --unsafe(-u -f)     # Display password in clear text even when safecontent is set
    --safe(-s)          # Hide password even when safecontent is disabled
    --password(-o)      # Print only the password line
    --revision(-r): string # Show a historical revision (`-<N>` for Nth previous)
    --noparsing(-n)     # Do not parse key-value YAML/KV metadata
    --nofuzzysearch     # Disable fuzzy matching when exact secret path is absent
    --nosync            # Disable automatic git pull/push synchronization
    --chars: string     # Print only specific character indices from password
)

type gopass-commit-flags = (
    --commit-message(-m): string  # Custom VCS commit message
    --interactive-commit(-i)      # Edit VCS commit message in `$EDITOR`
)

# Standard Unix password manager rewritten in Go (REPL or show secret)
@example "Show a particular password entry" "gopass <store_name_path_to_directory_email_email_com>"
export extern gopass [
    ...gopass-show-flags
    --exit-codes                    # Print all gopass exit codes and exit
    --help(-h)                      # Show help
    --version(-v)                   # Print gopass version
    secret?: string@gopass-secrets  # Secret entry to display (starts REPL when omitted)
    key?: string                    # Optional subkey inside secret
]

# Print configured password-rule domain aliases
export extern "gopass alias" [
    --help(-h)  # Show help
]

# Decrypt secrets and scan for weak, duplicate, expired, or breached passwords
export extern "gopass audit" [
    --expiry-days: int                        # Warn on secrets expiring within N days
    --format: string@$GOPASS_AUDIT_FORMATS    # Report format (default: text)
    --output-file(-o): path                   # Output file for CSV or HTML report
    --template: path                          # Custom HTML report template
    --full                                    # Print full per-finding details
    --summary                                 # Print audit summary statistics
    --help(-h)                                # Show help
    filter?: string@gopass-secrets            # Optional subtree filter prefix
]

# Decode binary secret to stdout or encode stdin into a secret
export extern "gopass cat" [
    --help(-h)                     # Show help
    secret: string@gopass-secrets  # Target binary or text secret
]

# Clone an existing password store from a Git repository
export extern "gopass clone" [
    --path: directory                       # Local directory to clone repository into
    --crypto: string@$GOPASS_CRYPTO         # Encryption backend
    --storage: string@$GOPASS_STORAGE       # Storage VCS backend
    --check-keys                            # Verify local decryption keys exist
    --help(-h)                              # Show help
    repo: string                            # Git remote URL to clone
    mount?: string                          # Optional sub-store mount point
]

# Generate shell auto-completion script
export extern "gopass completion" [
    --help(-h)  # Show help
]

# Print Bash completion script
export extern "gopass completion bash" [--help(-h)]

# Print Zsh completion script
export extern "gopass completion zsh" [--help(-h)]

# Print Fish completion script
export extern "gopass completion fish" [--help(-h)]

# Print OpenBSD ksh completion script
export extern "gopass completion openbsdksh" [--help(-h)]

# Display or update gopass configuration values
export extern "gopass config" [
    --store: string@gopass-stores  # Target mounted sub-store
    --help(-h)                     # Show help
    key?: string                   # Configuration key to read or set
    value?: string                 # New value for configuration key
]

# Convert a password store to different crypto or storage backends
export extern "gopass convert" [
    --store: string@gopass-stores      # Store mount to convert
    --move                             # Replace existing store in place
    --crypto: string@$GOPASS_CRYPTO    # Target encryption backend
    --storage: string@$GOPASS_STORAGE  # Target storage backend
    --help(-h)                         # Show help
]

# Copy secrets from one store path to another
export extern "gopass copy(cp)" [
    --force(-f)                  # Overwrite existing destination without prompting
    ...gopass-commit-flags
    --help(-h)                   # Show help
    from: string@gopass-secrets  # Source secret or folder
    to: string@gopass-secrets    # Destination secret or folder
]

# Launch guided wizard to create a new secret
@example "Create a new entry" "gopass new"
export extern "gopass create(new)" [
    --store(-s): string@gopass-stores  # Target sub-store
    --force(-f)                        # Force target path selection
    --help(-h)                         # Show help
    secret?: string@gopass-secrets     # Destination secret path
]

# Delete one or more secrets from the store
export extern "gopass delete(remove rm)" [
    --recursive(-r)                # Recursively delete folders and entries
    --force(-f)                    # Skip deletion confirmation prompt
    ...gopass-commit-flags
    --help(-h)                     # Show help
    secret: string@gopass-secrets  # Secret or folder path to delete
    key?: string                   # Optional YAML/KV key within secret to delete
]

# Run diagnostic checks on binaries, permissions, keys, and git remotes
export extern "gopass doctor" [
    --verbose(-v)  # Include passing checks in output
    --recipients   # Audit recipient fingerprints and `.public-keys/` consistency
    --help(-h)     # Show help
]

# Edit a new or existing secret in `$EDITOR`
export extern "gopass edit(set)" [
    --editor(-e): string           # Editor binary to launch
    --force                        # Encrypt even if no local secret key matches recipients
    --create(-c)                   # Create secret if it does not exist
    ...gopass-commit-flags
    --help(-h)                     # Show help
    secret: string@gopass-secrets  # Secret entry to edit
]

# Execute a subprocess with environment variables populated from a secret subtree
@options-first
export extern "gopass env" [
    --keep-case(--kc)               # Preserve original secret key case in env var names
    --stdin                         # Pipe secret password to child stdin instead of env
    --file                          # Materialize secrets in ramdisk files (`KEY_FILE=/path`)
    --exec                          # Replace gopass process via exec(3)
    --help(-h)                      # Show help
    secret: string@gopass-secrets   # Secret or folder prefix to expose
    ...command: string@command      # Command and arguments to execute
]

# Search secret names by substring or regular expression
@example "Search using a keyword" "gopass find <keyword>"
export extern "gopass find(search)" [
    --unsafe(-u)  # Show password directly on exact single match
    --regex(-r)   # Interpret search pattern as regular expression
    --json(-j)    # Output matching secret paths as JSON array
    --help(-h)    # Show help
    pattern: string # Search query or regex
]

# Verify and repair store permissions, configs, and recipient encryption
export extern "gopass fsck" [
    --decrypt                      # Decrypt and re-encrypt entries during integrity check
    --store: string@gopass-stores  # Restrict fsck to named sub-store
    --help(-h)                     # Show help
    filter?: string@gopass-secrets # Optional path prefix filter
]

# Copy binary file between local filesystem and encrypted store
export extern "gopass fscopy" [
    --help(-h)  # Show help
    from: path  # Source local file or store secret path
    to: path    # Destination store secret path or local file
]

# Move and shred binary file between local filesystem and encrypted store
export extern "gopass fsmove" [
    --help(-h)  # Show help
    from: path  # Source local file or store secret path
    to: path    # Destination store secret path or local file
]

# Generate a new password and save it into a secret entry
export extern "gopass generate" [
    --clip(-c)                                # Copy generated password to clipboard
    --print(-p)                               # Print generated password to terminal
    --force(-f)                               # Overwrite existing password without confirmation
    --edit(-e)                                # Open entry in `$EDITOR` after generation
    --symbols(-s)                             # Include punctuation symbols in password
    --generator(-g): string@$GOPASS_GENERATORS # Password generation algorithm
    --strict                                  # Enforce strict character-class presence
    --force-regen                             # Regenerate entire entry including templates
    --xkcd-sep: string                        # Word separator for XKCD passphrases
    --xkcd-lang: string@$GOPASS_XKCD_LANGS    # Wordlist language (`en` or `de`)
    --xkcd-capitalize                         # Capitalize words in XKCD passphrase
    --xkcd-numbers                            # Append random number to XKCD passphrase
    ...gopass-commit-flags
    --help(-h)                                # Show help
    secret?: string@gopass-secrets            # Target secret entry
    key_or_length?: string                    # Subkey name or password length
    length?: int                              # Password length when subkey is given
]

# Run a git command inside a password store repository
@options-first
export extern "gopass git" [
    --store: string@gopass-stores  # Mounted sub-store to run git inside
    --help(-h)                     # Show help
    ...args: string@(argv-of git)  # Arguments forwarded to `git`
]

# Decrypt secrets and search their plaintext contents
export extern "gopass grep" [
    --regexp(-r)    # Interpret search needle as RE2 regular expression
    --help(-h)      # Show help
    needle: string  # Substring or regex to match against decrypted bodies
]

# Display VCS revision history for a secret
export extern "gopass history(hist)" [
    --password(-p)                 # Include historical password values in output
    --help(-h)                     # Show help
    secret: string@gopass-secrets  # Secret entry to inspect
]

# Initialize a new password store or sub-store
export extern "gopass init" [
    --path(-p): directory              # Custom filesystem directory for store
    --store(-s): string@gopass-stores  # Sub-store mount alias
    --crypto: string@$GOPASS_CRYPTO    # Encryption backend (default: gpgcli)
    --storage: string@$GOPASS_STORAGE  # VCS storage backend (default: gitfs)
    --help(-h)                         # Show help
    ...gpg_ids: string                 # Recipient key IDs or fingerprints
]

# Insert a secret interactively or from stdin
export extern "gopass insert" [
    --echo(-e)                     # Echo characters to console while typing
    --multiline(-m)                # Read multi-line secret via `$EDITOR` or stdin
    --force(-f)                    # Overwrite existing secret without prompting
    --append(-a)                   # Append stdin data to existing secret
    --commit-message: string       # Custom VCS commit message
    --interactive-commit(-i)       # Open editor to write VCS commit message
    --help(-h)                     # Show help
    secret: string@gopass-secrets  # Destination secret path
]

# Create an intra-store symbolic link between entries
export extern "gopass link(ln symlink)" [
    --help(-h)                   # Show help
    from: string@gopass-secrets  # Target secret entry
    to: string@gopass-secrets    # Symlink path to create
]

# List secrets as a tree or flat list
export extern "gopass list(ls)" [
    --limit(-l): int                # Maximum tree depth to display
    --flat(-f)                      # Print flat list of secret paths
    --folders(-d)                   # Print flat list of folder prefixes
    --strip-prefix(-s)              # Strip queried prefix from printed paths
    --json(-j)                      # Format entry list as JSON array
    --help(-h)                      # Show help
    prefix?: string@gopass-secrets  # Subtree prefix to list
]

# Merge multiple secrets into a single entry and remove sources
export extern "gopass merge" [
    --delete(-d)                    # Delete merged source secrets afterwards (default: true)
    --force(-f)                     # Merge unattended without launching `$EDITOR`
    --help(-h)                      # Show help
    to: string@gopass-secrets       # Destination merged secret
    ...from: string@gopass-secrets  # Source secrets to merge
]

# Move or rename a secret or folder
export extern "gopass move(mv)" [
    --force(-f)                  # Overwrite destination secret if it exists
    ...gopass-commit-flags
    --help(-h)                   # Show help
    from: string@gopass-secrets  # Source secret or folder
    to: string@gopass-secrets    # Destination secret or folder
]

# Display or manage mounted password sub-stores
export extern "gopass mounts" [
    --help(-h)  # Show help
]

# Mount an existing or newly created password sub-store
@example "Mount a shared Git store" "gopass mounts add <store_name> <git_repo_url>"
export extern "gopass mounts add(mount)" [
    --create(-c)       # Initialize a new store at target directory
    --help(-h)         # Show help
    alias_or_path: path # Mount alias (when 2 args given) or store directory path
    local_path?: directory # Store directory path when custom alias is given
]

# Unmount one or more mounted password sub-stores
export extern "gopass mounts remove(rm unmount umount)" [
    --help(-h)                      # Show help
    ...mounts: string@gopass-stores # Mounted store aliases to detach
]

# Display external backend binary versions for mounted stores
export extern "gopass mounts versions(version)" [
    --help(-h)  # Show help
]

# Generate TOTP or HOTP codes from `otpauth://` secrets
export extern "gopass otp(totp hotp)" [
    --alsoclip(-C)                 # Copy OTP code to clipboard and print it
    --clip(-c)                     # Copy OTP code to clipboard only
    --qr(-q): path                 # Save OTP QR code PNG to file
    --chained(-p)                  # Concatenate OTP token onto main password
    --password(-o)                 # Print raw OTP code without countdown bar
    --snip(-s)                     # Capture screen to scan and save OTP QR code
    --help(-h)                     # Show help
    secret: string@gopass-secrets  # Secret containing `otpauth://` or `totp:` field
]

# Manage and use WebAuthn passkeys stored in gopass
export extern "gopass passkey(passkeys webauthn)" [
    --help(-h)     # Show help
    rp_id?: string # Optional relying party domain filter
]

# List stored WebAuthn passkeys
export extern "gopass passkey list(ls)" [
    --help(-h)     # Show help
    rp_id?: string # Optional relying party domain filter
]

# Create and store a new WebAuthn passkey for a relying party
export extern "gopass passkey create(new register)" [
    --algorithm(-a): string@$GOPASS_PASSKEY_ALGS # COSE signature algorithm (default: ES256)
    --display-name(-n): string                   # Friendly user display name
    --user-handle: string                        # Base64url user handle
    --challenge(-c): string                      # Base64url registration challenge
    --origin(-o): string                         # Relying party web origin URL
    --help(-h)                                   # Show help
    rp_id: string                                # Relying party domain ID
    user: string                                 # User account identifier
]

# Sign a WebAuthn authentication challenge with a stored passkey
export extern "gopass passkey assert(get sign)" [
    --challenge(-c): string                         # Base64url authentication challenge
    --origin(-o): string                            # Relying party web origin URL
    --credential: string                            # Base64url credential ID
    --user-verification: string@$GOPASS_USER_VERIFY # User verification policy
    --help(-h)                                      # Show help
    target: string@gopass-secrets                   # Relying party ID or secret path
]

# Remove a WebAuthn passkey from its backing secret
export extern "gopass passkey remove(rm delete)" [
    --credential: string           # Base64url credential ID when multiple exist
    --force(-f)                    # Skip confirmation prompt
    --help(-h)                     # Show help
    target: string@gopass-secrets  # Relying party ID or secret path
]

# Import passkeys from a FIDO Credential Exchange Format (CXF) JSON file
export extern "gopass passkey import" [
    --help(-h)  # Show help
    file: path  # CXF JSON document (`-` for stdin)
]

# Export passkeys as an unencrypted FIDO CXF JSON document
export extern "gopass passkey export" [
    --output(-o): path  # Destination file (must not already exist)
    --help(-h)          # Show help
    rp_id?: string      # Optional relying party domain filter
]

# Render a template file substituting secrets from the store
export extern "gopass process" [
    --allow-path(-p)*: string@gopass-secrets  # Restrict template access to secret prefix
    --help(-h)                                # Show help
    template: path                            # Template file to evaluate
]

# Pull changes from configured remote for a store
export extern "gopass pull" [
    --store(-s): string@gopass-stores  # Store to pull
    --help(-h)                         # Show help
    remote?: string                    # Optional Git remote name
    branch?: string                    # Optional Git branch name
]

# Push local commits to configured remote for a store
export extern "gopass push" [
    --store(-s): string@gopass-stores  # Store to push
    --help(-h)                         # Show help
    remote?: string                    # Optional Git remote name
    branch?: string                    # Optional Git branch name
]

# Standalone password and passphrase generator
@at-most-one [--memorable --no-numerals]
export extern "gopass pwgen" [
    --no-numerals(-0)          # Exclude digits from generated passwords
    --no-capitalize(-A)        # Exclude uppercase letters
    --ambiguous(-B)            # Avoid visually ambiguous characters (`1`/`l`, `0`/`O`)
    --symbols(-y)              # Include at least one symbol
    --one-per-line(-1)         # Print one generated password per line
    --xkcd(-x)                 # Generate multi-word XKCD passphrase
    --xkcd-sep: string         # Word separator for XKCD passphrases
    --xkcd-lang: string@$GOPASS_XKCD_LANGS # Wordlist language (`en` or `de`)
    --xkcd-capitalize          # Capitalize each XKCD word
    --xkcd-numbers             # Append a random number to XKCD passphrase
    --memorable(-m)            # Use memorable word-based generator
    --memorable-capitalize     # Capitalize words in memorable password
    --help(-h)                 # Show help
    length?: int               # Desired password length
    count?: int                # Number of passwords to print
]

# Manage revision-control backend inside a password store
export extern "gopass rcs" [--help(-h)]

# Initialize VCS repository in a store
export extern "gopass rcs init" [
    --store: string@gopass-stores      # Store to initialize
    --name: string                     # Author full name
    --email: string                    # Author email address
    --storage: string@$GOPASS_STORAGE  # Storage backend (default: gitfs)
    --help(-h)                         # Show help
]

# Show VCS status for a store
export extern "gopass rcs status" [
    --store: string@gopass-stores  # Store to inspect
    --help(-h)                     # Show help
]

# Display or modify store encryption recipients
export extern "gopass recipients" [
    --pretty    # Pretty-print recipient tree (default: true)
    --json(-j)  # Output recipients as JSON array
    --help(-h)  # Show help
]

# List recipients below an optional subtree prefix
export extern "gopass recipients list" [
    --pretty                        # Pretty-print recipient tree
    --json(-j)                      # Output recipients as JSON array
    --help(-h)                      # Show help
    prefix?: string@gopass-secrets  # Optional subtree prefix
]

# Acknowledge recipient list changes by updating `recipients.hash`
export extern "gopass recipients ack(acknowledge)" [
    --store: string@gopass-stores  # Store to update
    --help(-h)                     # Show help
]

# Rewrite `.gpg-id` entries into canonical full-fingerprint form
export extern "gopass recipients canonicalize(canon)" [
    --store: string@gopass-stores  # Store to canonicalize
    --help(-h)                     # Show help
]

# Authorize new recipient keys and re-encrypt store
export extern "gopass recipients add(authorize)" [
    --store: string@gopass-stores  # Store to add recipients to
    --force                        # Allow adding unverified/missing keys
    --help(-h)                     # Show help
    ...recipients: string          # Key fingerprints, IDs, or age public keys
]

# Revoke recipient keys from store and re-encrypt entries
export extern "gopass recipients remove(rm deauthorize)" [
    --store: string@gopass-stores  # Store to remove recipients from
    --force                        # Force removal
    --help(-h)                     # Show help
    ...recipients: string          # Key fingerprints or IDs to remove
]

# Refresh exported public keys in `.public-keys/` from local keyring
export extern "gopass recipients update(refresh)" [
    --store: string@gopass-stores  # Store to refresh keys in
    --help(-h)                     # Show help
    ...recipients: string          # Optional recipient IDs (defaults to own key)
]

# Batch-rename and reorganize store paths interactively in `$EDITOR`
export extern "gopass reorg" [
    --help(-h)                      # Show help
    prefix?: string@gopass-secrets  # Subtree prefix to reorganize
]

# Run or manage the freedesktop.org D-Bus Secret Service daemon
export extern "gopass secret-service" [--help(-h)]

# Serve org.freedesktop.secrets on the D-Bus session bus
export extern "gopass secret-service serve" [
    --replace           # Replace an active Secret Service owner (e.g. GNOME Keyring)
    --prefix: string    # Store folder prefix for D-Bus collections (default: secret-service)
    --notify-on-access  # Emit desktop notification when a secret is read
    --help(-h)          # Show help
]

# Query current D-Bus owner of org.freedesktop.secrets
export extern "gopass secret-service status" [--help(-h)]

# Install systemd user unit and D-Bus activation file
export extern "gopass secret-service install" [--help(-h)]

# Remove systemd user unit and D-Bus activation file
export extern "gopass secret-service uninstall" [--help(-h)]

# Guided initial onboarding for a personal or team password store
export extern "gopass setup" [
    --remote: string                   # Git remote URL of team store to join
    --team: string                     # Team name and local mount alias
    --create-team                      # Initialize a brand-new team repository
    --name: string                     # Full name for unattended key generation
    --email: string                    # Email address for unattended key generation
    --crypto: string@$GOPASS_CRYPTO    # Encryption backend
    --storage: string@$GOPASS_STORAGE  # Storage VCS backend
    --help(-h)                         # Show help
]

# Display the contents of an existing secret
@example "Search interactively using a keyword" "gopass show <keyword>"
export extern "gopass show" [
    ...gopass-show-flags
    --help(-h)                     # Show help
    secret: string@gopass-secrets  # Secret path to display
    key?: string                   # Optional subkey to extract
]

# Compute SHA-256 digest of a decoded secret
export extern "gopass sum(sha sha256)" [
    --help(-h)                     # Show help
    secret: string@gopass-secrets  # Secret entry to hash
]

# Synchronize all or one mounted store with Git remotes and import keys
export extern "gopass sync" [
    --store(-s): string@gopass-stores  # Limit sync to a single mounted store
    --help(-h)                         # Show help
]

# List or manage `.pass-template` secret templates
export extern "gopass templates" [--help(-h)]

# Display a secret template
export extern "gopass templates show(cat)" [
    --help(-h)                         # Show help
    template: string@gopass-templates  # Template path to print
]

# Create or edit a secret template in `$EDITOR`
export extern "gopass templates edit(create new)" [
    --help(-h)                         # Show help
    template: string@gopass-templates  # Template path to edit
]

# Delete a secret template
export extern "gopass templates remove(rm)" [
    --help(-h)                            # Show help
    ...templates: string@gopass-templates # Template paths to delete
]

# Internal helper to clear clipboard if hash still matches
export extern "gopass unclip" [
    --timeout: int  # Seconds to wait before clearing clipboard
    --force         # Clear clipboard even if content hash changed
    --help(-h)      # Show help
]

# Check GitHub releases and self-update gopass binary
export extern "gopass update" [
    --pre       # Include pre-releases and release candidates
    --help(-h)  # Show help
]

# Print gopass version and build metadata
export extern "gopass version" [--help(-h)]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
