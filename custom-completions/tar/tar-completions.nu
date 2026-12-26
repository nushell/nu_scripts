# Completions for tar, written in the completion language.
#
# GNU tar's options, which bsdtar (the macOS and BSD tar) mostly shares, plus bsdtar's own. The mode
# is exactly one of -c/-x/-t/-r/-u/-A/-d/--delete/--test-label, compression at most one; `tar xzvf
# archive.tar.gz` (letters without a dash in the first word) is read like `tar -x -z -v -f
# archive.tar.gz`, and its value-taking letters take the next words in order (`tar xbf 20
# archive.tar`). Extracting, listing, comparing and deleting complete the members of the archive
# given with -f, from `tar -tvf`; creating, appending and updating complete files, under the
# directory -C names.
#
#   use tar-completions.nu *

# --- Sources --------------------------------------------------------------------------------------

# The formats an archive can be written in.
const tar_formats = {
    gnu: "GNU tar 1.13.x format"
    oldgnu: "GNU format as per tar <= 1.12"
    pax: "POSIX 1003.1-2001 (pax) format"
    posix: "Same as pax"
    ustar: "POSIX 1003.1-1988 (ustar) format"
    v7: "Old V7 tar format"
    cpio: "cpio format (bsdtar)"
    shar: "Shell archive (bsdtar)"
    zip: "Zip archive (bsdtar)"
    "7zip": "7-Zip archive (bsdtar)"
}

# Programs that --use-compress-program can filter the archive through.
const tar_compressors = {
    gzip: "GNU zip"
    pigz: "Parallel gzip"
    bzip2: "bzip2"
    pbzip2: "Parallel bzip2"
    xz: "xz"
    "xz -T0": "xz on every core"
    zstd: "Zstandard"
    "zstd -T0": "Zstandard on every core"
    lz4: "LZ4"
    lzip: "lzip"
    lzop: "lzop"
    brotli: "Brotli"
}

# The kinds of warning --warning enables (or, prefixed with no-, disables).
const tar_warnings = {
    all: "Every warning"
    none: "No warning"
    verbose: "The verbose warnings"
    alone-zero-block: "A lone zero block at the end of the archive"
    bad-dumpdir: "A bad dumpdir entry"
    cachedir: "A directory skipped for its CACHEDIR.TAG"
    contiguous-cast: "Contiguous files extracted as regular files"
    decompress-program: "Trying a decompressor"
    existing-file: "An existing file skipped on extraction"
    file-changed: "A file changed while it was read"
    file-ignored: "An ignored file"
    file-removed: "A file removed before it was read"
    file-shrank: "A file that shrank while it was read"
    file-unchanged: "An unchanged file in an incremental dump"
    filename-with-nuls: "A file name with NUL characters"
    ignore-archive: "The archive itself among the files to add"
    ignore-newer: "A newer file kept on extraction"
    missing-zero-blocks: "Missing zero blocks at the end of the archive"
    new-directory: "A new directory in an incremental dump"
    rename-directory: "A renamed directory in an incremental dump"
    symlink-cast: "Symlinks extracted as hard links"
    timestamp: "An implausibly old or future timestamp"
    unknown-cast: "Unknown file types extracted as regular files"
    unknown-keyword: "An unknown pax keyword"
    xdev: "A mount point not crossed with --one-file-system"
}

const tar_quoting_styles = {
    literal: "No quoting"
    shell: "Bourne shell quoting when needed"
    shell-always: "Always quote for Bourne shell"
    shell-escape: "Shell quoting with $'...' escapes"
    shell-escape-always: "Always quote with $'...' escapes"
    c: "C string literal"
    c-maybe: "C string literal without outer quotes when safe"
    escape: "Backslash escapes without outer quotes"
    locale: "Locale single quotes"
    clocale: "Locale double quotes"
}

const tar_sparse_versions = {
    "0.0": "Original GNU sparse format (1990)"
    "0.1": "GNU sparse format (2004)"
    "1.0": "PAX 1.0 sparse format (default)"
}

const tar_backups = {
    none: "Never make backups"
    off: "Same as none"
    t: "Make numbered backups"
    numbered: "Same as t"
    nil: "Numbered if numbered backups exist, else simple"
    existing: "Same as nil"
    never: "Always make simple backups"
    simple: "Same as never"
}

