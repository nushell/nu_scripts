# Completions for sibprogrammer/xq (https://github.com/sibprogrammer/xq), from cmd/root.go.

# Print xq help or version
export extern xq [
    (
        --help(-h)                                  # Print help message
        | --version(-v)                             # Print version information
    )
]

# Command-line XML and HTML beautifier and content extractor
@requires [--attr] [--query]
@at-most-one [--in-place --xpath --extract --query]
export extern xq [
    (
        --xpath(-x): string                         # Extract matching XML nodes using an XPath expression
        | --extract(-e): string                     # Extract a single XML node using an XPath expression
        | --query(-q): string                       # Extract matching HTML/XML nodes using a CSS selector
    )?
    --attr(-a): string                              # Extract attribute value for CSS query (requires --query)
    --node(-n)                                      # Return full XML/HTML element tags instead of inner text
    --strict(-s)                                    # Exit non-zero when an XPath or CSS query yields no matches
    (
        --tab                                       # Use tabs for indentation
        | --indent: int@[0 1 2 3 4 5 6 7 8]         # Number of spaces per indentation level (0 to 8)
    )?
    (
        --color(-c)                                 # Force colored output
        | --no-color                                # Disable colored output
    )?
    --html(-m)                                      # Format input using the HTML formatter
    --json(-j)                                      # Convert XML/HTML input to JSON output
    --compact                                       # Emit compact JSON output without indentation
    --depth(-d): int                                # Maximum nesting depth for JSON conversion (-1 for unlimited)
    --in-place(-i)                                  # Format files in place (incompatible with query flags)
    --no-pager                                      # Disable output paging
    ...files: path                                  # Input XML, HTML, or JSON files (reads stdin when omitted)
]
