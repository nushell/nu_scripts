# Completions for md-to-clip, written in the completion language.
#
# md-to-clip converts tldr pages (Markdown) to Command Line Interface Pages. The pages and the
# placeholder configuration complete as files, the output directory as directories; writing to
# stdout (--no-file-save) and to a directory (--output-directory) exclude each other. The old
# single-dash long switches (`-nfs`, `-od`, `-spc`) are not covered.
# https://github.com/command-line-interface-pages/v2-tooling/tree/main/md-to-clip

# Convert tldr pages to Command Line Interface Pages.
export extern md-to-clip [
    (
        | --no-file-save                 # Print the conversion to stdout instead of writing a file
        | --output-directory: directory  # Write the conversion to this directory
    )?
    --special-placeholder-config: path   # Use this config of special placeholders
    ...files: path                       # tldr pages (.md) to convert
]

# Print help, the version or the author.
export extern md-to-clip [
    (
        | --help(-h)     # Display help
        | --version(-v)  # Display the version
        | --author(-a)   # Display the author
        | --email(-e)    # Display the author's email
    )
]