const tar_signals = {
    SIGHUP: "Hangup"
    HUP: "Hangup"
    SIGQUIT: "Quit"
    QUIT: "Quit"
    SIGINT: "Interrupt"
    INT: "Interrupt"
    SIGUSR1: "User signal 1"
    USR1: "User signal 1"
    SIGUSR2: "User signal 2"
    USR2: "User signal 2"
}

const tar_blocking_factors = {
    "10": "5 KiB blocks"
    "20": "10 KiB blocks (default)"
    "64": "32 KiB blocks"
    "128": "64 KiB blocks"
    "256": "128 KiB blocks"
    "512": "256 KiB blocks"
    "1024": "512 KiB blocks"
    "2048": "1 MiB blocks"
}

const tar_octal_modes = {
    "644": "rw-r--r--"
    "755": "rwxr-xr-x"
    "600": "rw-------"
    "700": "rwx------"
    "777": "rwxrwxrwx"
}

const tar_dates = {
    "@0": "Unix epoch (1970-01-01 00:00:00 UTC)"
    "1970-01-01 00:00:00Z": "Epoch in ISO 8601 UTC"
    today: "Today at current time"
    yesterday: "24 hours ago"
}

# Where the archive `file` is. tar opens the archive in the directory it starts in, while this
# provider runs in the directory -C names, so a relative -C is undone first (an absolute one
# cannot be: then only the -C directory is looked in).
def tar-archive [file?: string, directory?: string]: nothing -> any {
    if $file in [null '' '-'] { return null }
    let here = $file | path expand
    let parts = $directory | default '' | path split | where $it != '.'
    let undone = (
        ($parts | is-not-empty) and '..' not-in $parts
        and not ($directory | str starts-with '/') and not ($directory | str starts-with '~')
        and not ($file | str starts-with '/') and not ($file | str starts-with '~')
        and ($env.PWD | path split | last ($parts | length)) == $parts
    )
    let candidates = if $undone {
        [($env.PWD | path split | drop ($parts | length) | path join | path join $file) $here]
    } else {
        [$here]
    }
    $candidates | where {|f| ($f | path type) == 'file' } | get 0?
}

# One line of `tar -tvf`, GNU (`-rw-r--r-- user/group 6 2026-12-03 12:36 name`) or bsdtar
# (`-rw-r--r--  0 user group 6 Dec  3 12:36 name`): the member's name and what it is.
def tar-member [line: string]: nothing -> any {
    let gnu = $line | parse --regex '^(?<mode>\S+) +\S+/\S+ +(?<size>\S+) +\S+ +\S+ (?<name>.+)$'
    let row = if ($gnu | is-not-empty) {
        $gnu.0
    } else {
        let bsd = $line | parse --regex '^(?<mode>\S+) +\d+ +\S+ +\S+ +(?<size>\S+) +\S+ +\S+ +\S+ (?<name>.+)$'
        if ($bsd | is-empty) { return null }
        $bsd.0
    }
    let kind = $row.mode | str substring 0..0
    match $kind {
        'l' => {
            let link = $row.name | split row ' -> '
            {value: $link.0, description: $"symlink to ($link | skip 1 | str join ' -> ')"}
        }
        'h' => {
            let link = $row.name | split row ' link to '
            {value: $link.0, description: $"hard link to ($link | skip 1 | str join ' link to ')"}
        }
        'd' => {value: $row.name, description: 'directory'}
        'c' => {value: $row.name, description: 'character device'}
        'b' => {value: $row.name, description: 'block device'}
        'p' => {value: $row.name, description: 'FIFO'}
        _ => {
            let size = try { $row.size | into int | into filesize | into string } catch { $row.size }
            {value: $row.name, description: $size}
        }
    }
}

# The members of the archive named with -f, as `tar -tvf` lists them: the name, and its size or
# what kind of entry it is. Kept until the archive changes (its `ls` is traced).
@refresh once
def tar-members [
    --file(-f): string       # Archive file (-f)
    --directory(-C): string  # Working directory (-C)
]: nothing -> table<value: string, description: string> {
    let archive = tar-archive $file $directory
    if $archive == null { return [] }
    %ls $archive | ignore
    let listed = try { ^tar -tvf $archive | complete } catch { return [] }
    if $listed.exit_code != 0 { return [] }
    let members = $listed.stdout | lines | each {|line| tar-member $line } | compact
    if ($members | is-not-empty) { return $members }
    try { ^tar -tf $archive | complete | get stdout | lines | each {|name| {value: $name, description: ''} } } catch { [] }
}

