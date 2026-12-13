# Completions for mikefarah/yq v4 (https://github.com/mikefarah/yq), from cmd/ and pkg/yqlib/format.go.

# Output formats accepted by -o / --output-format
const YQ_OUTPUT_FORMATS = {
    auto: "Detect output format automatically from input/extension"
    a: "Short alias for auto"
    yaml: "YAML Ain't Markup Language"
    y: "Short alias for yaml"
    yml: "Alias for yaml"
    kyaml: "Kubernetes strict YAML subset"
    ky: "Short alias for kyaml"
    json: "JavaScript Object Notation"
    j: "Short alias for json"
    props: "Java .properties key=value format"
    p: "Short alias for props"
    properties: "Alias for props"
    csv: "Comma-Separated Values"
    c: "Short alias for csv"
    tsv: "Tab-Separated Values"
    t: "Short alias for tsv"
    xml: "Extensible Markup Language"
    x: "Short alias for xml"
    base64: "RFC 4648 standard Base64"
    base64url: "RFC 4648 URL-safe Base64"
    uri: "Percent-encoded URI text"
    toml: "Tom's Obvious, Minimal Language"
    hcl: "HashiCorp Configuration Language"
    h: "Short alias for hcl"
    tf: "Terraform HCL alias"
    shell: "Shell variable assignments"
    s: "Short alias for shell"
    sh: "Alias for shell"
    lua: "Lua table literals"
    l: "Short alias for lua"
    ini: "INI configuration sections"
    i: "Short alias for ini"
}

# Input formats accepted by -p / --input-format (decodable formats; excludes output-only shell)
const YQ_INPUT_FORMATS = {
    auto: "Detect input format automatically from filename extension"
    a: "Short alias for auto"
    yaml: "YAML Ain't Markup Language"
    y: "Short alias for yaml"
    yml: "Alias for yaml"
    kyaml: "Kubernetes strict YAML subset"
    ky: "Short alias for kyaml"
    json: "JavaScript Object Notation"
    j: "Short alias for json"
    props: "Java .properties key=value format"
    p: "Short alias for props"
    properties: "Alias for props"
    csv: "Comma-Separated Values"
    c: "Short alias for csv"
    tsv: "Tab-Separated Values"
    t: "Short alias for tsv"
    xml: "Extensible Markup Language"
    x: "Short alias for xml"
    base64: "RFC 4648 standard Base64"
    base64url: "RFC 4648 URL-safe Base64"
    uri: "Percent-encoded URI text"
    toml: "Tom's Obvious, Minimal Language"
    hcl: "HashiCorp Configuration Language"
    h: "Short alias for hcl"
    tf: "Terraform HCL alias"
    lua: "Lua table literals"
    l: "Short alias for lua"
    ini: "INI configuration sections"
    i: "Short alias for ini"
}

# Modes for -f / --front-matter
const YQ_FRONT_MATTER = {
    extract: "Extract only the YAML front-matter content"
    process: "Apply expression to YAML front-matter and preserve remaining document body"
}

# Target shells for yq completion / shell-completion
const YQ_SHELLS = {
    bash: "Bash completion script"
    zsh: "Zsh completion script"
    fish: "Fish completion script"
    powershell: "PowerShell completion script"
}

