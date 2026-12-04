# Completions for godoc, written in the completion language.
#
# godoc is the Go documentation tool. It parses flags with Go's flag package, which takes `-flag`
# as well as `--flag`, and `-flag=value`. Packages complete from the standard library.

# The packages of the standard library, as import paths.
@refresh once
export def godoc-packages []: nothing -> list<string> {
    try {
        let out = ^go list std | complete
        if $out.exit_code == 0 { $out.stdout | lines } else { [] }
    } catch { [] }
}

# Show Go documentation for packages, or serve it over HTTP.
export extern godoc [
    --http: string@none                 # Address to serve on, such as :6060
    --goroot: directory                 # Go root directory
    --index                             # Enable the search index
    --index_files: glob                 # Glob of the index files to read
    --index_interval: string@none       # How often to re-index, such as 5m
    --index_throttle: number            # Share of time the indexer may use, from 0.0 to 1.0
    --write_index                       # Write the index to a file
    --links                             # Link identifiers to their declarations
    --play                              # Enable the playground in the web interface
    --templates: directory              # Directory of alternate template files
    --timestamps                        # Show timestamps with directory listings
    --zip: path                         # Zip file providing the file system to serve
    --url: string@none                  # Print the HTML for this URL
    --server: string@none               # Web server address for command-line searches
    --ex                                # Show examples in command-line mode
    --html                              # Print HTML in command-line mode
    --src                               # Print exported source in command-line mode
    --v                                 # Verbose mode
    ...packages: string@godoc-packages  # Packages and symbols to document
]

# Print help.
export extern godoc [
    (--help(-h))  # Print help
]
