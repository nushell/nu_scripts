# Completions for `aria2c`, a high-speed multi-protocol & multi-source download utility.

const aria2_log_levels = {
    debug: "Verbose debug, info, notice, warning, and error logs"
    info: "Informational, notice, warning, and error logs"
    notice: "Important notices, warnings, and error logs"
    warn: "Warning and error logs only"
    error: "Error logs only"
}

const aria2_download_results = {
    default: "Print GID, status, average speed, and path/URI"
    full: "Print full progress, GID, status, speed, and all files"
    hide: "Suppress the Download Results summary table"
}

const aria2_event_polls = {
    epoll: "Linux epoll(7) readiness notification"
    kqueue: "BSD/macOS kqueue(2) event notification"
    port: "Solaris event completion ports"
    libuv: "Cross-platform libuv event loop"
    poll: "POSIX poll(2) descriptor array"
    select: "Portable select(2) fd_set polling"
}

const aria2_file_allocations = {
    none: "Do not pre-allocate file space beforehand"
    prealloc: "Write zeros across file blocks before downloading"
    trunc: "Truncate file length immediately without writing blocks"
    falloc: "Fast filesystem extent reservation via fallocate"
}

const aria2_min_tls_versions = {
    "TLSv1.1": "Allow TLS 1.1 and newer"
    "TLSv1.2": "Require TLS 1.2 or newer"
    "TLSv1.3": "Require TLS 1.3 only"
}

const aria2_piece_selectors = {
    default: "Select pieces to reduce the number of connections"
    inorder: "Select pieces sequentially from lowest index"
    random: "Select pieces in uniform random order"
    geom: "Select pieces with geometric spacing from start"
}

const aria2_uri_selectors = {
    inorder: "Try mirror URIs in the exact order given"
    feedback: "Pick fastest mirror using historical transfer speeds"
    adaptive: "Balance best mirror speed with periodic mirror probes"
}

const aria2_ftp_types = {
    binary: "Binary image transfer mode (TYPE I)"
    ascii: "ASCII text transfer mode (TYPE A)"
}

const aria2_proxy_methods = {
    get: "Send full target URI in HTTP proxy GET requests"
    tunnel: "Establish a TCP tunnel using HTTP CONNECT"
}

const aria2_bt_crypto_levels = {
    plain: "Header obfuscation without payload RC4 encryption"
    arc4: "Full BitTorrent MSE/PE RC4 stream encryption"
}

const aria2_follow_modes = {
    "true": "Save metadata file to disk and download its contents"
    "false": "Download the metadata file itself without following it"
    mem: "Follow metadata in memory without writing it to disk"
}

const aria2_metalink_protocols = {
    http: "Prefer plain HTTP mirrors"
    https: "Prefer HTTPS mirrors"
    ftp: "Prefer FTP mirrors"
    none: "No protocol preference"
}

const aria2_hash_types = {
    "sha-1": "160-bit SHA-1 digest (40 hex chars)"
    "sha-224": "224-bit SHA-224 digest (56 hex chars)"
    "sha-256": "256-bit SHA-256 digest (64 hex chars)"
    "sha-384": "384-bit SHA-384 digest (96 hex chars)"
    "sha-512": "512-bit SHA-512 digest (128 hex chars)"
    md5: "128-bit MD5 digest (32 hex chars)"
    adler32: "32-bit Adler-32 checksum (8 hex chars)"
    sha1: "Legacy Metalink3 alias for sha-1"
    sha256: "Legacy Metalink3 alias for sha-256"
}

const aria2_ssh_hash_types = {
    "sha-1": "160-bit SHA-1 host key fingerprint"
    md5: "128-bit MD5 host key fingerprint"
}

const aria2_help_tags = {
    "#basic": "Core everyday download options"
    "#advanced": "Advanced tuning, DNS, and system options"
    "#http": "HTTP protocol options"
    "#https": "HTTPS and SSL/TLS certificate options"
    "#ftp": "FTP and SFTP transfer options"
    "#metalink": "Metalink (.meta4 / .metalink) options"
    "#bittorrent": "BitTorrent and DHT swarm options"
    "#cookie": "HTTP cookie load and save options"
    "#hook": "Download lifecycle event hook options"
    "#file": "Disk allocation and local file path options"
    "#rpc": "JSON-RPC and XML-RPC server options"
    "#checksum": "Integrity verification and digest options"
    "#experimental": "Experimental options"
    "#deprecated": "Deprecated options retained for compatibility"
    "#help": "Help topic tags and search usage"
    "#all": "List every available command-line option"
}

