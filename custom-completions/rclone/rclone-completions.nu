# Completions for `rclone` — rsync for cloud storage, mounts, and multi-protocol servers.

const rclone_backends = {
    alias: "Alias for an existing remote or local path"
    amazonclouddrive: "Amazon Drive"
    azureblob: "Microsoft Azure Blob Storage"
    azurefiles: "Microsoft Azure Files"
    b2: "Backblaze B2 Cloud Storage"
    box: "Box cloud storage"
    cache: "Cache a remote locally (deprecated)"
    chunker: "Transparently split large files into chunks"
    combine: "Combine several remotes into a directory tree"
    compress: "Transparent gzip/zstd file compression wrapper"
    crypt: "Encrypt and decrypt an underlying remote"
    drive: "Google Drive"
    dropbox: "Dropbox"
    fichier: "1Fichier file hosting"
    filefabric: "Enterprise File Fabric"
    filescom: "Files.com cloud storage"
    ftp: "FTP server backend"
    gcs: "Google Cloud Storage"
    googlecloudstorage: "Google Cloud Storage"
    googlephotos: "Google Photos"
    hasher: "Cache cryptographic hashes for an underlying remote"
    hdfs: "Hadoop Distributed File System (HDFS)"
    hidrive: "Strato HiDrive"
    http: "Read-only HTTP/HTTPS directory listing remote"
    iclouddrive: "Apple iCloud Drive"
    imagekit: "ImageKit.io media storage"
    internetarchive: "Internet Archive items"
    jottacloud: "Jottacloud"
    koofr: "Koofr and Digi Storage"
    linkbox: "Linkbox cloud storage"
    local: "Local filesystem"
    mailru: "Mail.ru Cloud"
    mega: "MEGA encrypted cloud storage"
    memory: "In-memory ephemeral RAM backend"
    netstorage: "Akamai NetStorage"
    onedrive: "Microsoft OneDrive"
    opendrive: "OpenDrive"
    oracleobjectstorage: "Oracle Cloud Infrastructure Object Storage"
    pcloud: "pCloud"
    pikpak: "PikPak cloud storage"
    pixeldrain: "Pixeldrain file sharing"
    premiumizeme: "Premiumize.me cloud"
    protondrive: "Proton Drive end-to-end encrypted storage"
    putio: "Put.io cloud storage"
    qingstor: "QingCloud QingStor object storage"
    quatrix: "Maytech Quatrix"
    s3: "Amazon S3 and S3-compatible object storage"
    seafile: "Seafile cloud storage"
    sftp: "SSH/SFTP remote filesystem"
    sharefile: "Citrix ShareFile"
    sia: "Sia decentralized cloud"
    smb: "SMB / CIFS network share"
    storj: "Storj Decentralized Cloud Storage"
    sugarsync: "SugarSync"
    swift: "OpenStack Swift object storage"
    tardigrade: "Storj (legacy Tardigrade alias)"
    ulozto: "Uloz.to storage"
    union: "Union/merge multiple remotes into one view"
    uptobox: "Uptobox storage"
    webdav: "WebDAV server or Nextcloud/ownCloud"
    yandex: "Yandex Disk"
    zoho: "Zoho WorkDrive"
}

const rclone_log_levels = {
    DEBUG: "Verbose debug, info, notice, and error output"
    INFO: "Informational transfer notices and errors"
    NOTICE: "Normal notices and errors (default)"
    ERROR: "Errors only"
}

const rclone_win_log_levels = {
    DEBUG: "Debug, info, notice, and error events"
    INFO: "Info, notice, and error events"
    NOTICE: "Notice and error events"
    ERROR: "Error events only"
    OFF: "Disable Windows Event Log output"
}

const rclone_colors = {
    AUTO: "Enable ANSI colors when attached to a terminal"
    NEVER: "Disable ANSI color codes"
    ALWAYS: "Force ANSI color codes even when piped"
}

const rclone_cutoff_modes = {
    HARD: "Stop transferring immediately when limit is reached"
    SOFT: "Stop starting new transfers once limit is reached"
    CAUTIOUS: "Prevent starting transfers that could exceed limit"
}

const rclone_stats_units = {
    bytes: "Display transfer rates in bytes per second"
    bits: "Display transfer rates in bits per second"
}

const rclone_track_renames_strategies = {
    hash: "Match renamed files by content hash"
    modtime: "Match renamed files by modification timestamp"
    leaf: "Match renamed files by leaf filename"
    size: "Match renamed files by exact byte size"
}

const rclone_dump_flags = {
    headers: "HTTP request and response headers"
    bodies: "HTTP request and response headers and bodies"
    requests: "HTTP requests"
    responses: "HTTP responses"
    auth: "Include Authorization headers in HTTP dumps"
    filters: "Compiled file filter regular expressions"
    goroutines: "Dump live Go goroutines on exit"
    openfiles: "List open file descriptors on exit"
    mapper: "Metadata mapper input and output JSON"
}

const rclone_hashes = {
    md5: "128-bit MD5 hash"
    sha1: "160-bit SHA-1 hash"
    sha256: "256-bit SHA-256 hash"
    sha512: "512-bit SHA-512 hash"
    blake3: "256-bit BLAKE3 hash"
    xxh3: "64-bit XXH3 hash"
    xxh128: "128-bit XXH128 hash"
    crc32: "32-bit IEEE CRC-32 checksum"
    whirlpool: "512-bit Whirlpool hash"
    dropbox: "Dropbox block SHA-256 content hash"
    quickxor: "OneDrive QuickXorHash"
    mailru: "Mail.ru Cloud hash"
}

const rclone_dedupe_modes = {
    interactive: "Ask interactively how to resolve each duplicate set"
    skip: "Remove identical files and skip differing duplicates"
    first: "Keep the first duplicate after removing identical copies"
    newest: "Keep the most recently modified duplicate"
    oldest: "Keep the oldest modified duplicate"
    largest: "Keep the largest duplicate file"
    smallest: "Keep the smallest duplicate file"
    rename: "Rename duplicates with a numeric suffix (file-1.ext)"
    list: "List duplicate objects without modifying anything"
}

const rclone_vfs_cache_modes = {
    off: "Read/write directly without local VFS disk caching"
    minimal: "Cache only files opened simultaneously for read and write"
    writes: "Cache files opened for write until upload finishes"
    full: "Cache both reads and writes locally with sparse files"
}

const rclone_bisync_resync_modes = {
    path1: "Make Path2 match Path1 as source of truth"
    path2: "Make Path1 match Path2 as source of truth"
    newer: "Keep the newer version across Path1 and Path2"
    older: "Keep the older version across Path1 and Path2"
    larger: "Keep the larger file across Path1 and Path2"
    smaller: "Keep the smaller file across Path1 and Path2"
    none: "Disable resync mode"
}

const rclone_bisync_check_sync = {
    "true": "Verify final Path1 and Path2 listings match after sync"
    "false": "Skip post-sync listing verification"
    only: "Check existing saved listings without syncing"
}

const rclone_bisync_conflict_resolve = {
    none: "Do not auto-resolve conflicts; rename both sides"
    path1: "Prefer the Path1 version on conflict"
    path2: "Prefer the Path2 version on conflict"
    newer: "Prefer the more recently modified version"
    older: "Prefer the older modified version"
    larger: "Prefer the larger file version"
    smaller: "Prefer the smaller file version"
}

const rclone_bisync_conflict_loser = {
    num: "Rename loser with numbered .conflict1, .conflict2 suffix"
    pathname: "Rename loser with .path1 or .path2 suffix"
    delete: "Delete the losing version on conflict"
}

const rclone_archive_formats = {
    tar: "Uncompressed tar archive"
    "tar.gz": "Gzip-compressed tar archive"
    "tar.bz2": "Bzip2-compressed tar archive"
    "tar.xz": "XZ-compressed tar archive"
    "tar.zst": "Zstandard-compressed tar archive"
    "tar.lz4": "LZ4-compressed tar archive"
    "tar.br": "Brotli-compressed tar archive"
    zip: "ZIP archive"
    sqfs: "SquashFS read-only filesystem image"
}

const rclone_selfupdate_packages = {
    zip: "Standalone binary from official .zip archive"
    deb: "Debian/Ubuntu .deb package"
    rpm: "Fedora/RHEL/SUSE .rpm package"
}

const rclone_nfs_cache_types = {
    memory: "Keep NFS file handle mappings in RAM"
    disk: "Persist NFS file handle mappings on disk"
    symlink: "Store NFS file handle mappings as symlinks"
}