# Persistent flags shared across root yq and all subcommands
type yq-persistent-flags = (
    --verbose(-v)                                    # Enable verbose debug logging
    --debug-node-info                                # Print internal AST node debugging info
    --output-format(-o): string@$YQ_OUTPUT_FORMATS   # Output format type
    --tojson(-j)                                     # Output as JSON (deprecated alias for -o=json)
    --input-format(-p): string@$YQ_INPUT_FORMATS     # Parse format for input
    --null-input(-n)                                 # Evaluate expression without reading input files
    --no-doc(-N)                                     # Do not print YAML document separators (---)
    --indent(-I): int                                # Set indentation width in spaces (default 2)
    --inplace(-i)                                    # Update the first input file in place
    --unwrapScalar(-r)[=]: bool                      # Unwrap scalar output without quotes or comments
    --nul-output(-0)                                 # Separate output values with NUL characters
    --prettyPrint(-P)                                # Pretty-print idiomatic YAML styles
    --exit-status(-e)                                # Exit non-zero when no matches, null, or false are output
    --colors(-C)                                     # Force colored output
    --no-colors(-M)                                  # Force monochrome output
    --front-matter(-f): string@$YQ_FRONT_MATTER      # Extract or process YAML front-matter on first file
    --expression: string                             # Explicitly set the yq expression string
    --from-file: path                                # Load yq expression from file
    --header-preprocess[=]: bool                     # Slurp header comments and separators before evaluation
    --yaml-fix-merge-anchor-to-spec                  # Fix YAML merge anchors (<<) to match the YAML specification
    --yaml-compact-seq-indent(-c)                    # Treat '- ' sequence marker as part of indentation
    --split-exp(-s): string                          # Write each result document to path computed by expression
    --split-exp-file: path                           # Read split-exp filename expression from file
    --string-interpolation[=]: bool                  # Toggle \(exp) string interpolation
    --xml-attribute-prefix: string                   # Prefix for XML attribute keys
    --xml-content-name: string                       # Field name for XML inner text content
    --xml-strict-mode                                # Enable strict Go encoding/xml parsing
    --xml-keep-namespace                             # Preserve XML namespaces on parsed attributes
    --xml-raw-token                                  # Use xml.Decoder.RawToken without namespace translation
    --xml-proc-inst-prefix: string                   # Prefix for XML processing instructions
    --xml-directive-name: string                     # Field name for XML directives
    --xml-skip-proc-inst                             # Skip XML processing instructions
    --xml-skip-directives                            # Skip XML directives
    --csv-auto-parse[=]: bool                        # Automatically parse CSV cells as YAML/JSON values
    --csv-separator: string                          # Single-character CSV field separator
    --tsv-auto-parse[=]: bool                        # Automatically parse TSV cells as YAML/JSON values
    --lua-prefix: string                             # Prefix written before Lua output
    --lua-suffix: string                             # Suffix written after Lua output
    --lua-unquoted                                   # Emit unquoted Lua identifier keys
    --lua-globals                                    # Emit top-level keys as Lua globals
    --ini-preserve-quotes                            # Preserve surrounding quotes on INI values
    --ini-key-value-delimiters: string               # Delimiter characters separating INI keys and values
    --properties-separator: string                   # Separator placed between .properties keys and values
    --properties-array-brackets                      # Format array paths with [index] brackets
    --shell-key-separator: string                    # Separator used when flattening shell variable names
    --security-force-never-escape-shell-output       # Never quote or escape shell output values
    --security-disable-env-ops                       # Disable env/strenv operations in expressions
    --security-disable-file-ops                      # Disable file loading operations in expressions
    --security-enable-system-operator                # Enable system() external command operator
    --security-allow-write-any-path                  # Allow --split-exp to write outside current directory
)

# Print yq version or help
@example "Output a YAML file, in pretty-print format (v3)" "yq read <path_to_file_yaml> -C"
@example "Output the first element in a YAML file that contains only an array (v3)" "yq read <path_to_file_yaml> '[0]'"
@example "Set (or overwrite) a key to a value in a file (v3)" "yq write -i <path_to_file_yaml> '<key>' '<value>'"
@example "Merge two files and print to `stdout` (v3)" "yq merge <path_to_file1_yaml> <path_to_file2_yaml> -C"
@example "Read spec.template node from example.yml" "yq r example.yml spec.template"
@example "Print the path" 'yq r --printMode p "a.thing*.*"'
@example "Print the path and value" 'yq r --printMode pv "a.thing*.*"'
@example "Print the length of a list" "yq r sample.yml --length animals"
@example "Read with conditions" "yq r sample.yml spec.metadata[name==myapp]"
@example "Collect results into an array" "yq r sample.yaml --collect a.*.animal"
@example "Read from the 2nd document" "yq r -d1 sample.yaml b.c"
@example "Validate a document" "yq v valid.yaml"
@example "Compare documents" "yq compare data1.yaml data2.yaml"
@example "Write b.c value with 'cat'" "yq w sample.yaml b.c cat"
@example "Delete b.c node in place from sample.yaml" "yq d -i sample.yaml b.c"
@example "Merge documents" "yq merge data1.yaml data2.yaml"
export extern yq [
    (
        --help(-h)                                   # Show command help
        | --version(-V)                              # Print version information and quit
    )
]

