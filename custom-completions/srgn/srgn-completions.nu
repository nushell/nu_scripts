# Completions for srgn v0.14, a syntax-aware code search and manipulation tool.
# Load with `use srgn-completions.nu *`.

const SRGN_SHELLS = {
    bash: "Generate Bash completions"
    elvish: "Generate Elvish completions"
    fish: "Generate Fish completions"
    powershell: "Generate PowerShell completions"
    zsh: "Generate Zsh completions"
}

const SRGN_STDIN_DETECTION = {
    auto: "Automatically detect whether stdin is readable (default)"
    force-readable: "Treat stdin as readable"
    force-unreadable: "Treat stdin as unreadable and walk files"
}

const SRGN_STDOUT_DETECTION = {
    auto: "Automatically detect whether stdout is a TTY (default)"
    force-tty: "Format output for human TTY consumption"
    force-pipe: "Format output in machine-parseable pipe format"
}

const SRGN_C_QUERIES = {
    comments: "Single- and multi-line comments"
    strings: "String literals and system include strings"
    includes: "#include preprocessor directives"
    type-def: "typedef declarations"
    enum: "enum specifiers"
    struct: "struct specifiers"
    variable: "Variable declarations"
    function: "Function declarations and call expressions"
    function-def: "Function definitions"
    function-decl: "Function declarators"
    switch: "switch statements"
    if: "if statements"
    for: "for statements"
    while: "while statements"
    do: "do-while statements"
    union: "union specifiers"
    identifier: "Identifiers"
    declaration: "Declarations"
    call-expression: "Function call expressions"
}

const SRGN_CSHARP_QUERIES = {
    comments: "Inline, block, and XML doc comments"
    strings: "Regular, verbatim, raw, and interpolated string literals"
    usings: "using namespace directives"
    struct: "struct declarations"
    enum: "enum declarations"
    interface: "interface declarations"
    class: "class declarations"
    method: "Method declarations"
    variable-declaration: "Variable declarations"
    property: "Property declarations"
    constructor: "Constructor declarations"
    destructor: "Destructor declarations"
    field: "Field declarations"
    attribute: "Attribute annotations"
    identifier: "Identifier names"
}

const SRGN_GO_QUERIES = {
    comments: "Single- and multi-line comments"
    strings: "Interpreted and raw strings (excluding struct tags and imports)"
    imports: "Import path literals"
    expression: "All Go expressions"
    type-def: "Type declarations"
    type-alias: "Type alias assignments"
    struct: "struct type declarations (supports struct~PATTERN)"
    interface: "interface type declarations (supports interface~PATTERN)"
    const: "const specifications"
    var: "var specifications"
    func: "Functions, methods, and func literals (supports func~PATTERN)"
    method: "Method declarations with receivers"
    free-func: "Standalone function declarations"
    init-func: "func init() declarations"
    type-params: "Generic type parameter lists"
    defer: "defer statements"
    select: "select statements"
    go: "go goroutine statements"
    switch: "Expression switch statements"
    labeled: "Labeled statements"
    goto: "goto statements"
    struct-tags: "Raw struct field tags"
}

const SRGN_GO_NAMED = {
    struct: "Go struct declaration whose name matches ~PATTERN"
    interface: "Go interface declaration whose name matches ~PATTERN"
    func: "Go function or method whose name matches ~PATTERN"
}

const SRGN_HCL_QUERIES = {
    variable: "variable blocks"
    resource: "resource blocks"
    data: "data blocks"
    output: "output blocks"
    provider: "provider blocks"
    required-providers: "required_providers block in terraform (supports required-providers~PATTERN)"
    terraform: "terraform configuration blocks"
    locals: "locals blocks"
    module: "module blocks"
    variables: "Variable declarations and var.* usages"
    resource-names: "Resource instance names and references"
    resource-types: "Resource provider types and references"
    data-names: "Data source instance names and references"
    data-sources: "Data source types and references"
    comments: "Comments"
    strings: "String and heredoc template literals"
}

const SRGN_HCL_NAMED = {
    required-providers: "Required provider entry whose name matches ~PATTERN"
}

const SRGN_PYTHON_QUERIES = {
    comments: "Comments"
    strings: "String contents (excluding f-string interpolations)"
    imports: "Imported module names"
    doc-strings: "Module, class, and function docstrings"
    function-names: "Function names at definition sites"
    function-calls: "Function call identifiers"
    class: "class definitions"
    def: "All def function blocks"
    async-def: "async def function blocks"
    methods: "Method definitions inside classes"
    class-methods: "@classmethod function definitions"
    static-methods: "@staticmethod function definitions"
    with: "with context-manager blocks"
    try: "try/except/finally blocks"
    lambda: "lambda expressions"
    globals: "Module-level variable assignments"
    variable-identifiers: "Assigned variable identifiers"
    types: "Type annotation expressions"
    identifiers: "All identifiers"
}