const rclone_tree_sorts = {
    name: "Sort entries alphabetically by name"
    version: "Sort entries alphanumerically by version"
    size: "Sort entries by byte size"
    mtime: "Sort entries by last modification time"
    ctime: "Sort entries by status change time"
}

# Parse INI sections `[remote]` from `rclone.conf` + `RCLONE_CONFIG_<NAME>_TYPE` env vars.
# Pure Nushell file read (`open --raw`) so Nushell's file-read cache watches `rclone.conf` automatically.
def rclone-remotes [--config: path]: nothing -> table<name: string, description: string> {
    let default_cfg = $env.RCLONE_CONFIG? | default (
        ($env.XDG_CONFIG_HOME? | default ($nu.home-dir? | default "~" | path expand | path join ".config"))
        | path join "rclone" "rclone.conf"
    )
    let cfg_path = ($config | default $default_cfg) | path expand
    mut rows = []
    if ($cfg_path | path exists) {
        try {
            mut cur_name = ""
            mut cur_type = ""
            mut cur_desc = ""
            for raw_line in (open --raw $cfg_path | lines) {
                let line = $raw_line | str trim
                if ($line | is-empty) or ($line | str starts-with "#") or ($line | str starts-with ";") {
                    continue
                }
                if ($line | str starts-with "[") and ($line | str ends-with "]") {
                    if not ($cur_name | is-empty) {
                        let d = if not ($cur_desc | is-empty) { $cur_desc } else if not ($cur_type | is-empty) { $"($cur_type) remote" } else { "Configured remote" }
                        $rows = ($rows | append {name: $cur_name, description: $d})
                    }
                    $cur_name = ($line | str substring 1..<-1 | str trim)
                    $cur_type = ""
                    $cur_desc = ""
                } else if not ($cur_name | is-empty) {
                    let kv = $line | parse --regex '^(?<k>[A-Za-z0-9_-]+)\s*=\s*(?<v>.*)$'
                    if not ($kv | is-empty) {
                        let k = $kv.0.k | str lowercase
                        let v = $kv.0.v | str trim
                        if $k == "type" { $cur_type = $v }
                        if $k == "description" { $cur_desc = $v }
                    }
                }
            }
            if not ($cur_name | is-empty) {
                let d = if not ($cur_desc | is-empty) { $cur_desc } else if not ($cur_type | is-empty) { $"($cur_type) remote" } else { "Configured remote" }
                $rows = ($rows | append {name: $cur_name, description: $d})
            }
        } catch {}
    }

    let env_rows = (
        $env
        | transpose k v
        | where k =~ '^RCLONE_CONFIG_[A-Za-z0-9_]+_TYPE$'
        | each {|row|
            let rname = ($row.k | str replace --regex '^RCLONE_CONFIG_(.+)_TYPE$' '$1' | str lowercase)
            {name: $rname, description: $"($row.v) env remote"}
        }
    )
    ($rows ++ $env_rows) | uniq-by name
}

# Configured remote name (without trailing colon) for `rclone config` subcommands.
type rclone-remote-name = string@rclone-remotes.name | string

# Remote path (`remote:path` or `:backend,opt=val:path`) or local filesystem path.
type rclone-target = [
    (
        remote: string@rclone-remotes.name ":" (rpath: string)?
        | ":" backend: string@$rclone_backends ("," opt: string)* ":" (rpath: string)?
    )
] | path

# File path or `-` for standard input.
type rclone-file-or-stdin = string@["-"] | path

# Shared VFS caching and permission flags for `mount` and `serve` commands
type rclone-vfs-flags = (
    --dir-cache-time: string            # Duration to cache directory entries in memory
    --dir-perms: string                 # Directory permissions in octal (default 0777)
    --file-perms: string                # File permissions in octal (default 0666)
    --gid: int                          # Override GID field set by the filesystem
    --no-checksum                       # Skip checksum verification on VFS read/write
    --no-modtime                        # Skip reading or writing modification times
    --no-seek                           # Disallow seeking inside open VFS files
    --poll-interval: string             # Interval to wait between polling for remote changes
    --read-only                         # Mount or serve the VFS as strictly read-only
    --uid: int                          # Override UID field set by the filesystem
    --umask: string                     # Override file permission bits mask (octal)
    --vfs-cache-max-age: string         # Max time since last access to keep objects in VFS cache
    --vfs-cache-max-size: string        # Max total disk size of objects in the VFS cache
    --vfs-cache-min-free-space: string  # Target minimum free disk space on the VFS cache volume
    --vfs-cache-mode: string@$rclone_vfs_cache_modes # VFS local disk caching level
    --vfs-cache-poll-interval: string   # Interval to poll the VFS cache for stale objects
    --vfs-case-insensitive              # Treat filenames as case-insensitive in the VFS
    --vfs-disk-space-total-size: string # Manually report total disk capacity for the VFS
    --vfs-fast-fingerprint              # Use fast (size+modtime only) VFS cache fingerprints
    --vfs-read-ahead: string            # Extra read-ahead bytes buffered in --vfs-cache-mode full
    --vfs-read-chunk-size: string       # Read source objects in range chunks of this size
    --vfs-read-chunk-size-limit: string # Max doubled chunk size ('off' for unlimited)
    --vfs-read-chunk-streams: int       # Number of parallel chunk streams for range reads
    --vfs-read-wait: string             # Time to wait for in-sequence read before seeking
    --vfs-refresh                       # Refresh the VFS directory tree asynchronously on start
    --vfs-used-is-size                  # Compute used space by walking remote object sizes
    --vfs-write-back: string            # Delay after close before uploading VFS-cached writes
    --vfs-write-wait: string            # Time to wait for in-sequence write before erroring
)

# Shared FUSE / WinFsp mount flags
type rclone-mount-flags = (
    --allow-idmap                       # Allow Linux 6.12+ id-mapped mounts (mount2)
    --allow-non-empty                   # Allow mounting over a non-empty directory
    --allow-other                       # Allow FUSE access to other local users
    --allow-root                        # Allow FUSE access to the root user
    --async-read                        # Perform asynchronous kernel FUSE reads
    --attr-timeout: string              # Kernel attribute cache TTL (default 1s)
    --daemon                            # Run mount in background and detach parent
    --daemon-timeout: string            # Kernel response timeout for background daemon
    --daemon-wait: string               # Max time to wait for background mount readiness
    --debug-fuse                        # Log verbose FUSE protocol debug messages
    --default-permissions               # Let kernel enforce POSIX mode bit checks
    --devname: string                   # Custom device name shown in mount table
    --direct-io                         # Use Direct I/O and bypass kernel page cache
    --fuse-flag*: string                # Raw flag passed directly to libfuse/WinFsp
    --max-read-ahead: string            # Max bytes kernel may prefetch on sequential reads
    --mount-case-insensitive            # Report mount to OS as case-insensitive
    --network-mode                      # Mount as network drive rather than fixed disk
    --noappledouble                     # Ignore macOS AppleDouble (._*) and .DS_Store files
    --noapplexattr                      # Ignore all com.apple.* extended attributes
    --option(-o)*: string               # Mount option passed to libfuse/WinFsp
    --volname: string                   # Custom volume name (Windows and macOS)
    --write-back-cache                  # Enable kernel write-back page buffering
)

# Shared HTTP server, TLS, auth, and template flags for `rclone serve` protocols
type rclone-http-serve-flags = (
    --addr*: string                     # IP:Port or :Port to bind the HTTP server on
    --auth-proxy: string                # External helper program mapping auth to backend config
    --baseurl: string                   # URL path prefix to strip when behind a reverse proxy
    --cert: path                        # TLS PEM certificate file (cert + intermediate CA)
    --client-ca: path                   # Client CA certificate file for mutual TLS verification
    --htpasswd: path                    # Apache htpasswd file for basic authentication
    --key: path                         # TLS PEM private key file
    --max-header-bytes: int             # Maximum byte size of incoming HTTP request headers
    --min-tls-version: string@[tls1.0 tls1.1 tls1.2 tls1.3] # Minimum accepted TLS protocol version
    --pass: string                      # Single-user authentication password
    --realm: string                     # HTTP Basic authentication realm banner
    --salt: string                      # Password hashing salt string
    --server-read-timeout: string       # Timeout for reading incoming HTTP requests
    --server-write-timeout: string      # Timeout for writing outgoing HTTP responses
    --template: path                    # Custom HTML directory listing template file
    --unix-socket: path                 # Bind server to a Unix domain socket path
    --user: string                      # Single-user authentication username
)

