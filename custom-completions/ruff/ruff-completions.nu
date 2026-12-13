# Completions for ruff, the Python linter and code formatter, in the completion language.
# Load with `use ruff-completions.nu *`.

const RUFF_COLORS = {
    auto: "Color output only when connected to a terminal"
    always: "Always emit colored output"
    never: "Never emit colored output"
}

const RUFF_HELP_FORMATS = {
    text: "Human-readable plain text output"
    json: "Machine-readable JSON output"
}

const RUFF_OUTPUT_FORMATS = {
    concise: "One line per diagnostic violation"
    full: "Source snippets and rich context for each diagnostic (default)"
    json: "JSON array of diagnostics"
    json-lines: "Newline-delimited JSON objects"
    junit: "JUnit XML test report format"
    grouped: "Violations grouped by file"
    github: "GitHub Actions workflow annotations"
    gitlab: "GitLab Code Quality JSON report"
    pylint: "Pylint-compatible text output"
    rdjson: "Reviewdog Diagnostic Format (RDJSON)"
    azure: "Azure Pipelines logging commands"
    sarif: "Static Analysis Results Interchange Format (SARIF)"
}

const RUFF_TARGET_VERSIONS = {
    py37: "Python 3.7"
    py38: "Python 3.8"
    py39: "Python 3.9"
    py310: "Python 3.10"
    py311: "Python 3.11"
    py312: "Python 3.12"
    py313: "Python 3.13"
    py314: "Python 3.14"
    py315: "Python 3.15"
}

const RUFF_LANGUAGES = {
    python: "Standard Python source file (.py)"
    ipynb: "Jupyter / IPython notebook (.ipynb)"
    pyi: "Python type stub file (.pyi)"
}

const RUFF_GRAPH_DIRECTIONS = {
    dependencies: "Map each file to the files it imports (default)"
    dependents: "Map each file to the files that import it"
}

const RUFF_SHELLS = {
    bash: "Bourne Again SHell"
    elvish: "Elvish shell"
    fish: "Friendly Interactive SHell"
    nushell: "Nushell"
    powershell: "PowerShell"
    zsh: "Z shell"
}

const RUFF_LINTERS = {
    ALL: "All available lint rules"
    A: "flake8-builtins"
    AIR: "Airflow"
    ANN: "flake8-annotations"
    ARG: "flake8-unused-arguments"
    ASYNC: "flake8-async"
    B: "flake8-bugbear"
    BLE: "flake8-blind-except"
    C4: "flake8-comprehensions"
    C90: "mccabe"
    COM: "flake8-commas"
    CPY: "flake8-copyright"
    D: "pydocstyle"
    DJ: "flake8-django"
    DOC: "pydoclint"
    DTZ: "flake8-datetimez"
    E: "pycodestyle errors"
    EM: "flake8-errmsg"
    ERA: "eradicate"
    EXE: "flake8-executable"
    F: "Pyflakes"
    FA: "flake8-future-annotations"
    FAST: "FastAPI"
    FBT: "flake8-boolean-trap"
    FIX: "flake8-fixme"
    FLY: "flynt"
    FURB: "refurb"
    G: "flake8-logging-format"
    I: "isort"
    ICN: "flake8-import-conventions"
    INP: "flake8-no-pep420"
    INT: "flake8-gettext"
    ISC: "flake8-implicit-str-concat"
    LOG: "flake8-logging"
    N: "pep8-naming"
    NPY: "NumPy-specific rules"
    PD: "pandas-vet"
    PERF: "Perflint"
    PGH: "pygrep-hooks"
    PIE: "flake8-pie"
    PL: "Pylint"
    PLC: "Pylint convention"
    PLE: "Pylint error"
    PLR: "Pylint refactor"
    PLW: "Pylint warning"
    PT: "flake8-pytest-style"
    PTH: "flake8-use-pathlib"
    PYI: "flake8-pyi"
    Q: "flake8-quotes"
    RET: "flake8-return"
    RSE: "flake8-raise"
    RUF: "Ruff-specific rules"
    S: "flake8-bandit"
    SIM: "flake8-simplify"
    SLF: "flake8-self"
    SLOT: "flake8-slots"
    T10: "flake8-debugger"
    T20: "flake8-print"
    TC: "flake8-type-checking"
    TD: "flake8-todos"
    TID: "flake8-tidy-imports"
    TRY: "tryceratops"
    UP: "pyupgrade"
    W: "pycodestyle warnings"
    YTT: "flake8-2020"
}

