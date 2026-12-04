# Completions for rsync 3.x, written in the completion language.
#
# Flags from `rsync --help`. Operands are local paths or `[user@]host:path`, whose path is listed on
# the host over ssh with the options of the `-e` remote shell (`-e 'ssh -p 2222'`); users and hosts
# come from the ssh configuration (see `../ssh/ssh-hosts.nu`). Implied options take their `--no-`
# form, `--info` and `--debug` read comma lists of this rsync's flags, `--chown` reads `USER:GROUP`
# and `--out-format` completes its `%` escapes. Load with `use rsync-completions.nu *`.

use ../ssh/ssh-hosts.nu *

# The `--info` or `--debug` flags of this rsync, lowercased (`progress2`, `name`).
def rsync-flags [kind: string]: nothing -> table<value: string, description: string> {
    try {
        let out = ^rsync $"--($kind)=help" | complete
        if $out.exit_code != 0 { return [] }
        $out.stdout | lines | parse --regex '^(?<value>[A-Z0-9]+)\s+(?<description>.+)$' | update value { str lowercase }
    } catch { [] }
}

# The `--info` flags this rsync knows.
@refresh once
def rsync-info []: nothing -> table<value: string, description: string> { rsync-flags info }

# The `--debug` flags this rsync knows.
@refresh once
def rsync-debug []: nothing -> table<value: string, description: string> { rsync-flags debug }

# A list of `rsync --version`, such as `Checksum list` or `Compress list`.
def rsync-version-list [title: string]: nothing -> list<string> {
    try {
        ^rsync --version | lines | skip until {|l| $l starts-with $title } | get 1
        | str replace --all --regex '\(.*?\)' '' | split row ' ' | where $it != ''
    } catch { [] }
}

# The checksum algorithms this rsync was built with.
@refresh once
def rsync-checksums []: nothing -> table<value: string, description: string> {
    rsync-version-list 'Checksum list' | each {|c| {value: $c, description: 'checksum algorithm'} }
}

# The compression algorithms this rsync was built with.
@refresh once
def rsync-compressions []: nothing -> table<value: string, description: string> {
    rsync-version-list 'Compress list' | each {|c| {value: $c, description: 'compression algorithm'} }
}

# The paths of `host` an operand names, listed over ssh with the options of the `-e` shell.
@refresh 30sec
def rsync-remote-paths [
    host: string       # The host whose files to list
    token: record      # The path typed so far
    user?: string      # The login name of the operand
    --rsh(-e): string  # The remote shell of `rsync -e`
]: nothing -> table<path: string, description: string> {
    let words = if $rsh == null { [] } else { $rsh | split row ' ' | where $it != '' }
    if ($words | is-not-empty) and ($words.0 | path basename) != ssh { return [] }
    let option = {|flag| $words | window 2 | where {|w| $w.0 == $flag } | get --optional 0.1 }
    let port = do $option '-p' | if $in != null { $in | into int }
    ssh-remote-paths $host $token $user --port $port --config (do $option '-F') --identity (do $option '-i')
}

const rsync_out_format_escapes = [
    [value description];
    [a "Remote IP address"] [b "Bytes transferred"] [B "Permission bits (rwxrwxrwx)"]
    [c "Total size of the block checksums"] [C "Full-file checksum"] [f "File name (long form on sender)"]
    [G "Group ID"] [h "Remote host name"] [i "Itemized list of what is being updated"]
    [l "Length of the file in bytes"] [L "' -> target' for a symlink, ' => target' for a hard link"]
    [m "Module name"] [M "Last-modified time"] [n "File name (short form)"] [o "Operation: send, recv or del."]
    [p "Process ID"] [P "Module path"] [t "Current date and time"] [u "Authenticated user name"]
    [U "User ID"] ["%" "A literal %"]
]

# An `--out-format`/`--log-file-format` format: text with `%` escapes (`%i %n%L`).
type rsync-format = [(text | "%" (int)? string@$rsync_out_format_escapes)*]

# An owner: `USER[:GROUP]`, or `:GROUP`.
type rsync-owner = [(user: string@users)? (":" group: string@groups)?]

# A remote rsync path: `[user@]host:path` over ssh, or a daemon's `host::module` or `rsync://host/module`.
type rsync-operand = ssh-remote-path-of-rsync | path