# Shared check/comparison output report flags
type rclone-check-report-flags = (
    --combined: rclone-file-or-stdin    # Write combined +/-/=/! status report to file
    --differ: rclone-file-or-stdin      # Write non-matching file paths to file
    --error: rclone-file-or-stdin       # Write errored file paths to file
    --match: rclone-file-or-stdin       # Write matching file paths to file
    --missing-on-dst: rclone-file-or-stdin # Write paths missing from destination to file
    --missing-on-src: rclone-file-or-stdin # Write paths missing from source to file
    --one-way                           # Only verify that source files exist on destination
)

# Sync, transfer, mount, and serve files across cloud storage and local filesystems.
@global
@example "Simulate deleting a remote file or directory (remove `--dry-run` from the command to actually delete)" "rclone -n delete <remote_name>:<path_to_file_or_directory>"
export extern rclone [
    (
        --verbose(-v)*                  # Print more details (repeat -vv for debug)
        | --quiet(-q)                   # Print as little output as possible
        | --log-level: string@$rclone_log_levels | string  # Log severity level
    )?
    (
        --delete-before                 # Delete extraneous destination files before transfer
        | --delete-during               # Delete extraneous destination files during transfer
        | --delete-after                # Delete extraneous destination files after transfer
    )?
    --allow-https-downgrade             # Follow HTTPS-to-HTTP redirects (insecure)
    --ask-password                      # Prompt interactively for encrypted config password
    --auto-confirm                      # Automatically confirm prompts without interaction
    --backup-dir: rclone-target         # Move overwritten or deleted files into this backup dir
    --bind: string                      # Local IPv4/IPv6 address or host for outgoing sockets
    --buffer-size: string               # Per-transfer in-memory read buffer size (default 16Mi)
    --bwlimit: string                   # Bandwidth cap in KiB/s, suffix B|K|M|G, or timetable
    --bwlimit-file: string              # Per-file bandwidth cap in KiB/s or timetable
    --ca-cert*: path                    # Custom CA certificate PEM file to verify servers
    --cache-dir: directory              # Directory used by rclone for local caching
    --check-first                       # Run all comparison checks before starting transfers
    --checkers: int                     # Number of parallel listing/comparison checkers
    --checksum(-c)                      # Compare files by size and hash instead of modtime
    --client-cert: path                 # Client TLS PEM certificate for mutual TLS auth
    --client-key: path                  # Client TLS PEM private key for mutual TLS auth
    --client-pass: string               # Obscured password for --client-key
    --color: string@$rclone_colors | string # Terminal ANSI color mode (AUTO|NEVER|ALWAYS)
    --compare-dest*: rclone-target      # Extra server-side directory to compare against
    --config: path                      # Path to rclone.conf configuration file
    --contimeout: string                # TCP connection establishment timeout (default 1m0s)
    --copy-dest*: rclone-target         # Compare against and server-side copy matching files from dir
    --cpuprofile: path                  # Write Go CPU profile to file
    --cutoff-mode: string@$rclone_cutoff_modes | string # Stop mode when --max-transfer or --max-duration hits
    --default-time: string              # Fallback timestamp used when object modtime is unknown
    --delete-excluded                   # Also delete destination files excluded by filters
    --disable: string                   # Comma-separated backend features to disable ('help' lists)
    --disable-http-keep-alives          # Use each HTTP connection once without keep-alive reuse
    --disable-http2                     # Disable HTTP/2 in the global HTTP transport
    --dry-run(-n)                       # Trial run showing planned changes without writing
    --dscp: string                      # Outgoing IP DSCP traffic class name (e.g. CS1, LE, EF)
    --dump: list<string@$rclone_dump_flags> # Comma-separated debug items to dump
    --dump-bodies                       # Dump HTTP headers and bodies (obsolete; use --dump)
    --dump-headers                      # Dump HTTP headers (obsolete; use --dump)
    --error-on-no-transfer              # Exit with code 9 when zero files were transferred
    --exclude*: string                  # Exclude files matching glob pattern
    --exclude-from*: rclone-file-or-stdin # Read exclude patterns from file ('-' for stdin)
    --exclude-if-present*: string       # Exclude directories containing this marker filename
    --expect-continue-timeout: string   # HTTP 100-continue wait timeout (default 1s)
    --fast-list                         # Use recursive listing calls when backend supports them
    --files-from*: rclone-file-or-stdin # Read exact list of source paths from file ('-' for stdin)
    --files-from-raw*: rclone-file-or-stdin # Read raw unparsed source lines from file
    --files-from0*: rclone-file-or-stdin # Read NUL-separated source paths from file
    --filter(-f)*: string               # Add a +/- file filtering rule
    --filter-from*: rclone-file-or-stdin # Read +/- file filtering rules from file ('-' for stdin)
    --fix-case                          # Rename case-insensitive destination files to match source
    --fs-cache-expire-duration: string  # Cache initialized remotes for this duration
    --fs-cache-expire-interval: string  # Interval between expired remote cache sweeps
    --hash-filter: string               # Partition filenames by hash bucket k/n or @/n
    --header*: string                   # Extra HTTP header 'Key: Value' for all requests
    --header-download*: string          # Extra HTTP header for download transactions
    --header-upload*: string            # Extra HTTP header for upload transactions
    --http-proxy: string                # HTTP proxy URL overriding environment variables
    --human-readable                    # Format byte counts and sizes with Ki/Mi/Gi suffixes
    --ignore-case                       # Make file filter pattern matching case-insensitive
    --ignore-case-sync                  # Ignore filename case differences during sync
    --ignore-checksum                   # Skip post-transfer checksum verification
    --ignore-errors                     # Proceed with deletions even when I/O errors occurred
    --ignore-existing                   # Skip all files that already exist on destination
    --ignore-size                       # Ignore file size differences when comparing objects
    --ignore-times(-I)                  # Transfer all files unconditionally regardless of modtime
    --immutable                         # Fail if any existing destination file would be modified
    --include*: string                  # Include files matching glob pattern
    --include-from*: rclone-file-or-stdin # Read include patterns from file ('-' for stdin)
    --inplace                           # Write directly to destination file without temp file
    --interactive(-i)                   # Prompt interactively before every transfer/delete
    --kv-lock-time: string              # Maximum lock hold duration on internal KV database
    --links(-l)                         # Translate symlinks to/from '.rclonelink' marker files
    --list-cutoff: int                  # Sort directory listings on disk above this entry count
    --log-file: path                    # Write all log messages to this file
    --log-file-compress                 # Compress rotated log files with gzip
    --log-file-max-age: string          # Maximum retention age for rotated log files
    --log-file-max-backups: int         # Maximum number of old rotated log files kept
    --log-file-max-size: string         # Rotate --log-file once it reaches this size
    --log-format: string                # Comma-separated log prefix fields (date,time,microseconds,...)
    --log-systemd                       # Emit systemd journal severity prefixes on log lines
    --low-level-retries: int            # Number of low-level HTTP/API retries per operation
    --max-age: string                   # Only transfer files younger than duration or timestamp
    --max-backlog: int                  # Maximum queued objects in sync/check backlog
    --max-buffer-memory: string         # Cap aggregate memory used by transfer buffers
    --max-connections: int              # Cap simultaneous backend API connections (0 unlimited)
    --max-delete: int                   # Abort sync if deletions exceed this file count
    --max-delete-size: string           # Abort sync if deleted data exceeds this total size
    --max-depth: int                    # Limit directory recursion to N levels
    --max-duration: string              # Maximum duration rclone may transfer data
    --max-errors: int                   # Stop transferring after N errors (0 disables)
    --max-size: string                  # Only transfer files smaller than size (e.g. 100M, 2G)
    --max-stats-groups: int             # Max transfer stats groups retained in memory
    --max-transfer: string              # Maximum total data volume to transfer (e.g. 50G)
    --memprofile: path                  # Write Go heap memory profile to file
    --metadata(-M)                      # Preserve object metadata during copies and syncs
    --metadata-exclude*: string         # Exclude objects whose metadata matches pattern
    --metadata-exclude-from*: rclone-file-or-stdin # Read metadata exclude rules from file
    --metadata-filter*: string          # Add a +/- metadata filtering rule
    --metadata-filter-from*: rclone-file-or-stdin # Read +/- metadata filter rules from file
    --metadata-include*: string         # Include objects whose metadata matches pattern
    --metadata-include-from*: rclone-file-or-stdin # Read metadata include rules from file
    --metadata-mapper: string           # External program transforming metadata before upload
    --metadata-set*: [key: string "=" value: string] # Set metadata key=value when uploading
    --min-age: string                   # Only transfer files older than duration or timestamp
    --min-size: string                  # Only transfer files larger than size (e.g. 10K, 5M)
    --modify-window: string             # Maximum timestamp difference treated as identical
    --multi-thread-chunk-size: string   # Chunk size for multi-threaded downloads/uploads
    --multi-thread-cutoff: string       # Use multi-threaded downloads for files above size
    --multi-thread-streams: int         # Parallel streams per multi-threaded download
    --multi-thread-write-buffer-size: string # Write buffer size in multi-threaded mode
    --name-transform*: string           # Filename transformation rules applied during copy
    --no-check-certificate              # Skip TLS server certificate verification (insecure)
    --no-check-dest                     # Upload unconditionally without checking destination
    --no-console                        # Hide console window (Windows only)
    --no-gzip-encoding                  # Do not request Accept-Encoding: gzip
    --no-traverse                       # Do not pre-traverse destination directory tree
    --no-unicode-normalization          # Do not NFC-normalize Unicode filenames
    --no-update-dir-modtime             # Do not update directory modification times
    --no-update-modtime                 # Do not update destination modtime when content matches
    --order-by: string                  # Transfer ordering rule (e.g. 'size,descending')
    --partial-suffix: string            # Temporary suffix while uploading without --inplace
    --password-command: string          # Command run to supply encrypted config password
    --progress(-P)                      # Display real-time transfer progress in terminal
    --progress-terminal-title           # Update terminal window title with transfer progress
    --rc                                # Start the HTTP remote-control API server
    --rc-addr*: string                  # IP:Port or :Port for the remote-control server
    --rc-allow-origin: string           # Access-Control-Allow-Origin header for RC server
    --rc-allow-host*: string            # Extra Host header value permitted without RC auth
    --rc-baseurl: string                # URL prefix stripped by the remote-control server
    --rc-cert: path                     # TLS PEM certificate for the remote-control server
    --rc-client-ca: path                # Client CA file for mutual TLS on RC server
    --rc-enable-metrics                 # Expose Prometheus /metrics endpoint on RC server
    --rc-files: directory               # Local directory of static files served on RC HTTP port
    --rc-htpasswd: path                 # htpasswd file for remote-control authentication
    --rc-job-expire-duration: string    # Retention duration for finished async RC jobs
    --rc-job-expire-interval: string    # Sweep interval for expiring finished async RC jobs
    --rc-key: path                      # TLS PEM private key for the remote-control server
    --rc-max-header-bytes: int          # Max HTTP request header size for RC server
    --rc-min-tls-version: string@[tls1.0 tls1.1 tls1.2 tls1.3] # Minimum TLS version for RC server
    --rc-no-auth                        # Allow unauthenticated access to RC methods
    --rc-pass: string                   # Basic-auth password for remote-control server
    --rc-realm: string                  # Basic-auth realm name for remote-control server
    --rc-salt: string                   # Password hashing salt for remote-control server
    --rc-serve                          # Allow serving remote objects directly via RC HTTP
    --rc-serve-no-modtime               # Skip reading modtime when serving objects via RC
    --rc-server-read-timeout: string    # HTTP read timeout for remote-control server
    --rc-server-write-timeout: string   # HTTP write timeout for remote-control server
    --rc-template: path                 # HTML template used by --rc-serve listings
    --rc-user: string                   # Basic-auth username for remote-control server
    --rc-web-fetch-url: string          # Release metadata URL for WebGUI (deprecated)
    --rc-web-gui                        # Launch WebGUI on localhost (deprecated; use gui)
    --rc-web-gui-force-update           # Force redownload of WebGUI bundle (deprecated)
    --rc-web-gui-no-open-browser        # Do not auto-open browser for WebGUI (deprecated)
    --rc-web-gui-update                 # Check and update WebGUI bundle (deprecated)
    --refresh-times                     # Refresh remote modtimes when hashes match
    --retries: int                      # Retry whole high-level operations N times on failure
    --retries-sleep: string             # Sleep interval between high-level operation retries
    --server-side-across-configs        # Allow server-side copies across distinct remote configs
    --size-only                         # Compare files by byte size only, ignoring modtime/hash
    --stats: string                     # Interval between stats summaries (e.g. 30s, 1m; 0 off)
    --stats-file-name-length: int       # Max filename display length in stats (0 unlimited)
    --stats-log-level: string@$rclone_log_levels | string # Log level used for periodic --stats lines
    --stats-one-line                    # Format transfer stats onto a single summary line
    --stats-one-line-date               # Prefix single-line stats with current date and time
    --stats-one-line-date-format: string # Custom Go time layout for --stats-one-line-date
    --stats-unit: string@$rclone_stats_units # Show transfer rates in 'bytes' or 'bits' per second
    --streaming-upload-cutoff: string   # Switch unknown-size uploads to chunked above cutoff
    --suffix: string                    # Suffix appended to backed-up or displaced files
    --suffix-keep-extension             # Insert --suffix before file extension
    --syslog                            # Send log output to local syslog daemon
    --syslog-facility: string           # Syslog facility name (e.g. DAEMON, KERN, USER)
    --temp-dir: directory               # Directory used for temporary files
    --timeout: string                   # I/O idle timeout (default 5m0s; 0 disables)
    --tpslimit: number                  # Limit HTTP transactions per second (0 unlimited)
    --tpslimit-burst: int               # Max transaction burst allowed for --tpslimit
    --track-renames                     # Detect renamed files during sync and move server-side
    --track-renames-strategy: list<string@$rclone_track_renames_strategies> # Criteria for --track-renames
    --transfers: int                    # Number of file transfers to run in parallel
    --update(-u)                        # Skip files that have a newer modtime on destination
    --use-cookies                       # Enable in-memory HTTP session cookie jar
    --use-json-log                      # Format log entries as structured JSON lines
    --use-mmap                          # Use mmap buffer allocator to return memory promptly
    --use-server-modtime                # Compare using server upload time instead of metadata
    --user-agent: string                # Custom HTTP User-Agent string
    --version(-V)                       # Print rclone version and build details
    --windows-event-log-level: string@$rclone_win_log_levels # Windows Event Log severity level
    --help(-h)                          # Show help for rclone
]

