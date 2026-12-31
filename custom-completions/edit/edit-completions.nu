# Completions for Microsoft Edit (`edit`), a terminal text editor.

# File path with optional 1-based line and character coordinates for `--goto`
type edit-goto-target = [file: path (":" line: int (":" character: int)?)?]

# Open files in the Microsoft Edit terminal text editor
@example "Open a file" "edit <path_to_file>"
export extern edit [
    --goto(-g)*: edit-goto-target # Open file at FILE:LINE[:CHARACTER]
    --help(-h)                    # Print help message and exit
    --version(-v)                 # Print version number and exit
    --
    ...files: path                # Files or directory to open (or - for stdin)
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
