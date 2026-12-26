# Completions for rsync 3.x, written in the completion language.
#
# Flags from rsync(1) of 3.5. Operands are local paths, `[user@]host:[path]`, whose path is listed
# on the host over ssh with the options of the `-e` remote shell (`-e 'ssh -p 2222'`), or a daemon's
# `[user@]host::module[/path]` and `rsync://[user@]host[:port]/module[/path]`; users and hosts come
# from the ssh configuration (see `../ssh/ssh-hosts.nu`). Implied options take their `--no-` form,
# `--info` and `--debug` read comma lists of this rsync's flags, `--chown` reads `USER:GROUP`,
# `--chmod` its mode clauses and `--out-format` completes its `%` escapes. `rsync --daemon` has
# options of its own. Load with `use rsync-completions.nu *`.

use ../ssh/ssh-hosts.nu *

# The `--info` or `--debug` flags of this rsync, lowercased (`progress2`, `name`).
def rsync-flags [kind: string]: nothing -> table<value: string, description: string> {
    let fallback = if $kind == 'info' {
        [
            [value description];
            [all "Set all --info options"] [backup "Mention backed-up files"]
            [copy "Mention files copied locally"] [del "Mention deletions on receiver"]
            [flist "Mention file-list progress"] [misc "Mention miscellaneous information"]
            [mount "Mention mounts skipped"] [name "Mention updated file/dir names"]
            [nonreg "Mention skipped non-regular files"] [none "Silence all --info options"]
            [progress "Mention 1) per-file or 2) total progress"] [progress2 "Overall transfer progress"]
            [remove "Mention removals on sender"] [skip "Mention files skipped"]
            [stats "Mention 1-3 levels of statistics"] [stats2 "Transfer summary statistics"]
            [symsafe "Mention unsafe symlinks"]
        ]
    } else {
        [
            [value description];
            [acl "Debug ACL handling"] [all "Set all --debug options"] [backup "Debug backup steps"]
            [bind "Debug socket bind addresses"] [chdir "Debug working directory changes"]
            [connect "Debug connection startup"] [cmd "Debug remote command line"]
            [del "Debug deletion steps"] [deltasum "Debug delta-transfer checksums"]
            [dup "Debug duplicate detection"] [exit "Debug exit steps"] [filter "Debug filter rules"]
            [flist "Debug file-list operations"] [fuzzy "Debug fuzzy basis matching"]
            [genr "Debug receiver generator"] [hash "Debug hash tables"] [hlink "Debug hard links"]
            [iconv "Debug charset conversion"] [io "Debug I/O framing"] [none "Silence all --debug options"]
            [own "Debug ownership changes"] [proto "Debug protocol negotiation"] [recv "Debug receiver"]
            [send "Debug sender"] [time "Debug mtime modifications"]
        ]
    }
    try {
        let out = ^rsync $"--($kind)=help" | complete
        if $out.exit_code != 0 { return $fallback }
        let live = $out.stdout | lines | parse --regex '^(?<value>[A-Z0-9]+)\s+(?<description>.+)$' | update value { str lowercase }
        if ($live | is-empty) { $fallback } else { ($live ++ $fallback) | uniq-by value }
    } catch { $fallback }
}

# The `--info` flags this rsync knows.
@refresh once
def rsync-info []: nothing -> table<value: string, description: string> { rsync-flags info }

# The `--debug` flags this rsync knows.
@refresh once
def rsync-debug []: nothing -> table<value: string, description: string> { rsync-flags debug }

# A list of `rsync --version`, such as `Checksum list` or `Compress list`.
def rsync-version-list [title: string, fallback: list<string>]: nothing -> list<string> {
    try {
        let parsed = ^rsync --version | lines | skip until {|l| $l starts-with $title } | get 1
        | str replace --all --regex '\(.*?\)' '' | split row ' ' | where $it != ''
        if ($parsed | is-empty) { $fallback } else { ($parsed ++ $fallback) | uniq }
    } catch { $fallback }
}

# The checksum algorithms this rsync was built with.
@refresh once
def rsync-checksums []: nothing -> table<value: string, description: string> {
    rsync-version-list 'Checksum list' [xxh128 xxh3 xxh64 md5 md4 sha1 none auto]
    | each {|c| {value: $c, description: 'checksum algorithm'} }
}

# The compression algorithms this rsync was built with.
@refresh once
def rsync-compressions []: nothing -> table<value: string, description: string> {
    rsync-version-list 'Compress list' [zstd lz4 zlibx zlib none]
    | each {|c| {value: $c, description: 'compression algorithm'} }
}

