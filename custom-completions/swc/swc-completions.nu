# Completions for swc and swcx (@swc/cli), the Speedy Web Compiler for JavaScript and TypeScript.
# Load with `use swc-completions.nu *`.

# --- Constant value sets --------------------------------------------------------------------------

const SWC_SOURCE_MAPS = {
    "true": "Generate external .map source map files"
    "false": "Disable source map generation"
    inline: "Embed base64 source map inline in compiled output"
    both: "Emit both inline and external .map source maps"
}

const SWC_SYNTAX = {
    typescript: "Parse input as TypeScript / TSX"
    ecmascript: "Parse input as ECMAScript / JSX"
}

const SWC_TARGETS = {
    es3: "ECMAScript 3"
    es5: "ECMAScript 5"
    es2015: "ECMAScript 2015 (ES6)"
    es2016: "ECMAScript 2016"
    es2017: "ECMAScript 2017"
    es2018: "ECMAScript 2018"
    es2019: "ECMAScript 2019"
    es2020: "ECMAScript 2020"
    es2021: "ECMAScript 2021"
    es2022: "ECMAScript 2022"
    es2023: "ECMAScript 2023"
    es2024: "ECMAScript 2024"
    esnext: "Latest ECMAScript draft features"
}

const SWC_MODULE_TYPES = {
    es6: "ECMAScript modules (import/export)"
    commonjs: "Node.js CommonJS modules (require/module.exports)"
    amd: "Asynchronous Module Definition"
    umd: "Universal Module Definition"
    systemjs: "SystemJS module loader format"
    nodenext: "Node.js ESM/CJS resolution semantics"
}

const SWC_REACT_RUNTIMES = {
    automatic: "React 17+ automatic jsx-runtime import"
    classic: "Classic React.createElement transform"
}

const SWC_IS_MODULE = {
    "true": "Treat input strictly as an ES module"
    "false": "Treat input strictly as a script"
    unknown: "Auto-detect module vs script syntax"
}

const SWC_ENV_NAMES = {
    development: "Development environment configuration"
    production: "Production environment configuration"
    test: "Test environment configuration"
}

const SWC_EXTENSIONS = [
    .js .jsx .es6 .es .mjs .cjs .ts .tsx .cts .mts
]

const SWC_OUT_EXTENSIONS = {
    js: "Standard .js output extension"
    mjs: "ES module .mjs output extension"
    cjs: "CommonJS .cjs output extension"
    jsx: "Preserved .jsx output extension"
}

const SWC_BOOL_KEYS = [
    minify
    swcrc
    inlineSourcesContent
    jsc.loose
    jsc.externalHelpers
    jsc.keepClassNames
    jsc.preserveAllComments
    jsc.parser.tsx
    jsc.parser.jsx
    jsc.parser.decorators
    jsc.parser.decoratorsBeforeExport
    jsc.parser.dynamicImport
    jsc.parser.exportDefaultFrom
    jsc.transform.legacyDecorator
    jsc.transform.decoratorMetadata
    jsc.transform.useDefineForClassFields
    jsc.transform.react.development
    jsc.transform.react.refresh
    jsc.transform.compress
    jsc.transform.mangle
    module.strict
    module.strictMode
    module.lazy
    module.noInterop
    module.ignoreDynamic
    module.preserveImportMeta
]

const SWC_STRING_KEYS = [
    jsc.baseUrl
    jsc.transform.react.pragma
    jsc.transform.react.pragmaFrag
    jsc.transform.react.importSource
    module.moduleId
    sourceRoot
]

# --- Structured `-C` / `--config` `.swcrc` key=value sequence -------------------------------------

