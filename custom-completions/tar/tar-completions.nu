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

# The formats an archive can be written in.
const tar_formats = [
    [value description];
    [gnu "GNU tar 1.13.x format"]
    [oldgnu "GNU format as per tar <= 1.12"]
    [pax "POSIX 1003.1-2001 (pax) format"]
    [posix "Same as pax"]
    [ustar "POSIX 1003.1-1988 (ustar) format"]
    [v7 "Old V7 tar format"]
    [cpio "cpio format (bsdtar)"]
    [shar "Shell archive (bsdtar)"]
    [zip "Zip archive (bsdtar)"]
    [7zip "7-Zip archive (bsdtar)"]
]

# Programs that --use-compress-program can filter the archive through.
const tar_compressors = [
    [value description];
    [gzip "GNU zip"]
    [pigz "Parallel gzip"]
    [bzip2 "bzip2"]
    [pbzip2 "Parallel bzip2"]
    [xz "xz"]
    ["xz -T0" "xz on every core"]
    [zstd "Zstandard"]
    ["zstd -T0" "Zstandard on every core"]
    [lz4 "LZ4"]
    [brotli "Brotli"]
]

# The kinds of warning --warning enables (or, prefixed with no-, disables).
const tar_warnings = [
    [value description];
    [all "Every warning"]
    [none "No warning"]
    [verbose "The verbose warnings"]
    [alone-zero-block "A lone zero block at the end of the archive"]
    [bad-dumpdir "A bad dumpdir entry"]
    [cachedir "A directory skipped for its CACHEDIR.TAG"]
    [decompress-program "Trying a decompressor"]
    [existing-file "An existing file skipped on extraction"]
    [file-changed "A file changed while it was read"]
    [file-ignored "An ignored file"]
    [file-removed "A file removed before it was read"]
    [file-shrank "A file that shrank while it was read"]
    [file-unchanged "An unchanged file in an incremental dump"]
    [filename-with-nuls "A file name with NUL characters"]
    [ignore-archive "The archive itself among the files to add"]
    [ignore-newer "A newer file kept on extraction"]
    [missing-zero-blocks "Missing zero blocks at the end of the archive"]
    [new-directory "A new directory in an incremental dump"]
    [rename-directory "A renamed directory in an incremental dump"]
    [timestamp "An implausibly old or future timestamp"]
    [unknown-keyword "An unknown pax keyword"]
    [xdev "A mount point not crossed with --one-file-system"]
]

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
    --file(-f): string       # The archive (-f)
    --directory(-C): string  # The directory tar changes to (-C)
]: nothing -> table<value: string, description: string> {
    let archive = tar-archive $file $directory
    if $archive == null { return [] }
    ls $archive | ignore
    let listed = try { ^tar -tvf $archive | complete } catch { return [] }
    if $listed.exit_code != 0 { return [] }
    let members = $listed.stdout | lines | each {|line| tar-member $line } | compact
    if ($members | is-not-empty) { return $members }
    # A listing this does not read: the bare names, from `tar -tf`.
    try { ^tar -tf $archive | complete | get stdout | lines | each {|name| {value: $name, description: ''} } } catch { [] }
}