# Get quota and storage usage information from a remote.
export extern "rclone about" [
    --full                              # Print exact byte counts instead of human-readable units
    --json                              # Format quota report as JSON
    remote: rclone-target               # Remote or local filesystem to query (e.g. drive:)
]

# Perform create, extract, or list actions on archive files.
export extern "rclone archive" []

# Create an archive from source files and write it to destination.
export extern "rclone archive create" [
    --format: string@$rclone_archive_formats | string # Explicit archive format (or infer from extension)
    --full-path                         # Use source path as entry prefix inside archive
    --prefix: string                    # Custom path prefix for entries inside archive
    source: rclone-target               # Source files or directory to archive
    dest?: rclone-target                # Destination archive file (stdout if omitted)
]

# Extract an archive from source into destination.
export extern "rclone archive extract" [
    source: rclone-target               # Source archive file to extract
    dest: rclone-target                 # Destination directory for extracted entries
]

# List entries stored inside a remote or local archive file.
export extern "rclone archive list" [
    --dirs-only                         # List directory entries only
    --files-only                        # List regular file entries only
    --long                              # Show extended entry sizes and timestamps
    --plain                             # Print bare entry paths only
    source: rclone-target               # Archive file to inspect
]

# Perform headless OAuth2 remote authorization in a local browser.
export extern "rclone authorize" [
    --auth-no-open-browser              # Print auth URL without launching browser automatically
    --template: path                    # Custom HTML template for the OAuth callback page
    backend: string@$rclone_backends    # Backend type to authorize (e.g. drive, dropbox, box)
    token_or_client_id?: string         # Base64 config blob or OAuth2 client_id
    client_secret?: string              # OAuth2 client_secret when client_id is supplied
]

# Run a backend-specific maintenance or extension command.
export extern "rclone backend" [
    --json                              # Always format backend response as JSON
    --option(-o)*: string               # Backend command option as key=value or key
    command: string                     # Backend-specific command name (e.g. help, features)
    remote: rclone-target               # Target remote:path
    ...args: string                     # Additional arguments passed to the backend command
]

