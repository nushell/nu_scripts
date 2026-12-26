# Completions for copyparty (9001/copyparty: copyparty/__main__.py).

const COPYPARTY_VC_SEV = {
    low: "Report low and higher severity advisories (default)"
    medium: "Report medium, high, and critical advisories"
    high: "Report high and critical advisories"
    critical: "Report critical advisories only"
}

const COPYPARTY_YN_AUTO = {
    auto: "Detect automatically (default)"
    y: "Enable"
    n: "Disable"
}

const COPYPARTY_FSNT = {
    auto: "Match host operating system rules (default)"
    win: "Enforce Windows-safe filenames"
    mac: "Enforce macOS-safe filenames"
    lin: "Allow full Linux filenames"
}

const COPYPARTY_SHR_WHO = {
    no: "Disable share creation"
    a: "Users with admin permission only"
    auth: "Any authenticated user (default)"
}

const COPYPARTY_HASHERS = {
    no: "Disable upload checksum hashing"
    md5: "MD5 digest"
    sha1: "SHA-1 digest"
    sha256: "SHA-256 digest"
    sha512: "SHA-512 digest (default)"
    b2: "BLAKE2b digest"
    blake2: "BLAKE2b digest"
    b2s: "BLAKE2s digest"
    blake2s: "BLAKE2s digest"
}

const COPYPARTY_APND_WHO = {
    no: "Forbid appending to existing files"
    aw: "Require admin + write permissions"
    dw: "Require delete + write permissions (default)"
    w: "Require write permission"
}

const COPYPARTY_U2TS = {
    c: "Preserve client last-modified timestamp (default)"
    u: "Stamp with server upload time"
    fc: "Force client last-modified timestamp"
    fu: "Force server upload timestamp"
}

const COPYPARTY_U2SORT = {
    s: "Smallest files first (default)"
    n: "Alphabetical order"
    fs: "Force smallest files first"
    fn: "Force alphabetical order"
}

const COPYPARTY_CRT_ALG = {
    ecdsa-256: "ECDSA P-256 certificate key (default)"
    rsa-4096: "RSA 4096-bit certificate key"
    rsa-2048: "RSA 2048-bit certificate key"
}

const COPYPARTY_BWRAP = {
    a: "Auto-enable bubblewrap sandbox when installed"
    n: "Disable bubblewrap sandbox (default)"
    f: "Force bubblewrap sandbox or fail"
}

const COPYPARTY_AH_ALG = {
    argon2: "Argon2id password hashing"
    scrypt: "scrypt password hashing"
    sha2: "Iterated SHA-512 password hashing"
    none: "Plaintext account passwords (default)"
}

const COPYPARTY_EXIT = {
    cfg: "Exit immediately after parsing configuration"
    idx: "Exit after volume scan and media indexing finish"
    thgen: "Exit after thumbnail pre-generation finishes"
}

const COPYPARTY_STACK_WHO = {
    no: "Nobody"
    a: "Admins only (default)"
    rw: "Users with read+write permission"
    all: "Everyone"
}

const COPYPARTY_DBD = {
    wal: "SQLite WAL mode (default)"
    acid: "Full synchronous ACID durability"
    yolo: "Relaxed sync for maximum throughput"
}

const COPYPARTY_MD_HIST = {
    s: "Store history inside subfolder (default)"
    v: "Store history inside volume .hist directory"
    n: "Disable textfile version history"
}

const COPYPARTY_EOL = {
    LF: "Unix LF line endings"
    CRLF: "Windows CRLF line endings"
}

const COPYPARTY_VER_WHO = {
    no: "Hide server version (default)"
    a: "Admins only"
    auth: "Authenticated users"
    all: "Everyone"
}

const COPYPARTY_DU_WHO = {
    no: "Hide disk usage"
    a: "Admins only"
    rw: "Users with read+write permission"
    w: "Users with write permission"
    auth: "Authenticated users"
    all: "Everyone (default)"
}

@refresh 30sec
def copyparty-interfaces []: nothing -> list<string> {
    let nics = if ('/sys/class/net' | path exists) {
        %ls /sys/class/net | get name | path basename
    } else {
        []
    }
    $nics | append ["::" "0.0.0.0" "127.0.0.1" "no"] | uniq
}

type copyparty-account = [
    user: string ":" password: text
]

type copyparty-volume = [
    src: path ":" dst: string (":" flags: text)*
]

type copyparty-group = [
    group: string ":" members: list<string>
]

type copyparty-kv = [
    key: string "=" value: text
]

type copyparty-bind-item = [
    "unix:" sock: path
    | "fd:" fd: int
    | addr: string@copyparty-interfaces
]

type copyparty-bind = [
    items: list<copyparty-bind-item>
]

