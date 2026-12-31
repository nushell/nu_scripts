# Completions for envio, written in the completion language.
#
# envio (https://github.com/envio-cli/envio) manages encrypted and plain environment-variable
# profiles. Profiles complete from `./.envio/profiles/*.envio` (reading cleartext metadata and
# unencrypted variable keys) as well as `~/.envio/profiles/*.{envio,env}`. Variable assignments
# (`KEY=VALUE`) complete profile keys and `@env` before `=` and file paths after `=`, and
# `envio run <profile> -- <cmd>` delegates the command tail via `@command`.

const ENVIO_CIPHERS = {
    none: "Store variables unencrypted as JSON"
    passphrase: "Encrypt with Argon2id + XChaCha20-Poly1305 passphrase"
    symmetric: "Encrypt with a generated 32-byte XChaCha20-Poly1305 symmetric key"
    gpg: "Encrypt with an existing GnuPG recipient key"
}

const ENVIO_EXPORT_FORMATS = {
    dotenv: "KEY=VALUE dotenv format (default .env)"
    json: "Pretty-printed JSON object (<profile>.json)"
    yaml: "YAML mapping (<profile>.yaml)"
    shell: "POSIX `export KEY=VALUE` shell script (<profile>.sh)"
}

const ENVIO_SHELLS = {
    bash: "Bash completion script"
    zsh: "Zsh completion script"
    fish: "fish completion script"
    powershell: "PowerShell completion script"
}

const ENVIO_SELECT_KEYWORD = {
    select: "Interactively multi-select keys to export"
}

# Candidate directories where envio stores profile files.
def envio-profile-dirs []: nothing -> list<string> {
    let local_dir = (".envio/profiles" | path expand)
    let home_base = if ($env.ENVIO_HOME? | default "") != "" {
        $env.ENVIO_HOME
    } else {
        $nu.home-dir | path join ".envio"
    }
    let home_dir = ($home_base | path join "profiles")
    [$local_dir $home_dir] | uniq | where {|d| $d | path exists }
}

# Discover envio profiles and extract cleartext metadata descriptions when available.
def envio-profiles []: nothing -> table<profile: string, description: string> {
    envio-profile-dirs
    | each {|dir|
        try {
            %ls $dir
            | where type == file
            | each {|f|
                let parsed = ($f.name | path parse)
                let stem = $parsed.stem
                let ext = $parsed.extension
                if ($stem | str starts-with ".") or ($ext not-in ["envio" "env"]) {
                    null
                } else if $ext == "envio" {
                    let desc = try {
                        let doc = (open --raw $f.name | from json)
                        let meta_desc = ($doc.metadata?.description? | default "")
                        let cipher = ($doc.metadata?.cipher_kind? | default "")
                        if $meta_desc != "" and $cipher != "" {
                            $"($meta_desc) [($cipher)]"
                        } else if $cipher != "" {
                            $"envio profile [($cipher)]"
                        } else {
                            "envio profile"
                        }
                    } catch { "envio profile" }
                    {profile: $stem, description: $desc}
                } else {
                    {profile: $stem, description: "envio .env profile"}
                }
            }
            | compact
        } catch { [] }
    }
    | flatten
    | uniq-by profile
}

# Discover cleartext variable keys from unencrypted `.envio` or `.env` profiles, joined by `profile`.
def envio-profile-vars []: nothing -> table<profile: string, key: string, description: string> {
    envio-profile-dirs
    | each {|dir|
        try {
            %ls $dir
            | where type == file
            | each {|f|
                let parsed = ($f.name | path parse)
                let stem = $parsed.stem
                let ext = $parsed.extension
                if ($stem | str starts-with ".") {
                    []
                } else if $ext == "envio" {
                    try {
                        let doc = (open --raw $f.name | from json)
                        let kind = ($doc.content | describe)
                        if ($doc.metadata?.cipher_kind? | default "") == "none" and (($kind | str starts-with "list") or ($kind | str starts-with "table")) {
                            $doc.content | each {|item|
                                let comment = ($item.comment? | default "")
                                let desc = if $comment != "" { $comment } else { $"Variable in profile ($stem)" }
                                {profile: $stem, key: ($item.key | into string), description: $desc}
                            }
                        } else { [] }
                    } catch { [] }
                } else if $ext == "env" {
                    try {
                        open --raw $f.name
                        | lines
                        | where {|l|
                            let t = ($l | str trim)
                            ($t != "") and (not ($t | str starts-with "#")) and ($t | str contains "=")
                        }
                        | each {|l|
                            let k = (($l | split row -n 2 "=").0 | str trim)
                            {profile: $stem, key: $k, description: $"Variable in profile ($stem)"}
                        }
                    } catch { [] }
                } else { [] }
            }
            | flatten
        } catch { [] }
    }
    | flatten
}