type swc-config-override = [
    "jsc.parser.syntax=" syntax: string@$SWC_SYNTAX
    | "jsc.target=" target: string@$SWC_TARGETS
    | "module.type=" mod: string@$SWC_MODULE_TYPES
    | "jsc.transform.react.runtime=" runtime: string@$SWC_REACT_RUNTIMES
    | "isModule=" is_module: string@$SWC_IS_MODULE
    | "sourceMaps=" smap: string@$SWC_SOURCE_MAPS
    | key: string@$SWC_BOOL_KEYS ("=" enabled: bool)?
    | key: string@$SWC_STRING_KEYS "=" val: text
    | key: text ("=" value: text)?
]

# Shared CLI flags for `swc` and `swcx`
type swc-cli-flags = (
    --filename(-f): path                                # Virtual filename used for stdin source maps and diagnostics
    --config-file: path                                 # Explicit path to a .swcrc configuration file
    --cli-config-file: path                             # Path to a JSON file containing @swc/cli options
    --env-name: string@$SWC_ENV_NAMES | string          # Environment name when loading configs and plugins
    --no-swcrc                                          # Ignore .swcrc configuration files on disk
    --delete-dir-on-start                               # Delete output directory before starting compilation
    --ignore*: list<string>                             # Comma-separated or repeated glob patterns not to compile
    --only*: list<string>                               # Comma-separated or repeated glob patterns to compile exclusively
    --watch(-w)                                         # Watch input files and recompile on changes (requires -o or -d)
    --quiet(-q)                                         # Suppress compilation status output
    --source-maps(-s): string@$SWC_SOURCE_MAPS          # Source map generation mode
    --source-map-target: string                         # Set `file` field on generated source map
    --source-file-name: string                          # Set `sources[0]` field on generated source map
    --source-root: string                               # Root path/URL from which all sources are relative
    (
        --out-file(-o): path                            # Compile all input files into a single output file
        | --out-dir(-d): directory                      # Compile input modules into an output directory
    )?
    --out-file-extension: string@$SWC_OUT_EXTENSIONS | string  # Override file extension for emitted output files
    --copy-files(-D)                                    # Copy non-compilable assets when compiling a directory
    --strip-leading-paths                               # Strip leading directory components from output paths
    --include-dotfiles                                  # Include dotfiles when compiling and copying directories
    --config(-C)*: list<swc-config-override>            # Override .swcrc options (e.g. -C jsc.target=es2022 -C minify=true)
    --sync                                              # Run SWC transformSync synchronously for debugging
    --workers: int                                      # Number of worker threads for parallel directory compilation
    --log-watch-compilation                             # Log a message whenever a watched file compiles
    --extensions*: list<string@$SWC_EXTENSIONS | string>  # File extensions to compile (default .js,.jsx,.ts,.tsx,.mjs,.mts,.cts)
    --version(-V)                                       # Print @swc/cli and @swc/core versions
    --help(-h)                                          # Print help information
)

# --- Exported commands ----------------------------------------------------------------------------

# Compile and transpile JavaScript and TypeScript files with SWC.
@requires [--watch] [--out-file --out-dir]
@example "Transpile a specified input file and output to `stdout`" "swc <path_to_file>"
@example "Transpile the input file every time it is changed" "swc <path_to_file> -w"
@example "Transpile a specified input file and output to a specific file" "swc <path_to_input_file> -o <path_to_output_file>"
@example "Transpile a specified input directory and output to a specific directory" "swc <path_to_input_directory> -d <path_to_output_directory>"
@example "Transpile a specified input directory using a specific configuration file" "swc <path_to_input_directory> --config-file <path_to_swcrc>"
@example "Ignore files in a directory specified using `glob` path" "swc <path_to_input_directory> --ignore <path_to_ignored_file1> <path_to_ignored_file2>"
export extern swc [
    ...swc-cli-flags
    ...files: path                                      # Input files or directories to compile
]

# Native Rust binary wrapper for the SWC CLI.
@requires [--watch] [--out-file --out-dir]
export extern swcx [
    ...swc-cli-flags
    ...files: path                                      # Input files or directories to compile
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