# Structured `--owner=NAME[:UID]` or `:UID`.
type tar-owner = [user: string@users (":" uid: int)?] | [":" uid: int]

# Structured `--group=NAME[:GID]` or `:GID`.
type tar-group = [group: string@groups (":" gid: int)?] | [":" gid: int]

# Structured `--mode`: octal or symbolic chmod clauses (`u+rwX,go+rX,go-w`).
type tar-mode-clause = [
    (who: string@[u g o a])+ op: string@["+" "-" "="] (bit: string@[r w x X s t u g o])*
    | op: string@["+" "-" "="] (bit: string@[r w x X s t u g o])*
]
type tar-mode = [mode: string@$tar_octal_modes | tar-mode-clause ("," tar-mode-clause)* | oct: int]

# Structured `--mtime`: `@EPOCH`, date string, or reference file path.
type tar-mtime = ["@" epoch: int] | [date: string@$tar_dates] | [file: path] | [text]

# Structured `--warning=[no-]KEYWORD`.
type tar-warning = [("no-")? kind: string@$tar_warnings]

# Structured `--transform` / `--xform`: sed `s/from/to/[gixrRsShH]`, with `/`, `:`, `,` or `|`.
type tar-transform = [
    "s"
    (
        "/" from: text "/" to: text "/"
        | ":" from: text ":" to: text ":"
        | "," from: text "," to: text ","
        | "|" from: text "|" to: text "|"
    )
    (flags: string@[g i x r R s S h H])?
] | [expr: text]

# Structured `--checkpoint-action`.
type tar-checkpoint-action = [
    string@[bell dot totals]
    | "echo" ("=" msg: text)?
    | "ttyout=" msg: text
    | "exec=" cmd: string
    | "sleep=" secs: int
    | "wait=" sig: string@$tar_signals
]

# --- tar ------------------------------------------------------------------------------------------

# Print help, usage or the version.
@example "Create an archive and write it to a file" "tar cf <path_to_target_tar> <path_to_file1> <path_to_file2>"
@example "Create a gzipped archive and write it to a file" "tar czf <path_to_target_tar_gz> <path_to_file1> <path_to_file2>"
@example "Create a gzipped (compressed) archive from a directory using relative paths" "tar czf <path_to_target_tar_gz> -C <path_to_directory> ."
@example "Extract a (compressed) archive file into the current directory verbosely" "tar xvf <path_to_source_tar_ext>"
@example "Extract a (compressed) archive file into the target directory" "tar xf <path_to_source_tar_ext> -C <path_to_directory>"
@example "Create a compressed archive and write it to a file, using the file extension to automatically determine the compression program" "tar caf <path_to_target_tar_xz> <path_to_file1> <path_to_file2>"
@example "List the contents of a tar file verbosely" "tar tvf <path_to_source_tar>"
@example "Extract files matching a pattern from an archive file" 'tar xf <path_to_source_tar> --wildcards "<html>"'
@example "An approach to backing up the current user's HOME, using tar(1) and Gzip compression" r#'tar -czvpf "$(printf '/media/%s/%s/%d:%d_%(%F)T.tgz' "$USER" 'DEVICE' ${UID:-`id -u`} ${GID:-`id -g`} -1)" "$HOME"'#
@example "Extract the contents of the given archive (which is not compressed) to the destination given to the `-C` flag; not many seem to know of this flag" "tar -C /mnt -xvf Tarball.tar"
@example "Extract an uncompressed archive" "tar -xvf /path/to/foo.tar"
@example "Extract a .tar in specified directory" "tar -xvf /path/to/foo.tar -C /path/to/destination/"
@example "Create an uncompressed archive" "tar -cvf /path/to/foo.tar /path/to/foo/"
@example "Extract a .tgz or .tar.gz archive" "tar -xzvf /path/to/foo.tgz"
@example "Extract a .tgz or .tar.gz archive" "tar -xzvf /path/to/foo.tar.gz"
@example "Create a .tgz or .tar.gz archive" "tar -czvf /path/to/foo.tgz /path/to/foo/"
@example "Create a .tgz or .tar.gz archive" "tar -czvf /path/to/foo.tar.gz /path/to/foo/"
@example "List the content of an .tgz or .tar.gz archive" "tar -tzvf /path/to/foo.tgz"
@example "List the content of an .tgz or .tar.gz archive" "tar -tzvf /path/to/foo.tar.gz"
@example "Extract a .tar.bz2 archive" "tar -xjvf /path/to/foo.tar.bz2"
@example "Create a .tar.bz2 archive" "tar -cjvf /path/to/foo.tar.bz2 /path/to/foo/"
@example "List the content of an .tar.bz2 archive" "tar -tjvf /path/to/foo.tar.bz2"
@example "Create a .tgz archive and exclude all jpg,gif,... from the tgz" 'tar -czvf /path/to/foo.tgz --exclude=\*.{jpg,gif,png,wmv,flv,tar.gz,zip} /path/to/foo/'
@example "Use parallel (multi-threaded) implementation of compression algorithms" "tar -z ... -> tar -Ipigz ..."
@example "Use parallel (multi-threaded) implementation of compression algorithms" "tar -j ... -> tar -Ipbzip2 ..."
@example "Use parallel (multi-threaded) implementation of compression algorithms" "tar -J ... -> tar -Ipixz ..."
@example "Append a new file to an old tar archive" "tar -rf <archive.tar> <new-file-to-append>"
@example "Create a tar containing files" "tar cf <name>.tar <files>"
@example "Extract the files from a tar" "tar xf <tar_file>"
@example "Create a tar with Gzip compression" "tar czf <name>.tar.gz <files>"
@example "Extract a tar using Gzip" "tar xzf <targz_file>"
@example "MD5 hash for folders" "tar c <folder> | md5sum"
@example "Extract a package, equal to `dpkg-deb -x <pkg_file>`" "tar -xf <pkg_file>"
export extern tar [
    (
        --help(-?)   # Show help list
        | --usage    # Show short usage message
        | --version  # Show program version
    )
]