# Perform bidirectional synchronization between two paths.
export extern "rclone bisync" [
    --backup-dir1: rclone-target        # Non-overlapping backup directory on Path1's remote
    --backup-dir2: rclone-target        # Non-overlapping backup directory on Path2's remote
    --check-access                      # Verify RCLONE_TEST marker files match on both sides
    --check-filename: string            # Marker filename used by --check-access
    --check-sync: string@$rclone_bisync_check_sync # Post-sync final listing verification mode
    --compare: string                   # Comma-separated compare fields (size,modtime,checksum)
    --conflict-loser: string@$rclone_bisync_conflict_loser # Action applied to conflict loser
    --conflict-resolve: string@$rclone_bisync_conflict_resolve # Automatic conflict winner policy
    --conflict-suffix: string           # Custom rename suffix for conflicting files
    --create-empty-src-dirs             # Propagate creation and deletion of empty directories
    --debugname: string                 # Trace a single filename across bisync stages
    --download-hash                     # Compute hashes by downloading when remote lacks hash
    --filters-file: path                # File containing bisync filter rules (MD5-tracked)
    --force                             # Bypass --max-delete safety abort threshold
    --ignore-listing-checksum           # Omit checksums when recording listing snapshots
    --localtime                         # Format listing timestamps in local timezone
    --max-delete-renames-aware          # Exclude tracked renames from --max-delete limit
    --max-lock: string                  # Expire bisync lock files older than duration (>=2m)
    --no-cleanup                        # Retain temporary working listing files after run
    --no-slow-hash                      # Skip listing checksums on backends with slow hashing
    --recover                           # Automatically recover from interrupted runs without --resync
    --remove-empty-dirs                 # Remove all empty directories on both sides at cleanup
    --resilient                         # Allow retrying recoverable errors on future runs
    --resync(-1)                        # Initialize bisync baseline (equivalent to --resync-mode path1)
    --resync-mode: string@$rclone_bisync_resync_modes # Winner strategy during initial resync run
    --slow-hash-sync-only               # Ignore slow hashes during listing, use during sync
    --workdir: directory                # Custom local directory for bisync state and listings
    path1: rclone-target                # First remote:path or local directory
    path2: rclone-target                # Second remote:path or local directory
]

# Print cache backend statistics for a remote.
export extern "rclone cachestats" [
    source: rclone-target               # Cache remote to inspect
]

# Concatenate remote files and write their contents to standard output.
export extern "rclone cat" [
    --count: int                        # Print at most N bytes (-1 for all)
    --discard                           # Read and discard bytes instead of writing to stdout
    --head: int                         # Only print the first N bytes
    --offset: int                       # Byte offset to start reading from (negative from end)
    --separator: string                 # String printed between multiple concatenated files
    --tail: int                         # Only print the last N bytes
    remote: rclone-target               # Remote file or directory to print
]

# Verify that files in source and destination match by size and hash.
export extern "rclone check" [
    --checkfile(-C): string@$rclone_hashes | string # Treat source:path as a SUM file of this hash type
    --download                          # Compare actual bytes by downloading both sides
    ...rclone-check-report-flags
    source: rclone-target               # Source remote:path (or SUM file with --checkfile)
    dest: rclone-target                 # Destination remote:path to verify
]

# Check destination files against an existing hash SUM file.
export extern "rclone checksum" [
    --download                          # Compute hashes locally by downloading file contents
    ...rclone-check-report-flags
    hash: string@$rclone_hashes | string # Hash algorithm used in the SUM file
    sumfile: rclone-target              # SUM file containing expected digests
    dest: rclone-target                 # Destination remote:path to validate
]

# Empty trash or clean up temporary/deleted versions on a remote.
export extern "rclone cleanup" [
    remote: rclone-target               # Remote:path to clean up
]

# Mount a remote on a local mountpoint via cgo libfuse / WinFsp.
export extern "rclone cmount" [
    ...rclone-mount-flags
    ...rclone-vfs-flags
    remote: rclone-target               # Remote:path to mount
    mountpoint: directory               # Local mountpoint directory (or drive letter on Windows)
]

# Output shell autocompletion scripts for bash, zsh, fish, or powershell.
export extern "rclone completion(genautocomplete)" []

# Output bash completion script for rclone.
export extern "rclone completion bash" [
    output_file?: path                  # Output file (default /etc/bash_completion.d/rclone; '-' stdout)
]

# Output zsh completion script for rclone.
export extern "rclone completion zsh" [
    output_file?: path                  # Output file ('-' writes to stdout)
]

# Output fish completion script for rclone.
export extern "rclone completion fish" [
    output_file?: path                  # Output file ('-' writes to stdout)
]

# Output PowerShell completion script for rclone.
export extern "rclone completion powershell" [
    output_file?: path                  # Output file (stdout if omitted)
]

# Enter an interactive configuration session or manage rclone.conf via subcommands.
export extern "rclone config" []

# Create a new remote entry with name, backend type, and key=value options.
export extern "rclone config create" [
    --all                               # Ask the full set of interactive configuration questions
    --continue                          # Continue a non-interactive config state machine step
    (
        --obscure                       # Force password fields to be obscured
        | --no-obscure                  # Store password fields literally without obscuring
    )?
    --no-output                         # Suppress printing the created remote stanza
    --non-interactive                   # Return JSON config questions instead of prompting
    --result: string                    # Answer value passed back with --continue
    --state: string                     # Opaque state token passed back with --continue
    name: string                        # New remote name
    type: string@$rclone_backends       # Backend storage type
    ...options: string                  # Backend key value pairs or key=value parameters
]

# Delete an existing remote from the configuration file.
export extern "rclone config delete" [
    name: rclone-remote-name            # Configured remote name to delete
]

# Disconnect and revoke OAuth token on a remote if supported.
export extern "rclone config disconnect" [
    remote: rclone-target               # Remote to disconnect (e.g. drive:)
]

# Dump the entire decrypted configuration file as JSON.
export extern "rclone config dump" []

# Enter an interactive session to edit the rclone configuration.
export extern "rclone config edit" []

# Manage password encryption of the rclone.conf file.
export extern "rclone config encryption" []

# Verify that the configuration file is encrypted and password works.
export extern "rclone config encryption check" []

# Remove password encryption from the configuration file.
export extern "rclone config encryption remove" []

# Set or change the configuration file encryption password.
export extern "rclone config encryption set" []

# Show the filesystem path of the active rclone.conf file.
export extern "rclone config file" []

# Update obscured password attributes in an existing remote.
export extern "rclone config password" [
    name: rclone-remote-name            # Configured remote name
    ...options: string                  # Password field key and clear-text value pairs
]

# Show filesystem paths used for config, cache, and temporary files.
export extern "rclone config paths" []

# Dump all available backend providers and their option schemas as JSON.
export extern "rclone config providers" []

# Re-authenticate an existing remote interactively.
export extern "rclone config reconnect" [
    remote: rclone-target               # Remote to reconnect (e.g. drive:)
]

# Print redacted configuration file, or redacted stanza for one remote.
export extern "rclone config redacted" [
    remote?: rclone-remote-name         # Optional single remote name to redact
]

# Print decrypted configuration file, or stanza for a single remote.
export extern "rclone config show" [
    remote?: rclone-remote-name         # Optional single remote name to print
]

# Print equivalent `:backend,opt=val:` connection string for a remote.
export extern "rclone config string" [
    remote: rclone-remote-name          # Configured remote name
]

# Ensure the rclone.conf configuration file exists on disk.
export extern "rclone config touch" []

# Unset one or more option keys in an existing remote stanza.
export extern "rclone config unset" [
    name: rclone-remote-name            # Configured remote name
    key: string                         # First option key to unset
    ...keys: string                     # Additional option keys to unset
]

# Update options on an existing remote entry.
export extern "rclone config update" [
    --all                               # Ask the full set of interactive configuration questions
    --continue                          # Continue a non-interactive config state machine step
    (
        --obscure                       # Force password fields to be obscured
        | --no-obscure                  # Store password fields literally without obscuring
    )?
    --no-output                         # Suppress printing the updated remote stanza
    --non-interactive                   # Return JSON config questions instead of prompting
    --result: string                    # Answer value passed back with --continue
    --state: string                     # Opaque state token passed back with --continue
    name: rclone-remote-name            # Configured remote name to update
    ...options: string                  # Option key value pairs or key=value assignments
]

# Print account info about the logged-in user on a remote.
export extern "rclone config userinfo" [
    --json                              # Format user account metadata as JSON
    remote: rclone-target               # Remote to query (e.g. drive:)
]

# Convert file and directory names in place using --name-transform rules.
export extern "rclone convmv" [
    --create-empty-src-dirs             # Preserve empty source directories during rename
    --delete-empty-src-dirs             # Delete empty source directories after rename
    dest: rclone-target                 # Remote:path whose filenames will be transformed
]