# The paths of `host` an operand names, listed over ssh with the options of the `-e` shell.
@refresh 30sec
def rsync-remote-paths [
    host: string       # The host whose files to list
    token: record      # The path typed so far
    user?: string      # The login name of the operand
    --rsh(-e): string  # The remote shell of `rsync -e`
]: nothing -> table<path: string, description: string> {
    # `host::module` names a daemon's module, which is not listed over ssh.
    if ($token.text | str starts-with ':') { return [] }
    let words = if $rsh == null { [] } else { $rsh | split row ' ' | where $it != '' }
    if ($words | is-not-empty) and ($words.0 | path basename) != ssh { return [] }
    let option = {|flag| $words | window 2 | where {|w| $w.0 == $flag } | get --optional 0.1 }
    let port = do $option '-p' | if $in != null { $in | into int }
    ssh-remote-paths $host $token $user --port $port --config (do $option '-F') --identity (do $option '-i')
}

const rsync_out_format_escapes = {
    a: "Remote IP address"
    b: "Bytes transferred"
    B: "Permission bits (rwxrwxrwx)"
    c: "Total block checksum bytes"
    C: "Full-file checksum"
    f: "File name (long form on sender)"
    G: "Group ID"
    h: "Remote host name"
    i: "Itemized update summary"
    l: "File length in bytes"
    L: "Symlink/hardlink target arrow"
    m: "Daemon module name"
    M: "Last-modified timestamp"
    n: "File name (short form)"
    o: "Operation (send, recv, del.)"
    p: "rsync process ID"
    P: "Daemon module root path"
    t: "Current date and time"
    u: "Authenticated daemon username"
    U: "User ID"
    "%": "Literal %"
}

# An `--out-format`/`--log-file-format` format: text with `%` escapes (`%i %n%L`).
type rsync-format = [(text | "%" (int)? string@$rsync_out_format_escapes)*]

# An I/O scheduling priority of `--nice`.
const rsync_io_priorities = [none idle rt_0 rt_1 rt_2 rt_3 rt_4 rt_5 rt_6 rt_7 be_0 be_1 be_2 be_3 be_4 be_5 be_6 be_7]

# A `--nice` setting: `[TARGET:]PRIORITY`, PRIORITY a CPU nice value, an I/O priority, or both as
# `19/idle`; a target alone means `19/idle`.
type rsync-nice = [(target: string@[local remote all] ":")? (cpu: int ("/" io: string@$rsync_io_priorities)? | io: string@$rsync_io_priorities)]
    | [target: string@[local remote all]]

# An owner: `USER[:GROUP]`, or `:GROUP`.
type rsync-owner = [user: string@users (":" (group: string@groups)?)?] | [":" group: string@groups]

# A size: a number with a unit (`100M`, `1.5GiB`; KB is 1000), and `+1` or `-1` to shift it by a byte.
type rsync-size = [number (string@[K M G T P KB MB GB TB PB KiB MiB GiB TiB PiB])? (("+" | "-") int)?]

# A `--chmod` clause: `[D|F]` then `who+perms` or an octal mode, as in `Du+rwx,Fgo-w,F644`.
type rsync-chmod-clause = [(string@[D F])? ((string@[u g o a])* ("+" | "-" | "=") (string@[r w x X s t u g o])+ | int)]
type rsync-chmod = list<rsync-chmod-clause>

# The `FROM:TO` pairs of `--usermap` and `--groupmap`, separated by commas.
type rsync-usermap = list<[from: string ":" to: string@users]>
type rsync-groupmap = list<[from: string ":" to: string@groups]>

# `[user@]host:path`, the path listed through the `-e` shell.
type ssh-remote-path-of-rsync = [(user: string@ssh-logins.user "@")? host: string@ssh-known-hosts.host ":" (path: string@rsync-remote-paths.path)?]

# A module of an rsync daemon: `[user@]host::module[/path]`, or `rsync://[user@]host[:port]/module[/path]`.
type rsync-daemon-operand = [(user: string@users "@")? host: string@ssh-known-hosts.host "::" (module: string ("/" (text)?)?)?]
    | ["rsync://" (user: string@users "@")? host: string@ssh-known-hosts.host (":" port: int)? ("/" (module: string ("/" (text)?)?)?)?]

