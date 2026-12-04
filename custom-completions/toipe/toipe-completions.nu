# Completions for toipe, written in the completion language.
#
# toipe 0.4.1, a trusty terminal typing tester: word lists complete with their descriptions.

const toipe_wordlists = [
    [value description];
    [top250 "The 250 most common English words (default)"]
    [top500 "The 500 most common English words"]
    [top1000 "The 1000 most common English words"]
    [top2500 "The 2500 most common English words"]
    [top5000 "The 5000 most common English words"]
    [top10000 "The 10000 most common English words"]
    [top25000 "The 25000 most common English words"]
    [commonly-misspelled "Commonly misspelled English words"]
    [os "Operating system and Unix terms"]
]

# A trusty terminal typing tester.
export extern toipe [
    (
        --file(-f): path  # Custom word list file (overrides --wordlist)
        | --wordlist(-w): string@$toipe_wordlists # Built-in word list [default: top250]
    )?
    --num-words(-n): int  # Words per test [default: 30]
    --punctuation(-p)     # Include punctuation
]

# Print help or the version.
export extern toipe [
    (
        --help(-h)       # Print help
        | --version(-V)  # Print version
    )
]
