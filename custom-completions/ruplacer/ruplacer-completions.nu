# Completions for ruplacer v0.10, find and replace text in source files.
# Load with `use ruplacer-completions.nu *`.

const RUPLACER_COLORS = {
    auto: "Enable color when writing to a terminal (default)"
    always: "Always enable colored diff output"
    never: "Disable colored output"
}

# Built-in `ignore` crate file types accepted by -t/--type and -T/--type-not (globs like `*.nu` also work).
@refresh once
def ruplacer-file-types []: nothing -> table<value: string, description: string> {
    [
        {value: "c", description: "C source and headers (*.c, *.h)"}
        {value: "cpp", description: "C++ source and headers (*.cpp, *.hpp, *.cc)"}
        {value: "csharp", description: "C# source (*.cs)"}
        {value: "css", description: "CSS stylesheets (*.css, *.scss)"}
        {value: "dockerfile", description: "Dockerfiles"}
        {value: "elixir", description: "Elixir source (*.ex, *.exs)"}
        {value: "fish", description: "Fish shell scripts (*.fish)"}
        {value: "go", description: "Go source (*.go)"}
        {value: "haskell", description: "Haskell source (*.hs)"}
        {value: "html", description: "HTML templates (*.html, *.htm)"}
        {value: "java", description: "Java source (*.java)"}
        {value: "js", description: "JavaScript source (*.js, *.mjs, *.jsx)"}
        {value: "json", description: "JSON documents (*.json)"}
        {value: "kotlin", description: "Kotlin source (*.kt, *.kts)"}
        {value: "lua", description: "Lua scripts (*.lua)"}
        {value: "make", description: "Makefiles"}
        {value: "md", description: "Markdown files (*.md, *.markdown)"}
        {value: "nix", description: "Nix expressions (*.nix)"}
        {value: "ocaml", description: "OCaml source (*.ml, *.mli)"}
        {value: "php", description: "PHP scripts (*.php)"}
        {value: "py", description: "Python source (*.py, *.pyi)"}
        {value: "ruby", description: "Ruby source (*.rb)"}
        {value: "rust", description: "Rust source (*.rs)"}
        {value: "scala", description: "Scala source (*.scala)"}
        {value: "sh", description: "POSIX/Bash shell scripts (*.sh, *.bash)"}
        {value: "sql", description: "SQL queries (*.sql)"}
        {value: "swift", description: "Swift source (*.swift)"}
        {value: "toml", description: "TOML config files (*.toml)"}
        {value: "ts", description: "TypeScript source (*.ts, *.tsx)"}
        {value: "xml", description: "XML documents (*.xml)"}
        {value: "yaml", description: "YAML documents (*.yaml, *.yml)"}
        {value: "zig", description: "Zig source (*.zig)"}
        {value: "zsh", description: "Zsh scripts (*.zsh)"}
    ]
}

# Source directory/file path or `-` to transform standard input.
type ruplacer-target = ["-" | source: path]

# List known file types, version, or help without running a replacement.
export extern ruplacer [
    (
        --type-list  # List all known built-in file types and their globs
        | --version(-V)  # Print version information
        | --help(-h)  # Print help information
    )
]

# Find and replace text across source files (dry-run by default; pass --go to apply).
@at-most-one [--no-regex --preserve-case --word-regex]
export extern ruplacer [
    --go  # Write replacements to disk instead of performing a dry run
    --quiet  # Suppress diff and summary output except on errors
    --no-regex  # Treat pattern as a literal substring instead of a regex
    --hidden  # Also inspect and patch hidden dotfiles
    --ignored  # Also inspect and patch git-ignored files
    --word-regex(-w)  # Match pattern only on whole-word boundaries
    --preserve-case  # Replace all case variants (CamelCase, snake_case, kebab-case, SCREAMING_SNAKE_CASE)
    --type(-t)*: string@ruplacer-file-types.value  # Only search files matching named file type or glob pattern
    --type-not(-T)*: string@ruplacer-file-types.value  # Exclude files matching named file type or glob pattern
    --color: string@$RUPLACER_COLORS  # Control colored diff output
    --allow-empty(-e)  # Exit with status 0 instead of 2 when no matches are found
    pattern: string  # Regex or literal search pattern
    replacement: string  # Replacement string (supports $1, $2 capture groups in regex mode)
    path?: ruplacer-target  # Source directory, file, or `-` for stdin (defaults to current directory)
]