const RUFF_CONFIG_KEYS = {
    builtins: "Additional builtins to treat as defined"
    cache-dir: "Path to the cache directory"
    exclude: "Paths to exclude from linting and formatting"
    extend: "Path to another configuration file to extend"
    extend-exclude: "Additional paths to exclude from linting and formatting"
    extend-include: "Additional file patterns to include"
    fix: "Enable automatic fixes by default"
    fix-only: "Apply fixes without reporting remaining diagnostics"
    force-exclude: "Enforce exclusions even on explicitly passed paths"
    format: "Formatter configuration table"
    "format.docstring-code-format": "Format code examples inside docstrings"
    "format.docstring-code-line-length": "Line length for formatted docstring code blocks"
    "format.indent-style": "Whether to use spaces or tabs for indentation"
    "format.line-ending": "Character Ruff uses at the end of a line"
    "format.preview": "Enable unstable preview formatting style"
    "format.quote-style": "Quote character style for strings"
    "format.skip-magic-trailing-comma": "Ignore magic trailing commas when formatting"
    include: "File patterns to include in analysis"
    indent-width: "Number of spaces per indentation level"
    line-length: "Maximum line length for linting and formatting"
    lint: "Linter configuration table"
    "lint.allowed-confusables": "Allowed ambiguous Unicode characters"
    "lint.dummy-variable-rgx": "Regex matching dummy unused variables"
    "lint.extend-fixable": "Additional rules eligible for autofix"
    "lint.extend-per-file-ignores": "Additional file-pattern to rule-code ignore mappings"
    "lint.extend-safe-fixes": "Rules whose unsafe fixes should be promoted to safe"
    "lint.extend-select": "Additional rule codes or prefixes to enable"
    "lint.extend-unsafe-fixes": "Rules whose safe fixes should be demoted to unsafe"
    "lint.fixable": "Rule codes or prefixes eligible for autofix"
    "lint.flake8-annotations": "flake8-annotations plugin settings"
    "lint.flake8-bandit": "flake8-bandit plugin settings"
    "lint.flake8-bugbear": "flake8-bugbear plugin settings"
    "lint.flake8-builtins": "flake8-builtins plugin settings"
    "lint.flake8-comprehensions": "flake8-comprehensions plugin settings"
    "lint.flake8-errmsg": "flake8-errmsg plugin settings"
    "lint.flake8-import-conventions": "flake8-import-conventions plugin settings"
    "lint.flake8-pytest-style": "flake8-pytest-style plugin settings"
    "lint.flake8-quotes": "flake8-quotes plugin settings"
    "lint.flake8-tidy-imports": "flake8-tidy-imports plugin settings"
    "lint.flake8-type-checking": "flake8-type-checking plugin settings"
    "lint.ignore": "Rule codes or prefixes to disable"
    "lint.isort": "isort import-sorting plugin settings"
    "lint.mccabe": "McCabe complexity settings"
    "lint.pep8-naming": "pep8-naming plugin settings"
    "lint.per-file-ignores": "File-pattern to rule-code ignore mappings"
    "lint.preview": "Enable preview lint rules and fixes"
    "lint.pycodestyle": "pycodestyle plugin settings"
    "lint.pydocstyle": "pydocstyle plugin settings"
    "lint.pyflakes": "Pyflakes plugin settings"
    "lint.pylint": "Pylint plugin settings"
    "lint.pyupgrade": "pyupgrade plugin settings"
    "lint.select": "Rule codes or prefixes to enable"
    "lint.unfixable": "Rule codes or prefixes ineligible for autofix"
    namespace-packages: "Paths to treat as PEP 420 namespace packages"
    output-format: "Default diagnostic serialization format"
    per-file-target-version: "Per-file minimum Python version overrides"
    preview: "Enable preview mode across linter and formatter"
    required-version: "Required Ruff version constraint"
    respect-gitignore: "Respect .gitignore and standard ignore files"
    show-fixes: "Enumerate all applied fixes in output"
    src: "Source root directories for first-party import resolution"
    target-version: "Minimum supported Python version"
    unsafe-fixes: "Allow applying unsafe fixes"
}

const RUFF_SUBCOMMANDS = {
    check: "Run Ruff on the given files or directories"
    rule: "Explain a rule (or all rules)"
    config: "List or describe the available configuration options"
    linter: "List all supported upstream linters"
    clean: "Clear any caches in the current directory and any subdirectories"
    format: "Run the Ruff formatter on the given files or directories"
    server: "Run the language server"
    analyze: "Run analysis over Python source code"
    version: "Display Ruff's version"
}

# Open rule selector: offers all linter prefixes and accepts concrete numeric codes such as E501
type ruff-rule-selector = string@$RUFF_LINTERS | string

# Mapping of file pattern to rule code or prefix (`path:code`)
type ruff-per-file-ignore = [pattern: path ":" code: ruff-rule-selector]