# Integrity digest specification (`HASH_TYPE=HEX_DIGEST`).
type aria2-checksum = [algo: string@$aria2_hash_types | string "=" digest: string]

# SSH host key digest specification (`sha-1=HEX` or `md5=HEX`).
type aria2-ssh-checksum = [algo: string@$aria2_ssh_hash_types "=" digest: string]

# Per-entry output path mapping (`INDEX=PATH`).
type aria2-index-out = [index: int "=" out: path]

# Comma-separated 1-based integers or inclusive ranges (`1-5,8`).
type aria2-int-range = list<[start: int ("-" end: int)?]>

# Comma-separated head/tail piece priority rules (`head[=SIZE],tail[=SIZE]`).
type aria2-prioritize-piece = list<[("head" ("=" size: filesize)? | "tail" ("=" size: filesize)?)]>

# Dynamic concurrency switch or `A:B` speed curve coefficients.
type aria2-optimize-concurrent = bool | [coeff_a: number ":" coeff_b: number]

# Host and port pair (`HOST:PORT`).
type aria2-host-port = [host: string@hosts ":" port: int]

# HTTP/HTTPS/FTP proxy endpoint (`[http://][USER:PASSWORD@]HOST[:PORT]`).
type aria2-proxy = [("http://" | "https://" | "ftp://")? (user: string ":" password: string "@")? host: string@hosts (":" port: int)?]

# File path or `-` for standard input/output.
type aria2-file-or-stdin = string@["-"] | path