# Store, list or extract files in an archive.
@bundle
@prefix
export extern tar [
    # The operation: exactly one.
    (
        --create(-c)                              # Create a new archive
        | --extract(-x)                           # Extract files from an archive
        | --list(-t)                              # List the contents of an archive
        | --append(-r)                            # Append files to the end of an archive
        | --update(-u)                            # Append files newer than their copy in the archive
        | --concatenate(-A)                       # Append tar files to an archive
        | --diff(-d)                              # Find differences between the archive and the file system
        | --delete                                # Delete members from the archive (not on tapes)
        | --test-label                            # Test the archive's volume label and exit
    )

    # Compression: at most one.
    (
        --gzip(-z)                                # Filter the archive through gzip
        | --bzip2(-j)                             # Filter the archive through bzip2
        | --xz(-J)                                # Filter the archive through xz
        | --zstd                                  # Filter the archive through zstd
        | --lzip                                  # Filter the archive through lzip
        | --lzma                                  # Filter the archive through lzma
        | --lzop                                  # Filter the archive through lzop
        | --lz4                                   # Filter the archive through lz4 (bsdtar)
        | --compress(-Z)                          # Filter the archive through compress
        | --auto-compress(-a)                     # Pick the compression program from the archive's suffix
        | --use-compress-program(-I): string@$tar_compressors  # Filter the archive through this program
    )?

    # The archive and where the files are.
    --file(-f): path                              # Use this archive file or device (- for stdin/stdout)
    --directory(-C)*: directory@cwd               # Change to this directory before the files after it
    --files-from(-T)*: path                       # Read the names to add or extract from this file
    --null                                        # Names read with -T are NUL-terminated
    --verbatim-files-from                         # Read the names of -T verbatim, never as options
    --exclude*: string                            # Leave out the files this pattern matches
    --exclude-from(-X)*: path                     # Read the patterns to leave out from this file
    --include*: string                            # Process only the files this pattern matches (bsdtar)
    --exclude-vcs                                 # Leave out version-control directories (.git, .svn, …)
    --exclude-vcs-ignores                         # Leave out the files the VCS ignore files list
    --exclude-backups                             # Leave out backup and lock files
    --exclude-caches                              # Leave out the contents of directories with a CACHEDIR.TAG
    --exclude-caches-all                          # Leave out directories with a CACHEDIR.TAG
    --exclude-tag: string                         # Leave out the contents of directories holding this file
    (
        --wildcards                               # Patterns on the command line are wildcards
        | --no-wildcards                          # Names on the command line match literally
    )*
    (
        --anchored                                # Patterns match the start of file names
        | --no-anchored                           # Patterns match after any slash (default)
    )*
    (
        --ignore-case                             # Patterns ignore case
        | --no-ignore-case                        # Patterns are case-sensitive (default)
    )*
    (
        --recursion                               # Recurse into directories (default)
        | --no-recursion                          # Don't descend into directories
    )*
    --one-file-system                             # Stay in the local file system when creating
    --check-links(-l)                             # Print a message if not all links are dumped
    --dereference(-h)                             # Follow symlinks; archive the files they point to
    --hard-dereference                            # Follow hard links; archive the files they refer to
    --absolute-names(-P)                          # Don't strip leading / from file names
    --strip-components: int                       # Strip this many leading path components on extraction
    --transform: string                           # Rewrite member names with a sed expression (s/old/new/)
    --one-top-level[=]: directory                 # Extract into a directory named after the archive (or this one)
    --newer(-N): string                           # Only store files newer than this date or file
    --newer-mtime: string                         # Only store files whose data changed after this date
    --after-date: string                          # Same as --newer
    --newer-than: path                            # Only store files newer than this file (bsdtar)
    --older: string                               # Only store files older than this date (bsdtar)
    --older-than: path                            # Only store files older than this file (bsdtar)

    # Format and devices.
    --format(-H): string@$tar_formats             # Create the archive in this format
    --old-archive(-o)                             # Same as --format=v7 (on extraction: --no-same-owner)
    --posix                                       # Same as --format=posix
    --options: string                             # Format and filter options, key=value,… (bsdtar)
    --label(-V): string                           # Create the archive with this volume name
    --multi-volume(-M)                            # Create, list or extract a multi-volume archive
    --tape-length(-L): int                        # Change the tape after this many x1024 bytes
    --info-script(-F): path                       # Run this script at the end of each tape
    --incremental(-G)                             # Handle old GNU-format incremental backups
    --listed-incremental(-g): path                # Handle new GNU-format incremental backups with this snapshot
    --level: int                                  # The dump level of a --listed-incremental archive
    --sparse(-S)                                  # Handle sparse files efficiently
    --blocking-factor(-b): int                    # Use this many 512-byte records per block
    --record-size: int                            # Use this many bytes per record
    --read-full-records(-B)                       # Reblock as the archive is read (for 4.2BSD pipes)
    --ignore-zeros(-i)                            # Ignore zeroed blocks in the archive (end of file)
    --ignore-failed-read                          # Don't exit on unreadable files
    --force-local                                 # The archive file is local even if its name has a colon
    --rsh-command: string                         # Use this remote shell instead of rsh
    --verify(-W)                                  # Verify the archive after writing it

    # Extraction.
    (
        --keep-old-files(-k)                      # Don't replace existing files
        | --keep-newer-files                      # Don't replace files newer than their copy in the archive
        | --skip-old-files                        # Silently skip files that already exist
        | --overwrite                             # Overwrite existing files
        | --unlink-first(-U)                      # Remove each file before extracting over it
        | --recursive-unlink                      # Empty directories before extracting over them
    )?
    --overwrite-dir                               # Overwrite the metadata of existing directories
    --keep-directory-symlink                      # Keep symlinks to directories when extracting
    --to-stdout(-O)                               # Extract files to standard output
    --to-command: string                          # Pipe each extracted file to this shell command
    --touch(-m)                                   # Don't extract files' modification times
    (
        --same-permissions(-p)                    # Extract permissions as in the archive
        | --no-same-permissions                   # Apply the user's umask when extracting
    )*
    (
        --same-owner                              # Extract files with the owner in the archive
        | --no-same-owner                         # Extract files as yourself
    )*
    --same-order(-s)                              # The names to extract are in the archive's order
    --preserve                                    # Same as both -p and -s
    --delay-directory-restore                     # Set directories' times and modes after extracting
    --safe-writes                                 # Extract files atomically (bsdtar)

    # Metadata of the files added.
    --remove-files                                # Remove files after adding them to the archive
    --owner: string@users                         # Store this owner for the files added
    --group: string@groups                        # Store this group for the files added
    --uname: string@users                         # Store or extract with this user name (bsdtar)
    --gname: string@groups                        # Store or extract with this group name (bsdtar)
    --uid: int                                    # Store or extract with this user id (bsdtar)
    --gid: int                                    # Store or extract with this group id (bsdtar)
    --mode: string                                # Apply this symbolic mode change to the files added (u+x)
    --mtime: string                               # Store this modification time (a date, or a file's)
    --sort: string@[none name inode]              # Order of the directory entries added
    --numeric-owner                               # Always use numbers for user and group names
    --atime-preserve[=]: string@[replace system]  # Preserve the access times of the files read
    --acls                                        # Store and extract POSIX ACLs
    --xattrs                                      # Store and extract extended attributes
    --selinux                                     # Store and extract SELinux contexts
    --mac-metadata                                # Store and extract macOS metadata in AppleDouble form (bsdtar)
    --no-mac-metadata                             # Leave out macOS metadata (bsdtar)

    # Output.
    --verbose(-v)*                                # List the files processed (twice: in detail)
    --interactive(-w)                             # Ask for confirmation for every action
    --checkpoint[=]: int                          # Show a progress message every this many records
    --totals[=]: string@[SIGHUP SIGQUIT SIGINT SIGUSR1 SIGUSR2]  # Print the bytes processed (on this signal)
    --block-number(-R)                            # Show each message's block number in the archive
    --show-transformed-names                      # Show file or archive names after --transform
    --index-file: path                            # Send the verbose output to this file
    --utc                                         # Print modification times in UTC
    --warning*: string@$tar_warnings              # Enable (or, as no-KIND, disable) this kind of warning
    --quoting-style: string@[literal shell shell-always c c-maybe escape locale clocale]  # How names are quoted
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
    ...labels: string@none  # Volume labels to look for
]

# Print help, usage or the version.
export extern tar [
    (
        --help       # Show the options
        | --usage    # Show a short usage message
        | --version  # Print the program's version
    )
]