# Mapping of file extension to source language (`ext:lang`)
type ruff-extension-pair = [ext: string ":" lang: string@$RUFF_LANGUAGES]

# Line/column range (`start[:col][-end[:col]]`)
type ruff-format-range = [(start_line: int (":" start_col: int)?)? ("-" (end_line: int (":" end_col: int)?)?)?] | string

# An extremely fast Python linter and code formatter
@global
export extern ruff [
    --isolated                         # Ignore all configuration files
    --config*: path | string           # Path to a TOML configuration file or inline `KEY = VALUE` override
    --color: string@$RUFF_COLORS       # Control when colored output is used
    (
        --verbose(-v)                  # Enable verbose logging
        | --quiet(-q)                  # Print diagnostics, but nothing else
        | --silent(-s)                 # Disable all logging while preserving diagnostic exit codes
    )?
    --help(-h)                         # Print help
]

# Print Ruff's version or help
export extern ruff [
    (
        --version(-V)                  # Print version
        | --help(-h)                   # Print help
    )
]

# Run Ruff on the given files or directories
@at-most-one [--diff --show-fixes]
@at-most-one [--exit-zero --exit-non-zero-on-fix]
@at-most-one [--statistics --diff]
@at-most-one [--statistics --watch]
@at-most-one [--add-noqa --add-ignore --show-files --show-settings]
@example "Run the linter on the given files or directories" "ruff check <path_to_file_or_directory1> <path_to_file_or_directory2>"
@example "Apply the suggested fixes, modifying the files in-place" "ruff check --fix"
@example "Run the linter and re-lint on change" "ruff check --watch"
@example "Only enable the specified rules (or all rules), ignoring the configuration file" "ruff check --select <ALL_rule_code1_rule_code2>"
@example "Additionally enable the specified rules" "ruff check --extend-select <rule_code1_rule_code2>"
@example "Disable the specified rules" "ruff check --ignore <rule_code1_rule_code2>"
@example "Ignore all existing violations of a rule by adding `# noqa` directives to all lines that violate it" "ruff check --select <rule_code> --add-noqa"
export extern "ruff check" [
    --[no-]fix                                         # Apply fixes to resolve lint violations
    --[no-]unsafe-fixes                                # Include fixes that may not retain the original intent
    --[no-]show-fixes                                  # Show an enumeration of all fixed lint violations
    --diff                                             # Output a diff for each changed file without modifying files
    --watch(-w)                                        # Run in watch mode by re-running whenever files change
    --[no-]fix-only                                    # Apply fixes without reporting or failing on leftover violations
    --ignore-noqa                                      # Ignore any `# noqa` comments
    --output-format: string@$RUFF_OUTPUT_FORMATS       # Output serialization format for violations
    --output-file(-o): path                            # File to write linter output to
    --target-version: string@$RUFF_TARGET_VERSIONS     # Minimum Python version that should be supported
    --[no-]preview                                     # Enable preview mode with unstable rules and fixes
    --select*: list<ruff-rule-selector>                # Comma-separated list of rule codes or prefixes to enable
    --ignore*: list<ruff-rule-selector>                # Comma-separated list of rule codes or prefixes to disable
    --extend-select*: list<ruff-rule-selector>         # Additional rule codes or prefixes to enable
    --extend-ignore*: list<ruff-rule-selector>         # Additional rule codes or prefixes to disable
    --per-file-ignores*: list<ruff-per-file-ignore>    # Comma-separated `path:code` mappings to ignore
    --extend-per-file-ignores*: list<ruff-per-file-ignore> # Additional `path:code` mappings to ignore
    --exclude*: list<path>                             # Comma-separated paths or globs to omit from analysis
    --extend-exclude*: list<path>                      # Additional paths or globs to omit from analysis
    --fixable*: list<ruff-rule-selector>               # Comma-separated rule codes eligible for fix
    --unfixable*: list<ruff-rule-selector>             # Comma-separated rule codes ineligible for fix
    --extend-fixable*: list<ruff-rule-selector>        # Additional rule codes eligible for fix
    --extend-unfixable*: list<ruff-rule-selector>      # Additional rule codes ineligible for fix
    --[no-]respect-gitignore                           # Respect file exclusions via `.gitignore` and ignore files
    --[no-]force-exclude                               # Enforce exclusions even for paths passed explicitly
    --line-length: int                                 # Set line length for length-associated rules
    --dummy-variable-rgx: string                       # Regular expression matching dummy variable names
    --no-cache(-n)                                     # Disable cache reads
    --cache-dir: directory                             # Path to the cache directory
    --stdin-filename: path                             # Filename to associate when reading from stdin
    --extension*: list<ruff-extension-pair>            # Comma-separated `ext:language` mappings
    --exit-zero(-e)                                    # Exit with status code 0 even upon detecting violations
    --exit-non-zero-on-fix                             # Exit with non-zero status if any files were modified via fix
    --statistics                                       # Show counts for every rule with at least one violation
    --add-noqa[=]: string                              # Automatically add `# noqa` directives with optional reason
    --add-ignore[=]: string                            # Automatically add `# ruff: ignore` directives with optional reason
    --show-files                                       # Show the files Ruff will check under current settings
    --show-settings                                    # Show the resolved settings Ruff will use to lint files
    ...files: path                                     # Files or directories to check (`-` for stdin)
]