# Synchronise files and directories, locally, over a remote shell or with an rsync daemon.
@example "Transfer a file (use `--dry-run` to simulate the transfer)" "rsync <path_to_source> <path_to_destination>"
@example "Use archive mode (recursively copy directories, copy symlinks without resolving, and preserve permissions, ownership, and modification times)" "rsync -a <path_to_source> <path_to_destination>"
@example "Compress the data as it is sent to the destination, display verbose and human-readable progress, and keep partially transferred files if interrupted" "rsync -zvhP <path_to_source> <path_to_destination>"
@example "Recursively copy directories and ensure each file is fully committed to disk rather than remaining in RAM" "rsync -r --fsync <path_to_source> <path_to_destination>"
@example "Transfer directory contents, but not the directory itself" "rsync -r <path_to_source>/ <path_to_destination>"
@example "Use archive mode, resolve symlinks, and skip files that are newer on the destination" "rsync -auL <path_to_source> <path_to_destination>"
@example "Transfer a directory from a remote host running `rsyncd` and delete files on the destination that do not exist on the source" "rsync -r --delete rsync://<host>/<path_to_source> <path_to_destination>"
@example "Transfer a file over SSH using a different port than the default (22) and show global progress" "rsync -e 'ssh -p <port>' --info progress2 <host>:<path_to_source> <path_to_destination>"
@example "Copy files from remote to local, maintaining file properties and sym-links (-a), zipping for faster transfer (-z), verbose (-v)" "rsync -avz host:file1 :file1 /dest/"
@example "Copy files from remote to local, maintaining file properties and sym-links (-a), zipping for faster transfer (-z), verbose (-v)" "rsync -avz /source host:/dest"
@example "Copy files using checksum (-c) rather than time to detect if the file has changed. (Useful for validating backups)" "rsync -avc <src> <dest>"
@example "Copy /src/foo folder into destination: This command will create /dest/foo if it does not already exist" "rsync -auv /src/foo /dest"
@example "Copy contents of /src/foo into destination: This command will not create /foo_bak/foo folder" "rsync -auv /src/foo/ /foo_bak"
@example "Copy file from local to remote over ssh with non standard port 1234 to destination folder in remoteuser's home directory" 'rsync -avz -e "ssh -p1234" <source> <username>@<host>:<dest>'
@example "Use the specified authentication key, instead of typing a password: (The key can be generated by ssh-keygen, and the public key should be placed in remote's authorized_keys, e.g. using ssh-copy-id)" 'rsync -avz -e "ssh -i ~/.ssh/id_rsa" <src> <dest>'
@example "Log into remote as a user, but promote to root, to access privileged files" 'rsync -avz --rsync-path="sudo rsync" user@<src> <dest>'
export extern rsync [
    (
        --[no-]verbose(-v)*                          # Increase verbosity
        | --quiet(-q)                                # Suppress non-error messages
    )?
    --info: list<string@rsync-info>                  # Fine-grained informational verbosity, e.g. progress2,stats2
    --debug: list<string@rsync-debug>                # Fine-grained debug verbosity
    --stderr: string@[errors all client]             # Where error messages go
    --[no-]motd                                      # Show the daemon's message of the day
    --[no-]relative(-R)                              # Use relative path names
    --[no-]implied-dirs                              # Send the implied directories of --relative
    (
        --existing(--ignore-non-existing)            # Skip creating new files on the receiver
        | --ignore-existing                          # Skip updating files that exist on the receiver
    )?
    (
        --delete-before                              # Delete before the transfer
        | --delete-during                            # Delete during the transfer
        | --del                                      # Delete during the transfer (--delete-during)
        | --delete-delay                             # Find deletions during, delete after
        | --delete-after                             # Delete after the transfer
    )?
    --[no-]whole-file(-W)                            # Copy whole files, without the delta algorithm
    --[no-]inc-recursive                             # Recurse incrementally
    (
        --ipv4(-4)                                   # Prefer IPv4
        | --ipv6(-6)                                 # Prefer IPv6
    )?
    (
        --write-batch: path                          # Write a batched update to a file
        | --only-write-batch: path                   # Write a batched update to a file, and do not update
        | --read-batch: path                         # Read a batched update from a file
    )?
    --rsh(-e): string@(script sh)                    # Remote shell to use, e.g. 'ssh -p 2222'
    --checksum-choice(--cc): list<string@rsync-checksums>  # Checksum algorithm (transfer[,file])
    --compress-choice(--zc): string@rsync-compressions  # Compression algorithm
    --chown: rsync-owner                             # Set the owner and group of transferred files: USER:GROUP
    --copy-as: rsync-owner                           # Run the transfer as this USER[:GROUP]
    --outbuf: string@[N L B None Line Block]         # Buffering of output
    --out-format: rsync-format                       # Output updates in this format, e.g. '%i %n%L'
    --log-file-format: rsync-format                  # Format of the log file lines
    --[no-]checksum(-c)                              # Skip files on checksum, not modification time and size
    --archive(-a)                                    # Archive mode: -rlptgoD
    --[no-]recursive(-r)                             # Recurse into directories
    --[no-]backup(-b)                                # Make backups of replaced files
    --backup-dir: directory                          # Make backups into this directory
    --suffix: string                            # Backup suffix
    --[no-]update(-u)                                # Skip files that are newer on the receiver
    --[no-]inplace                                   # Update destination files in place
    --[no-]append                                    # Append data onto shorter files
    --append-verify                                  # Append, checking the old data
    --[no-]dirs(-d)                                  # Transfer directories without recursing
    --old-dirs                                       # Works like --dirs when talking to old rsync
    --[no-]mkpath                                    # Create the missing parts of the destination path
    --[no-]links(-l)                                 # Copy symlinks as symlinks
    --delay-symlinks                                 # Create symlinks after all files are in place
    --[no-]copy-links(-L)                            # Copy what symlinks point to
    --copy-unsafe-links                              # Copy the targets of unsafe symlinks only
    --safe-links                                     # Ignore symlinks that point outside the tree
    --[no-]insecure-links                            # Follow attacker-owned symlinks in operator paths
    --[no-]munge-links                               # Munge symlinks to make them safe & unusable
    --copy-dirlinks(-k)                              # Copy what symlinks to directories point to
    --keep-dirlinks(-K)                              # Keep symlinked directories on the receiver
    --[no-]hard-links(-H)                            # Preserve hard links
    --[no-]perms(-p)                                 # Preserve permissions
    --executability(-E)                              # Preserve executability
    --chmod*: rsync-chmod                            # Change the permissions of transferred files
    --[no-]acls(-A)                                  # Preserve ACLs
    --[no-]xattrs(-X)                                # Preserve extended attributes
    --[no-]owner(-o)                                 # Preserve the owner
    --[no-]group(-g)                                 # Preserve the group
    --[no-]devices                                   # Preserve device files
    --drop-D                                         # Refuse to create devices and specials on the receiver
    --[no-]specials                                  # Preserve special files
    -D                                               # Same as --devices --specials
    --no-D                                           # Equivalent to --no-devices --no-specials
    --copy-devices                                   # Copy device contents as a regular file
    --[no-]write-devices                             # Write to devices as files (implies --inplace)
    --[no-]times(-t)                                 # Preserve modification times
    --[no-]atimes(-U)                                # Preserve access times
    --[no-]open-noatime                              # Avoid changing the atime on opened files
    --[no-]crtimes(-N)                               # Preserve create times (newness)
    --[no-]omit-dir-times(-O)                        # Omit directories from --times
    --[no-]omit-link-times(-J)                       # Omit symlinks from --times
    --[no-]super                                     # Make the receiver attempt super-user activities
    --fake-super                                     # Store/recover privileged attrs using xattrs
    --[no-]sparse(-S)                                # Turn sequences of nulls into sparse blocks
    --preallocate                                    # Allocate dest files before writing them
    --dry-run(-n)                                    # Show what would be done, and change nothing
    --[no-]one-file-system(-x)                       # Do not cross filesystem boundaries
    --block-size(-B): rsync-size                     # Fixed checksum block size
    --rsync-path: string@(script sh)                 # The rsync to run on the remote machine
    --remove-source-files                            # Remove synchronised source files
    --delete                                         # Delete files from the destination that the source lacks
    --delete-excluded                                # Also delete excluded files from the destination
    --ignore-missing-args                            # Ignore missing source arguments without error
    --delete-missing-args                            # Delete missing source arguments from destination
    --[no-]ignore-errors                             # Delete even if there are I/O errors
    --[no-]force                                     # Delete directories even if not empty
    --max-delete: int                                # Delete no more than this many files
    --max-size: rsync-size                           # Transfer no file larger than this
    --min-size: rsync-size                           # Transfer no file smaller than this
    --max-alloc: rsync-size                          # Change a limit relating to memory alloc
    --[no-]partial                                   # Keep partially transferred files
    --partial-dir: directory                         # Keep partially transferred files in this directory
    --[no-]delay-updates                             # Put all updated files into place at the end
    --[no-]prune-empty-dirs(-m)                      # Prune empty directory chains from the file list
    --[no-]numeric-ids                               # Do not map uid/gid values by name
    --usermap: rsync-usermap                         # Custom user name mapping
    --groupmap: rsync-groupmap                       # Custom group name mapping
    --timeout: int                                   # I/O timeout in seconds
    --contimeout: int                                # Daemon connection timeout in seconds
    --ignore-times(-I)                               # Do not skip files that match in size and time
    --size-only                                      # Skip files that match in size
    --modify-window(-@): int                         # Accuracy for modification times
    --temp-dir(-T): directory                        # Create temporary files in this directory
    --[no-]fuzzy(-y)*                                # Find a similar file for the delta basis
    --compare-dest*: directory                       # Also compare against this directory
    --copy-dest*: directory                          # Like --compare-dest, copying unchanged files from it
    --link-dest*: directory                          # Hard link unchanged files to this directory
    --[no-]compress(-z)                              # Compress data during the transfer
    --compress-level(--zl): int                      # Compression level
    --compress-threads(--zt): int                    # Explicitly set compression threads
    --skip-compress: string                     # Suffixes of files not to compress
    --cvs-exclude(-C)*                               # Ignore files the way CVS does
    --filter(-f)*: string                       # Add a file-filtering rule
    -F*                                              # Read per-directory .rsync-filter files
    --exclude*: string                          # Exclude files that match the pattern
    --exclude-from*: path                            # Read exclude patterns from a file
    --include*: string                          # Do not exclude files that match the pattern
    --include-from*: path                            # Read include patterns from a file
    --files-from*: path                              # Read the list of source files from a file
    --[no-]from0(-0)                                 # Read lists with NUL, not newline, as separator
    --[no-]old-args                                  # Disable the modern argument-protection idiom
    --[no-]secluded-args(-s)                         # Send arguments over the protocol, not the shell
    --trust-sender                                   # Trust the remote sender's file list
    --confine-root: directory                        # Refuse operator paths resolving outside DIR
    --address: string                           # Local address to bind to
    --port: int                                      # Port of the daemon to connect to
    --sockopts: string                          # Socket options
    --[no-]blocking-io                               # Use blocking I/O for the remote shell
    --stats                                          # Show file-transfer statistics
    --[no-]human-readable(-h)                        # Output numbers in a human-readable format
    --[no-]progress                                  # Show progress during the transfer
    -P                                               # Same as --partial --progress
    --[no-]itemize-changes(-i)*                      # Output a change summary for all updates
    --log-file: path                                 # Log what is done to this file
    --password-file: path                            # Read the daemon password from a file
    --early-input: path                              # Use FILE for daemon's early exec input
    --list-only                                      # List the files instead of copying them
    --bwlimit: rsync-size                            # Limit the I/O bandwidth, in KiB/s
    --stop-after: int                                # Stop after this many minutes
    --stop-at: string                           # Stop at this date and time
    --fsync                                          # Fsync every written file
    --protocol: int                                  # Force an older protocol version
    --iconv: string@[utf8 latin1 "utf8,latin1" "."]  # Convert file names between character sets
    --no-iconv                                       # Disable filename charset conversion
    --[no-]8-bit-output(-8)                          # Leave high-bit chars unescaped in output
    --remote-option(-M)*: string                # Send OPTION to the remote side only
    --checksum-seed: int                             # Set block/file checksum seed (advanced)
    --nice*: list<rsync-nice>                        # CPU and I/O priority: [local:|remote:|all:]PRIORITY
    --no-nice                                        # Clear earlier --nice settings
    ...paths: [rsync-daemon-operand | ssh-remote-path-of-rsync | path]  # Sources, then the destination: a path, or [user@]host:path
]

