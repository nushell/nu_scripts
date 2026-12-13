# Completions for `termscp`, a terminal file transfer and explorer TUI.

const termscp_generic_protocols = {
    sftp: "SSH File Transfer Protocol (default port 22)"
    scp: "Secure Copy Protocol over SSH (default port 22)"
    ftp: "File Transfer Protocol (default port 21)"
    ftps: "FTP over TLS/SSL (default port 21)"
}

const termscp_webdav_protocols = {
    webdav: "WebDAV server over HTTP"
    http: "WebDAV server over HTTP"
    https: "WebDAV server over HTTPS"
}

# Saved bookmarks from `~/.config/termscp/bookmarks.toml` (file-traced via `open`).
def termscp-bookmarks []: nothing -> table<name: string, description: string> {
    let cfg_root = $env.XDG_CONFIG_HOME? | default (
        $nu.home-dir? | default "~" | path expand | path join ".config"
    )
    let bfile = $cfg_root | path join "termscp" "bookmarks.toml"
    if not ($bfile | path exists) {
        return []
    }
    try {
        let parsed = open $bfile
        $parsed.bookmarks?
        | default {}
        | transpose name entry
        | each {|row|
            let proto = $row.entry.protocol? | default "SFTP"
            let target = $row.entry.address? | default (
                $row.entry.s3?.bucket? | default ($row.entry.gcs?.bucket? | default "")
            )
            let desc = if ($target | is-empty) { $"($proto) bookmark" } else { $"($proto) ($target)" }
            {name: $row.name, description: $desc}
        }
    } catch {
        []
    }
}

# Structured remote URI across all protocols supported by `termscp`.
type termscp-remote = [
    (
        (protocol: string@$termscp_generic_protocols "://")? (user: string@users "@")? host: string@hosts (":" port: int)? (":" wrkdir: string)?
        | "s3://" bucket: string "@" region: string (":" profile: string)? (":" wrkdir: string)?
        | "gcs://" bucket: string (":" wrkdir: string)?
        | "smb://" (user: string@users "@")? host: string@hosts (":" port: int)? "/" share: string ("/" wrkdir: string)?
        | protocol: string@$termscp_webdav_protocols "://" user: string ":" password: string "@" host: string ("/" wrkdir: string)?
        | "kube://" namespace: string ("@" cluster: string)? ("$" wrkdir: string)?
    )
]

# Positional remote URI or local working directory.
type termscp-target = termscp-remote | directory

# Terminal file transfer and explorer with SFTP/SCP/FTP/S3/GCS/SMB/WebDAV/Kube.
export extern termscp [
    --bookmark(-b)*: string@termscp-bookmarks.name # Connect using a saved bookmark name
    (
        --debug(-D)                     # Enable verbose TRACE logging
        | --quiet(-q)                   # Disable all file logging
    )?
    --password(-P)*: string             # Password(s) matching remote addresses in order
    --ticks(-T): int                    # UI event loop tick interval in ms (default 10)
    --version(-v)                       # Print version information and exit
    --wno-keyring                       # Disable OS keyring credential storage
    --help                              # Display usage information
    address_a?: termscp-target          # First remote URI ([proto://][user@]host[:port][:dir]) or local dir
    address_b?: termscp-target          # Optional second remote URI (host bridge) or local dir
    local_wrkdir?: directory            # Local startup working directory
]

# Open the interactive termscp configuration TUI.
export extern "termscp config" [
    --help                              # Display help for config
]

# Update termscp in-place to the latest upstream release.
export extern "termscp update" [
    --help                              # Display help for update
]

# Import SSH hosts from an ssh_config file into termscp bookmarks.
export extern "termscp import-ssh-hosts" [
    --wno-keyring                       # Disable OS keyring during import
    --help                              # Display help for import-ssh-hosts
    ssh_config?: path                   # Optional ssh_config path (default ~/.ssh/config)
]

# Import a TOML color theme into termscp.
export extern "termscp theme" [
    --help                              # Display help for theme
    theme: path                         # Path to the TOML theme file to import
]