# Explain a rule or all rules
export extern "ruff rule" [
    (
        --all                                          # Explain all rules
        | rule: ruff-rule-selector                     # Rule code or name to explain
    )
    --output-format: string@$RUFF_HELP_FORMATS         # Output format (`text` or `json`)
]

# List or describe the available configuration options
export extern "ruff config" [
    option?: string@$RUFF_CONFIG_KEYS | string         # Configuration key to inspect (e.g. `lint.isort`)
    --output-format: string@$RUFF_HELP_FORMATS         # Output format (`text` or `json`)
]

# List all supported upstream linters
export extern "ruff linter" [
    --output-format: string@$RUFF_HELP_FORMATS         # Output format (`text` or `json`)
]

# Clear any caches in the current directory and any subdirectories
export extern "ruff clean" []

# Run the Ruff formatter on the given files or directories
@example "Format given files or directories in-place" "ruff format <path_to_file_or_directory1> <path_to_file_or_directory2>"
@example "Print which files would have been modified and return a non-zero exit code if there are files to reformat, and zero otherwise" "ruff format --check"
@example "Print what changes would be made without modifying the files" "ruff format --diff"
export extern "ruff format" [
    --check                                            # Exit non-zero if any file would be reformatted without writing
    --diff                                             # Print formatting diff without modifying files
    --no-cache(-n)                                     # Disable cache reads
    --cache-dir: directory                             # Path to the cache directory
    --[no-]respect-gitignore                           # Respect file exclusions via `.gitignore` and ignore files
    --exclude*: list<path>                             # Comma-separated paths or globs to omit from formatting
    --extend-exclude*: list<path>                      # Additional paths or globs to omit from formatting
    --[no-]force-exclude                               # Enforce exclusions even for paths passed explicitly
    --line-length: int                                 # Set maximum line length for formatting
    --stdin-filename: path                             # Filename to associate when formatting stdin
    --extension*: list<ruff-extension-pair>            # Comma-separated `ext:language` mappings
    --target-version: string@$RUFF_TARGET_VERSIONS     # Minimum Python version that should be supported
    --[no-]preview                                     # Enable preview formatting style
    --range: ruff-format-range                         # Format only the given `line[:col]-line[:col]` range
    --exit-non-zero-on-format(--exit-non-zero-on-fix)  # Exit non-zero if any files were modified via format
    --output-format: string@$RUFF_OUTPUT_FORMATS       # Output format for violations when used with `--check`
    ...files: path                                     # Files or directories to format (`-` for stdin)
]

# Run the Ruff language server
export extern "ruff server" [
    --untrusted-workspace                              # Treat all workspaces as untrusted
    --[no-]preview                                     # Enable unstable server, linter, and formatter features
]

# Run analysis over Python source code
export extern "ruff analyze" []

# Generate a map of Python file dependencies or dependents
export extern "ruff analyze graph" [
    --direction: string@$RUFF_GRAPH_DIRECTIONS         # Direction of the import map (`dependencies` or `dependents`)
    --detect-string-imports                            # Attempt to detect imports from string literals
    --min-dots: int                                    # Minimum number of dots in a string to treat as an import
    --[no-]preview                                     # Enable preview mode
    --target-version: string@$RUFF_TARGET_VERSIONS     # Minimum Python version that should be supported
    --python: path                                     # Path to virtual environment or Python interpreter
    --[no-]type-checking-imports                       # Include imports inside `if TYPE_CHECKING:` blocks
    ...files: path                                     # Files or directories to include
]

# Display Ruff's version
export extern "ruff version" [
    --output-format: string@$RUFF_HELP_FORMATS         # Output format (`text` or `json`)
]

# Generate shell completion script
export extern "ruff generate-shell-completion" [
    shell: string@$RUFF_SHELLS                         # Target shell to generate completions for
]

# Print help for a Ruff subcommand
export extern "ruff help" [
    subcommand?: string@$RUFF_SUBCOMMANDS              # Subcommand to display help for
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