# Portable command-line YAML, JSON, XML, CSV, TOML, and INI data processor (default eval sequence)
@global [
    --verbose --debug-node-info --output-format --tojson --input-format --null-input --no-doc
    --indent --inplace --unwrapScalar --nul-output --prettyPrint --exit-status --colors --no-colors
    --front-matter --expression --from-file --header-preprocess --yaml-fix-merge-anchor-to-spec
    --yaml-compact-seq-indent --split-exp --split-exp-file --string-interpolation
    --xml-attribute-prefix --xml-content-name --xml-strict-mode --xml-keep-namespace --xml-raw-token
    --xml-proc-inst-prefix --xml-directive-name --xml-skip-proc-inst --xml-skip-directives
    --csv-auto-parse --csv-separator --tsv-auto-parse --lua-prefix --lua-suffix --lua-unquoted
    --lua-globals --ini-preserve-quotes --ini-key-value-delimiters --properties-separator
    --properties-array-brackets --shell-key-separator --security-force-never-escape-shell-output
    --security-disable-env-ops --security-disable-file-ops --security-enable-system-operator
    --security-allow-write-any-path
]
@at-most-one [--colors --no-colors]
@at-most-one [--inplace --split-exp --split-exp-file]
@at-most-one [--inplace --null-input]
export extern yq [
    ...yq-persistent-flags
    (expression: string, ...files: path)?            # Optional expression followed by input data files
]

# Apply expression to each document in each file in sequence
@at-most-one [--colors --no-colors]
@at-most-one [--inplace --split-exp --split-exp-file]
@at-most-one [--inplace --null-input]
@example "Output a YAML file, in pretty-print format (v4+)" "yq eval <path_to_file_yaml>"
@example "Output the first element in a YAML file that contains only an array (v4+)" "yq eval '.[0]' <path_to_file_yaml>"
@example "Set (or overwrite) a key to a value in a file (v4+)" r#'yq eval '.<key> = "<value>"' -i <path_to_file_yaml>'#
@example "Select a specific field from a YAML file" "yq e '.path.to.field' file.yaml"
@example "Select a specific field from a YAML file and output in JSON" "yq e -j '.path.to.field' file.yaml"
@example "Update a field's value in a YAML file" r#'yq e '.path.to.field = "new value"' file.yaml -i'#
@example "Delete a field from a YAML file" "yq e 'del(.path.to.field)' file.yaml -i"
@example "Convert YAML to JSON" "yq e -o=json . file.yaml"
@example "Convert JSON to YAML" "yq e -o=yaml '.' file.json"
@example "Transpose YAML into environment variables" r#'yq e -o=props . file.yaml | sed 's/\'/\\\'/' | envsubst'#
@example "Display the structure of the YAML file (keys only)" "yq e 'keys' file.yaml"
@example "Checking existence of a key in a YAML file" r#'yq e 'has("key")' file.yaml'#
export extern "yq eval(e)" [
    --help(-h)                                       # Show command help
    (expression: string, ...files: path)?            # Optional expression followed by input data files
]

# Load all documents of all files and run expression once across all of them
@at-most-one [--colors --no-colors]
@at-most-one [--inplace --split-exp --split-exp-file]
@at-most-one [--inplace --null-input]
@example "Merge two files and print to `stdout` (v4+)" r#'yq eval-all 'select(filename == "<path_to_file1_yaml>") * select(filename == "<path_to_file2_yaml>")' <path_to_file1_yaml> <path_to_file2_yaml>'#
@example "Merge two YAML files" "yq eval-all 'select(fileIndex == 0) * select(fileIndex == 1)' file1.yaml file2.yaml"
@example "Use multi-document processing to apply filter to each document separately" "yq ea '.[] | .key' file.yaml"
export extern "yq eval-all(ea)" [
    --help(-h)                                       # Show command help
    (expression: string, ...files: path)?            # Optional expression followed by input data files
]

# Generate shell autocompletion script
@example "Shell completion" "yq shell-completion"
export extern "yq completion(shell-completion)" [
    --help(-h)                                       # Show command help
    shell: string@$YQ_SHELLS                         # Target shell
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
# Some examples are from cheat.sheets (https://github.com/chubin/cheat.sheets), under the MIT license.
