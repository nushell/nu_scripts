# Completions for md-to-clip, written in the completion language.
#
# md-to-clip converts tldr pages (Markdown) to Command Line Interface Pages. The pages and the
# placeholder configuration complete as files, the output directory as directories; writing to
# stdout (--no-file-save) and to a directory (--output-directory) exclude each other. The old
# single-dash spellings (`-nfs`, `-od`, `-spc`) stand for the same options.
# https://github.com/command-line-interface-pages/v2-tooling/tree/main/md-to-clip

# Convert tldr pages to Command Line Interface Pages.
@example "Convert tldr-pages files and save into the same directories" "md-to-clip <path_to_page1_md> <path_to_page2_md>"
@example "Convert tldr-pages files and save into a specific directory" "md-to-clip --output-directory <path_to_directory> <path_to_page1_md> <path_to_page2_md>"
@example "Convert a tldr-page file to `stdout`" "md-to-clip --no-file-save <(echo '<page_content>')"
@example "Convert tldr-pages files while recognizing additional placeholders from a specific config" "md-to-clip --special-placeholder-config <path_to_config_yaml> <path_to_page1_md> <path_to_page2_md>"
@example "Display help" "md-to-clip --help"
@example "Display version" "md-to-clip --version"
export extern md-to-clip [
    (
        --no-file-save                   # Print the conversion to stdout instead of writing a file
        | -nfs                           # Same as --no-file-save
        | --output-directory: directory  # Write the conversion to this directory
        | -od: directory                 # Same as --output-directory
    )?
    (
        --special-placeholder-config: path  # Use this config of special placeholders
        | -spc: path                        # Same as --special-placeholder-config
    )?
    ...files: path                       # tldr pages (.md) to convert
]

# Print help, the version or the author.
export extern md-to-clip [
    (
        --help(-h)       # Display help
        | --version(-v)  # Display the version
        | --author(-a)   # Display the author
        | --email(-e)    # Display the author's email
    )
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