# Copy new and changed files from source to dest without deleting from dest.
@example "Copy a file or directory from the local machine to the remote destination" "rclone copy <path_to_source_file_or_directory> <remote_name>:<path_to_directory>"
@example "Copy files changed within the past 24 hours to a remote from the local machine, asking the user to confirm each file" "rclone copy -i --max-age 24h <remote_name>:<path_to_directory> <path_to_local_directory>"
@example "Copy /local/path to the remote" "rclone copy /local/path remote:path"
@example "Server side Copy" "rclone copy s3:oldbucket s3:newbucket"
export extern "rclone copy" [
    --create-empty-src-dirs             # Create empty source directories on destination
    source: rclone-target               # Source remote:path or local path
    dest: rclone-target                 # Destination remote:path or local directory
]

# Copy a single file (or directory) from source path to exact dest path.
export extern "rclone copyto" [
    source: rclone-target               # Source file or directory
    dest: rclone-target                 # Exact destination file or directory path
]

# Stream an HTTP/HTTPS URL directly into a remote destination path.
export extern "rclone copyurl" [
    --auto-filename(-a)                 # Derive destination filename from the URL path
    --header-filename                   # Derive filename from Content-Disposition header
    --no-clobber                        # Never overwrite an existing destination file
    --print-filename(-p)                # Print resolved filename from --auto-filename
    --stdout                            # Stream URL response bytes to stdout
    --urls                              # Read CSV file of URLs instead of single URL
    url: string                         # Source URL (or CSV file when --urls is set)
    dest?: rclone-target                # Destination remote:path (omit with --stdout)
]

# Verify the integrity of a crypt remote against an unencrypted source.
export extern "rclone cryptcheck" [
    ...rclone-check-report-flags
    source: rclone-target               # Unencrypted source remote:path
    crypted: rclone-target              # Target crypt remote:path
]

# Decode encrypted filenames on a crypt remote (or encode with --reverse).
export extern "rclone cryptdecode" [
    --reverse                           # Encrypt plaintext filenames instead of decrypting
    crypted: rclone-target              # Configured crypt remote:
    filename: string                    # First filename to decode (or encode)
    ...filenames: string                # Additional filenames to decode (or encode)
]

# Find duplicate filenames or content hashes and merge, delete, or rename them.
export extern "rclone dedupe" [
    --by-hash                           # Group duplicates by identical content hash instead of name
    --dedupe-mode: string@$rclone_dedupe_modes # Duplicate resolution mode
    mode_or_remote: string@$rclone_dedupe_modes | rclone-target # Dedupe mode or remote:path
    remote?: rclone-target              # Target remote:path when mode is given positionally
]

# Delete files matching filters under path without removing directories.
export extern "rclone delete" [
    --rmdirs                            # Also remove empty directories beneath root
    remote: rclone-target               # Remote:path whose matching files will be deleted
]

# Delete a single file object from a remote.
export extern "rclone deletefile" [
    remote: rclone-target               # Exact remote:file path to delete
]

# Write rclone Markdown reference documentation into an output directory.
export extern "rclone gendocs" [
    output_directory: directory         # Destination directory for generated Markdown docs
]

# Speak the git-annex external special remote protocol over stdin/stdout.
export extern "rclone gitannex" []

# Launch the local web-based rclone GUI.
export extern "rclone gui" [
    --addr*: string                     # IP:Port for the GUI HTTP server
    --api-addr*: string                 # IP:Port for the backing RC API server
    --enable-metrics                    # Expose Prometheus /metrics endpoint
    --no-auth                           # Disable authentication on the backing RC API
    --no-check-usage                    # Skip automatic remote quota checks in the GUI
    --no-open-browser                   # Do not launch the web browser automatically
    --pass: string                      # Basic-auth password for RC API
    --user: string                      # Basic-auth username for RC API
    path?: string                       # Optional initial GUI route path
]

# Compute or verify hash digests for all objects in remote:path.
export extern "rclone hashsum" [
    --base64                            # Print digests in Base64 instead of hexadecimal
    --checkfile(-C): rclone-target      # Validate objects against an existing SUM file
    --download                          # Hash bytes locally by downloading objects
    --output-file: path                 # Write hashsum lines to file instead of stdout
    hash?: string@$rclone_hashes | string # Hash algorithm (omit to list supported hashes)
    remote?: rclone-target              # Target remote:path to hash
]

# Show help for rclone commands, global flags, or storage backends.
export extern "rclone help" [
    topic?: string                      # Command name or help subtopic
]

# Show detailed configuration options for a specific storage backend.
export extern "rclone help backend" [
    backend: string@$rclone_backends    # Storage backend name (e.g. s3, drive, crypt)
]

# List all compiled-in rclone storage backends.
export extern "rclone help backends" []

# Search and display global rclone command-line flags.
export extern "rclone help flags" [
    --group: string                     # Restrict output to a specific flag group
    --name                              # Match filter substring against flag names only
    filter?: string                     # Optional filter substring or regex
]

# Generate static HTML/JSON/text directory index files inside a remote.
export extern "rclone index" [
    --changed*: string                  # Only re-index directories affected by changed path
    --changed-combined*: rclone-file-or-stdin # Read changed paths from a --combined sync report
    --changed-from*: rclone-file-or-stdin # Read changed paths from file ('-' for stdin)
    --changed-max-dirs: int             # Fall back to full index above this directory count
    --dir-time: string@[none leaf all]  # How directory modification times are computed
    --index-exclude*: string            # Skip writing index files in matching directories
    --index-exclude-from*: rclone-file-or-stdin # Read directory exclude patterns from file
    --index-filter*: string             # Add a +/- rule for indexed directories
    --index-filter-from*: rclone-file-or-stdin # Read directory filter rules from file
    --index-include*: string            # Only write index files in matching directories
    --index-include-from*: rclone-file-or-stdin # Read directory include patterns from file
    --index-max-depth: int              # Only write index files up to N directories deep
    --index-rewrite                     # Rewrite index listings even when unchanged
    --link-index                        # Link to dir/NAME instead of bare dir/
    --no-modtime                        # Omit modification times from generated listings
    --output*: string                   # Listing file to write per directory as NAME=FORMAT
    --print-template: string            # Print built-in template for FORMAT and exit
    remote?: rclone-target              # Target remote:path to index
]

# Create or revoke a public sharing URL for a remote file or folder.
export extern "rclone link" [
    --expire: string                    # Duration until the shared link expires
    --unlink                            # Remove an existing public sharing link
    remote: rclone-target               # Remote file or folder to share
]

# List all remotes defined in rclone.conf and environment variables.
export extern "rclone listremotes" [
    --description: string               # Filter remotes by description glob
    --exact                             # Match filter strings literally instead of as globs
    --json                              # Format remote list as JSON array
    --long                              # Show remote backend type and description columns
    --name: string                      # Filter remotes by name glob
    --order-by: string                  # Sort output fields (e.g. 'type,name=descending')
    --source: string@[file environment] # Filter remotes by definition source
    --type: string@$rclone_backends | string # Filter remotes by backend type
    filter?: string                     # Optional name glob filter
]

# List size and relative path of all objects recursively under remote:path.
@example "Lists a re" "rclone ls remote:path"
export extern "rclone ls" [
    --output-file: path                 # Write listing to file instead of stdout
    remote: rclone-target               # Remote:path to list
]

# List directories, containers, or buckets under remote:path.
export extern "rclone lsd" [
    --output-file: path                 # Write listing to file instead of stdout
    --recursive(-R)                     # Recurse through all subdirectories
    remote: rclone-target               # Remote:path whose directories will be listed
]

# List objects and directories formatted for easy script parsing.
@example "List contents of a directory on an rclone remote" "rclone lsf <remote_name>:<path_to_directory>"
export extern "rclone lsf" [
    --absolute                          # Prefix listed relative paths with leading '/'
    --csv                               # Quote fields in RFC 4180 CSV format
    --dir-slash(-d)                     # Append trailing '/' to directory names
    --dirs-only                         # List directories only
    --files-only                        # List regular files only
    --format(-F): string                # Field format letters (p=path, s=size, t=time, h=hash, ...)
    --hash: string@$rclone_hashes | string # Hash type used when 'h' appears in --format
    --output-file: path                 # Write listing to file instead of stdout
    --recursive(-R)                     # Recurse into subdirectories
    --separator(-s): string             # Field separator string (default ';')
    --time-format(-t): string           # Custom Go time format or 'max' precision
    remote: rclone-target               # Remote:path to list
]

