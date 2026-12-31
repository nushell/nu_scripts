# Completions for jq (https://github.com/jqlang/jq), from src/main.c.

# Common input, formatting, module, and variable-binding flags shared across jq filter readings
type jq-common-flags = (
    --null-input(-n)                             # Use null as the single input value
    --raw-input(-R)                              # Read each line as string instead of JSON
    --slurp(-s)                                  # Read all inputs into an array as the single input value
    --compact-output(-c)                         # Compact instead of pretty-printed output
    --raw-output(-r)                             # Output strings without escapes and quotes
    --raw-output0                                # Implies -r and outputs NUL after each output
    --join-output(-j)                            # Implies -r and outputs without newline after each output
    --ascii-output(-a)                           # Escape non-ASCII characters in string output
    --sort-keys(-S)                              # Sort keys of each object on output
    (
        --color-output(-C)                       # Colorize JSON output
        | --monochrome-output(-M)                # Disable colored output
    )?
    (
        --tab                                    # Use tabs for indentation
        | --indent: int@[-1 0 1 2 3 4 5 6 7]     # Number of spaces per indentation level (-1 to 7)
    )?
    --unbuffered                                 # Flush output stream after each output
    --stream                                     # Parse input in streaming fashion
    --stream-errors                              # Implies --stream and reports parse errors as arrays
    --seq                                        # Use application/json-seq record separators
    --library-path(-L)*: directory               # Search jq modules from directory
    --arg*: (name: string, value: string)        # Bind $name to string value
    --argjson*: (name: string, json: string)     # Bind $name to parsed JSON value
    --slurpfile*: (name: string, file: path)     # Bind $name to array of JSON values from file
    --rawfile*: (name: string, file: path)       # Bind $name to raw string contents of file
    --exit-status(-e)                            # Set exit status based on output value
    --binary(-b)                                 # Open streams in binary mode
    --debug-dump-disasm                          # Dump compiled filter bytecode disassembly
    --debug-trace[=]: string@[all]               # Trace filter execution (or --debug-trace=all)
)

