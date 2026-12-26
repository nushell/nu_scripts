# Completions for fuc (SUPERCILEX/fuc: cpz and rmz), in the completion language.

# Shared copy flags for cpz.
type cpz-common-flags = (
    --force(-f)                                     # Overwrite existing destination files
    --dereference(-L --follow-symlinks)             # Follow symlinks in source paths instead of copying links
    --link(-l --hard-link)                          # Create hard links instead of copying file data
)

# Zippy alternative to cp for copying files and directories (`cpz <FROM>... <TO>`).
@prefix
export extern cpz [
    ...cpz-common-flags
    from: path                                      # Source file or directory to copy
    to: path                                        # Destination path (or extra source when 3+ paths given)
    ...more: path                                   # Additional source paths followed by destination directory
]

# Zippy alternative to cp with reversed argument order (`cpz -t <TO> <FROM>...`).
@prefix
export extern cpz [
    ...cpz-common-flags
    (--reverse-args(-t))                            # Reverse argument order to `cpz <TO> <FROM>...`
    to: path                                        # Destination path or directory
    from: path                                      # Source file or directory to copy
    ...more_from: path                              # Additional source files or directories to copy
]

# Print cpz help or version information.
@prefix
export extern cpz [
    (
        --help(-h)                                  # Print help information
        | -?                                        # Print short help summary
        | --version(-V)                             # Print version information
    )
]

# Zippy alternative to rm for removing files and directories.
@prefix
export extern rmz [
    --force(-f)                                     # Ignore non-existent files and arguments
    --no-preserve-root                              # Allow recursive deletion of `/`
    file: path                                      # File or directory to remove
    ...files: path                                  # Additional files or directories to remove
]

# Print rmz help or version information.
@prefix
export extern rmz [
    (
        --help(-h)                                  # Print help information
        | -?                                        # Print short help summary
        | --version(-V)                             # Print version information
    )
]
