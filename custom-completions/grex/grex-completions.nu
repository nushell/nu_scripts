# Completions for grex (https://github.com/pemistahl/grex), from src/main.rs.

# Character class, quantifier, escaping, anchor, and formatting options shared across grex readings
type grex-common-flags = (
    --digits(-d)                                # Convert Unicode decimal digits to \d
    --non-digits(-D)                            # Convert non-digit characters to \D
    --spaces(-s)                                # Convert Unicode whitespace characters to \s
    --non-spaces(-S)                            # Convert non-whitespace characters to \S
    --words(-w)                                 # Convert Unicode word characters to \w
    --non-words(-W)                             # Convert non-word characters to \W
    --escape(-e)                                # Replace non-ASCII characters with Unicode escape sequences
    --with-surrogates                           # Convert astral code points to UTF-16 surrogate pairs (requires -e)
    --repetitions(-r)                           # Convert repeated substrings to {min,max} quantifier notation
    --min-repetitions: int                      # Minimum repetition count for --repetitions (default 1)
    --min-substring-length: int                 # Minimum repeated substring length for --repetitions (default 1)
    --no-start-anchor                           # Omit leading ^ anchor from generated regex
    --no-end-anchor                             # Omit trailing $ anchor from generated regex
    --no-anchors                                # Omit both ^ and $ anchors from generated regex
    --verbose(-x)                               # Format generated regex across indented lines in verbose mode
    --colorize(-c)                              # Syntax-highlight the generated regular expression
    --ignore-case(-i)                           # Generate case-insensitive regular expression
    --capture-groups(-g)                        # Emit capturing groups instead of non-capturing (?:...) groups
)

# Print grex help or version
@example "Generate a simple `regex`" "grex <string1> <string2>"
@example "Generate a case-insensitive `regex`" "grex -i <string1> <string2>"
@example 'Replace digits with `\d`' "grex -d <string1> <string2>"
@example 'Replace Unicode word character with `\w`' "grex -w <string1> <string2>"
@example 'Replace spaces with `\s`' "grex -s <string1> <string2>"
@example "Detect repeating patterns in the input and shorten them using `{min,max}` quantifiers" "grex -r <string1> <string2>"
@example "Generate `regex` of test cases (separated by newline) from a file" "grex -f <path_to_file>"
@example "Do not generate anchors and non-capture groups" "grex --no-anchors -g <string1> <string2>"
export extern grex [
    (
        --help(-h)                              # Print help information
        | --version(-v)                         # Print version information
    )
]

# Generate a regular expression from inline test case strings
@requires [--with-surrogates] [--escape]
export extern grex [
    ...grex-common-flags
    input: string                               # First test case string (or '-' for stdin)
    ...inputs: string                           # Additional test case strings
]

# Generate a regular expression from line-separated test cases in a file
@requires [--with-surrogates] [--escape]
export extern grex [
    ...grex-common-flags
    (--file(-f): path)                          # File containing one test case per line
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
