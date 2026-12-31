# Completions for mdbook, which makes books from Markdown files, written in the completion language.
#
# `mdbook test --chapter` offers the chapters of the book's SUMMARY.md.

const MDBOOK_WATCHERS = {
    poll: "Poll the files for changes (default)"
    native: "Use the system's file events"
}

const MDBOOK_SHELLS = [bash elvish fish powershell zsh]

const MDBOOK_COMMANDS = {
    init: "Create a new book"
    build: "Build a book"
    test: "Test the Rust code of a book"
    clean: "Delete a built book"
    completions: "Print the completion script of a shell"
    watch: "Rebuild a book on changes"
    serve: "Serve a book, rebuilding it on changes"
}

# The chapters of the book here, from its SUMMARY.md.
def mdbook-chapters []: nothing -> table<value: string, description: string> {
    let src = try { open --raw book.toml | from toml | get -o book.src } catch { null } | default src
    let summary = $src | path join SUMMARY.md
    if not ($summary | path exists) { return [] }
    open --raw $summary | lines
    | parse --regex '\[(?P<value>[^\]]+)\]\((?P<file>[^)]*)\)'
    | each {|c| {value: $c.value, description: (if ($c.file | is-empty) { 'Draft' } else { $c.file })} }
    | uniq-by value
}

# Print help or the version.
export extern mdbook [
    (
        --help(-h)       # Print help
        | --version(-V)  # Print the version
    )
]

# Create a new book.
@example "Create an mdbook project in a specific directory" "mdbook init <path_to_directory>"
export extern "mdbook init" [
    dir?: directory                 # Where to create it (default: .)
    --theme                         # Copy the default theme into the source directory
    --force                         # Don't ask for confirmation
    --title: string                 # The title of the book
    --ignore: string@[none git]     # Create a .gitignore for the build directory, or not
    --help(-h)                      # Print help
]

# Build a book.
export extern "mdbook build" [
    dir?: directory                 # The book's root (default: .)
    --dest-dir(-d): directory       # Where to write the book
    --open(-o)                      # Open the book in the browser
    --help(-h)                      # Print help
]

# Rebuild a book on changes.
export extern "mdbook watch" [
    dir?: directory                 # The book's root (default: .)
    --dest-dir(-d): directory       # Where to write the book
    --open(-o)                      # Open the book in the browser
    --watcher: string@$MDBOOK_WATCHERS  # How to notice changes
    --help(-h)                      # Print help
]

# Serve a book, rebuilding it on changes.
export extern "mdbook serve" [
    dir?: directory                 # The book's root (default: .)
    --dest-dir(-d): directory       # Where to write the book
    --hostname(-n): string          # The host to listen on (default: localhost)
    --port(-p): int                 # The port to listen on (default: 3000)
    --open(-o)                      # Open the book in the browser
    --watcher: string@$MDBOOK_WATCHERS  # How to notice changes
    --help(-h)                      # Print help
]

# Test the Rust code of a book.
export extern "mdbook test" [
    dir?: directory                 # The book's root (default: .)
    --dest-dir(-d): directory       # Where to write the test files
    --chapter(-c): string@mdbook-chapters.value  # Test only this chapter
    --library-path(-L)*: list<directory>  # Directories rustdoc searches for crates
    --help(-h)                      # Print help
]

# Delete a built book.
export extern "mdbook clean" [
    dir?: directory                 # The book's root (default: .)
    --dest-dir(-d): directory       # The build directory to delete
    --help(-h)                      # Print help
]

# Print the completion script of a shell.
export extern "mdbook completions" [
    shell: string@$MDBOOK_SHELLS    # The shell
    --help(-h)                      # Print help
]

# Print the help of a command.
export extern "mdbook help" [
    command?: string@$MDBOOK_COMMANDS  # The command
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