# Portable multi-protocol file server (HTTP/WebDAV/SFTP/FTP/TFTP/SMB, up2k resumable uploads & media indexer)
@at-most-one [--http-only --https-only]
@at-most-one [--no-fpool --use-fpool]
@at-most-one [--no-ansi --ansi]
export extern copyparty [
    -c*: path                                    # add config file
    -nc: int                                     # max num clients
    -a*: copyparty-account                       # add account, USER:PASS
    -v*: copyparty-volume                        # add volume, SRC:DST:FLAG
    --grp*: copyparty-group                      # add group, NAME:USER1,USER2,...; example [admins:ed,foo,bar]
    --usernames                                  # require username and password for login
    --chdir: directory@cwd                       # change working-directory to PATH before mapping volumes
    -ed                                          # enable the ?dots url parameter / client option which allows clients to see dotfiles
    --urlform: string                            # how to handle url-form POSTs
    --wintitle: string                           # server terminal title, for example [$ip-10.1.2.] or [$ip-]
    --name: string                               # server name (displayed topleft in browser and in mDNS)
    --name-url: string                           # URL for server name hyperlink (displayed topleft in browser)
    --site: string                               # public URL to assume when creating links
    --env-expand: int                            # expand environment-variables in config-files? [0]=no, [1]=$VAR (old scary syntax), [2]=${VAR}
    --mime*: copyparty-kv                        # map file EXTension to MIMEtype, for example [jpg=image/jpeg]
    --mimes                                      # list default mimetype mapping and exit
    --rmagic                                     # do expensive analysis to improve accuracy of returned mimetypes
    -j: int                                      # num cpu-cores for uploads/downloads (0=all)
    --reload-sig: string                         # reload server config when unix-signal S is received
    --vc-url: string                             # URL to check for vulnerable versions (default-disabled)
    --vc-age: int                                # how many hours to wait between vulnerability checks
    --vc-sev: string@$COPYPARTY_VC_SEV           # minimum severity to care about
    --vc-exit                                    # panic and exit 112 if current version is vulnerable
    --license                                    # show licenses and exit
    --version                                    # show versions and exit
    --versionb                                   # show version and exit
    --qr                                         # show QR-code on startup
    --qrs                                        # change the QR-code URL to https://
    --qrl: string                                # location to include in the url, for example [priv/?pw=hunter2]
    --qri: string                                # select IP which starts with PREFIX
    --qr-fg: int                                 # foreground
    --qr-bg: int                                 # background (white=255)
    --qrp: int                                   # padding (spec says 4 or more, but 1 is usually fine)
    --qrz: int                                   # [1]=1x, [2]=2x, [0]=auto (try [2] on broken fonts)
    --qr-pin: int                                # sticky/pin the qr-code to always stay on-screen
    --qr-wait: float                             # wait SEC before printing the qr-code to the log
    --qr-every: float                            # print the qr-code every SEC (try this with/without --qr-pin in case of issues)
    --qr-winch: float                            # when --qr-pin is enabled, check for terminal size change every SEC
    --qr-file*: string                           # write qr-code to file
    --qr-stdout                                  # always display the QR-code on STDOUT in the terminal, even if -q
    --qr-stderr                                  # always display the QR-code on STDERR in the terminal, even if -q
    --casechk: string@$COPYPARTY_YN_AUTO         # detect and prevent CI (case-insensitive) behavior if the underlying filesystem is CI?
    --fsnt: string@$COPYPARTY_FSNT               # which characters to allow in file/folder names
    --rm-retry: string                           # if a file cannot be deleted because it is busy, continue trying for T seconds
    --mv-retry: string                           # if a file cannot be renamed because it is busy, continue trying for T seconds
    --iobuf: int                                 # file I/O buffer-size
    --mtab-age: int                              # rebuild mountpoint cache every SEC to keep track of sparse-files support
    --shr: string                                # toplevel virtual folder for shared files/folders, for example [/share]
    --shr-db: path                               # database to store shares in
    --shr-who: string@$COPYPARTY_SHR_WHO         # who can create a share? [no]=nobody, [a]=admin-permission, [auth]=authenticated
    --shr-adm: string                            # comma-separated list of users allowed to view/delete any share
    --shr-rt: int                                # shares can be revived by their owner if they expired less than MIN minutes ago
    --shr-site: string                           # public URL to assume when creating share-links
    --shr-v                                      # debug
    --dotpart                                    # dotfile incomplete uploads, hiding them from clients unless -ed
    --plain-ip                                   # append the uploader's ip to colliding filenames in plain text instead of salted and hashed
    --up-site: string                            # public URL to assume when creating links to uploaded files
    --put-name: string                           # filename for nameless uploads (when uploader doesn't provide a name)
    --put-ck: string@$COPYPARTY_HASHERS          # default checksum-hasher for PUT/WebDAV uploads: no / md5 / sha1 / sha256 / sha512 / b2
    --bup-ck: string@$COPYPARTY_HASHERS          # default checksum-hasher for bup/basic-uploader: no / md5 / sha1 / sha256 / sha512 / b2
    --unpost: int                                # grace period where uploads can be deleted by the uploader, even without delete permissions
    --unp-who: int                               # clients can undo recent uploads by using the unpost tab (requires -e2d)
    --apnd-who: string@$COPYPARTY_APND_WHO       # who can append to existing files? [no]=nobody, [aw]=admin+write, [dw]=delete+write, [w]=write
    --u2abort: int                               # clients can abort incomplete uploads by using the unpost tab (requires -e2d)
    --blank-wt: int                              # file write grace period
    --reg-cap: int                               # max number of uploads to keep in memory when running without -e2d
    --no-fpool                                   # disable file-handle pooling -- instead, repeatedly close and reopen files during upload
    --use-fpool                                  # force file-handle pooling, even when it might be dangerous
    --chmod-f: string                            # unix file permissions to use when creating files
    --chmod-d: string                            # unix file permissions to use when creating directories
    --uid: int                                   # unix user-id to chown new files/folders to
    --gid: int                                   # unix group-id to chown new files/folders to
    --wram                                       # allow uploading even if a volume is inside a ramdisk
    --dedup                                      # enable symlink-based upload deduplication
    --safe-dedup: int                            # how careful to be when deduplicating files
    --hardlink                                   # enable hardlink-based dedup
    --hardlink-only                              # do not fallback to symlinks when a hardlink cannot be made
    --reflink                                    # enable reflink-based dedup
    --redup: string                              # convert dedup-type for existing files
    --redup-dry                                  # dry-run
    --no-dupe                                    # reject duplicate files during upload
    --no-dupe-m                                  # also reject dupes when moving a file into another volume (volflag=nodupem)
    --no-clone                                   # do not use existing data on disk to satisfy dupe uploads
    --no-snap                                    # disable snapshots -- forget unfinished uploads on shutdown
    --snap-wri: int                              # write upload state to ./hist/up2k.snap every SEC seconds
    --snap-drop: float                           # forget unfinished uploads after MIN minutes
    --rm-partial                                 # delete the .PARTIAL file when an unfinished upload expires after --snap-drop
    --u2ts: string@$COPYPARTY_U2TS               # how to timestamp uploaded files
    --rotf-tz: string                            # default timezone for the rotf upload rule
    --rand                                       # force randomized filenames, --nrand chars long (volflag=rand)
    --nrand: int                                 # randomized filenames length (volflag=nrand)
    --magic                                      # enable filetype detection on nameless uploads (volflag=magic)
    --df: string                                 # ensure GiB free disk space by rejecting upload requests
    --sparse: int                                # windows-only: minimum size of incoming uploads through up2k before they are made into sparse
    --turbo: int                                 # configure turbo-mode in up2k client
    --nosubtle: int                              # when to use a wasm-hasher instead of the browser's builtin
    --u2j: int                                   # web-client: number of file chunks to upload in parallel
    --u2sz: string                               # web-client: default upload chunksize in MiB, either target,max or just target (sets both)
    --u2ow: int                                  # web-client: default setting for when to replace/overwrite existing files
    --u2sort: string@$COPYPARTY_U2SORT           # upload order
    --write-uplog                                # write POST reports to textfiles in working-directory
    -i: copyparty-bind                           # IPs and/or unix-sockets to listen on (comma-separated list
    -p: string                                   # ports to listen on (comma/range)
    --ll                                         # include link-local IPv4/IPv6 in mDNS replies, even if the NIC has routable IPs
    --rproxy: int                                # which ip to associate clients with
    --xff-hdr: string                            # if reverse-proxied, which http header to read the client's real ip from
    --xf-host: string                            # if reverse-proxied, which http header to read the correct Host value from
    --xf-proto: string                           # if reverse-proxied, which http header to read the correct protocol value from
    --xf-proto-fb: string                        # protocol to assume if the X-Forwarded-Proto header
    --xff-src: string                            # list of trusted reverse-proxy CIDRs (comma-separated)
    --ipa: string                                # only accept connections from IP-addresses inside CIDR (comma-separated)
    --ipar: string                               # only accept connections from IP-addresses inside CIDR (comma-separated)
    --rp-loc: string                             # if reverse-proxying on a location instead of a dedicated domain/subdomain, provide the base
    --cachectl: string                           # default-value of the 'Cache-Control' response-header (controls caching in webbrowsers)
    --http-vary: string                          # value of the 'Vary' response-header
    --http-no-tcp                                # do not listen on TCP/IP for http/https
    --scots                                      # we at the slan go foill
    --wr-h-eps: path                             # write list of listening-on ip:port to textfile at PATH when http-servers have started
    --wr-h-aon: path                             # write list of accessible-on ip:port to textfile at PATH when http-servers have started
    --s-thead: int                               # socket timeout (read request header)
    --s-tbody: float                             # socket timeout (read/write request/response bodies)
    --s-rd-sz: int                               # socket read size in bytes (indirectly affects filesystem writes
    --s-wr-sz: int                               # socket write size in bytes
    --s-wr-slp: float                            # debug: socket write delay in seconds
    --rsp-slp: float                             # debug: response delay in seconds
    --rsp-jtr: float                             # debug: response delay, random duration 0..SEC
    --list-nics                                  # debug: list detected network adapters
    --list-ips                                   # debug: list detected LAN IPs
    --http-only                                  # disable ssl/tls -- force plaintext
    --https-only                                 # disable plaintext -- force tls
    --cert: path                                 # path to file containing a concatenation of TLS key and certificate chain
    --certkey: path                              # path to file containing just the certificate key
    --ssl-ver: string                            # set allowed ssl/tls versions
    --ciphers: string                            # set allowed ssl/tls ciphers
    --ssl-dbg                                    # dump some tls info
    --ssl-log: path                              # log master secrets for later decryption in wireshark
    --no-crt                                     # disable automatic certificate creation
    --crt-ns: string                             # comma-separated list of FQDNs (domains) to add into the certificate
    --crt-exact                                  # do not add wildcard entries for each --crt-ns
    --crt-noip                                   # do not add autodetected IP addresses into cert
    --crt-nolo                                   # do not add 127.0.0.1 / localhost into cert
    --crt-nohn                                   # do not add mDNS names / hostname into cert
    --crt-dir: directory                         # where to save the CA cert
    --crt-cdays: float                           # ca-certificate expiration time in days
    --crt-sdays: float                           # server-cert expiration time in days
    --crt-cn: string                             # CA/server-cert common-name
    --crt-cnc: string                            # override CA name
    --crt-cns: string                            # override server-cert name
    --crt-back: float                            # backdate in hours
    --crt-alg: string@$COPYPARTY_CRT_ALG         # algorithm and keysize
    --idp-h-usr*: string                         # bypass the copyparty authentication checks if the request-header HN contains a username
    --idp-hm-usr*: string                        # bypass the copyparty authentication checks if the request-header T is provided
    --idp-h-grp: string                          # assume the request-header HN contains the groupname of the requesting user
    --idp-h-key: string                          # optional but recommended safeguard
    --idp-gsep: string                           # if there are multiple groups in --idp-h-grp, they are separated by one of the characters in RE
    --idp-chsub: string                          # characters to replace in usernames/groupnames
    --idp-db: path                               # where to store the known IdP users/groups
    --idp-store: int                             # how to use --idp-db
    --idp-adm: string                            # comma-separated list of users allowed to use /?idp (the cache management UI)
    --idp-cookie: int                            # generate a session-token for IdP users which is written to cookie cppws
    --idp-login: string                          # replace all login-buttons with a link to URL L
    --idp-login-t: string                        # the label/text for the idp-login button
    --idp-logout: string                         # replace all logout-buttons with a link to URL L
    --auth-ord: string                           # controls auth precedence
    --pw-hdr: string                             # lowercase name of password-header (NAME: foo)
    --pw-urlp: string                            # lowercase name of password url-param (?NAME=foo)
    --no-bauth                                   # disable basic-authentication support
    --bauth-last                                 # keeps basic-authentication enabled, but only as a last-resort
    --bauth-q: string                            # challenge to send for basic-auth (use this to change realm)
    --ses-db: path                               # where to store the sessions database
    --ses-len: int                               # session key length
    --no-ses                                     # disable sessions
    --grp-all: string                            # the name of the auto-generated group which contains every username which is known
    --ipu*: copyparty-kv                         # users with IP matching CIDR are auto-authenticated as username USR
    --ipr*: copyparty-kv                         # username USR can only connect from an IP matching one or more CIDR (comma-sep.)
    --chpw                                       # allow users to change their own passwords
    --chpw-no*: string                           # do not allow password-changes for this comma-separated list of usernames
    --chpw-db: path                              # where to store the passwords database
    --chpw-len: int                              # minimum password length
    --chpw-v: int                                # verbosity of summary on config load [0] = nothing at all, [1] = number of users
    -z                                           # enable all zeroconf backends (mdns, ssdp)
    --z-on: string                               # enable zeroconf ONLY on the comma-separated list of subnets and/or interface names/indexes
    --z-off: string                              # disable zeroconf on the comma-separated list of subnets and/or interface names/indexes
    --z-chk: int                                 # check for network changes every SEC seconds (0=disable)
    -zv                                          # verbose all zeroconf backends
    --mc-hop: int                                # rejoin multicast groups every SEC seconds
    --zm                                         # announce the enabled protocols over mDNS (multicast DNS-SD) -- compatible with KDE, gnome
    --zm-on: string                              # enable mDNS ONLY on the comma-separated list of subnets and/or interface names/indexes
    --zm-off: string                             # disable mDNS on the comma-separated list of subnets and/or interface names/indexes
    --zm4                                        # IPv4 only -- try this if some clients can't connect
    --zm6                                        # IPv6 only
    --zmv                                        # verbose mdns
    --zmvv                                       # verboser mdns
    --zm-http: int                               # port to announce for http/webdav
    --zm-https: int                              # port to announce for https/webdavs
    --zm-no-pe                                   # mute parser errors (invalid incoming MDNS packets)
    --zm-nwa-1                                   # disable workaround for avahi-bug #379 (corruption in Avahi's mDNS reflection feature)
    --zms: string                                # list of services to announce -- d=webdav h=http f=ftp s=smb
    --zm-ld: string                              # link a specific folder for webdav shares
    --zm-lh: string                              # link a specific folder for http shares
    --zm-lf: string                              # link a specific folder for ftp shares
    --zm-ls: string                              # link a specific folder for smb shares
    --zm-fqdn: string                            # the domain to announce
    --zm-mnic                                    # merge NICs which share subnets
    --zm-msub                                    # merge subnets on each NIC -- always enabled for ipv6 -- reduces network load
    --zm-noneg                                   # disable NSEC replies -- try this if some clients don't see copyparty
    --zm-spam: float                             # send unsolicited announce every SEC
    --zs                                         # announce the enabled protocols over SSDP -- compatible with Windows
    --zs-on: string                              # enable SSDP ONLY on the comma-separated list of subnets and/or interface names/indexes
    --zs-off: string                             # disable SSDP on the comma-separated list of subnets and/or interface names/indexes
    --zsv                                        # verbose SSDP
    --zsl: string                                # location to include in the url (or a complete external URL), for example [priv/?pw=hunter2]
    --zsid: string                               # USN (device identifier) to announce
    --sftp: int                                  # enable SFTP server on PORT, for example 3922
    --sftpv                                      # verbose
    --sftpvv                                     # verboser
    --sftp-i: string                             # IPs to listen on (comma-separated list)
    --sftp4                                      # only listen on IPv4
    --sftp-key*: string                          # add ssh-key K for user U (username, space, key-type, space, base64)
    --sftp-pw                                    # allow password-authentication with sftp (not just ssh-keys)
    --sftp-anon: string                          # allow anonymous/unauthenticated connections with TXT as username
    --sftp-hostk: directory                      # path to folder with hostkeys, for example 'ssh_host_rsa_key'
    --sftp-fastldr                               # speedhack for 'loading hostkeys' on old CPUs
    --sftp-chattr: string                        # which attributes can be modified with chattr? [s]=size, [t]=mtime, [p]=permissions
    --sftp-banner: string                        # bannertext to send when someone connects
    --sftp-ipa: string                           # only accept connections from IP-addresses inside CIDR (comma-separated)
    --sftp-hs-t: int                             # connection handshake timeout in seconds
    --sftp-hs-n: int                             # max num ongoing/incomplete handshakes
    --ftp: int                                   # enable FTP server on PORT, for example 3921
    --ftps: int                                  # enable FTPS server on PORT, for example 3990
    --ftpv                                       # verbose
    --ftp-i: string                              # IPs to listen on (comma-separated list)
    --ftp4                                       # only listen on IPv4
    --ftp-ipa: string                            # only accept connections from IP-addresses inside CIDR (comma-separated)
    --ftp-no-ow                                  # if target file exists, reject upload instead of overwrite
    --ftp-wt: int                                # grace period for resuming interrupted uploads
    --ftp-nat: string                            # the NAT address to use for passive connections
    --ftp-pr: string                             # the range of TCP ports to use for passive connections, for example 12000-13000
    --ftp-banner: string                         # bannertext to send when someone connects
    --daw                                        # enable full write support, even if client may not be webdav
    --dav-inf                                    # allow depth:infinite requests (recursive file listing)
    --dav-mac                                    # disable apple-garbage filter -- allow macos to create junk files
    --dav-rt                                     # show symlink-destination's lastmodified instead of the link itself
    --dav-auth                                   # force auth for all folders (required by davfs2 when only some folders are world-readable)
    --dav-ua1: string                            # regex of user-agents which ARE webdav-clients, and expect 401 from GET requests; disable
    --dav-port: int                              # additional port to listen on for misbehaving webdav clients which pretend they are graphical
    --ua-nodav: string                           # regex of user-agents which are NOT webdav-clients
    --p-nodav: string                            # server-ports (comma-sep.) which are NOT webdav-clients
    --tftp: int                                  # enable TFTP server on PORT, for example 69 or 3969
    --tftp-i: string                             # IPs to listen on (comma-separated list)
    --tftp4                                      # only listen on IPv4
    --tftpv                                      # verbose
    --tftpvv                                     # verboser
    --tftp-no-fast                               # debug: disable optimizations
    --tftp-lsf: string                           # return a directory listing if a file with this name is requested and it does not exist
    --tftp-nols                                  # if someone tries to download a directory, return an error instead of showing its directory
    --tftp-ipa: string                           # only accept connections from IP-addresses inside CIDR (comma-separated)
    --tftp-pr: string                            # the range of UDP ports to use for data transfer, for example 12000-13000
    --smb                                        # enable smb (read-only) -- this requires running copyparty as root on linux and macos unless
    --smb-i: string                              # IPs to listen on (comma-separated list)
    --smbw                                       # enable write support (please dont)
    --smb1                                       # disable SMBv2, only enable SMBv1 (CIFS)
    --smb-port: int                              # port to listen on -- if you change this value
    --smb-nwa-1                                  # truncate directory listings to 64kB (~400 files)
    --smb-nwa-2                                  # disable impacket workaround for filecopy globs
    --smba                                       # small performance boost: disable per-account permissions, enables account coalescing instead
    --smb6                                       # enable IPv6
    --smbv                                       # verbose
    --smbvv                                      # verboser
    --smbvvv                                     # verbosest
    --opds                                       # enable opds -- allows e-book readers to browse and download files
    --opds-exts: string                          # file formats to list in OPDS feeds
    --wopi                                       # enable integration with office suites using WOPI
    --wopi-accs: string                          # restrict wopi to this comma-separated list of usernames
    --wopi-api: string                           # URL that the WOPI-client should use to communicate with copyparty
    --wopi-url: string                           # URL to your WOPI client
    --wopi-urls*: copyparty-kv                   # maps http HOST copyparty being accessed by to specific WOPI client instance URL
    --wopi-crt: string                           # if --wopi-url is selfsigned: path to ca.pem or cert.pem to expect/verify
    --wopi-crt-icn                               # if --wopi-url is selfsigned: ignore the CN (server ip/name) in cert
    --wopi-ttl: int                              # session lifetime
    --wopi-wdel                                  # require permissions read+write+delete for writing to file
    --on404*: path                               # handle 404s by executing PY file
    --on403*: path                               # handle 403s by executing PY file
    --hot-handlers                               # recompile handlers on each request -- expensive but convenient when hacking on stuff
    --xbu*: string                               # execute CMD before a file upload starts
    --xau*: string                               # execute CMD after a file upload finishes
    --xiu*: string                               # execute CMD after all uploads finish and volume is idle
    --xbc*: string                               # execute CMD before a file copy
    --xac*: string                               # execute CMD after a file copy
    --xbr*: string                               # execute CMD before a file move/rename
    --xar*: string                               # execute CMD after a file move/rename
    --xbd*: string                               # execute CMD before a file delete
    --xad*: string                               # execute CMD after a file delete
    --xm*: string                                # execute CMD on message
    --xban*: string                              # execute CMD if someone gets banned (pw/404/403/url)
    --hook-v                                     # verbose hooks
    --stats                                      # enable openmetrics at /.cpr/metrics for admin accounts
    --stats-u: string                            # comma-separated list of users allowed to access /.cpr/metrics even if they aren't admin
    --nos-hdd                                    # disable disk-space metrics (used/free space)
    --nos-vol                                    # disable volume size metrics (num files, total bytes, vmaxb/vmaxn)
    --nos-vst                                    # disable volume state metrics (indexing, analyzing, activity)
    --nos-dup                                    # disable dupe-files metrics (good idea
    --nos-unf                                    # disable unfinished-uploads metrics
    --hack-me-bro                                # allow enabling dangerously buggy protocols such as --smb / --tftp
    --allow-csrf                                 # disable csrf protections
    --cookie-lax                                 # allow cookies from other domains
    --allow-svg-js                               # allow svg images to execute javascript
    --no-fnugg                                   # disable the smoketest for caching-related issues in the web-UI
    --getmod                                     # permit ?move=[...] and ?delete as GET -- DANGEROUS, removes csrf protection
    --wo-up-readme                               # allow users with write-only access to upload logues and readmes without adding the _wo_
    --unsafe-state                               # when one of the emergency fallback locations are used for runtime state ($TMPDIR, /tmp)
    -nw                                          # never write anything to disk (debug/benchmark)
    --keep-qem                                   # do not disable quick-edit-mode on windows
    --no-dav                                     # disable webdav support
    --no-del                                     # disable delete operations
    --no-mv                                      # disable move/rename operations
    --no-cp                                      # disable copy operations
    --no-fs-abrt                                 # disable ability to abort ongoing copy/move
    -nih                                         # no info hostname -- removes it from the UI corner
    -nid                                         # no info disk-usage -- don't show in UI
    -nb                                          # no powered-by-copyparty branding in UI
    --smsg: string                               # HTTP-methods to allow ?smsg for
    --zipmaxn: string                            # reject download-as-zip if more than N files in total
    --zipmaxs: string                            # reject download-as-zip if total download size exceeds SZ bytes
    --zipmaxt: string                            # custom errormessage when download size exceeds max (volflag=zipmaxt)
    --zipmaxu                                    # authenticated users bypass the zip size limit (volflag=zipmaxu)
    --zip-who: int                               # who can download as zip/tar? [0]=nobody, [1]=admins, [2]=authenticated-with-read-access
    --ua-nozip: string                           # regex of user-agents to reject from download-as-zip/tar
    --no-zip                                     # disable download as zip/tar
    --no-tarcmp                                  # disable download as compressed tar (?tar=gz, ?tar=bz2, ?tar=xz, ?tar=gz:9, ...)
    --no-lifetime                                # do not allow clients (or server config) to schedule an upload to be deleted after a given time
    --no-pipe                                    # disable race-the-beam (lockstep download of files which are currently being uploaded)
    --no-tail                                    # disable streaming a growing files with ?tail (volflag=notail)
    --no-db-ip                                   # do not write uploader-IP into the database
    --no-zls                                     # disable browsing the contents of zip/cbz files, does not affect thumbnails
    -s*                                          # increase safety: Disable thumbnails / potentially dangerous software (ffmpeg/pillow/vips)
    -ss                                          # further increase safety: Prevent js-injection, accidental move/delete, broken symlinks
    -sss                                         # further increase safety: Enable logging to disk, scan for dangerous symlinks
    --ls: string                                 # do a sanity/safety check of all volumes on startup
    --xvol                                       # never follow symlinks leaving the volume root
    --xdev                                       # stay within the filesystem of the volume root
    --vol-nospawn                                # if a volume's folder does not exist on the HDD, then do not create it (continue with warning)
    --vol-or-crash                               # if a volume's folder does not exist on the HDD, then burst into flames
    --no-dot-mv                                  # disallow moving dotfiles
    --no-dot-ren                                 # disallow renaming dotfiles
    --no-logues                                  # disable rendering .prologue/.epilogue.html into directory listings
    --no-readme                                  # disable rendering readme/preadme.md into directory listings
    --csp-ui: string                             # content-security-policy to apply for the web-UI
    --csp-dl: string                             # content-security-policy to apply for static files (volflag=csp_dl)
    --no-script                                  # disables javascript in html files
    --no-html                                    # show html-files as plain text
    --no-mime                                    # disallow changing the response mimetype with url-parameter ?mime=..
    --vague-403                                  # send 404 instead of 403 (security through ambiguity, very enterprise)
    --force-js                                   # don't send folder listings as HTML, force clients to use the embedded json instead
    --no-robots                                  # adds http and html headers asking search engines to not index anything
    --logout: float                              # logout clients after H hours of inactivity
    --dont-ban: string                           # anyone at this accesslevel or above will not get banned: [av]=admin-in-volume
    --banmsg: string                             # the response to send to banned users
    --ban-pw: string                             # more than N wrong passwords in W minutes = ban for B minutes
    --ban-pwc: string                            # more than N password-changes in W minutes = ban for B minutes
    --ban-404: string                            # hitting more than N 404's in W minutes = ban for B minutes
    --ban-403: string                            # hitting more than N 403's in W minutes = ban for B minutes
    --ban-422: string                            # hitting more than N 422's in W minutes = ban for B minutes
    --ban-url: string                            # hitting more than N sus URL's in W minutes = ban for B minutes
    --sus-urls: string                           # URLs which are considered sus / eligible for banning
    --nonsus-urls: string                        # harmless URLs ignored from 403/404-bans
    --early-ban                                  # if a client is banned, reject its connection as soon as possible
    --cookie-nmax: int                           # reject HTTP-request from client if they send more than N cookies
    --cookie-cmax: int                           # reject HTTP-request from client if more than N characters in Cookie header
    --aclose: int                                # if a client maxes out the server connection limit, downgrade it from connection:keep-alive
    --loris: int                                 # if a client maxes out the server connection limit without sending headers, ban it for B
    --acao: string                               # Access-Control-Allow-Origin
    --acao-re: string                            # Access-Control-Allow-Origin
    --acam: string                               # Access-Control-Allow-Methods
    --ah-alg: string@$COPYPARTY_AH_ALG           # account-pw hashing algorithm
    --ah-salt: string                            # account-pw salt
    --ah-gen: string                             # generate hashed password for PW, or read passwords from STDIN if PW is [-]
    --ah-cli                                     # launch an interactive shell which hashes passwords without ever storing or displaying
    --fk-salt: string                            # per-file accesskey salt
    --dk-salt: string                            # per-directory accesskey salt
    --warksalt: string                           # up2k file-hash salt
    --wopi-salt: string                          # WOPI file ID salt
    --show-ah-salt                               # on startup, print the effective value of --ah-salt
    --show-fk-salt                               # on startup, print the effective value of --fk-salt
    --show-dk-salt                               # on startup, print the effective value of --dk-salt
    --ign-ebind                                  # continue running even if it's impossible to listen on some of the requested endpoints
    --ign-ebind-all                              # continue running even if it's impossible to receive connections at all
    --exit: string@$COPYPARTY_EXIT               # shutdown after WHEN has finished
    -q                                           # quiet
    -lo: path                                    # logfile
    --flo: int                                   # log format for -lo
    --rlo: string                                # logrotate counter format
    --logrot-sig: string                         # immediately logrotate when unix-signal S is received
    --no-ansi                                    # disable colors
    --ansi                                       # force colors
    --no-logflush                                # don't flush the logfile after each write
    --no-voldump                                 # do not list volumes and permissions on startup
    --log-utc                                    # do not use local timezone
    --log-tdec: int                              # timestamp resolution / number of timestamp decimals
    --log-date: string                           # date-format, for example [%%Y-%%m-%%d] (default is disabled
    --log-badpwd: int                            # log failed login attempt passwords: 0=terse, 1=plaintext, 2=hashed
    --log-badxml                                 # log any invalid XML received from a client
    --log-conn                                   # debug: print tcp-server msgs
    --log-htp                                    # debug: print http-server threadpool scaling
    --ihead*: string                             # print request HEADER
    --ohead*: string                             # print response HEADER
    --lf-url: string                             # dont log URLs matching regex RE
    --scan-st-r: float                           # fs-indexing: wait SEC between each status-message
    --scan-pr-r: float                           # fs-indexing: wait SEC between each 'progress:' message
    --scan-pr-s: float                           # fs-indexing: say 'file: <name>' when a file larger than MiB is about to be hashed
    --no-reload                                  # disable ?reload=cfg (reload users/volumes/volflags from config file)
    --no-rescan                                  # disable ?scan (volume reindexing)
    --no-stack                                   # disable ?stack (list all stacks)
    --no-ups-page                                # disable ?ru (list of recent uploads)
    --no-up-list                                 # don't show list of incoming files in controlpanel
    --dl-list: int                               # who can see active downloads in the controlpanel? [0]=nobody, [1]=admins, [2]=everyone
    --ups-who: int                               # who can see recent uploads on the ?ru page? [0]=nobody, [1]=admins, [2]=everyone
    --ups-when                                   # let everyone see upload timestamps on the ?ru page, not just admins
    --stack-who: string@$COPYPARTY_STACK_WHO     # who can see the ?stack page (list of threads)? [no]=nobody, [a]=admins, [rw]=read+write
    --stack-v                                    # verbose ?stack
    --no-thumb                                   # disable all thumbnails (volflag=dthumb)
    --no-vthumb                                  # disable video thumbnails (volflag=dvthumb)
    --no-athumb                                  # disable audio thumbnails (spectrograms) (volflag=dathumb)
    --th-size: string                            # thumbnail res (volflag=thsize)
    --th-mt: int                                 # num cpu cores to use for generating thumbnails
    --th-convt: float                            # convert-to-image timeout in seconds (volflag=convt)
    --ac-convt: float                            # convert-to-audio timeout in seconds (volflag=aconvt)
    --th-ram-max: float                          # max memory usage (GiB) permitted by thumbnailer
    --th-crop: string                            # crop thumbnails to 4:3 or keep dynamic height
    --th-x3: string                              # show thumbs at 3x resolution
    --th-qv: int                                 # webp/jpg thumbnail quality (10~90)
    --th-qvx: int                                # jxl thumbnail quality (10~90)
    --th-dec: string                             # image decoders, in order of preference
    --th-no-jpg                                  # disable jpg output
    --th-no-webp                                 # disable webp output
    --th-no-jxl                                  # disable jpeg-xl output
    --th-ff-jpg                                  # force jpg output for video thumbs (avoids issues on some FFmpeg builds)
    --th-ff-swr                                  # use swresample instead of soxr for audio thumbs
    --th-vips-jxl: int                           # when to allow generating jxl thumbnails with libvips
    --th-poke: int                               # activity labeling cooldown -- avoids doing keepalive pokes
    --th-clean: int                              # cleanup interval
    --th-maxage: int                             # max folder age -- folders which haven't been poked for longer than --th-poke seconds will get
    --th-pregen: string                          # pregenerate thumbnails on startup
    --th-pre-rl: int                             # while pregen is running, ratelimit the thumbnailer logger to one message every SEC seconds
    --th-covers: string                          # folder thumbnails to stat/look for
    --th-spec-p: string                          # for music, do spectrograms or embedded coverart? [0]=only-art, [1]=prefer-art, [2]=only-spec
    --th-spec-fl                                 # generate spectrograms with logarithmic frequency scale instead of linear
    --th-r-pil: string                           # image formats to decode using pillow
    --th-r-vips: string                          # image formats to decode using pyvips
    --th-r-raw: string                           # image formats to decode using rawpy (if available) or libraw's dcraw_emu
    --th-r-ffi: string                           # image formats to decode using ffmpeg
    --th-r-ffv: string                           # video formats to decode using ffmpeg
    --th-r-ffa: string                           # audio formats to decode using ffmpeg
    --th-pil-add: string                         # add or remove image formats to decode using pillow listed in --th-r-pil
    --th-vips-add: string                        # add or remove formats
    --th-raw-add: string                         # add or remove formats
    --th-ffi-add: string                         # add or remove formats
    --th-ffv-add: string                         # add or remove formats
    --th-ffa-add: string                         # add or remove formats
    --th-spec-cnv: string                        # audio formats which provoke https://trac.ffmpeg.org/ticket/10797
    --au-unpk: string                            # audio/image formats to decompress before passing to ffmpeg
    --th-extract*: string                        # list of file extensions to thumbnail using a custom plugin (a python script)
    --th-extr-sz: int                            # max num megabytes to allow --th-extract plugins to extract from each file
    --hot-th-extr                                # recompile extractors on each thumbnail extraction
    --q-opus: int                                # target bitrate for transcoding to opus
    --q-mp3: string                              # target quality for transcoding to mp3, for example [192k] (CBR) or [q0]
    --allow-wav                                  # allow transcoding to wav (lossless, uncompressed)
    --allow-flac                                 # allow transcoding to flac (lossless, compressed)
    --no-caf                                     # disable transcoding to caf-opus (affects iOS v12~v17), will use mp3 instead
    --no-owa                                     # disable transcoding to webm-opus (iOS v18 and later), will use mp3 instead
    --no-acode                                   # disable audio transcoding
    --no-bacode                                  # disable batch audio transcoding by folder download (zip/tar)
    --ac-maxage: int                             # delete cached transcode output after SEC seconds
    --tail-who: int                              # who can tail? [0]=nobody, [1]=admins, [2]=authenticated-with-read-access
    --tail-cmax: int                             # do not allow starting a new tail if more than N active downloads
    --tail-tmax: float                           # terminate connection after SEC seconds
    --tail-rate: float                           # check for new data every SEC seconds (volflag=tail_rate)
    --tail-ka: float                             # send a zerobyte if connection is idle for SEC seconds to prevent disconnect
    --tail-fd: float                             # check if file was replaced (new fd) if idle for SEC seconds (volflag=tail_fd)
    --rss                                        # enable RSS output (experimental) (volflag=rss)
    --rss-nf: int                                # default number of files to return (url-param 'nf')
    --rss-fext: string                           # default list of file extensions to include (url-param 'fext')
    --rss-sort: string                           # default sort order (url-param 'sort')
    --rss-fmt-t: string                          # title format (url-param 'rss_fmt_t') (volflag=rss_fmt_t)
    --rss-fmt-d: string                          # description format (url-param 'rss_fmt_d') (volflag=rss_fmt_d)
    -e2d                                         # enable up2k database
    -e2ds                                        # scan writable folders for new files on startup
    -e2dsa                                       # scans all folders on startup
    -e2v                                         # verify file integrity
    -e2vu                                        # on hash mismatch: update the database with the new hash
    -e2vp                                        # on hash mismatch: panic and quit copyparty
    --hist: directory                            # where to store volume data (db, thumbs)
    --dbpath: directory                          # override where the volume databases are to be placed
    --fika: string                               # list of user-actions to allow while filesystem-indexer is still busy
    --no-hash: string                            # regex: disable hashing of matching absolute-filesystem-paths during e2ds folder scans
    --no-idx: string                             # regex: disable indexing of matching absolute-filesystem-paths during e2ds folder scan
    --no-dirsz                                   # do not show total recursive size of folders in listings, show inode size instead
    --re-dirsz                                   # if the directory-sizes in the UI are bonkers, use this along with -e2dsa to rebuild the index
    --no-dhash                                   # disable rescan acceleration
    --re-dhash                                   # force a cache rebuild on startup
    --no-forget                                  # never forget indexed files, even when deleted from disk
    --forget-ip: int                             # remove uploader-IP from database (and make unpost impossible) MIN minutes after upload
    --dbd: string@$COPYPARTY_DBD                 # database durability profile
    --hist-cow                                   # btrfs-only: histpaths (db/thumbs) are nocow by default
    --xlink                                      # on upload: check all volumes for dupes, not just the target volume
    --hash-mt: int                               # num cpu cores to use for file hashing
    --re-maxage: int                             # rescan filesystem for changes every SEC seconds
    --db-act: float                              # defer any scheduled volume reindexing until SEC seconds after last db write
    --srch-icase                                 # case-insensitive search for all unicode characters (the default is icase for just ascii)
    --srch-nfkc                                  # case-insensitive and unicode-normalization-insensitive search (NFC/NFD) for filenames/paths
    --srch-time: int                             # search deadline -- terminate searches running for more than SEC seconds
    --srch-hits: int                             # max search results to allow clients to fetch
    --srch-excl: string                          # regex: exclude files from search results if the file-URL matches PTN (case-sensitive)
    --dotsrch                                    # show dotfiles in search results (volflags: dotsrch | nodotsrch)
    -e2t                                         # enable metadata indexing
    -e2ts                                        # scan newly discovered files for metadata on startup
    -e2tsr                                       # delete all metadata from DB and do a full rescan
    --no-mutagen                                 # use FFprobe for tags instead
    --no-mtag-ff                                 # never use FFprobe as tag reader
    --mtag-to: int                               # timeout for FFprobe tag-scan
    --mtag-mt: int                               # num cpu cores to use for tag scanning
    --mtag-v                                     # verbose tag scanning
    --mtag-vv                                    # debug mtp settings and mutagen/FFprobe parsers
    --db-xattr: string                           # read file xattrs as metadata tags
    -mtm*: string                                # add/replace metadata mapping
    -mte: string                                 # tags to index/display (comma-sep.)
    -mth: string                                 # tags to hide by default (comma-sep.)
    -mtp*: string                                # read tag M using program BIN to parse the file
    --rw-edit: string                            # comma-sep. list of file-extensions to allow editing with permissions read+write
    --md-no-br                                   # markdown: disable newline-is-newline
    --md-hist: string@$COPYPARTY_MD_HIST         # where to store old version of textfiles
    --md-nhist: int                              # how many old versions of textfiles to keep
    --show-hist                                  # allow browsing the .hist folder
    --txt-eol: string@$COPYPARTY_EOL             # enable EOL conversion when writing documents
    -mcr: int                                    # the textfile editor will check for serverside changes every SEC seconds
    -emp                                         # enable markdown plugins -- neat but dangerous, big XSS risk
    --exp                                        # enable textfile expansion -- replace {{self.ip}} and such
    --exp-md: string                             # comma/space-separated list of placeholders to expand in markdown files
    --exp-lg: string                             # comma/space-separated list of placeholders to expand in prologue/epilogue files
    --ua-nodoc: string                           # regex of user-agents to reject from viewing documents through ?doc=[...]
    --og                                         # disable hotlinking and return an html document instead
    --og-ua: string                              # only disable hotlinking / engage OG behavior if the useragent matches regex RE
    --og-tpl: path                               # do not return the regular copyparty html, but instead load the jinja2 template at PATH
    --og-no-head                                 # do not automatically add OG entries into <head>
    --og-th: string                              # thumbnail format
    --og-title: string                           # fallback title if there is nothing in the -e2t database (volflag=og_title)
    --og-title-a: string                         # audio title format
    --og-title-v: string                         # video title format
    --og-title-i: string                         # image title format
    --og-s-title                                 # force default title
    --og-desc: string                            # description text
    --og-site: string                            # sitename
    --tcolor: string                             # accent color (3 or 6 hex digits)
    --uqe                                        # query-string parceling
    --grid                                       # show grid/thumbnails by default (volflag=grid)
    --gsel                                       # select files in grid by ctrl-click (volflag=gsel)
    --localtime                                  # default to local timezone instead of UTC
    --ui-filesz: string                          # default filesize format
    --gauto: int                                 # switch to gridview if more than PERCENT of files are pics/vids
    --rcm: string                                # rightclick-menu
    --lang: string                               # language, for example eng or nor
    --glang                                      # guess the browser's default language, otherwise fall back to --lang
    --theme: int                                 # default theme to use (0..N)
    --themes: int                                # number of themes installed
    --au-vol: int                                # default audio/video volume percent
    --sort: string                               # default sort order, comma-separated column IDs (see header tooltips)
    --nsort                                      # default-enable natural sort of filenames with leading numbers (volflag=nsort)
    --hsortn: int                                # number of sorting rules to include in media URLs by default (volflag=hsortn)
    --see-dots                                   # default-enable seeing dotfiles
    --qdel: int                                  # number of confirmations to show when deleting files (2/1/0)
    --dlni                                       # force download (don't show inline) when files are clicked (volflag:dlni)
    --unlist: string                             # don't show files/folders matching REGEX in file list
    --dothidden                                  # hide specific files in a folder by listing them in a file named .hidden -- WARNING
    --favico: string                             # favicon-text [ foreground [ background ] ], set blank to disable
    --ufavico: string                            # URL to .ico/png/gif/svg file
    --ext-th*: copyparty-kv                      # use thumbnail-image VP for file-extension E, example: [exe=/.res/exe.png]
    --notooltips                                 # tooltips disabled as default
    --spinner: string                            # emoji or emoji,css Example: [🥖,padding:0]
    --css-browser: string                        # URL to additional CSS to include in the filebrowser html
    --js-browser: string                         # URL to additional JS to include in the filebrowser html
    --js-other: string                           # URL to additional JS to include in all other pages
    --html-head: string                          # text to append to the <head> of all HTML pages (except for basic-browser)
    --html-head-s: string                        # text to append to the <head> of all HTML pages (except for basic-browser)
    --ih                                         # if a folder contains index.html, show that instead of the directory listing by default
    --textfiles: string                          # file extensions to present as plaintext
    --txt-max: int                               # max size of embedded textfiles on ?doc= (anything bigger will be lazy-loaded by JS)
    --prologues: string                          # comma-sep. list of filenames to scan for and use as prologues
    --epilogues: string                          # comma-sep. list of filenames to scan for and use as epilogues
    --preadmes: string                           # comma-sep. list of filenames to scan for and use as preadmes
    --readmes: string                            # comma-sep. list of filenames to scan for and use as readmes
    --doctitle: string                           # title / service-name to show in html documents
    --bname: string                              # server name (displayed in filebrowser document title)
    --pb-url: string                             # powered-by link
    --ver                                        # show version on the control panel (incompatible with -nb)
    --ver-who: string@$COPYPARTY_VER_WHO         # only show version for: [a]=admin-permission-anywhere, [auth]=authenticated, [all]=anyone
    --du-who: string@$COPYPARTY_DU_WHO           # only show disk usage for: [no]=nobody, [a]=admin-permission, [rw]=read-write, [w]=write
    --k304: int                                  # configure the option to enable/disable k304 on the controlpanel
    --no304: int                                 # configure the option to enable/disable no304 on the controlpanel
    --ctl-re: int                                # the controlpanel Refresh-button will autorefresh every SEC
    --md-sbf: string                             # list of capabilities to allow in the iframe 'sandbox' attribute for README.md docs
    --lg-sbf: string                             # list of capabilities to allow in the iframe 'sandbox' attribute for prologue/epilogue docs
    --md-sba: string                             # the value of the iframe 'allow' attribute for README.md docs, for example [fullscreen]
    --lg-sba: string                             # the value of the iframe 'allow' attribute for prologue/epilogue docs (volflag=lg_sba)
    --no-sb-md                                   # don't sandbox README/PREADME.md documents (volflags: no_sb_md | sb_md)
    --no-sb-lg                                   # don't sandbox prologue/epilogue docs (volflags: no_sb_lg | sb_lg)
    --ui-nombar                                  # hide top-menu in the UI (volflag=ui_nombar)
    --ui-noacci                                  # hide account-info in the UI (volflag=ui_noacci)
    --ui-nosrvi                                  # hide server-info in the UI (volflag=ui_nosrvi)
    --ui-nonav                                   # hide navpane+breadcrumbs (volflag=ui_nonav)
    --ui-notree                                  # hide navpane in the UI (volflag=ui_notree)
    --ui-nocpla                                  # hide cpanel-link in the UI (volflag=ui_nocpla)
    --ui-nolbar                                  # hide link-bar in the UI (volflag=ui_nolbar)
    --ui-noctxb                                  # hide context-buttons in the UI (volflag=ui_noctxb)
    --ui-norepl                                  # hide repl-button in the UI (volflag=ui_norepl)
    --vc                                         # verbose config file parser (explain config)
    --cgen                                       # generate config file from current config (best-effort
    --deps                                       # list information about detected optional dependencies
    --no-sendfile                                # kernel-bug workaround: disable sendfile
    --no-scandir                                 # kernel-bug workaround: disable scandir
    --no-fastboot                                # wait for initial filesystem indexing before accepting client requests
    --no-htp                                     # disable httpserver threadpool, create threads as-needed instead
    --rm-sck                                     # when listening on unix-sockets, do a basic delete+bind instead of the default atomic bind
    --srch-dbg                                   # explain search processing, and do some extra expensive sanity checks
    --rclone-mdns                                # use mdns-domain instead of server-ip on /?hc
    --stackmon: string                           # write stacktrace to Path every S second, for example --stackmon=./st/%Y-%m/%d/%H%M.xz,60
    --stack-sig: string                          # show stacktrace when unix-signal S is received
    --log-thrs: float                            # list active threads every SEC
    --log-fk: string                             # log filekey params for files where path matches REGEX
    --bak-flips                                  # [up2k] if a client uploads a bitflipped/corrupted chunk
    --bf-nc: int                                 # bak-flips: stop if there's more than NUM files at --kf-dir already
    --bf-dir: directory                          # bak-flips: store corrupted chunks at PATH
    --bf-log: path                               # bak-flips: log corruption info to a textfile at PATH
    --reuseaddr                                  # set reuseaddr on listening sockets (windows-only)
    --freebind                                   # allow listening on IPs which do not yet exist
    --unsafe-tools                               # windows-only: allow running programs
    --th-bwrap: string                           # optional bwrap sandbox command for FFmpeg and dcraw (Linux-only)
    --use-bwrap: string@$COPYPARTY_BWRAP         # a/n/f
    --no-poll                                    # kernel-bug workaround: disable poll
    --sig-thr                                    # start separate thread for OS-signals (try this if CTRL-C is busted)
    --help-bind                                  # Show configure listening help and exit
    --help-accounts                              # Show accounts and volumes help and exit
    --help-auth                                  # Show how to login from a client help and exit
    --help-auth-ord                              # Show authentication precedence help and exit
    --help-flags                                 # Show list of volflags help and exit
    --help-dedup                                 # Show file deduplication on upload help and exit
    --help-redup                                 # Show deduplicating existing files on disk help and exit
    --help-thumb-ex                              # Show extract thumbnails from custom file formats with python scripts help and exit
    --help-handlers                              # Show use plugins to handle certain events help and exit
    --help-hooks                                 # Show execute commands before/after various events help and exit
    --help-idp                                   # Show replacing the login system with fancy middleware help and exit
    --help-urlform                               # Show how to handle url-form POSTs help and exit
    --help-exp                                   # Show text expansion help and exit
    --help-rlo                                   # Show logrotate format help and exit
    --help-ls                                    # Show volume inspection help and exit
    --help-dbd                                   # Show database durability profiles help and exit
    --help-chmod                                 # Show file/folder permissions help and exit
    --help-pwhash                                # Show password hashing help and exit
    --help-zm                                    # Show mDNS debugging help and exit
    --help(-h)                                   # Show general help message and exit
]