# High-speed download utility supporting HTTP(S), FTP, SFTP, BitTorrent, and Metalink.
@prefix
@example "Download a specific URI to a file" 'aria2c "<url>"'
@example "Download a file from a URI with a specific output name" 'aria2c -o <path_to_file> "<url>"'
@example "Download multiple different files in parallel" "aria2c -Z <url1> <url2>"
@example "Download the same file from different mirrors and verify the checksum of the downloaded file" "aria2c --checksum <sha-256>=<hash> <url1> <url2>"
@example "Download the URIs listed in a file with a specific number of parallel downloads" "aria2c -i <path_to_file> -j <number_of_downloads>"
@example "Download with multiple connections" 'aria2c -s <number_of_connections> "<url>"'
@example "Download a file via FTP with a username and password" 'aria2c --ftp-user <username> --ftp-passwd <password> "<url>"'
@example "Limit download speed in bytes/s" 'aria2c --max-download-limit <speed> "<url>"'
@example "Download a file: The url can be a http(s), ftp, .torrent file or even a magnet link" "aria2c <url>"
@example "Prevent downloading the .torrent file" "aria2c --follow-torrent=mem <url>"
@example "Download 1 file at a time (-j) continuing (-c) any partially downloaded ones to the directory specified (-d) reading urls from the file (-i)" "aria2c -j 1 -c -d ~/Downloads -i </path/to/file>"
export extern aria2c [
    --allow-overwrite[=]: bool                       # Restart download from scratch if control file is missing
    --allow-piece-length-change[=]: bool             # Allow piece length to differ from the control file
    --always-resume[=]: bool                         # Always resume downloads and abort if resume is unsupported
    --async-dns[=]: bool                             # Enable asynchronous DNS resolution
    --async-dns-server: string                       # Comma-separated DNS server IP addresses for async DNS
    --auto-file-renaming[=]: bool                    # Rename output file automatically if target already exists
    --auto-save-interval: int                        # Save the .aria2 control file every SEC seconds
    --check-integrity(-V)[=]: bool                   # Verify file integrity using piece hashes or whole-file hash
    --conditional-get[=]: bool                       # Download only when remote file is newer than local copy
    --conf-path: path                                # Load configuration options from this file path
    --continue(-c)[=]: bool                          # Continue downloading a partially downloaded file
    --daemon(-D)[=]: bool                            # Run aria2c in the background as a daemon
    --disk-cache: filesize                           # In-memory disk cache size (e.g. 16M, 64M; 0 disables)
    --console-log-level: string@$aria2_log_levels    # Minimum log severity printed to the console
    --deferred-input[=]: bool                        # Defer reading URIs from --input-file until download slots open
    --dir(-d): directory                             # Directory to store downloaded files
    --disable-ipv6[=]: bool                          # Disable IPv6 name resolution and connections
    --download-result: string@$aria2_download_results # Format of the final Download Results summary table
    --enable-async-dns6[=]: bool                     # Enable IPv6 AAAA lookups in the async DNS resolver (deprecated)
    --enable-color[=]: bool                          # Enable ANSI color output in terminal progress display
    --enable-mmap[=]: bool                           # Map downloaded file segments into memory with mmap
    --enable-rpc[=]: bool                            # Enable the JSON-RPC/XML-RPC control server
    --event-poll: string@$aria2_event_polls          # I/O readiness event polling backend
    --file-allocation(-a): string@$aria2_file_allocations # Disk space pre-allocation strategy before downloading
    --force-save[=]: bool                            # Save download to session file even when completed or removed
    --save-not-found[=]: bool                        # Save 404 not-found downloads to the --save-session file
    --force-sequential(-Z)[=]: bool                  # Fetch command-line URIs sequentially instead of as mirrors
    --gid: string                                    # Explicitly assign 16-hex-character download GID
    --hash-check-only[=]: bool                       # Exit after hash check completes without downloading missing parts
    --human-readable[=]: bool                        # Format sizes and transfer rates in human-readable units
    --input-file(-i): aria2-file-or-stdin            # Read download URIs and per-URI options from FILE ('-' for stdin)
    --interface: string                              # Bind outgoing sockets to interface name, IP, or hostname
    --keep-unfinished-download-result[=]: bool       # Keep all unfinished results even beyond --max-download-result
    --log(-l): aria2-file-or-stdin                   # Write log messages to FILE ('-' writes to stdout)
    --log-level: string@$aria2_log_levels            # Minimum log severity written to the --log file
    --max-concurrent-downloads(-j): int              # Maximum number of downloads to run in parallel
    --max-connection-per-server(-x): int             # Maximum number of connections to a single server per download
    --max-download-limit: filesize                   # Maximum download speed per individual download (bytes/sec or K/M)
    --max-download-result: int                       # Maximum number of download results kept in memory
    --max-mmap-limit: filesize                       # Maximum file size eligible for --enable-mmap
    --max-overall-download-limit: filesize           # Maximum aggregate download speed across all transfers
    --max-resume-failure-tries: int                  # Fallback to full download after N non-resumable responses
    --min-split-size(-k): filesize                   # Minimum byte size of each split download range
    --min-tls-version: string@$aria2_min_tls_versions # Minimum SSL/TLS protocol version allowed
    --multiple-interface: string                     # Comma-separated interfaces to round-robin connections across
    --no-conf[=]: bool                               # Do not load the default aria2.conf file
    --no-file-allocation-limit: filesize             # Skip pre-allocation for files smaller than SIZE
    --on-download-complete: path                     # Command or script to run when a download finishes
    --on-download-error: path                        # Command or script to run when a download aborts with error
    --on-download-pause: path                        # Command or script to run when a download is paused
    --on-download-start: path                        # Command or script to run when a download starts
    --on-download-stop: path                         # Command or script to run when a download stops
    --optimize-concurrent-downloads[=]: aria2-optimize-concurrent # Scale parallel downloads dynamically by speed (true/false/A:B)
    --parameterized-uri(-P)[=]: bool                 # Expand {a,b,c} and [000-100:2] brace ranges in URIs
    --pause[=]: bool                                 # Add new downloads in paused state (useful with --enable-rpc)
    --pause-metadata[=]: bool                        # Pause follow-up downloads spawned from torrent/metalink metadata
    --quiet(-q)[=]: bool                             # Suppress all console output
    --realtime-chunk-checksum[=]: bool               # Verify chunk checksums from Metalink during download
    --remove-control-file[=]: bool                   # Remove existing .aria2 control file before starting download
    --save-session: path                             # Save errored and unfinished downloads to FILE on exit
    --save-session-interval: int                     # Periodically save session state every SEC seconds
    --dscp: int                                      # DSCP traffic class value on outgoing IP packets
    --rlimit-nofile: int                             # Soft limit (RLIMIT_NOFILE) on open file descriptors
    --show-console-readout: bool                     # Show live interactive progress readout on console
    --socket-recv-buffer-size: filesize              # Maximum TCP socket SO_RCVBUF size in bytes
    --stderr[=]: bool                                # Send console progress output to stderr instead of stdout
    --stop: int                                      # Automatically stop aria2c after SEC seconds (0 disables)
    --stop-with-process: int@processes               # Exit aria2c automatically when process PID terminates
    --summary-interval: int                          # Print progress summary every SEC seconds (0 disables)
    --truncate-console-readout[=]: bool              # Truncate console progress lines to fit terminal width
    --rpc-allow-origin-all[=]: bool                  # Send Access-Control-Allow-Origin: * on RPC responses
    --rpc-certificate: path                          # PEM/PKCS12 certificate file for TLS-encrypted RPC server
    --rpc-listen-all[=]: bool                        # Listen for RPC requests on all network interfaces
    --rpc-listen-port: int                           # TCP port number for the JSON-RPC/XML-RPC server
    --rpc-max-request-size: filesize                 # Maximum byte size of incoming RPC request bodies
    --rpc-private-key: path                          # PEM private key file for TLS-encrypted RPC server
    --rpc-save-upload-metadata[=]: bool              # Save RPC-uploaded torrent or metalink metadata into --dir
    --rpc-secret: string                             # Shared secret bearer token for RPC authentication
    --rpc-secure[=]: bool                            # Encrypt RPC transport over SSL/TLS
    --rpc-user: string                               # RPC basic-auth username (deprecated; prefer --rpc-secret)
    --rpc-passwd: string                             # RPC basic-auth password (deprecated; prefer --rpc-secret)
    --checksum: aria2-checksum                       # Expected file checksum as HASH_TYPE=HEX_DIGEST
    --connect-timeout: int                           # TCP connection establishment timeout in seconds
    --dry-run[=]: bool                               # Check remote resource availability without downloading data
    --lowest-speed-limit: filesize                   # Drop connection if transfer speed falls below SPEED
    --max-file-not-found: int                        # Fail download after N consecutive HTTP/FTP file-not-found replies
    --max-tries(-m): int                             # Maximum retry attempts per URI (0 means unlimited)
    --no-netrc(-n)[=]: bool                          # Disable ~/.netrc credential lookup
    --out(-o): path                                  # Output filename relative to --dir for the downloaded file
    --piece-length: filesize                         # Piece size used when splitting HTTP/FTP downloads
    --remote-time(-R)[=]: bool                       # Apply remote server Last-Modified timestamp to local file
    --retry-wait: int                                # Seconds to wait before retrying failed requests
    --reuse-uri[=]: bool                             # Reuse already-tried URIs when all mirrors are exhausted
    --server-stat-if: path                           # Load saved server performance profile from FILE
    --server-stat-of: path                           # Write updated server performance profile to FILE on exit
    --server-stat-timeout: int                       # Seconds before cached server performance entries expire
    --split(-s): int                                 # Download each file using up to N parallel connections
    --stream-piece-selector: string@$aria2_piece_selectors # Piece selection algorithm for segmented HTTP/FTP streams
    --timeout(-t): int                               # Read/idle network timeout in seconds after connecting
    --uri-selector: string@$aria2_uri_selectors      # Mirror URI selection strategy when multiple URIs are given
    --ca-certificate: path                           # Trusted CA bundle PEM file for verifying TLS peers
    --certificate: path                              # Client TLS certificate file (PEM or PKCS12)
    --check-certificate[=]: bool                     # Verify server TLS certificates against trusted CAs
    --content-disposition-default-utf8[=]: bool      # Decode unlabelled Content-Disposition filenames as UTF-8
    --enable-http-keep-alive[=]: bool                # Enable HTTP/1.1 persistent connections
    --enable-http-pipelining[=]: bool                # Enable HTTP/1.1 request pipelining
    --header*: string                                # Extra HTTP request header line (repeatable)
    --http-accept-gzip[=]: bool                      # Send Accept-Encoding: deflate, gzip and decompress replies
    --http-auth-challenge[=]: bool                   # Wait for 401 WWW-Authenticate challenge before sending credentials
    --http-no-cache[=]: bool                         # Send Cache-Control: no-cache and Pragma: no-cache headers
    --http-passwd: string                            # HTTP basic authentication password
    --http-user: string                              # HTTP basic authentication username
    --load-cookies: path                             # Load HTTP cookies from Netscape/Mozilla or Firefox SQLite FILE
    --metalink-location: string                      # Comma-separated preferred ISO country codes for Metalink mirrors
    --private-key: path                              # Client TLS private key PEM file for --certificate
    --referer: string                                # HTTP Referer header URL sent on requests
    --save-cookies: path                             # Save session and persistent cookies to FILE in Mozilla format
    --use-head[=]: bool                              # Issue an HTTP HEAD request before the initial GET request
    --no-want-digest-header[=]: bool                 # Do not send RFC 3230 Want-Digest HTTP request headers
    --user-agent(-U): string                         # Custom User-Agent header string for HTTP/HTTPS requests
    --ftp-passwd: string                             # FTP/SFTP login password
    --ftp-pasv(-p)[=]: bool                          # Use passive (PASV/EPSV) mode for FTP data transfers
    --ftp-reuse-connection[=]: bool                  # Reuse established FTP control connections across transfers
    --ftp-type: string@$aria2_ftp_types              # FTP data representation transfer type
    --ftp-user: string                               # FTP/SFTP login username
    --ssh-host-key-md: aria2-ssh-checksum            # Expected SFTP host public key fingerprint (sha-1=... or md5=...)
    --netrc-path: path                               # Path to the netrc credentials file (default ~/.netrc)
    --http-proxy: aria2-proxy                        # Proxy server for HTTP requests ([http://][user:pass@]host[:port])
    --http-proxy-passwd: string                      # Authentication password for --http-proxy
    --http-proxy-user: string                        # Authentication username for --http-proxy
    --https-proxy: aria2-proxy                       # Proxy server for HTTPS requests ([http://][user:pass@]host[:port])
    --https-proxy-passwd: string                     # Authentication password for --https-proxy
    --https-proxy-user: string                       # Authentication username for --https-proxy
    --ftp-proxy: aria2-proxy                         # Proxy server for FTP requests ([http://][user:pass@]host[:port])
    --ftp-proxy-passwd: string                       # Authentication password for --ftp-proxy
    --ftp-proxy-user: string                         # Authentication username for --ftp-proxy
    --all-proxy: aria2-proxy                         # Fallback proxy server for HTTP, HTTPS, and FTP requests
    --all-proxy-passwd: string                       # Authentication password for --all-proxy
    --all-proxy-user: string                         # Authentication username for --all-proxy
    --no-proxy: string                               # Comma-separated hosts, domains, or CIDRs bypassing proxies
    --proxy-method: string@$aria2_proxy_methods      # HTTP proxy forwarding method (GET request or CONNECT tunnel)
    --select-file: aria2-int-range                   # 1-based file index list/ranges to download (e.g. 1-5,8)
    --show-files(-S)[=]: bool                        # List files inside .torrent or .metalink and exit
    --bt-detach-seed-only[=]: bool                   # Exclude seed-only torrents from --max-concurrent-downloads count
    --bt-enable-hook-after-hash-check[=]: bool       # Allow BitTorrent download-complete hooks after hash check only
    --bt-enable-lpd[=]: bool                         # Enable BitTorrent Local Peer Discovery (BEP 14)
    --bt-exclude-tracker: string                     # Comma-separated tracker announce URIs to ignore ('*' for all)
    --bt-external-ip: string                         # External IP address reported to BitTorrent trackers and DHT
    --bt-force-encryption[=]: bool                   # Require full BitTorrent MSE/PE payload encryption with peers
    --bt-hash-check-seed[=]: bool                    # Seed torrent immediately after successful --check-integrity check
    --bt-load-saved-metadata[=]: bool                # Load cached <infohash>.torrent from --dir before fetching magnet
    --bt-lpd-interface: string                       # Network interface or IP address for Local Peer Discovery
    --bt-max-open-files: int                         # Maximum open files pooled across multi-file BitTorrent downloads
    --bt-max-peers: int                              # Maximum connected peers per torrent (0 means unlimited)
    --bt-metadata-only[=]: bool                      # Download torrent metadata only without fetching payload files
    --bt-min-crypto-level: string@$aria2_bt_crypto_levels # Minimum BitTorrent message stream encryption level
    --bt-prioritize-piece: aria2-prioritize-piece    # Prioritize leading/trailing file pieces (head[=SIZE],tail[=SIZE])
    --bt-remove-unselected-file[=]: bool             # Delete unselected files from disk when a torrent completes
    --bt-request-peer-speed-limit: filesize          # Request more peers from tracker when torrent speed is below SPEED
    --bt-require-crypto[=]: bool                     # Reject unencrypted legacy BitTorrent peer handshakes
    --bt-seed-unverified[=]: bool                    # Seed existing files without verifying piece hashes first
    --bt-save-metadata[=]: bool                      # Save fetched magnet metadata as <infohash>.torrent in --dir
    --bt-stop-timeout: int                           # Stop torrent if throughput stays at 0 for SEC seconds
    --bt-tracker: string                             # Comma-separated extra BitTorrent tracker announce URIs
    --bt-tracker-connect-timeout: int                # TCP connect timeout in seconds for BitTorrent trackers
    --bt-tracker-interval: int                       # Fixed interval in seconds between tracker announce requests
    --bt-tracker-timeout: int                        # Response timeout in seconds for BitTorrent tracker requests
    --dht-entry-point: aria2-host-port               # Bootstrap host:port node for IPv4 BitTorrent DHT
    --dht-entry-point6: aria2-host-port              # Bootstrap host:port node for IPv6 BitTorrent DHT
    --dht-file-path: path                            # File path used to persist the IPv4 DHT routing table
    --dht-file-path6: path                           # File path used to persist the IPv6 DHT routing table
    --dht-listen-addr6: string                       # Global unicast IPv6 address bound by the IPv6 DHT socket
    --dht-listen-port: aria2-int-range               # UDP port or port ranges for IPv4/IPv6 DHT (e.g. 6881-6999)
    --dht-message-timeout: int                       # Timeout in seconds for BitTorrent DHT RPC messages
    --enable-dht[=]: bool                            # Enable IPv4 BitTorrent Distributed Hash Table (DHT)
    --enable-dht6[=]: bool                           # Enable IPv6 BitTorrent Distributed Hash Table (DHT)
    --enable-peer-exchange[=]: bool                  # Enable BitTorrent Peer Exchange (PEX) extension
    --follow-torrent: string@$aria2_follow_modes     # Action when a downloaded file is a .torrent (true, false, or mem)
    --index-out(-O)*: aria2-index-out                # Override output path for torrent/metalink entry as INDEX=PATH
    --listen-port: aria2-int-range                   # TCP/UDP port or port ranges for incoming BitTorrent peers
    --max-overall-upload-limit: filesize             # Maximum aggregate BitTorrent upload rate across all torrents
    --max-upload-limit(-u): filesize                 # Maximum BitTorrent upload rate per individual torrent
    --on-bt-download-complete: path                  # Command to run when torrent finishes leeching and starts seeding
    --peer-id-prefix: string                         # 20-byte BitTorrent peer ID prefix string
    --peer-agent: string                             # Client version string advertised in BitTorrent extended handshakes
    --seed-time: number                              # Seed completed torrents for MINUTES minutes (fractional allowed)
    --seed-ratio: number                             # Seed completed torrents until upload/download ratio reaches RATIO
    --torrent-file(-T): path                         # Local .torrent file to download
    --follow-metalink: string@$aria2_follow_modes    # Action when a downloaded file is a Metalink (true, false, or mem)
    --metalink-base-uri: string                      # Base URI used to resolve relative URLs inside local Metalink files
    --metalink-enable-unique-protocol[=]: bool       # Use only one protocol among mirrors from a Metalink file
    --metalink-file(-M): path                        # Local .meta4 or .metalink file to download
    --metalink-language: string                      # Preferred language code when selecting files from a Metalink
    --metalink-os: string                            # Preferred operating system when selecting files from a Metalink
    --metalink-preferred-protocol: string@$aria2_metalink_protocols # Preferred download protocol among Metalink mirrors
    --metalink-version: string                       # Preferred software version when selecting files from a Metalink
    --version(-v)                                    # Print aria2c version and build configuration and exit
    --help(-h)[=]: string@$aria2_help_tags | string  # Print usage help for a #tag category or option keyword
    ...sources: path | string                        # URIs, magnet links, .torrent, or .metalink files
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
