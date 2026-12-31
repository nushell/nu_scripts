# Completions for `ouch`, a painless compression and decompression CLI.

const ouch_stream_formats = {
    gz: "Gzip stream compression"
    bz: "Bzip2 stream compression"
    bz2: "Bzip2 stream compression"
    bz3: "Bzip3 stream compression"
    lz4: "LZ4 frame stream compression"
    xz: "XZ (LZMA2) stream compression"
    lzma: "Legacy LZMA stream compression"
    lz: "Lzip (LZMA) stream compression"
    sz: "Snappy frame stream compression"
    zst: "Zstandard stream compression"
    br: "Brotli stream compression"
}

const ouch_chainable_formats = {
    tar: "Uncompressed POSIX tar archive"
    gz: "Gzip stream compression"
    bz: "Bzip2 stream compression"
    bz2: "Bzip2 stream compression"
    bz3: "Bzip3 stream compression"
    lz4: "LZ4 frame stream compression"
    xz: "XZ (LZMA2) stream compression"
    lzma: "Legacy LZMA stream compression"
    lz: "Lzip (LZMA) stream compression"
    sz: "Snappy frame stream compression"
    zst: "Zstandard stream compression"
    br: "Brotli stream compression"
}

const ouch_standalone_formats = {
    zip: "ZIP archive"
    7z: "7-Zip archive"
    rar: "RAR archive"
    tgz: "Tar archive compressed with Gzip"
    tbz: "Tar archive compressed with Bzip2"
    tbz2: "Tar archive compressed with Bzip2"
    tbz3: "Tar archive compressed with Bzip3"
    tlz4: "Tar archive compressed with LZ4"
    txz: "Tar archive compressed with XZ"
    tlzma: "Tar archive compressed with LZMA"
    tlz: "Tar archive compressed with Lzip"
    tsz: "Tar archive compressed with Snappy"
    tzst: "Tar archive compressed with Zstandard"
    cbt: "Comic book tar archive"
    cbz: "Comic book ZIP archive"
    cb7: "Comic book 7-Zip archive"
    cbr: "Comic book RAR archive"
    epub: "EPUB ZIP publication archive"
}

# An explicit archive or chained compression format such as `tar.zst` or `zip`.
type ouch-format = [first: string@$ouch_chainable_formats ("." codec: string@$ouch_stream_formats)*] | string@$ouch_standalone_formats

# Archive path or `-` for standard input.
type ouch-input = string@["-"] | path

# Painless compression and decompression for archives and streams.
@global
export extern ouch [
    (
        --yes(-y)                       # Skip [Y/n] prompts and answer yes
        | --no(-n)                      # Skip [Y/n] prompts and answer no
    )?
    --accessible(-A)                    # Reduce visual noise for screen readers
    --quiet(-q)                         # Silence non-error output
    --format(-f): ouch-format           # Explicit archive format (e.g. tar.zst, zip)
    (
        --password(-p): string          # Password for encrypted archives
        | --pass: string                # Password for encrypted archives (alias)
        | --pw: string                  # Password for encrypted archives (alias)
    )?
    --threads(-c): int                  # Number of concurrent working threads
    --no-sandbox                        # Disable the Landlock process sandbox
    --version(-V)                       # Print version information
    --help(-h)                          # Print help information
]

# Compress one or more files or directories into an output archive.
@example "Compress files" "ouch compress <path_to_file1> <path_to_file2> <path_to_archive_zip>"
export extern "ouch compress(c)" [
    --hidden(-H)                        # Include hidden files and directories
    --gitignore(-g)                     # Ignore files matched by git ignore files
    (
        --level(-l): int                # Explicit numeric compression level
        | --fast                        # Fastest compression level possible
        | --slow                        # Slowest (best ratio) compression level
    )?
    --follow-symlinks(-S)               # Archive symlink targets instead of symlinks
    --help(-h)                          # Print help for compress
    file: path                          # First input file or directory to compress
    ...files: path                      # Additional input files or directories
    output: path                        # Output archive path (extensions pick format)
]

# Decompress one or more archives, optionally into a target directory.
@example "Decompress a specific file" "ouch decompress <path_to_archive_tar_xz>"
@example "Decompress a file to a specific location" "ouch decompress <path_to_archive_tar_xz> --dir <path_to_directory>"
@example "Decompress multiple files" "ouch decompress <path_to_archive1_tar> <path_to_archive2_tar_gz>"
export extern "ouch decompress(d)" [
    (
        --dir(-d): directory            # Extract into this output directory
        | --here                        # Extract directly into current directory
    )?
    --remove(-r)                        # Delete source archives after decompression
    --help(-h)                          # Print help for decompress
    file: ouch-input                    # First archive to decompress, or '-' for stdin
    ...files: path                      # Additional archives to decompress
]

# List the contents of one or more archives.
export extern "ouch list(l ls)" [
    --tree(-t)                          # Format archive entries as a directory tree
    --show-size                         # Show uncompressed size of each entry
    --depth: int                        # Maximum directory recursion depth to list
    --help(-h)                          # Print help for list
    archive: ouch-input                 # First archive to list, or '-' for stdin
    ...archives: path                   # Additional archives to list
]

# Print help for ouch or one of its subcommands.
export extern "ouch help" [
    subcommand?: string@[compress c decompress d list l ls help] # Subcommand name
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
