# Completions for tl, the Teal typed-Lua compiler and runner (teal-language/tl tlcli/main.tl).
# Load with `use tl-completions.nu *`.

const TL_WARNINGS = {
    unknown: "Unknown variables in untyped code paths"
    unused: "Unused local variables, functions, or type parameters"
    redeclaration: "Shadowing or redeclaring an existing local variable"
    branch: "Unreachable or redundant conditional/type-narrowing branches"
    hint: "Type inference and idiomatic Teal hints"
    debug: "Leftover compiler/type-checker debug annotations"
    unread: "Variables assigned a value that is never subsequently read"
    inheritance: "Interface or record inheritance mismatches and ambiguities"
}

const TL_WERRORS = {
    all: "Promote every enabled compiler warning to a hard error"
    unknown: "Promote unknown-variable warnings to errors"
    unused: "Promote unused-declaration warnings to errors"
    redeclaration: "Promote variable-redeclaration warnings to errors"
    branch: "Promote unreachable/narrowing branch warnings to errors"
    hint: "Promote compiler hints to errors"
    debug: "Promote debug warnings to errors"
    unread: "Promote unread-assignment warnings to errors"
    inheritance: "Promote inheritance warnings to errors"
}

const TL_GEN_COMPAT = {
    off: "Emit no compatibility shims (require native target VM support)"
    optional: "Load compat53 via pcall when running on older Lua VMs (default)"
    required: "Require compat53 unconditionally in generated Lua code"
}

const TL_GEN_TARGETS = {
    "5.1": "Target Lua 5.1 and LuaJIT"
    "5.3": "Target Lua 5.3"
    "5.4": "Target Lua 5.4"
    "5.5": "Target Lua 5.5"
}

const TL_FEAT_ARITY = {
    on: "Enforce minimum function arities from optional argument annotations"
    off: "Allow Lua-style omitted trailing arguments without arity checks"
}

const TL_DUMP_FORMATS = {
    lua: "Dump reader block AST as a Lua table literal (default)"
    json: "Dump reader block AST as JSON"
}

type tl-position = [line: int (":" column: int)?]

# Teal compiler global options (inherited by subcommands).
@global
export extern tl [
    --global-env-def*: path | string  # Predefined global types from a custom .d.tl module
    --no-stdlib  # Do not load standard Lua library type definitions
    --include-dir(-I)*: directory  # Prepend directory to the Teal/Lua module search path
    --wdisable*: string@$TL_WARNINGS  # Disable the given category of compiler warning
    --werror*: string@$TL_WERRORS  # Promote the given warning category (or 'all') to an error
    --feat-arity: string@$TL_FEAT_ARITY  # Control function arity checking (on or off)
    --gen-compat: string@$TL_GEN_COMPAT  # Control Lua VM compatibility code generation
    --gen-target: string@$TL_GEN_TARGETS  # Minimum targeted Lua version for generated code
    --skip-compat53  # Skip compat53 insertions (equivalent to --gen-compat=off)
    --quiet(-q)  # Suppress informational stdout messages
    --pretend(-p)  # Dry run: type-check and print files that would be written
    --run-build-script  # Run project build script even outside 'tl build'
    --help(-h)  # Display help message and exit
]

# Print Teal compiler version and exit.
export extern tl [
    --version  # Print Teal version and exit
]

# Type-check one or more Teal (.tl) source files.
export extern "tl check" [
    (...files: path)+  # Teal source files to type-check
]

# Compile one or more Teal (.tl) source files into Lua (.lua) files.
export extern "tl gen" [
    --root: directory  # Interpret module paths relative to this root directory
    (
        --check(-c)  # Type-check and fail on type errors (default)
        | --no-check  # Emit Lua even with type errors (fail only on syntax errors)
    )?
    --keep-hashbang  # Preserve a leading '#!' hashbang line in generated output
    --output(-o): path | string@["-"]  # Write generated Lua to this file (or '-' for stdout)
    --output-dir: directory  # Base output directory for generated Lua files
    --custom-ext: string  # Custom file extension for generated output (default: .lua)
    (...files: path)+  # Teal source files to compile
]

# Type-check and execute a Teal script, passing trailing words in `arg`.
@options-first
export extern "tl run" [
    --require(-l)*: string  # Require module prior to executing the script
    script: path  # Teal script to execute
    ...args: string  # Arguments passed to the Teal script
]

# Report inferred types and symbols in one or more Teal files as JSON.
export extern "tl types" [
    --position(-p): tl-position  # Report symbols in scope at line[:column]
    (...files: path)+  # Teal source files to analyze
]

# List all compiler warning categories and their active configuration status.
export extern "tl warnings" [
]

# Dump reader block trees as Lua tables or JSON.
export extern "tl dump-blocks" [
    --format: string@$TL_DUMP_FORMATS  # Output serialization format (lua or json)
    file: path | string@["-"]  # Teal source file to parse, or '-' for STDIN
]

# Build all Teal sources configured in tlconfig.lua.
export extern "tl build" [
    --build-dir(-b): directory  # Output directory for generated Lua files
    --source-dir(-s): directory  # Source directory containing *.tl files
]

# Dump the active merged tlconfig.lua configuration.
export extern "tl dump-config" [
]

# Output shell completion script for tl.
export extern "tl complete" [
    shell?: string@[bash zsh fish]  # Target shell for completion script
]
