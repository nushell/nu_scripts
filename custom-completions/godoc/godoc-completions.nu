# Completions for godoc, written in the completion language.
#
# godoc is the Go documentation server. It parses flags with Go's flag package, which takes
# `-flag` as well as `--flag`, `-flag=value`, and the value of a bool flag only attached with `=`.
# Packages for `-url` come from the module in the working directory and the standard library.

# --- Sources --------------------------------------------------------------------------------------

# The packages of the module in the working directory, from go.mod and the directories holding
# .go files, for when `go list` can't answer.
def godoc-mod-packages []: nothing -> list<record<package: string, description: string>> {
    if not ('go.mod' | path exists) { return [] }
    let mod = try {
        open --raw go.mod | lines | parse --regex '^\s*module\s+(?<mod>\S+)' | get -o 0.mod
    } catch { null }
    if ($mod | is-empty) { return [] }
    let dirs = try {
        glob --depth 4 --no-dir '**/*.go' --exclude ['**/vendor/**' '**/.*/**' '**/testdata/**']
        | each {|f| $f | path dirname | path relative-to ('.' | path expand) }
        | uniq
    } catch { [] }
    $dirs
    | each {|dir| {package: (if $dir == '' { $mod } else { $"($mod)/($dir)" }), description: 'This module'} }
    | prepend {package: $mod, description: 'This module'}
    | uniq-by package
}

# The packages of the module in the working directory and of the standard library. `go` runs
# offline and with its own toolchain, so a go.mod never makes it download anything.
@refresh 30sec --watch [go.mod go.work]
export def godoc-packages []: nothing -> table<package: string, description: string> {
    if (which go | is-empty) { return (godoc-mod-packages) }
    with-env {GOPROXY: off, GOTOOLCHAIN: local, GOFLAGS: ''} {
        let local = if ('go.mod' | path exists) or ('go.work' | path exists) {
            let out = try { ^go list ./... | complete } catch { null }
            if $out != null and $out.exit_code == 0 {
                $out.stdout | lines | where $it != '' | each {|p| {package: $p, description: 'This module'} }
            } else {
                godoc-mod-packages
            }
        } else { [] }
        let std = try {
            let out = ^go list std | complete
            if $out.exit_code == 0 {
                $out.stdout | lines
                | where {|p| $p != '' and not ($p starts-with 'vendor/') and not ($p =~ '(^|/)internal(/|$)') }
                | each {|p| {package: $p, description: 'Standard library'} }
            } else { [] }
        } catch { [] }
        $local | append $std | uniq-by package
    }
}

# `[host]:port`, as `localhost:6060` or `:6060`.
type godoc-addr = [(host: string@hosts)? ":" port: int@[6060 8080]]

# A Go duration, as `5m`, `1h30m` or `-1s`.
type godoc-duration = [("-" | "+")? (amount: number unit: string@[ns us ms s m h])+]

# A page godoc serves: `/pkg/<package>` or `/src/<package>`.
type godoc-url = [("/pkg/" | "/src/") package: string@godoc-packages.package]

# --- godoc ----------------------------------------------------------------------------------------

# Print help.
@example "Display help for a specific package" "godoc <fmt>"
@example 'Display help for the function "Printf" of "fmt" package' "godoc <fmt> <Printf>"
@example "Serve documentation as a web server on port 6060" "godoc -http=:6060"
@example "Create an index file" "godoc -write_index -index_files=<path_to_file>"
@example "Use the given index file to search the docs" "godoc -http=:<6060> -index -index_files=<path_to_file>"
export extern godoc [
    (-help(-h))  # Print help
]

# Serve Go documentation over HTTP.
export extern godoc [
    -http: godoc-addr  # Address to serve on (default localhost:6060)
    -goroot: directory  # Go root directory
    -index[=]: bool  # Enable the search index
    -index_files: glob  # Glob of the index files to read
    -index_interval: godoc-duration  # How often to re-index (0 for 5m, negative to index once)
    -index_throttle: number  # Share of time the indexer may use, from 0.0 to 1.0
    -maxresults: int  # Most full-text search results to show (default 10000)
    -write_index[=]: bool  # Write the index to the -index_files file and exit
    -links[=]: bool  # Link identifiers to their declarations (default true)
    -play[=]: bool  # Enable the playground in the web interface
    -notes: string  # Regular expression of the note markers to show (default BUG)
    -templates: directory  # Directory of alternate template files
    -timestamps[=]: bool  # Show timestamps with directory listings
    -url: godoc-url  # Print the HTML for this URL and exit
    -zip: path  # Zip file providing the file system to serve
    -v[=]: bool  # Verbose mode
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