# Run as a daemon, serving the modules of rsyncd.conf.
export extern rsync [
    --daemon                                         # Run as an rsync daemon
    --address: string                                # Address to listen on
    --bwlimit: rsync-size                            # Limit the I/O bandwidth of each client, in KiB/s
    --config: path                                   # The rsyncd.conf to read
    --dparam(-M)*: [param: string "=" value: text]   # Override a global parameter of rsyncd.conf: NAME=VALUE
    --[no-]detach                                    # Detach from the parent (the default)
    (
        --ipv4(-4)                                   # Listen on IPv4 only
        | --ipv6(-6)                                 # Listen on IPv6 only
    )?
    --log-file: path                                 # Log to this file instead of rsyncd.conf's
    --log-file-format: rsync-format                  # Format of the log file lines
    --port: int                                      # Port to listen on
    --sockopts: string                               # Socket options
    --nice*: list<rsync-nice>                        # CPU and I/O priority of the daemon: [TARGET:]PRIORITY
    --no-nice                                        # Clear earlier --nice settings
    --verbose(-v)*                                   # Increase verbosity
    --help(-h)                                       # Show the help of the daemon
]

# Print help or the version.
export extern rsync [
    (
        --help           # Show the help
        | --version(-V)  # Show the version and exit
    )
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