const SRGN_RUST_QUERIES = {
    comments: "Line and block comments (excluding doc comments)"
    doc-comments: "Outer (///) and inner (//!) doc comments"
    uses: "use declaration paths"
    strings: "Regular, raw, and byte string contents"
    attribute: "Attribute items (#[...])"
    struct: "struct definitions (supports struct~PATTERN)"
    priv-struct: "Private struct definitions"
    pub-struct: "pub struct definitions"
    pub-crate-struct: "pub(crate) struct definitions"
    pub-self-struct: "pub(self) struct definitions"
    pub-super-struct: "pub(super) struct definitions"
    enum: "enum definitions (supports enum~PATTERN)"
    priv-enum: "Private enum definitions"
    pub-enum: "pub enum definitions"
    pub-crate-enum: "pub(crate) enum definitions"
    pub-self-enum: "pub(self) enum definitions"
    pub-super-enum: "pub(super) enum definitions"
    enum-variant: "Enum variant members"
    fn: "Function definitions (supports fn~PATTERN)"
    impl-fn: "Associated functions and methods inside impl blocks"
    priv-fn: "Private function definitions"
    pub-fn: "pub function definitions"
    pub-crate-fn: "pub(crate) function definitions"
    pub-self-fn: "pub(self) function definitions"
    pub-super-fn: "pub(super) function definitions"
    const-fn: "const fn definitions"
    async-fn: "async fn definitions"
    unsafe-fn: "unsafe fn definitions"
    extern-fn: "extern fn definitions"
    test-fn: "Test functions (#[test], #[rstest], ...)"
    trait: "trait definitions (supports trait~PATTERN)"
    impl: "All impl blocks"
    impl-type: "Inherent impl blocks (impl Type)"
    impl-trait: "Trait impl blocks (impl Trait for Type)"
    mod: "mod blocks (supports mod~PATTERN)"
    mod-tests: "mod tests blocks"
    test: "#[cfg(test)] modules and their attributes"
    non-test: "All code outside #[cfg(test)] modules"
    type-def: "Type definitions (struct, enum, union)"
    identifier: "Value identifiers"
    type-identifier: "Type identifiers"
    closure: "Closure expressions"
    unsafe: "unsafe functions, traits, impls, and blocks"
}

const SRGN_RUST_NAMED = {
    struct: "Rust struct whose name matches ~PATTERN"
    enum: "Rust enum whose name matches ~PATTERN"
    fn: "Rust function whose name matches ~PATTERN"
    trait: "Rust trait whose name matches ~PATTERN"
    mod: "Rust module whose name matches ~PATTERN"
}

const SRGN_TYPESCRIPT_QUERIES = {
    comments: "Single- and multi-line comments"
    strings: "Literal and template string fragments"
    imports: "Import module specifiers"
    function: "Function declarations"
    async-function: "async function declarations"
    sync-function: "Non-async function declarations"
    method: "Class and object method definitions"
    constructor: "constructor method definitions"
    class: "class declarations"
    enum: "enum declarations"
    interface: "interface declarations"
    try-catch: "try/catch/finally statements"
    var-decl: "Variable declarators"
    let: "let lexical declarations"
    const: "const lexical declarations"
    var: "var declarations"
    type-params: "Generic type parameters"
    type-alias: "type alias declarations"
    namespace: "namespace declarations"
    export: "export statements"
}

# Prepared Go tree-sitter scope or `item~PATTERN` named filter.
type srgn-go-query = [q: string@$SRGN_GO_QUERIES | (named: string@$SRGN_GO_NAMED "~" pattern: text)]

# Prepared HCL tree-sitter scope or `required-providers~PATTERN` named filter.
type srgn-hcl-query = [q: string@$SRGN_HCL_QUERIES | (named: string@$SRGN_HCL_NAMED "~" pattern: text)]

# Prepared Rust tree-sitter scope or `item~PATTERN` named filter.
type srgn-rust-query = [q: string@$SRGN_RUST_QUERIES | (named: string@$SRGN_RUST_NAMED "~" pattern: text)]

