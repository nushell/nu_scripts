# Completions for gron (https://github.com/tomnomnom/gron), from main.go.

# Print gron version or usage help
@example "Process `JSON` file into individual assignments" "gron <path_to_file_url>"
@example "Don't sort output data" "gron --no-sort <path_to_file_url>"
@example "Disable certificate validation" "gron -k <url>"
@example "Display values of `gron` assignments" "gron -v <path_to_file_url>"
@example "Turn assignments converted with `gron` back into `JSON`" "gron -u <path_to_file_url>"
@example "Process individual lines of input as separate `JSON` objects" "gron -s <path_to_file_url>"
@example "Represent processed data as a `JSON` stream" "gron -j <path_to_file_url>"
@example "Convert a JSON file to gron format (flatten JSON)" "gron input.json o> output.gron"
@example "Search for a specific key/value in a JSON file using grep after flattening" "gron input.json | grep 'specificKey'"
@example "Convert gron format back to JSON" "gron --ungron < output.gron o> output.json"
@example "Use gron to quickly verify structure in a large JSON file" "gron large_input.json | less"
export extern gron [
    (
        --help(-h)                              # Show usage help
        | --version                             # Print version information
    )
]

# Transform JSON from a file, URL, or stdin into discrete greppable assignments
@options-first
export extern gron [
    (
        --ungron(-u)                            # Reverse operation: turn gron assignments back into JSON
        | --values(-v --value)                  # Print only scalar values from input gron statements
        | --stream(-s)                          # Treat each input line as a separate JSON object
    )?
    (
        --colorize(-c)                          # Force colored output
        | --monochrome(-m)                      # Disable colored output
    )?
    --insecure(-k)                              # Disable TLS certificate validation when fetching URLs
    --proxy(-x): string                         # HTTP/HTTPS proxy URL
    --noproxy: list<string@hosts>               # Comma-separated hosts that bypass the proxy
    --json(-j)                                  # Represent gron statements as a JSON stream
    --no-sort                                   # Do not sort output statements
    target?: path                               # Input JSON file, URL, or '-' for stdin
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
# Some examples are from cheat.sheets (https://github.com/chubin/cheat.sheets), under the MIT license.