# Store, list or extract files in an archive.
@bundle
@prefix
export extern tar [
    (
        --create(-c)       # Create a new archive
        | --extract(-x --get)  # Extract files from an archive
        | --list(-t)       # List the contents of an archive
        | --append(-r)     # Append files to the end of an archive
        | --update(-u)     # Append files newer than their copy in the archive
        | --concatenate(-A --catenate)  # Append tar files to an archive
        | --diff(-d --compare)  # Find differences between the archive and the file system
        | --delete         # Delete members from the archive (not on tapes)
        | --test-label     # Test the archive's volume label and exit
    )
    (
        --gzip(-z --gunzip --ungzip)  # Filter the archive through gzip
        | --bzip2(-j)       # Filter the archive through bzip2
        | --xz(-J)          # Filter the archive through xz
        | --zstd            # Filter the archive through zstd
        | --lzip            # Filter the archive through lzip
        | --lzma            # Filter the archive through lzma
        | --lzop            # Filter the archive through lzop
        | --lz4             # Filter the archive through lz4 (bsdtar)
        | --compress(-Z --uncompress)  # Filter the archive through compress
        | --[no-]auto-compress(-a)  # Pick the compression program from the archive's suffix
        | --use-compress-program(-I): string@$tar_compressors | string  # Filter the archive through this program
    )?
    --file(-f): path                              # Use this archive file or device (- for stdin/stdout)
    --directory(-C)*: directory@cwd               # Change to this directory before the files after it
    --add-file*: path                             # Add file (even starting with -)
    --files-from(-T)*: path                       # Read the names to add or extract from this file
    --[no-]null                                   # Names read with -T are NUL-terminated
    --[no-]unquote                                # Unquote input file or member names
    --[no-]verbatim-files-from                    # Read the names of -T verbatim, never as options
    --starting-file(-K): string@tar-members       # Begin reading archive at this member
    --exclude*: string                       # Leave out the files this pattern matches
    --exclude-from(-X)*: path                     # Read the patterns to leave out from this file
    --exclude-ignore*: path                       # Read per-directory exclude patterns from file
    --exclude-ignore-recursive*: path             # Read recursive exclude patterns from file
    --include*: string                       # Process only the files this pattern matches (bsdtar)
    --exclude-vcs                                 # Leave out version-control directories (.git, .svn, …)
    --exclude-vcs-ignores                         # Leave out the files the VCS ignore files list
    --exclude-backups                             # Leave out backup and lock files
    --exclude-caches                              # Leave out the contents of directories with a CACHEDIR.TAG
    --exclude-caches-all                          # Leave out directories with a CACHEDIR.TAG
    --exclude-caches-under                        # Exclude everything under CACHEDIR.TAG directories
    --exclude-tag*: path                          # Leave out the contents of directories holding this file
    --exclude-tag-all*: path                      # Exclude directories containing file
    --exclude-tag-under*: path                    # Exclude everything under directories with file
    --[no-]wildcards                              # Patterns on the command line are wildcards
    --[no-]wildcards-match-slash                  # Let `*` match `/` in wildcards
    --[no-]anchored                               # Patterns match the start of file names
    --[no-]ignore-case                            # Patterns ignore case
    --[no-]recursion                              # Recurse into directories (default)
    --one-file-system                             # Stay in the local file system when creating
    --check-links(-l)                             # Print a message if not all links are dumped
    --dereference(-h)                             # Follow symlinks; archive the files they point to
    --hard-dereference                            # Follow hard links; archive the files they refer to
    --absolute-names(-P)                          # Don't strip leading / from file names
    --strip-components: int                  # Strip this many leading path components on extraction
    --transform(--xform)*: tar-transform          # Rewrite member names with a sed expression (s/old/new/)
    --one-top-level[=]: directory                 # Extract into a directory named after the archive (or this one)
    --newer(-N --after-date): tar-mtime           # Only store files newer than this date or file
    --newer-mtime: tar-mtime                      # Only store files whose data changed after this date
    --newer-than: path                            # Only store files newer than this file (bsdtar)
    --older: tar-mtime                            # Only store files older than this date (bsdtar)
    --older-than: path                            # Only store files older than this file (bsdtar)
    --backup[=]: string@$tar_backups              # Backup before removal
    --suffix: string                         # Override backup suffix (default `~`)
    --format(-H): string@$tar_formats             # Create the archive in this format
    --old-archive(-o)                             # Same as --format=v7 (on extraction: --no-same-owner)
    --portability                                 # Same as --format=v7
    --posix                                       # Same as --format=posix
    --pax-option*: string                    # Control pax extended keywords
    --options: string                        # Format and filter options, key=value,… (bsdtar)
    --label(-V): string                      # Create the archive with this volume name
    --multi-volume(-M)                            # Create, list or extract a multi-volume archive
    --tape-length(-L): int                   # Change the tape after this many x1024 bytes
    --info-script(-F --new-volume-script): path   # Run this script at the end of each tape
    --volno-file: path                            # Track volume number in file
    --incremental(-G)                             # Handle old GNU-format incremental backups
    --listed-incremental(-g): path                # Handle new GNU-format incremental backups with this snapshot
    --level: int                             # The dump level of a --listed-incremental archive
    --[no-]check-device                           # Check device numbers in incremental dumps
    --sparse(-S)                                  # Handle sparse files efficiently
    --sparse-version: string@$tar_sparse_versions # Sparse format version (implies --sparse)
    --hole-detection: string@[raw seek]           # Sparse hole detection technique
    --occurrence[=]: int                     # Process only Nth occurrence of each member
    (
        --seek(-n)                                # Assume archive is seekable
        | --no-seek                               # Assume archive is not seekable
    )*
    --blocking-factor(-b): [int@$tar_blocking_factors | int]  # Use this many 512-byte records per block
    --record-size: int                       # Use this many bytes per record
    --read-full-records(-B)                       # Reblock as the archive is read (for 4.2BSD pipes)
    --ignore-zeros(-i)                            # Ignore zeroed blocks in the archive (end of file)
    --ignore-failed-read                          # Don't exit on unreadable files
    --force-local                                 # The archive file is local even if its name has a colon
    --rmt-command: string@command                # Alternative rmt program
    --rsh-command: string@command                # Use this remote shell instead of rsh
    --verify(-W)                                  # Verify the archive after writing it
    (
        --keep-old-files(-k)                      # Don't replace existing files
        | --keep-newer-files                      # Don't replace files newer than their copy in the archive
        | --skip-old-files                        # Silently skip files that already exist
        | --overwrite                             # Overwrite existing files
        | --unlink-first(-U)                      # Remove each file before extracting over it
        | --recursive-unlink                      # Empty directories before extracting over them
    )?
    --[no-]overwrite-dir                          # Overwrite the metadata of existing directories
    --keep-directory-symlink                      # Keep symlinks to directories when extracting
    --to-stdout(-O)                               # Extract files to standard output
    --to-command: string@(script sh)                 # Pipe each extracted file to this shell command
    --[no-]ignore-command-error                   # Ignore non-zero exit codes from --to-command
    --touch(-m)                                   # Don't extract files' modification times
    (
        --same-permissions(-p --preserve-permissions)  # Extract permissions as in the archive
        | --no-same-permissions                   # Apply the user's umask when extracting
    )*
    --[no-]same-owner                             # Extract files with the owner in the archive
    --same-order(-s --preserve-order)             # The names to extract are in the archive's order
    --preserve                                    # Same as both -p and -s
    --[no-]delay-directory-restore                # Set directories' times and modes after extracting
    --safe-writes                                 # Extract files atomically (bsdtar)
    --remove-files                                # Remove files after adding them to the archive
    --owner: tar-owner                            # Store this owner for the files added
    --group: tar-group                            # Store this group for the files added
    --owner-map: path                             # Map file UIDs/names from file
    --group-map: path                             # Map file GIDs/names from file
    --uname: string@users                         # Store or extract with this user name (bsdtar)
    --gname: string@groups                        # Store or extract with this group name (bsdtar)
    --uid: int                               # Store or extract with this user id (bsdtar)
    --gid: int                               # Store or extract with this group id (bsdtar)
    --mode: tar-mode                              # Apply this symbolic mode change to the files added (u+x)
    --mtime: tar-mtime                            # Store this modification time (a date, or a file's)
    --clamp-mtime                                 # Only apply --mtime to newer files
    --sort: string@[none name inode]              # Order of the directory entries added
    --numeric-owner                               # Always use numbers for user and group names
    --atime-preserve[=]: string@[replace system]  # Preserve the access times of the files read
    --[no-]acls                                   # Store and extract POSIX ACLs
    --[no-]xattrs                                 # Store and extract extended attributes
    --xattrs-include*: string                # Include pattern mask for xattr keys
    --xattrs-exclude*: string                # Exclude pattern mask for xattr keys
    --[no-]selinux                                # Store and extract SELinux contexts
    --[no-]mac-metadata                           # Store and extract macOS metadata in AppleDouble form (bsdtar)
    --verbose(-v)*                                # List the files processed (twice: in detail)
    --interactive(-w --confirmation)         # Ask for confirmation for every action
    --checkpoint[=]: int                     # Show a progress message every this many records
    --checkpoint-action*: tar-checkpoint-action   # Action executed at each checkpoint
    --totals[=]: string@$tar_signals              # Print the bytes processed (on this signal)
    --block-number(-R)                            # Show each message's block number in the archive
    --show-transformed-names(--show-stored-names)  # Show file or archive names after --transform
    --show-defaults                               # Show built-in tar defaults
    --show-omitted-dirs                           # List directories skipped during scan
    --show-snapshot-field-ranges                  # Show snapshot field value ranges
    --full-time                                   # Print timestamps at full resolution
    --index-file: path                            # Send the verbose output to this file
    --utc                                         # Print modification times in UTC
    --warning*: tar-warning                       # Enable (or, as no-KIND, disable) this kind of warning
    --quoting-style: string@$tar_quoting_styles   # How names are quoted
    --quote-chars: string                    # Additional characters to quote
    --no-quote-chars: string                 # Disable quoting for these characters
    --restrict                                    # Disable potentially harmful options
]

# The members to extract (all when none is named).
export extern "tar --extract" [
    ...members: string@tar-members  # Members to extract
]

# The members to list (all when none is named).
export extern "tar --list" [
    ...members: string@tar-members  # Members to list
]

# The members to compare with the file system.
export extern "tar --diff" [
    ...members: string@tar-members  # Members to compare
]

# The members to delete.
@example "Delete file 'xdm' from the archive given to the `-f` flag" "tar --delete -f xdm_edited.tar.gz xdm"
export extern "tar --delete" [
    ...members: string@tar-members  # Members to delete
]

# The files to put in a new archive.
export extern "tar --create" [
    ...files: path  # Files and directories to add
]

# The files to append.
export extern "tar --append" [
    ...files: path  # Files and directories to append
]

# The files to add if they are newer.
export extern "tar --update" [
    ...files: path  # Files and directories to update
]

# The archives to append.
export extern "tar --concatenate" [
    ...archives: path  # Archives to append
]

# The labels to test.
export extern "tar --test-label" [
    ...labels: string  # Volume labels to look for
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
# Some examples are from cheat.sheets (https://github.com/chubin/cheat.sheets), under the MIT license.