# Syntax-aware grep and code manipulation tool powered by tree-sitter.
@requires [--invert] [--symbols]
@at-most-one [--delete --squeeze --squeeze-repeats]
@at-most-one [--delete --upper]
@at-most-one [--delete --lower]
@at-most-one [--delete --titlecase]
@at-most-one [--delete --normalize]
@at-most-one [--delete --german]
@at-most-one [--delete --symbols]
export extern srgn [
    --completions: string@$SRGN_SHELLS  # Print shell completions for target shell and exit
    --upper(-u)  # Uppercase text in scope
    --lower(-l)  # Lowercase text in scope
    --titlecase(-t)  # Titlecase text in scope
    --normalize(-n)  # Unicode NFD-normalize text in scope and strip combining marks
    --german(-g)  # Convert ASCII German digraphs (ae, oe, ue, ss) in scope to umlauts/ß
    --german-prefer-original  # Prefer original spelling when both ASCII and umlaut words are valid
    --german-naive  # Convert all German digraphs unconditionally without dictionary checks
    --symbols(-S)  # Replace ASCII operator art (!=, ->, <=, ...) in scope with Unicode symbols
    --invert(-i)  # Invert reversible actions (requires --symbols)
    --delete(-d)  # Delete matched text in scope (standalone action)
    (
        --squeeze(-s)  # Squeeze consecutive occurrences of scope into one
        | --squeeze-repeats  # Alias for --squeeze (-s)
    )?
    (
        --glob(-G): glob  # Glob pattern of files to process in-place instead of stdin
        | --files: glob  # Alias for --glob (-G)
    )?
    --fail-no-files(--fail-empty-glob)  # Exit with error when file glob matches zero files
    --dry-run  # Preview colored diff of changes without modifying files on disk
    --literal-string(-L)  # Interpret SCOPE as a literal string instead of a regular expression
    --fail-any  # Exit with error if any input matches scope
    --fail-none  # Exit with error if no input matches scope
    --join-language-scopes(-j)  # Union (logical OR) multiple language scopes instead of intersecting
    --hidden(-H)  # Do not ignore hidden dotfiles and dot-directories
    --gitignored  # Do not ignore .gitignored files and directories
    --sorted  # Process files sequentially in lexicographical path order
    --stdin-detection: string@$SRGN_STDIN_DETECTION  # Control stdin readability heuristic
    --stdout-detection: string@$SRGN_STDOUT_DETECTION  # Control stdout TTY formatting heuristic
    --threads: int  # Number of worker threads for parallel file processing
    --verbose(-v)*  # Increase logging verbosity (repeatable up to trace)
    --version(-V)  # Print version information
    --help(-h)  # Print help information
    (
        (
            --c: string@$SRGN_C_QUERIES  # Scope C code via prepared tree-sitter query
            | --c-query: string  # Scope C code via custom tree-sitter S-expression query
            | --c-query-file: path  # Scope C code via tree-sitter query file
        )+
        | (
            --csharp(--cs): string@$SRGN_CSHARP_QUERIES  # Scope C# code via prepared tree-sitter query
            | --csharp-query: string  # Scope C# code via custom tree-sitter S-expression query
            | --csharp-query-file: path  # Scope C# code via tree-sitter query file
        )+
        | (
            --go: srgn-go-query  # Scope Go code via prepared query (or struct~/interface~/func~PATTERN)
            | --go-query: string  # Scope Go code via custom tree-sitter S-expression query
            | --go-query-file: path  # Scope Go code via tree-sitter query file
        )+
        | (
            --hcl: srgn-hcl-query  # Scope HCL/Terraform code via prepared query
            | --hcl-query: string  # Scope HCL/Terraform code via custom tree-sitter S-expression query
            | --hcl-query-file: path  # Scope HCL/Terraform code via tree-sitter query file
        )+
        | (
            --python(--py): string@$SRGN_PYTHON_QUERIES  # Scope Python code via prepared tree-sitter query
            | --python-query: string  # Scope Python code via custom tree-sitter S-expression query
            | --python-query-file: path  # Scope Python code via tree-sitter query file
        )+
        | (
            --rust(--rs): srgn-rust-query  # Scope Rust code via prepared query (or struct~/enum~/fn~/trait~/mod~PATTERN)
            | --rust-query: string  # Scope Rust code via custom tree-sitter S-expression query
            | --rust-query-file: path  # Scope Rust code via tree-sitter query file
        )+
        | (
            --typescript(--ts): string@$SRGN_TYPESCRIPT_QUERIES  # Scope TypeScript code via prepared tree-sitter query
            | --typescript-query: string  # Scope TypeScript code via custom tree-sitter S-expression query
            | --typescript-query-file: path  # Scope TypeScript code via tree-sitter query file
        )+
    )?
    scope?: string  # Regex or literal scope pattern within matched syntax nodes (defaults to .*)
    --
    replacement?: string  # Replacement string passed after `--` (supports $1, $NAME captures)
]