# Known profile name or custom identifier.
type envio-profile-name = string@envio-profiles.profile | string

# Environment variable key drawn from the selected profile, current environment, or user input.
type envio-var-key = string@envio-profile-vars.key | string@env | string

# Key selector for `envio export --keys` (profile variable keys, `select`, or arbitrary key).
type envio-export-key = string@$ENVIO_SELECT_KEYWORD | string@envio-profile-vars.key | string@env | string

# `KEY=VALUE` pair (or bare `KEY` for interactive value prompt) accepted by `create --envs` and `set`.
type envio-kv = [key: envio-var-key "=" (value: path)?] | envio-var-key

# Modern, secure CLI tool for managing encrypted environment-variable profiles.
@global
export extern envio [
    --diagnostic  # Show diagnostic information for bug reports
    --help(-h)    # Print help
]

# Print version information.
export extern envio [
    --version(-V)  # Print version
]

# Initialize `.envio/profiles` in the current project directory.
export extern "envio init" []

# Create a new environment profile.
export extern "envio create(new)" [
    profile: string                       # Name of the new profile
    --description(-d): string             # Optional note or description for the profile
    --from-file(-f): path                 # Load initial environment variables from a file
    --envs(-e): ...envio-kv               # Variables to add (`KEY=VALUE` or `KEY`)
    --cipher-kind(-k): string@$ENVIO_CIPHERS | string  # Encryption cipher
    --comments(-c)                        # Prompt for comments on added variables
    --expires(-x)                         # Prompt for expiration dates on added variables
]

# Delete an environment profile and its stored keyring entry.
export extern "envio delete(remove)" [
    profile: envio-profile-name  # Profile to delete
]

# List all profiles in the active directory.
export extern "envio list(ls)" [
    --no-pretty-print  # Print plain lines instead of a formatted table
]

# Show environment variables stored in a profile.
export extern "envio show" [
    profile: envio-profile-name  # Profile to inspect
    --show-comments(-c)          # Include the variable comment column
    --show-expiration(-x)        # Include the expiration date column
    --no-pretty-print            # Print raw `KEY=VALUE` lines without table formatting
]

# Check for expired and upcoming variable expirations in a profile.
export extern "envio check" [
    profile: envio-profile-name  # Profile to check for expired variables
]

# Edit a profile's variables, comments, and expirations in `$EDITOR`.
export extern "envio edit" [
    profile: envio-profile-name  # Profile to open in `$EDITOR`
]

# Set or update one or more environment variables in a profile.
export extern "envio set" [
    profile: envio-profile-name  # Profile to update
    ...envs: envio-kv            # Variables to set (`KEY=VALUE` or `KEY`)
    --comments(-c)               # Prompt for comments on each variable
    --expires(-x)                # Prompt for expiration dates on each variable
]

# Remove one or more environment variables from a profile.
export extern "envio unset" [
    profile: envio-profile-name  # Profile to modify
    ...keys: envio-var-key       # Variable keys to remove
]

# Spawn a subshell with environment variables loaded from a profile.
export extern "envio shell" [
    profile: envio-profile-name  # Profile to load into a new shell session
]

# Run a command with environment variables injected from a profile.
export extern "envio run" [
    profile: envio-profile-name  # Profile whose variables are injected
    --
    ...command: string@command   # Command and arguments to execute
]

# Import a profile from a local `.envio` file or remote URL.
export extern "envio import" [
    source: path                # File path or URL of the profile to import
    --profile-name(-n): string  # Custom name for the imported profile
]

# Export a profile's environment variables to a file.
export extern "envio export" [
    profile: envio-profile-name                 # Profile to export
    --output-file-path(-o): path                # Destination file path (defaults to `.env` or `<profile>.<ext>`)
    --keys(-k): list<envio-export-key>          # Comma-separated keys to export (or `select`)
    --format(-f): string@$ENVIO_EXPORT_FORMATS  # Output file format
]

# Store a profile's encryption key in the system keyring.
export extern "envio add-key" [
    profile: envio-profile-name  # Profile whose key will be stored in the keyring
]

# Remove a profile's encryption key from the system keyring.
export extern "envio remove-key" [
    profile: envio-profile-name  # Profile whose key will be removed from the keyring
]

# Rotate the encryption key of a profile.
export extern "envio rotate-key" [
    profile: envio-profile-name  # Profile whose encryption key will be rotated
]

# Launch the interactive Ratatui profile manager.
export extern "envio tui" []

# Print shell completion scripts for a supported shell.
export extern "envio completion" [
    shell: string@$ENVIO_SHELLS  # Target shell
]

# Print envio version and optional build metadata.
export extern "envio version" [
    --verbose(-v)  # Show author, license, repository, and build timestamp
]
