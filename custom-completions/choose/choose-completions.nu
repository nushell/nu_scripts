# Completions for choose (https://github.com/theryangeary/choose).

@refresh once
def choose-field-separators []: nothing -> table<value: string, description: string> {
    [
        [value description];
        ["," "Comma separator"]
        [":" "Colon separator"]
        [";" "Semicolon separator"]
        ['\|' "Literal pipe separator (regex escaped)"]
        ['\t' "Tab separator"]
        ['\s+' "One or more whitespace characters"]
    ]
}

@refresh once
def choose-output-separators []: nothing -> table<value: string, description: string> {
    [
        [value description];
        [" " "Single space (default in field mode)"]
        ["," "Comma"]
        ["\t" "Tab"]
        [":" "Colon"]
        [";" "Semicolon"]
        ["|" "Pipe"]
        ['\n' "Newline"]
    ]
}

# Field or character index or slice (`N`, `A:B`, `A..B`, `A..=B`, `:B`, `A:`, `..B`, `..=B`)
type choose-choice = [
    ("+" | "-")? start: int ((":" | ".." ("=")?) (("+" | "-")? end: int)?)?
] | [
    ("+" | "-")? (":" | ".." ("=")?) (("+" | "-")? end: int)?
]

# Human-friendly and fast alternative to cut and (sometimes) awk
@example "Print the 5th item from a line (starting from 0)" "choose <4>"
@example "Print the first, 3rd, and 5th item from a line, where items are separated by ':' instead of whitespace" "choose -f '<value>' <0> <2> <4>"
@example "Print everything from the 2nd to 5th item on the line, including the 5th" "choose <1>:<4>"
@example "Print everything from the 2nd to 5th item on the line, excluding the 5th" "choose -x <1>:<4>"
@example "Print the beginning of the line to the 3rd item" "choose :<2>"
@example "Print all items from the beginning of the line until the 3rd item (exclusive)" "choose -x :<2>"
@example "Print all items from the 3rd to the end of the line" "choose <2>:"
@example "Print the last item from a line" "choose <-1>"
export extern choose [
    --character-wise(-c)                                          # Choose fields by character number
    --debug(-d)                                                   # Activate debug mode
    --exclusive(-x)                                               # Use exclusive ranges, similar to array indexing
    --field-separator(-f): string@choose-field-separators.value   # Specify field separator other than whitespace (Rust regex syntax)
    --input(-i): path                                             # Input file
    --non-greedy(-n)                                              # Use non-greedy field separators
    --one-indexed                                                 # Index from 1 instead of 0
    --output-field-separator(-o): string@choose-output-separators.value # Specify output field separator
    --help(-h)                                                    # Print help information
    --version(-V)                                                 # Print version information
    ...choices: choose-choice                                     # Fields or slices to print (e.g. 0, 1:3, -3:-1, 2..=5)
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
