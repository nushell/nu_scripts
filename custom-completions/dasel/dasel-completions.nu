# Completions for dasel v3 (https://github.com/TomWright/dasel), from internal/cli/ and parsing/.

# Input formats registered in dasel v3 (parsing.RegisteredReaders)
const DASEL_READ_FORMATS = {
    csv: "Comma-Separated Values"
    dasel: "Dasel expression literal format"
    hcl: "HashiCorp Configuration Language"
    ini: "INI configuration sections"
    json: "JavaScript Object Notation"
    kdl: "KDL Document Language"
    toml: "Tom's Obvious, Minimal Language"
    xml: "Extensible Markup Language"
    yaml: "YAML Ain't Markup Language"
}

# Output formats registered in dasel v3 (parsing.RegisteredWriters)
const DASEL_WRITE_FORMATS = {
    csv: "Comma-Separated Values"
    hcl: "HashiCorp Configuration Language"
    ini: "INI configuration sections"
    json: "JavaScript Object Notation"
    kdl: "KDL Document Language"
    plain: "Plain unquoted scalar/line output"
    toml: "Tom's Obvious, Minimal Language"
    xml: "Extensible Markup Language"
    yaml: "YAML Ain't Markup Language"
}

# Target shells for dasel completion
const DASEL_SHELLS = {
    bash: "Bash completion script"
    zsh: "Zsh completion script"
    fish: "Fish completion script"
    powershell: "PowerShell completion script"
}

# Variable binding syntax: name=value, name=format:value, or name=[format:]file:path
type dasel-var = [
    name: text
    "="
    (format: string@$DASEL_READ_FORMATS ":")?
    ("file:" file: path | value: string)
]

# Reader extension options (--read-flag)
type dasel-read-ext = ["csv-delimiter=" delim: string] | ["xml-mode=" mode: string@[structured]] | ["hcl-block-format=" fmt: string@[array]]

# Writer extension options (--write-flag)
type dasel-write-ext = ["csv-delimiter=" delim: string] | ["json-escape=" esc: string@[html]] | ["kdl-version=" ver: string@[1 2]]

# Combined read/write extension options (--rw-flag)
type dasel-rw-ext = ["csv-delimiter=" delim: string] | ["xml-mode=" mode: string@[structured]] | ["hcl-block-format=" fmt: string@[array]] | ["json-escape=" esc: string@[html]] | ["kdl-version=" ver: string@[1 2]]

# Shared flags between root dasel, dasel query, and dasel interactive
type dasel-io-flags = (
    --in(-i): string@$DASEL_READ_FORMATS        # Format of the input data
    --out(-o): string@$DASEL_WRITE_FORMATS      # Format of the output data
    --var*: dasel-var                           # Bind query variable (foo=bar or foo=json:file:./a.json)
    --rw-flag*: dasel-rw-ext                    # Reader and writer format option (e.g. csv-delimiter=;)
    --read-flag*: dasel-read-ext                # Reader format option (e.g. xml-mode=structured)
    --write-flag*: dasel-write-ext              # Writer format option (e.g. kdl-version=2)
    --config(-c): path                          # Path to dasel config file (default ~/dasel.yaml)
    --help(-h)                                  # Show context-sensitive help
)

# Query and modify JSON, YAML, TOML, XML, CSV, INI, HCL, and KDL data structures
@example "Retrieve a value from a JSON file" "dasel select -f data.json -p json -r string .path.to.value"
@example "Update a value in a YAML file" 'dasel put string -f data.yaml -p yaml .path.to.value "newValue"'
@example "Convert a JSON file to YAML" "dasel convert -f data.json -p json -t yaml"
@example "Query nested data in a TOML file" "dasel select -f data.toml -p toml .section.key"
@example "Delete a key from a JSON file" "dasel delete -f data.json -p json .path.to.remove"
@example "Extract a specific list item from an XML file" "dasel select -f data.xml -p xml .parent.child[0]"
export extern dasel [
    ...dasel-io-flags
    --root                                      # Return the modified root value
    --compact                                   # Output in compact mode without indentation or newlines
    --unstable                                  # Allow access to unstable selector features
    --it                                        # Run query in interactive TUI mode
    query?: string                              # Dasel query expression to execute
]

# Execute a dasel query against input data or variables
export extern "dasel query" [
    ...dasel-io-flags
    --root                                      # Return the modified root value
    --compact                                   # Output in compact mode without indentation or newlines
    --unstable                                  # Allow access to unstable selector features
    --it                                        # Run query in interactive TUI mode
    query?: string                              # Dasel query expression to execute
]

# Start an interactive terminal query session
export extern "dasel interactive" [
    ...dasel-io-flags
    query?: string                              # Initial dasel query expression
]

# Print the dasel version
export extern "dasel version" [
    --help(-h)                                  # Show context-sensitive help
]

# Generate shell completion script
export extern "dasel completion" [
    --help(-h)                                  # Show context-sensitive help
    shell: string@$DASEL_SHELLS                 # Target shell
]

# Generate roff man page on standard output
export extern "dasel man" [
    --help(-h)                                  # Show context-sensitive help
]

# Some examples are from cheat.sheets (https://github.com/chubin/cheat.sheets), under the MIT license.
