# Completions for zola, the static site generator, written in the completion language.
#
# Checked against zola 0.21. `--base-url` offers the site's configured base_url (from the
# config the line's --root and --config name) and the local server.

const ZOLA_SHELLS = [bash elvish fish powershell zsh]

# The base URLs a build or the server may use: the configured one first, then the local server's.
def zola-base-urls [--root: string, --config: string]: nothing -> record {
    let dir = $root | default '.'
    let files = if $config != null { [$config] } else { [($dir | path join zola.toml) ($dir | path join config.toml)] }
    let configured = $files | where { path exists } | first 1 | each {|f|
        try { open --raw $f | from toml | get -o base_url } catch { null }
    } | compact | each {|url| {value: ($url | into string), description: 'The configured base_url'} }
    let rows = $configured ++ [
        {value: 'http://127.0.0.1:1111', description: 'The local server'}
        {value: 'http://localhost:1111', description: 'The local server'}
    ] | uniq-by value
    {options: {sort: false}, completions: $rows}
}

# Print help or the version.
export extern zola [
    (
        --help(-h)       # Print help
        | --version(-V)  # Print the version
    )
]

# A fast static site generator.
export extern zola [
    --root(-r): directory  # The directory of the site (default: .)
    --config(-c): path     # The config file (default: zola.toml or config.toml)
]

# Create a new site.
@example "Create the directory structure used by Zola at the given directory" "zola init <my_site>"
export extern "zola init" [
    name?: string  # The directory to create it in (default: .)
    --force(-f)    # Create it even if the directory isn't empty
    --help(-h)     # Print help
]

# Build the site, replacing the output directory.
@example "Build the whole site into a different directory" "zola build --output-dir <path_to_output_directory>/"
export extern "zola build" [
    --base-url(-u): string@zola-base-urls.value  # Use this base_url instead of the configured one
    --output-dir(-o): directory                  # Where to write the site (default: public)
    --force(-f)                                  # Replace the output directory even if it isn't empty
    --drafts                                     # Include drafts
    --minify                                     # Minify the HTML
    --help(-h)                                   # Print help
]

# Serve the site, rebuilding and reloading it on changes.
export extern "zola serve" [
    --interface(-i): string                      # The address to listen on (default: 127.0.0.1)
    --port(-p): int                              # The port to listen on (default: 1111)
    --output-dir(-o): directory                  # Where to write the site (default: public)
    --force                                      # Replace the output directory even if it isn't empty
    --base-url(-u): string@zola-base-urls.value  # Use this base_url instead of the configured one
    --drafts                                     # Include drafts
    --open(-O)                                   # Open the site in the browser
    --store-html                                 # Also write the rendered pages to disk
    --fast(-f)                                   # Rebuild only the page or section that changed
    --no-port-append                             # Don't append the port to the base_url
    --extra-watch-path*: path                    # Also watch this path, relative to the root
    --debounce(-d): int                          # Wait this many milliseconds between rebuilds (default: 1000)
    --help(-h)                                   # Print help
]

# Check the site and its links without writing it.
export extern "zola check" [
    --drafts               # Include drafts
    --skip-external-links  # Don't check external links
    --help(-h)             # Print help
]

# Print the completion script of a shell.
export extern "zola completion" [
    shell: string@$ZOLA_SHELLS  # The shell
    --help(-h)                  # Print help
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