# `[user@]host:path`, the path listed through the `-e` shell.
type ssh-remote-path-of-rsync = [(user: string@ssh-logins.user "@")? host: string@ssh-known-hosts.host ":" path: string@rsync-remote-paths.path]

# Synchronise files and directories, locally or over a remote shell.
export extern rsync [
    (
        --verbose(-v)*                               # Increase verbosity
        | --quiet(-q)                                # Suppress non-error messages
    )?
    --info: list<string@rsync-info>                  # Fine-grained informational verbosity, e.g. progress2,stats2
    --debug: list<string@rsync-debug>                # Fine-grained debug verbosity
    --stderr: string@[errors all client]             # Where error messages go
    --[no-]motd                                      # Show the daemon's message of the day
    --[no-]relative(-R)                              # Use relative path names
    --[no-]implied-dirs                              # Send the implied directories of --relative
    (
        --existing                                   # Skip creating new files on the receiver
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
    --checksum-choice: list<string@rsync-checksums>  # Checksum algorithm (transfer[,file])
    --compress-choice: string@rsync-compressions # Compression algorithm
    --chown: rsync-owner                             # Set the owner and group of transferred files: USER:GROUP
    --copy-as: rsync-owner                           # Run the transfer as this USER[:GROUP]
    --outbuf: string@[None Line Block]               # Buffering of output
    --out-format: rsync-format                       # Output updates in this format, e.g. '%i %n%L'
    --log-file-format: rsync-format                  # Format of the log file lines
    --[no-]checksum(-c)                              # Skip files on checksum, not modification time and size
    --archive(-a)                                    # Archive mode: -rlptgoD
    --[no-]recursive(-r)                             # Recurse into directories
    --[no-]backup(-b)                                # Make backups of replaced files
    --backup-dir: directory                          # Make backups into this directory
    --suffix: string                                 # Backup suffix
    --[no-]update(-u)                                # Skip files that are newer on the receiver
    --inplace                                        # Update destination files in place
    --append                                         # Append data onto shorter files
    --append-verify                                  # Append, checking the old data
    --[no-]dirs(-d)                                  # Transfer directories without recursing
    --mkpath                                         # Create the missing parts of the destination path
    --[no-]links(-l)                                 # Copy symlinks as symlinks
    --[no-]copy-links(-L)                            # Copy what symlinks point to
    --copy-unsafe-links                              # Copy the targets of unsafe symlinks only
    --[no-]safe-links                                # Ignore symlinks that point outside the tree
    --copy-dirlinks(-k)                              # Copy what symlinks to directories point to
    --[no-]keep-dirlinks(-K)                         # Keep symlinked directories on the receiver
    --[no-]hard-links(-H)                            # Preserve hard links
    --[no-]perms(-p)                                 # Preserve permissions
    --[no-]executability(-E)                         # Preserve executability
    --chmod: string                                  # Change the permissions of transferred files
    --[no-]acls(-A)                                  # Preserve ACLs
    --[no-]xattrs(-X)                                # Preserve extended attributes
    --[no-]owner(-o)                                 # Preserve the owner
    --[no-]group(-g)                                 # Preserve the group
    --[no-]devices                                   # Preserve device files
    --[no-]specials                                  # Preserve special files
    -D                                               # Same as --devices --specials
    --[no-]times(-t)                                 # Preserve modification times
    --[no-]atimes(-U)                                # Preserve access times
    --[no-]omit-dir-times(-O)                        # Omit directories from --times
    --[no-]super                                     # Make the receiver attempt super-user activities
    --[no-]sparse(-S)                                # Turn sequences of nulls into sparse blocks
    --dry-run(-n)                                    # Show what would be done, and change nothing
    --[no-]one-file-system(-x)                       # Do not cross filesystem boundaries
    --block-size(-B): string                         # Fixed checksum block size
    --rsync-path: string                             # The rsync to run on the remote machine
    --remove-source-files                            # Remove synchronised source files
    --delete                                         # Delete files from the destination that the source lacks
    --delete-excluded                                # Also delete excluded files from the destination
    --ignore-errors                                  # Delete even if there are I/O errors
    --force                                          # Delete directories even if not empty
    --max-delete: int                                # Delete no more than this many files
    --max-size: string                               # Transfer no file larger than this
    --min-size: string                               # Transfer no file smaller than this
    --[no-]partial                                   # Keep partially transferred files
    --partial-dir: directory                         # Keep partially transferred files in this directory
    --delay-updates                                  # Put all updated files into place at the end
    --[no-]prune-empty-dirs(-m)                      # Prune empty directory chains from the file list
    --numeric-ids                                    # Do not map uid/gid values by name
    --usermap: string                                # Custom user name mapping
    --groupmap: string                               # Custom group name mapping
    --timeout: int                                   # I/O timeout in seconds
    --contimeout: int                                # Daemon connection timeout in seconds
    --ignore-times(-I)                               # Do not skip files that match in size and time
    --size-only                                      # Skip files that match in size
    --modify-window: int                             # Accuracy for modification times
    --temp-dir(-T): directory                        # Create temporary files in this directory
    --[no-]fuzzy(-y)                                 # Find a similar file for the delta basis
    --compare-dest: directory                        # Also compare against this directory
    --copy-dest: directory                           # Like --compare-dest, copying unchanged files from it
    --link-dest: directory                           # Hard link unchanged files to this directory
    --[no-]compress(-z)                              # Compress data during the transfer
    --compress-level: int                            # Compression level
    --skip-compress: string                          # Suffixes of files not to compress
    --cvs-exclude(-C)                                # Ignore files the way CVS does
    --filter(-f): string                             # Add a file-filtering rule
    -F                                               # Read per-directory .rsync-filter files
    --exclude: string                                # Exclude files that match the pattern
    --exclude-from: path                             # Read exclude patterns from a file
    --include: string                                # Do not exclude files that match the pattern
    --include-from: path                             # Read include patterns from a file
    --files-from: path                               # Read the list of source files from a file
    --from0(-0)                                      # Read lists with NUL, not newline, as separator
    --old-args                                       # Disable the modern argument-protection idiom
    --secluded-args(-s)                              # Send arguments over the protocol, not the shell
    --trust-sender                                   # Trust the remote sender's file list
    --address: string                                # Local address to bind to
    --port: int                                      # Port of the daemon to connect to
    --sockopts: string                               # Socket options
    --[no-]blocking-io                               # Use blocking I/O for the remote shell
    --stats                                          # Show file-transfer statistics
    --[no-]human-readable(-h)                        # Output numbers in a human-readable format
    --[no-]progress                                  # Show progress during the transfer
    -P                                               # Same as --partial --progress
    --itemize-changes(-i)                            # Output a change summary for all updates
    --log-file: path                                 # Log what is done to this file
    --password-file: path                            # Read the daemon password from a file
    --list-only                                      # List the files instead of copying them
    --bwlimit: string                                # Limit the I/O bandwidth, in KiB/s
    --stop-after: int                                # Stop after this many minutes
    --stop-at: string                                # Stop at this date and time
    --fsync                                          # Fsync every written file
    --protocol: int                                  # Force an older protocol version
    --iconv: string@[utf8 latin1 "utf8,latin1" .]    # Convert file names between character sets
    --old-dirs                                       # Works like --dirs when talking to old rsync
    --insecure-links                                 # Follow attacker-owned symlinks in operator paths
    --confine-root: directory                        # Refuse operator paths resolving outside DIR
    --munge-links                                    # Munge symlinks to make them safe & unusable
    --copy-devices                                   # Copy device contents as a regular file
    --write-devices                                  # Write to devices as files (implies --inplace)
    --open-noatime                                   # Avoid changing the atime on opened files
    --[no-]crtimes(-N)                               # Preserve create times (newness)
    --[no-]omit-link-times(-J)                       # Omit symlinks from --times
    --fake-super                                     # Store/recover privileged attrs using xattrs
    --preallocate                                    # Allocate dest files before writing them
    --ignore-missing-args                            # Ignore missing source arguments without error
    --delete-missing-args                            # Delete missing source arguments from destination
    --max-alloc: string                              # Change a limit relating to memory alloc
    --compress-threads: int                          # Explicitly set compression threads
    --8-bit-output(-8)                               # Leave high-bit chars unescaped in output
    --remote-option(-M): string                      # Send OPTION to the remote side only
    --early-input: path                              # Use FILE for daemon's early exec input
    --checksum-seed: int                             # Set block/file checksum seed (advanced)
    ...paths: [rsync-operand]                        # Sources, then the destination: a path, or [user@]host:path
]

# Print help or the version.
export extern rsync [
    (
        --help           # Show the help
        | --version(-V)  # Show the version and exit
    )
]
