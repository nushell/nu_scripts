# Completions for cargo-readme, which writes README.md from a crate's doc comments, in the
# completion language. Load with `use cargo-readme-completions.nu *`.

# Generate README.md from the crate-level doc comments (`//!`).
@at-most-one [--template --no-template]
export extern "cargo readme" [
    --input(-i): path  # Source file to read the doc comments from (default: src/lib.rs or src/main.rs)
    --output(-o): path  # File to write to (default: stdout)
    --project-root(-r): directory  # Directory to use as the project root
    --template(-t): path  # Template to render (default: README.tpl, if there is one)
    --no-template  # Ignore README.tpl
    --no-title  # Don't prepend the crate name as a title
    --no-badges  # Don't prepend the badges of Cargo.toml
    --no-license  # Don't append the license of Cargo.toml
    --no-indent-headings  # Don't add a level to the headings
    --help(-h)  # Print help
    --version(-V)  # Print the version
]