# List directories and objects under remote:path as structured JSON.
export extern "rclone lsjson" [
    --dirs-only                         # Include directories only
    --encrypted                         # Include encrypted names from crypt remotes
    --files-only                        # Include regular files only
    --hash                              # Include object checksums in JSON entries
    --hash-type*: string@$rclone_hashes | string # Restrict included hashes to given types
    --metadata(-M)                      # Include backend metadata dictionary on each item
    --no-mimetype                       # Skip determining MIME types to speed up listing
    --no-modtime                        # Skip reading modification times to speed up listing
    --original                          # Include underlying object IDs on wrapped remotes
    --output-file: path                 # Write JSON listing to file instead of stdout
    --recursive(-R)                     # Recurse through all subdirectories
    --stat                              # Return single JSON object for exact pointed-to path
    remote: rclone-target               # Remote:path to list as JSON
]

# List objects with byte size, modification timestamp, and relative path.
export extern "rclone lsl" [
    --output-file: path                 # Write listing to file instead of stdout
    remote: rclone-target               # Remote:path to list
]

# Produce or verify an MD5 checksum file for all objects in remote:path.
export extern "rclone md5sum" [
    --base64                            # Print MD5 digests in Base64 instead of hex
    --checkfile(-C): rclone-target      # Verify against an existing MD5 SUM file
    --download                          # Hash bytes locally by downloading objects
    --output-file: path                 # Write md5sum output to file instead of stdout
    remote: rclone-target               # Remote:path to hash
]

# Create remote container, bucket, or directory path if it does not exist.
export extern "rclone mkdir" [
    remote: rclone-target               # Remote:path directory or bucket to create
]

# Mount a remote as a local FUSE / WinFsp filesystem on a mountpoint.
@example "Mount rclone remote (experimental)" "rclone mount <remote_name>:<path_to_directory> <path_to_mount_point>"
export extern "rclone mount" [
    ...rclone-mount-flags
    ...rclone-vfs-flags
    remote: rclone-target               # Remote:path to mount
    mountpoint: directory               # Local mountpoint directory (or drive letter)
]

# Mount a remote using the go-fuse v2 FUSE implementation on Linux.
export extern "rclone mount2" [
    ...rclone-mount-flags
    ...rclone-vfs-flags
    remote: rclone-target               # Remote:path to mount
    mountpoint: directory               # Local mountpoint directory
]

# Move files from source to dest, deleting transferred source files.
export extern "rclone move" [
    --create-empty-src-dirs             # Create empty source directories on destination
    --delete-empty-src-dirs             # Remove emptied source directories after move
    source: rclone-target               # Source remote:path or local path
    dest: rclone-target                 # Destination remote:path or local directory
]

# Move or rename a single file or directory from source to exact dest path.
export extern "rclone moveto" [
    source: rclone-target               # Source file or directory path
    dest: rclone-target                 # Exact destination file or directory path
]

# Explore a remote interactively with an ncdu-style terminal disk usage UI.
export extern "rclone ncdu" [
    remote: rclone-target               # Remote:path to browse
]

# Mount a remote on Unix by running an internal loopback NFSv3 server.
export extern "rclone nfsmount" [
    --nfs-cache-dir: directory          # Directory used by disk/symlink NFS handle cache
    --nfs-cache-handle-limit: int       # Maximum NFS file handles cached simultaneously
    --nfs-cache-type: string@$rclone_nfs_cache_types # NFS handle cache backend
    --nfs-mount-path: string            # Subpath of the remote to mount via NFS
    --sudo                              # Run OS mount/umount commands via sudo
    ...rclone-mount-flags
    ...rclone-vfs-flags
    remote: rclone-target               # Remote:path to mount via NFS
    mountpoint: directory               # Local mountpoint directory
]

# Obscure a plaintext password for use inside rclone.conf (`-` reads stdin).
export extern "rclone obscure" [
    password: string                    # Plaintext password (or '-' to read from stdin)
]

# Delete a remote path and all of its contents, bypassing filters.
export extern "rclone purge" [
    remote: rclone-target               # Remote:path to permanently remove
]

# Execute a remote-control API call against a running rclone instance.
export extern "rclone rc" [
    --arg(-a)*: string                  # Positional string placed in '_arg' array
    --json: string                      # Raw JSON request object (replaces key=value args)
    --loopback                          # Run RC call in-process instead of over HTTP
    --no-output                         # Suppress printing the JSON response
    --opt(-o)*: string                  # Option key=value placed in '_config' / '_filter'
    --pass: string                      # Basic-auth password for RC server
    --unix-socket: path                 # Connect to RC server over Unix domain socket
    --url: string                       # Base HTTP URL of RC server (default http://localhost:5572/)
    --user: string                      # Basic-auth username for RC server
    command?: string                    # RC endpoint path (e.g. core/stats, operations/list)
    ...params: string                   # Request parameters as key=value or key:=json
]

# Stream standard input into a new remote file object.
export extern "rclone rcat" [
    --size: int                         # Optional exact byte size hint to preallocate
    remote: rclone-target               # Destination remote:file path
]

# Run rclone daemon listening strictly for remote-control (RC) commands.
export extern "rclone rcd" [
    serve_dir?: directory               # Optional local static files directory to serve
]

# Reveal an obscured password from rclone.conf.
export extern "rclone reveal" [
    password: string                    # Obscured password string
]

# Remove an empty directory on a remote.
export extern "rclone rmdir" [
    remote: rclone-target               # Empty remote:path directory to remove
]

# Recursively remove all empty directories under remote:path.
export extern "rclone rmdirs" [
    --leave-root                        # Keep the top-level root directory even if empty
    remote: rclone-target               # Remote:path under which empty dirs are removed
]

# Update the rclone binary in place to the latest stable or beta release.
export extern "rclone selfupdate(self-update)" [
    (
        --stable                        # Install latest stable release (default)
        | --beta                        # Install latest beta build
    )?
    --check                             # Check available versions without downloading
    --output: path                      # Save downloaded binary/package to path instead of replacing
    --package: string@$rclone_selfupdate_packages # Download format (zip, deb, or rpm)
    --version: string                   # Install a specific rclone version string
]

# Serve a remote over HTTP, WebDAV, SFTP, FTP, S3, NFS, DLNA, Docker, or Restic.
export extern "rclone serve" []

# Serve multimedia from remote:path over UPnP / DLNA.
export extern "rclone serve dlna" [
    --addr: string                      # IP:Port or :Port for DLNA HTTP server (default :7879)
    --announce-interval: string         # Interval between SSDP multicast announcements
    --interface*: string                # Network interface name used for SSDP multicast
    --log-trace                         # Log full UPnP SOAP traffic
    --name: string                      # Friendly DLNA media server display name
    ...rclone-vfs-flags
    remote: rclone-target               # Remote:path to serve over DLNA
]

# Run rclone as a Docker volume plugin daemon.
export extern "rclone serve docker" [
    --base-dir: directory               # Local base directory where Docker volumes mount
    --forget-state                      # Do not restore previously mounted volumes on start
    --no-spec                           # Do not write Docker plugin .spec/.json file
    --socket-addr: string               # Unix socket path or host:port for plugin API
    --socket-gid: int                   # Group ID owner for Unix plugin socket
    ...rclone-mount-flags
    ...rclone-vfs-flags
]

# Serve remote:path over FTP or explicit/implicit FTPS.
export extern "rclone serve ftp" [
    --addr: string                      # IP:Port or :Port to bind FTP server (default localhost:2121)
    --auth-proxy: string                # External auth proxy command
    --cert: path                        # TLS PEM certificate chain for FTPS
    --key: path                         # TLS PEM private key for FTPS
    --pass: string                      # FTP login password (empty accepts any password)
    --passive-port: string              # Passive data port range (default 30000-32000)
    --public-ip: string                 # Public IPv4 address advertised for PASV replies
    --tls                               # Require implicit FTPS on every connection
    --user: string                      # FTP login username (default anonymous)
    ...rclone-vfs-flags
    remote: rclone-target               # Remote:path to serve over FTP
]

# Serve remote:path as a browsable HTTP/HTTPS file server.
export extern "rclone serve http" [
    --disable-dir-list                  # Return 404 instead of HTML index on directory GET
    --disable-zip                       # Disable on-the-fly .zip archive downloads of folders
    ...rclone-http-serve-flags
    ...rclone-vfs-flags
    remote: rclone-target               # Remote:path to serve over HTTP
]

# Serve remote:path over NFSv3.
export extern "rclone serve nfs" [
    --addr: string                      # IP:Port or :Port to bind NFSv3 server
    --nfs-cache-dir: directory          # Directory used by disk/symlink NFS handle cache
    --nfs-cache-handle-limit: int       # Max file handles kept in NFS handle cache
    --nfs-cache-type: string@$rclone_nfs_cache_types # NFS handle cache backend
    ...rclone-vfs-flags
    remote: rclone-target               # Remote:path to export via NFSv3
]