# Show jq version, help, or build configuration
@example "Execute a specific expression only using the `jq` binary (print a colored and formatted JSON output)" "jq '.' <path_to_file_json>"
@example "Output all elements from arrays (or all key-value pairs from objects) in a JSON file" "jq .[]"
@example "Use jq to pretty-print JSON" "jq '.' file.json"
@example "Filter JSON object by extracting a specific field" "jq '.fieldName' file.json"
@example "Filter JSON array to extract specific element by index" "jq '.[index]' file.json"
@example "Select multiple fields from JSON" "jq '{field1: .field1, field2: .field2}' file.json"
@example "Use jq to count the number of elements in an array" "jq '.arrayName | length' file.json"
@example "Apply a function to each element in a JSON array" "jq '.arrayName[] | .fieldName' file.json"
@example "Use jq to filter JSON objects by condition" r#'jq 'select(.fieldName == "value")' file.json'#
@example "Modify JSON field value" r#'jq '.fieldName = "newValue"' file.json'#
@example "Combine operations and select elements from different levels" "jq '.[] | {id: .id, name: .info.name}' file.json"
@example "Query nested JSON data" "jq '.outerField.innerField' file.json"
@example "Concatenate fields" r#'jq '.field1 + " " + .field2' file.json'#
@example "Group by a particular field" "jq 'group_by(.fieldName)' file.json"
@example "Sort JSON objects by field" "jq 'sort_by(.fieldName)' file.json"
@example "Use jq to find unique values" "jq 'unique' file.json"
@example "Print keys and values of a JSON object" r#'jq 'to_entries | .[] | "\(.key): \(.value)"' file.json'#
@example "Output compact JSON without whitespace" "jq -c '.' file.json"
@example "Use jq to delete a field" "jq 'del(.fieldName)' file.json"
@example "Combine data from two JSON files" "jq -s '.[0] + .[1]' file1.json file2.json"
@example "Read JSON objects from a file into an array, and output it (inverse of jq .[])" "jq --slurp"
@example "Output the first element in a JSON file" "jq .[0]"
@example "Output the value of a given key of the first element in a JSON file" "jq .[0].key_name"
@example "Output the value of a given key of each element in a JSON file" "jq 'map(.key_name)'"
@example "Extract as stream of values instead of a list" "jq '.[] | .foo'"
@example "Slicing" "jq '.[1:2]'"
@example "Dictionary subset shorthand" "jq 'map({ a, b })'"
@example "Converting arbitrary data to json" "jq -r '(map(keys) | add | unique | sort) as $cols  | .[] as $row | $cols | map($row[.]) | @csv'"
@example "Filter a list of objects" r#'jq 'map(select(.name == "foo"))''#
@example "Add + 1 to all items" "jq 'map(.+1)'"
@example "Delete 2 items" "jq 'del(.[1, 2])'"
@example "Concatenate arrays" "jq 'add'"
@example "Flatten an array" "jq 'flatten'"
@example "Create a range of numbers" "jq '[range(2;4)]'"
@example "Display the type of each item" "jq 'map(type)'"
@example "Sort an array of basic type" "jq 'sort'"
@example "Sort an array of objects" "jq 'sort_by(.foo)'"
@example "Sort lines of a file" "jq --slurp '. | sort | .[]'"
@example "Group by a key - opposite to flatten" "jq 'group_by(.foo)'"
@example "Minimum value of an array" "jq 'min'"
@example "Remove duplicates" "jq 'unique'"
@example "Or" "jq 'unique_by(.foo)'"
@example "Or" "jq 'unique_by(length)'"
@example "Reverse an array" "jq 'reverse'"
@example "Create proper JSON from a shell script and properly escape variables" r#'jq -n --arg foobaz "$FOOBAZ" '{"foobaz":$foobaz}''#
@example "Parsing json" "jq 'with_entries(.value |= fromjson)' --sort-keys"
@example "Serializing json" "jq 'with_entries(.value |= tojson)' --sort-keys"
@example "Converting to csv" "jq '.[] | [.foo, .bar] | @csv' -r"
@example "Pretty print the json" 'jq "." < filename.json'
@example 'Access the value at key "foo"' "jq '.foo'"
@example "Access first list item" "jq '.[0]'"
@example "To slice and dice" "jq '.[2:4]'"
@example "To slice and dice" "jq '.[:3]'"
@example "To slice and dice" "jq '.[-2:]'"
@example "To extract all keys from json" "jq keys"
@example "To sort by a key" "jq '.foo | sort_by(.bar)'"
@example "To count elements" "jq '.foo | length'"
@example "Print only selected fields" "jq '.foo[] | {field_1,field_2}'"
@example "Print selected fields as text instead of json" r#'jq '.foo[] | {field_1,field_2} | join(" ")''#
@example "Only print records where given field matches a value" r#'jq '.foo[] | select(.field_1 == "value_1")''#
export extern jq [
    (
        --help(-h)                               # Show command help
        | --version(-V)                          # Show jq version
        | --build-configuration                  # Show jq build configuration
    )
]

# Run the jq test suite
export extern jq [
    --library-path(-L)*: directory               # Search jq modules from directory
    --debug-dump-disasm                          # Dump compiled filter bytecode disassembly
    --debug-trace[=]: string@[all]               # Trace filter execution (or --debug-trace=all)
    (--run-tests)                                # Run jq test suite files
    ...tests: path                               # Test suite files to run
]

# Command-line JSON processor (inline filter over JSON files, or default '.' filter on piped stdin)
export extern jq [
    ...jq-common-flags
    (filter: string, ...files: path)?            # Optional jq filter followed by input JSON files
]

# Command-line JSON processor (filter loaded from file over JSON files)
export extern jq [
    ...jq-common-flags
    (--from-file(-f))                            # Load jq filter from file
    filter_file: path                            # Path to jq filter script
    ...files: path                               # Input JSON files
]

# Command-line JSON processor (inline filter with trailing positional string/JSON arguments)
export extern jq [
    ...jq-common-flags
    (
        --args                                   # Consume remaining arguments as positional strings ($ARGS.positional)
        | --jsonargs                             # Consume remaining arguments as positional JSON values ($ARGS.positional)
    )
    filter: string                               # jq filter expression
    ...values: string                            # Positional string or JSON values for $ARGS.positional
]

# Command-line JSON processor (filter file with trailing positional string/JSON arguments)
export extern jq [
    ...jq-common-flags
    (--from-file(-f))                            # Load jq filter from file
    (
        --args                                   # Consume remaining arguments as positional strings ($ARGS.positional)
        | --jsonargs                             # Consume remaining arguments as positional JSON values ($ARGS.positional)
    )
    filter_file: path                            # Path to jq filter script
    ...values: string                            # Positional string or JSON values for $ARGS.positional
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
# Some examples are from cheat.sheets (https://github.com/chubin/cheat.sheets), under the MIT license.