# Serve remote:path as a restic REST backup repository endpoint.
export extern "rclone serve restic" [
    --append-only                       # Disallow deleting or overwriting existing repo blobs
    --cache-objects                     # Cache listed restic repository object inventory
    --private-repos                     # Restrict authenticated users to /<username> sub-repos
    --stdio                             # Speak HTTP/2 directly over stdin and stdout
    ...rclone-http-serve-flags
    remote: rclone-target               # Remote:path backing the restic REST server
]

# Serve remote:path as an S3-compatible object storage gateway.
export extern "rclone serve s3" [
    --auth-key*: string                 # AWS v4 credential pair 'ACCESS_KEY_ID,SECRET_ACCESS_KEY'
    --directory-markers(--no-cleanup)   # Expose every directory as an S3 directory marker object
    --disable-multipart-streaming       # Buffer multipart uploads instead of streaming
    --etag-hash: string                 # Hash algorithm used for ETag ('MD5', 'auto', or '')
    --force-path-style                  # Use path-style bucket URLs instead of virtual-hosted
    --metadata-max-objects: int         # Max per-user objects whose metadata is cached in RAM
    --multipart-expiry: string          # Abort idle multipart uploads older than duration
    --multipart-max-uploads: int        # Max concurrent streamed multipart uploads per user
    --multipart-streaming-buffer-limit: string # Max memory buffered per streamed multipart upload
    --multipart-streaming-buffer-total: string # Max total memory across all multipart uploads
    ...rclone-http-serve-flags
    ...rclone-vfs-flags
    remote: rclone-target               # Remote:path to serve over S3 API
]

# Serve remote:path over SSH / SFTP.
export extern "rclone serve sftp" [
    --addr*: string                     # IP:Port or :Port to bind SFTP server (default localhost:2022)
    --auth-proxy: string                # External auth proxy command
    --authorized-keys: path             # SSH authorized_keys file (default ~/.ssh/authorized_keys)
    --key*: path                        # SSH private host key file (repeatable; auto-generated if empty)
    --max-connections: int              # Maximum concurrent SFTP client sessions
    --no-auth                           # Accept connections without SSH authentication
    --pass: string                      # Password authentication secret
    --stdio                             # Run SFTP subsystem directly over stdin/stdout
    --user: string                      # Username for SFTP login
    ...rclone-vfs-flags
    remote: rclone-target               # Remote:path to serve over SFTP
]

# Serve remote:path over WebDAV (HTTP/HTTPS).
export extern "rclone serve webdav" [
    --disable-dir-list                  # Disable HTML directory listings on browser GET
    --disable-zip                       # Disable zip archive downloads of directories
    --etag-hash: string                 # Hash algorithm used for WebDAV ETag headers
    ...rclone-http-serve-flags
    ...rclone-vfs-flags
    remote: rclone-target               # Remote:path to serve over WebDAV
]

# Change the cloud storage class / tier of objects in remote:path.
export extern "rclone settier" [
    tier: string                        # Target storage tier (e.g. STANDARD, GLACIER, ARCHIVE, HOT, COOL)
    remote: rclone-target               # Remote:path whose objects will change storage tier
]

# Produce or verify a SHA-1 checksum file for all objects in remote:path.
export extern "rclone sha1sum" [
    --base64                            # Print SHA-1 digests in Base64 instead of hex
    --checkfile(-C): rclone-target      # Verify against an existing SHA-1 SUM file
    --download                          # Hash bytes locally by downloading objects
    --output-file: path                 # Write sha1sum output to file instead of stdout
    remote: rclone-target               # Remote:path to hash
]

# Print the total object count and aggregate byte size in remote:path.
export extern "rclone size" [
    --json                              # Format count and total byte size as JSON
    remote: rclone-target               # Remote:path to measure
]

# Make source and dest identical, modifying destination only.
@example "Mirror a specific file or directory (Note: Unlike copy, sync removes files from the remote if it does not exist locally)" "rclone sync <path_to_file_or_directory> <remote_name>:<path_to_directory>"
@example "Sync /local/path to the remote" "rclone sync /local/path remote:path"
export extern "rclone sync" [
    --create-empty-src-dirs             # Create empty source directories on destination
    source: rclone-target               # Source remote:path or local path
    dest: rclone-target                 # Destination remote:path or local directory
]

# Run diagnostic, benchmark, and test utilities on remotes or local data.
export extern "rclone test" []

# Log backend change-notification events from remote:path.
export extern "rclone test changenotify" [
    --poll-interval: string             # Poll interval between remote change checks
    remote: rclone-target               # Remote:path supporting ChangeNotify
]

# Print a character/byte frequency histogram for objects in remote:path.
export extern "rclone test histogram" [
    remote: rclone-target               # Remote:path to analyze
]

# Probe backend filesystem capabilities (encoding, path length, precision).
export extern "rclone test info" [
    --all                               # Run every capability probe
    --check-base32768                   # Test Base32768 Unicode filename support
    --check-control                     # Test control characters in filenames
    --check-length                      # Probe maximum path and filename lengths
    --check-normalization               # Test Unicode normalization preservation
    --check-streaming                   # Test streaming upload capability
    --clean                             # Remove temporary test files after probing
    --upload-wait: string               # Delay after upload before verifying existence
    --write-json: path                  # Write discovered backend capabilities JSON to file
    ...remotes: rclone-target           # Remote:path targets to probe
]

# Generate a random directory hierarchy of test files under a path.
export extern "rclone test makefiles(makefile)" [
    --ascii                             # Restrict generated filenames to printable ASCII
    --chargen                           # Fill files with deterministic chargen pattern
    --files: int                        # Total number of files to generate
    --max-file-size: string             # Maximum size of each generated file
    --max-name-length: int              # Maximum filename length
    --min-file-size: string             # Minimum size of each generated file
    --min-name-length: int              # Minimum filename length
    --seed: int                         # PRNG seed (0 for random)
    --sparse                            # Create sparse zero-filled files where supported
    --zero                              # Fill generated files with zero bytes
    dir: rclone-target                  # Output directory or remote:path
]

# Load all object metadata in remote:path and measure Go heap memory usage.
export extern "rclone test memory" [
    remote: rclone-target               # Remote:path whose object listing memory is measured
]

# Create an empty file or update modification timestamps on remote:path.
export extern "rclone touch" [
    --localtime                         # Interpret --timestamp in local time rather than UTC
    --no-create(-C)                     # Do not create a new file if target is missing
    --recursive(-R)                     # Touch every matching object recursively
    --timestamp(-t): string             # Explicit timestamp (YYMMDD, YYYY-MM-DDTHH:MM:SS, ...)
    remote: rclone-target               # Remote file or directory path to touch
]

# List the contents of remote:path as an indented ASCII/UTF-8 directory tree.
export extern "rclone tree" [
    --all(-a)                           # Include hidden dotfiles in tree output
    --device                            # Print device ID number for each entry
    --dirs-only(-d)                     # List directories only
    --dirsfirst                         # List directories before regular files
    --exclude: string                   # Omit entries matching pattern
    --follow(-l)                        # Follow symbolic links into directories
    --full-path                         # Print full path prefix on every entry
    --gid                               # Display group owner or GID
    --ignore-case                       # Case-insensitive --pattern and --exclude matching
    --inodes                            # Print inode number for each entry
    --level: int                        # Descend at most N directory levels
    --modtime(-D)                       # Print last modification date on each entry
    --noindent                          # Omit tree indentation connector lines
    --noreport                          # Omit trailing file and directory summary count
    --output(-o): path                  # Write tree listing to file instead of stdout
    --pattern(-P): string               # Only list files matching pattern
    --protections(-p)                   # Print rwx file mode permissions
    --quote(-Q)                         # Enclose filenames in double quotes
    --size(-s)                          # Print byte size of each file
    --sort: string@$rclone_tree_sorts   # Sort key
    --sort-ctime                        # Sort entries by last status change time
    --sort-modtime(-t)                  # Sort entries by last modification time
    --sort-reverse(-r)                  # Reverse sort order
    --uid                               # Display file owner or UID
    --unsorted(-U)                      # Leave directory entries in raw unsorted order
    --version                           # Sort entries alphanumerically by version
    remote: rclone-target               # Remote:path to render as a tree
]

# Show the rclone version, OS/Go build info, or check for updates.
export extern "rclone version" [
    --check                             # Compare installed version against latest upstream releases
    --deps                              # List compiled Go module dependencies
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
# Some examples are from cheat.sheets (https://github.com/chubin/cheat.sheets), under the MIT license.
