# Completions for Simon Willison's `llm` CLI, written in the completion language.
#
# Templates, model aliases and extra OpenAI endpoints come from llm's user directory. Key names are
# the usual ones: completion reads no keys and runs nothing.
# Load with `use llm-completions.nu *`.

const LLM_COMMON_MODELS = {
    "4o": "OpenAI GPT-4o"
    "4o-mini": "OpenAI GPT-4o mini"
    "gpt-4.1": "OpenAI GPT-4.1"
    "gpt-4.1-mini": "OpenAI GPT-4.1 mini"
    "gpt-4.1-nano": "OpenAI GPT-4.1 nano"
    "o1": "OpenAI o1 reasoning model"
    "o3": "OpenAI o3 reasoning model"
    "o3-mini": "OpenAI o3-mini reasoning model"
    "o4-mini": "OpenAI o4-mini reasoning model"
    "claude-sonnet-4-6": "Anthropic Claude Sonnet 4.6"
    "claude-opus-4-7": "Anthropic Claude Opus 4.7"
    "claude-haiku-4-5": "Anthropic Claude Haiku 4.5"
    "gemini-2.5-pro": "Google Gemini 2.5 Pro"
    "gemini-2.5-flash": "Google Gemini 2.5 Flash"
}

const LLM_COMMON_EMBED_MODELS = {
    "3-small": "OpenAI text-embedding-3-small"
    "3-large": "OpenAI text-embedding-3-large"
    "ada-002": "OpenAI text-embedding-ada-002"
}

const LLM_MIMETYPES = {
    "image/png": "PNG image"
    "image/jpeg": "JPEG image"
    "image/webp": "WebP image"
    "image/gif": "GIF image"
    "application/pdf": "PDF document"
    "audio/wav": "WAV audio"
    "audio/mpeg": "MP3 audio"
    "text/plain": "Plain text"
}

const LLM_EMBED_OUTPUT_FORMATS = {
    json: "JSON array of floats"
    blob: "Raw little-endian binary float32 blob"
    base64: "Base64-encoded binary float32 vector"
    hex: "Hex-encoded binary float32 vector"
}

const LLM_EMBED_INPUT_FORMATS = {
    json: "JSON array of objects"
    csv: "Comma-separated values"
    tsv: "Tab-separated values"
    nl: "Newline-delimited JSON objects"
}

const LLM_PLUGIN_HOOKS = {
    register_commands: "Add CLI subcommands"
    register_models: "Register chat/completion models"
    register_embedding_models: "Register embedding models"
    register_template_loaders: "Register template loaders"
    register_fragment_loaders: "Register fragment loaders"
    register_tools: "Register callable LLM tools"
}

# Resolve the io.datasette.llm user directory ($LLM_USER_PATH or platform config path).
def llm-user-dir []: nothing -> path {
    if ($env.LLM_USER_PATH? | is-not-empty) {
        $env.LLM_USER_PATH | path expand
    } else if $nu.os-info.name == "macos" {
        $nu.home-dir | path join "Library" "Application Support" "io.datasette.llm"
    } else if $nu.os-info.name == "windows" {
        ($env.APPDATA? | default ($nu.home-dir | path join "AppData" "Roaming")) | path join "io.datasette.llm"
    } else {
        ($env.XDG_CONFIG_HOME? | default ($nu.home-dir | path join ".config")) | path join "io.datasette.llm"
    }
}

# Saved prompt templates from <user_dir>/templates/*.yaml.
@refresh 5sec
export def llm-templates []: nothing -> table<name: string, description: string> {
    let dir = (llm-user-dir | path join "templates")
    try {
        %ls ($dir | path join "*.yaml" | into glob)
        | each {|f|
            let stem = ($f.name | path parse | get stem)
            {name: $stem, description: $"Saved template (($f.name | path basename))"}
        }
    } catch { [] }
}

# User-configured model aliases from <user_dir>/aliases.json.
@refresh 5sec
export def llm-aliases []: nothing -> table<alias: string, description: string> {
    let file = (llm-user-dir | path join "aliases.json")
    try {
        open $file
        | items {|k, target| {alias: $k, description: $"Alias for ($target)"} }
    } catch { [] }
}

# Combined model aliases (user aliases.json + extra-openai-models.yaml + well-known model IDs).
@refresh 5sec
export def llm-models []: nothing -> table<name: string, description: string> {
    let user_aliases = (llm-aliases | each {|r| {name: $r.alias, description: $r.description} })
    let extra = try {
        open (llm-user-dir | path join "extra-openai-models.yaml")
        | each {|m|
            let id = ($m.model_id? | default ($m.model_name? | default ""))
            {name: $id, description: $"Custom OpenAI model ($m.model_name? | default $id)"}
        }
        | where name != ""
    } catch { [] }
    let builtins = ($LLM_COMMON_MODELS | transpose name description)
    $user_aliases ++ $extra ++ $builtins | uniq-by name
}

# The usual key names; keys.json holds the keys themselves, so it isn't read.
const LLM_KEYS = {
    openai: "OpenAI API key"
    anthropic: "Anthropic API key"
    gemini: "Google Gemini API key"
    openrouter: "OpenRouter API key"
    groq: "Groq API key"
}

# Extra OpenAI endpoint model IDs from <user_dir>/extra-openai-models.yaml.
@refresh 5sec
export def llm-extra-openai-models []: nothing -> table<id: string, description: string> {
    try {
        open (llm-user-dir | path join "extra-openai-models.yaml")
        | each {|m|
            let id = ($m.model_id? | default ($m.model_name? | default ""))
            {id: $id, description: ($m.api_base? | default "extra-openai-models.yaml")}
        }
        | where id != ""
    } catch { [] }
}

# Open MIME type offering common media types and accepting arbitrary custom types.
type llm-mimetype = [string@$LLM_MIMETYPES] | [string]
type llm-embed-id = [string@$LLM_COMMON_EMBED_MODELS] | [string]

# Tool-calling options shared across `prompt`, `chat` and `openai endpoint prompt`.
type llm-tool-flags = (
    --tool(-T)*: string             # Name of a registered tool to expose to the model
    --functions*: string            # Python code block or file path defining tool functions
    --tools-debug(--td)             # Show full details of tool executions
    --tools-approve(--ta)           # Manually approve every tool execution
    --chain-limit(--cl): int        # Maximum number of chained tool calls (0 for unlimited)
)

# Prompt execution flags shared by default `llm` and `llm prompt`.
type llm-prompt-flags = (
    ...llm-tool-flags
    --system(-s): string                                                # System prompt to use
    --model(-m): string@llm-models.name                        # Model ID or alias to run
    --database(-d): path                                                # Path to SQLite log database
    --query(-q)*: string                                                # Use the first model matching these search strings
    --attachment(-a)*: path                                             # Attachment file path, URL, or `-` for stdin
    --attachment-type(--at)*: (source: path, mimetype: llm-mimetype)    # Attachment with explicit MIME type
    --option(-o)*: (key: string, value: string)                         # Key/value option passed to the model
    --options                                                           # Show supported options for the selected model
    --schema: string                                                    # Schema DSL, JSON Schema string, file path or ID
    --schema-multi: string                                              # Schema for extracting multiple structured items
    --fragment(-f)*: path                                               # Fragment (alias, URL, hash or file path) for user prompt
    --system-fragment(--sf)*: path                                      # Fragment to add to the system prompt
    --template(-t)*: string@llm-templates.name                 # Saved prompt template to apply (repeatable)
    --param(-p)*: (key: string, value: string)                          # Template parameter key and value
    --no-stream                                                         # Disable streaming output
    --no-log(-n)                                                        # Do not log this prompt to the database
    --log                                                               # Force logging prompt and response to the database
    --hide-reasoning(-R)                                                # Hide model reasoning blocks
    --continue(-c)                                                      # Continue the most recent conversation
    --conversation(--cid): string                                       # Continue a specific conversation ID
    --key: string@$LLM_KEYS | string                                # Stored key alias or raw API key
    --save: string                                                      # Save these prompt settings under a template name
    --async                                                             # Execute the prompt via the async model interface
    --usage(-u)                                                         # Display token usage statistics
    --extract(-x)                                                       # Extract only the first fenced code block
    --extract-last(--xl)                                                # Extract only the last fenced code block
    --json                                                              # Output response in llm logs JSON format
)

# Log listing flags shared by `llm logs` and `llm logs list`.
type llm-logs-list-flags = (
    --count(-n): int                                    # Number of log entries to return (0 for all)
    --path(-p): path                                    # Hidden alias for --database
    --database(-d): path                                # Path to SQLite log database
    --model(-m): string@llm-models.name        # Filter logs by model ID or alias
    --query(-q): string                                 # Full-text search string across logs
    --fragment(-f)*: string                             # Filter logs that used these fragments
    --tool(-T)*: string                                 # Filter logs invoking specific tools
    --tools                                             # Filter logs invoking any tool
    --schema: string                                    # Filter logs produced with this schema
    --schema-multi: string                              # Filter logs produced with this multi-item schema
    --latest(-l)                                        # Order search matches by most recent instead of rank
    --data                                              # Output newline-delimited JSON schema payloads
    --data-array                                        # Output JSON array of schema payloads
    --data-key: string                                  # Extract JSON objects from this array field
    --data-ids                                          # Attach log row IDs to extracted JSON objects
    --truncate(-t)                                      # Truncate long prompt fields in output
    --short(-s)                                         # Compact YAML summary with truncated prompts
    --usage(-u)                                         # Include token usage metadata
    --response(-r)                                      # Output only the final response text
    --extract(-x)                                       # Extract the first fenced code block
    --extract-last(--xl)                                # Extract the last fenced code block
    --current(-c)                                       # Show entries from the most recent conversation
    --conversation(--cid): string                       # Show entries for a specific conversation ID
    --id-gt: string                                     # Only responses with ULID/ID greater than this
    --id-gte: string                                    # Only responses with ULID/ID greater than or equal to this
    --json                                              # Format output as JSON
    --expand(-e)                                        # Inline full fragment contents in output
)

# Model listing flags shared by `llm models` and `llm models list`.
type llm-models-list-flags = (
    --options                                           # Include option schemas supported by each model
    --async                                             # List async-capable models
    --schemas                                           # List models supporting structured JSON schemas
    --tools                                             # List models supporting tool calling
    --json                                              # Format model list as JSON
    --query(-q)*: string                                # Filter models matching all query terms
    --model(-m)*: string@llm-models.name       # Restrict output to specific model IDs
)

# Schema listing flags shared by `llm schemas` and `llm schemas list`.
type llm-schemas-list-flags = (
    --path(-p): path                                    # Hidden alias for --database
    --database(-d): path                                # Path to SQLite log database
    --query(-q)*: string                                # Filter schemas matching query terms
    --full                                              # Output full JSON Schema definitions
    --json                                              # Format output as a JSON array
    --nl                                                # Format output as newline-delimited JSON
)

# OpenAI ad-hoc endpoint prompt flags shared by `llm openai endpoint` and `llm openai endpoint prompt`.
type llm-openai-endpoint-prompt-flags = (
    ...llm-tool-flags
    --model(-m): string@llm-models.name                        # Model ID to request from the endpoint
    --system(-s): string                                                # System prompt to send
    --template(-t): string@llm-templates.name                  # Saved prompt template to apply
    --param(-p)*: (key: string, value: string)                          # Template parameter key and value
    --option(-o)*: (key: string, value: string)                         # Model option key and value
    --schema: string                                                    # Schema DSL, JSON Schema string, file path or ID
    --schema-multi: string                                              # JSON Schema for multiple results
    --attachment(-a)*: path                                             # Attachment path, URL, or `-`
    --attachment-type(--at)*: (source: path, mimetype: llm-mimetype)                      # Attachment with explicit MIME type
    --key: string@$LLM_KEYS | string                                # Stored key alias or raw API key
    --header(-H)*: (name: string, value: string)                        # Extra HTTP header name and value
    --responses                                                         # Use OpenAI Responses API instead of Chat Completions
    --chat                                                              # Launch an interactive chat session against the endpoint
    --models                                                            # List model IDs served by the endpoint and exit
    --no-stream                                                         # Disable streaming output
    --hide-reasoning(-R)                                                # Hide reasoning output blocks
)

# Access large language models from the command line (defaults to `llm prompt`).
@at-most-one [--log --no-log]
@at-most-one [--continue --conversation --cid]
@at-most-one [--extract --extract-last --xl]
@example "Run a prompt" 'llm "<Ten_fun_names_for_a_pet_pelican>"'
@example "Download and run a prompt against a model" 'llm -m <orca-mini-3b-gguf2-q4_0> "<What_is_the_capital_of_France>"'
@example "Create a system prompt and save it with a template name" "llm -s '<You_are_a_sentient_cheesecake>' --save <sentient_cheesecake>"
export extern llm [
    --help(-h)              # Show help message and exit
    --version               # Show llm version and exit
    ...llm-prompt-flags
    prompt?: string         # Prompt text to send to the model
]

# Execute a prompt against a large language model.
@at-most-one [--log --no-log]
@at-most-one [--continue --conversation --cid]
@at-most-one [--extract --extract-last --xl]
export extern "llm prompt" [
    --help(-h)              # Show help message and exit
    ...llm-prompt-flags
    prompt?: string         # Prompt text to send to the model
]

# Hold an ongoing interactive chat with a model.
@at-most-one [--continue --conversation]
@example "Have an interactive chat with a specific model using a specific template" "llm chat -m <chatgpt> -t <sentient_cheesecake>"
export extern "llm chat" [
    --help(-h)                                          # Show help message and exit
    ...llm-tool-flags
    --system(-s): string                                # System prompt for the chat session
    --model(-m): string@llm-models.name        # Model ID or alias to chat with
    --continue(-c)                                      # Resume the most recent conversation
    --conversation(--cid): string                       # Resume a specific conversation ID
    --fragment(-f)*: path                               # Initial user prompt fragment
    --system-fragment(--sf)*: path                      # System prompt fragment
    --template(-t): string@llm-templates.name  # Saved prompt template to apply
    --param(-p)*: (key: string, value: string)          # Template parameter key and value
    --option(-o)*: (key: string, value: string)         # Model option key and value
    --database(-d): path                                # Path to SQLite log database
    --no-stream                                         # Disable streaming output
    --hide-reasoning(-R)                                # Hide reasoning output blocks
    --usage(-u)                                         # Show token usage after each chat turn
    --key: string@$LLM_KEYS | string                # Stored key alias or raw API key
]

# Manage stored API keys for LLM providers (defaults to `list`).
export extern "llm keys" [
    --help(-h)                                          # Show help message and exit
]

# List names of all stored API keys.
export extern "llm keys list" [
    --help(-h)                                          # Show help message and exit
]

# Output the filesystem path to keys.json.
export extern "llm keys path" [
    --help(-h)                                          # Show help message and exit
]

# Output the value of a stored API key.
@example "Print the value of a stored key" "llm keys get <openai>"
export extern "llm keys get" [
    --help(-h)                                          # Show help message and exit
    name: string@$LLM_KEYS | string                 # Key name in keys.json
]

# Save an API key in keys.json.
@example "Save an API key for a model provider (prompts for the key)" "llm keys set <openai>"
@example "Set up an OpenAI API Key" "llm keys set openai"
export extern "llm keys set" [
    --help(-h)                                          # Show help message and exit
    --value: string                                     # API key value (prompts interactively if omitted)
    name: string@$LLM_KEYS | string                 # Key name to set
]

# Inspect logged prompts and responses (defaults to `list`).
export extern "llm logs" [
    --help(-h)                                          # Show help message and exit
    ...llm-logs-list-flags
]

# List logged prompts and responses from the SQLite database.
@example "Show the n most recent entries" "llm logs list -n <10>"
@example "Search logged prompts and responses for a query string" "llm logs list -q <query>"
export extern "llm logs list" [
    --help(-h)                                          # Show help message and exit
    ...llm-logs-list-flags
]

# Output the filesystem path to logs.db.
export extern "llm logs path" [
    --help(-h)                                          # Show help message and exit
]

# Show current logging status and database row counts.
export extern "llm logs status" [
    --help(-h)                                          # Show help message and exit
]

# Back up the logs SQLite database to a destination file.
@example "Back up the logs database to a file" "llm logs backup <path_to_backup_db>"
export extern "llm logs backup" [
    --help(-h)                                          # Show help message and exit
    path: path                                          # Destination backup file or directory
]

# Enable automatic database logging for all prompts.
export extern "llm logs on" [
    --help(-h)                                          # Show help message and exit
]

# Disable automatic database logging for prompts.
export extern "llm logs off" [
    --help(-h)                                          # Show help message and exit
]

# List and configure registered models (defaults to `list`).
export extern "llm models" [
    --help(-h)                                          # Show help message and exit
    ...llm-models-list-flags
]

# List registered models and their aliases.
@example "List models matching a query string" "llm models list -q <gpt>"
@example "List models that support tools" "llm models list --tools"
@example "List models along with their supported options" "llm models list --options"
export extern "llm models list" [
    --help(-h)                                          # Show help message and exit
    ...llm-models-list-flags
]

# Show or set the default chat model.
@example "Set the default model" "llm models default <model_id_or_alias>"
export extern "llm models default" [
    --help(-h)                                          # Show help message and exit
    model?: string@llm-models.name             # Model ID or alias to make default
]

# Manage persistent default options per model (defaults to `list`).
export extern "llm models options" [
    --help(-h)                                          # Show help message and exit
]

# List all stored default model options.
export extern "llm models options list" [
    --help(-h)                                          # Show help message and exit
]

# Show stored default options for a specific model.
export extern "llm models options show" [
    --help(-h)                                          # Show help message and exit
    model: string@llm-models.name              # Model ID or alias
]

# Set a persistent default option for a model.
export extern "llm models options set" [
    --help(-h)                                          # Show help message and exit
    model: string@llm-models.name              # Model ID or alias
    key: string                                         # Option name (e.g. temperature)
    value: string                                       # Option value
]

# Clear one or all stored default options for a model.
export extern "llm models options clear" [
    --help(-h)                                          # Show help message and exit
    model: string@llm-models.name              # Model ID or alias
    key?: string                                        # Specific option name to clear (clears all if omitted)
]

# Manage saved prompt templates (defaults to `list`).
export extern "llm templates" [
    --help(-h)                                          # Show help message and exit
]

# List available prompt templates.
export extern "llm templates list" [
    --help(-h)                                          # Show help message and exit
]

# Display the YAML contents of a saved template.
export extern "llm templates show" [
    --help(-h)                                          # Show help message and exit
    name: string@llm-templates.name            # Template name or loader prefix
]

# Edit a prompt template in $EDITOR.
export extern "llm templates edit" [
    --help(-h)                                          # Show help message and exit
    name: string@llm-templates.name            # Template name to create or edit
]

# Output the path to the templates directory.
export extern "llm templates path" [
    --help(-h)                                          # Show help message and exit
]

# List template loader plugins registered with llm.
export extern "llm templates loaders" [
    --help(-h)                                          # Show help message and exit
]

# Manage stored JSON schemas from logs.db (defaults to `list`).
export extern "llm schemas" [
    --help(-h)                                          # Show help message and exit
    ...llm-schemas-list-flags
]

# List stored JSON schemas.
export extern "llm schemas list" [
    --help(-h)                                          # Show help message and exit
    ...llm-schemas-list-flags
]

# Display a stored JSON schema by ID.
export extern "llm schemas show" [
    --help(-h)                                          # Show help message and exit
    --path(-p): path                                    # Hidden alias for --database
    --database(-d): path                                # Path to SQLite log database
    schema_id: string                                   # Schema hash/ID to inspect
]

# Convert llm's concise schema DSL into JSON Schema.
export extern "llm schemas dsl" [
    --help(-h)                                          # Show help message and exit
    --multi                                             # Wrap the generated object schema in an array
    input: string                                       # Concise schema DSL string
]

# Inspect registered LLM callable tools (defaults to `list`).
export extern "llm tools" [
    --help(-h)                                          # Show help message and exit
    --json                                              # Format output as JSON
    --model(-m): string@llm-models.name        # List tools supported by a model
    --functions*: string                                # Python code or file defining functions
    ...tool_defs: string                                # Optional tool names or specs to inspect
]

# List registered tools available to models.
export extern "llm tools list" [
    --help(-h)                                          # Show help message and exit
    --json                                              # Format output as JSON
    --model(-m): string@llm-models.name        # List tools supported by a model
    --functions*: string                                # Python code or file defining functions
    ...tool_defs: string                                # Optional tool names or specs to inspect
]

# Manage custom model aliases (defaults to `list`).
export extern "llm aliases" [
    --help(-h)                                          # Show help message and exit
    --json                                              # Format aliases as JSON
]

# List all configured model aliases.
export extern "llm aliases list" [
    --help(-h)                                          # Show help message and exit
    --json                                              # Format aliases as JSON
]

# Create or update a model alias.
export extern "llm aliases set" [
    --help(-h)                                          # Show help message and exit
    --query(-q)*: string                                # Bind alias to the first model matching query terms
    alias: string                                       # Alias name to define
    model_id?: string@llm-models.name          # Target model ID
]

# Remove a custom model alias.
export extern "llm aliases remove" [
    --help(-h)                                          # Show help message and exit
    alias: string@llm-aliases.alias            # Alias name to remove
]

# Output the path to aliases.json.
export extern "llm aliases path" [
    --help(-h)                                          # Show help message and exit
]

# Manage reusable prompt fragments (defaults to `list`).
export extern "llm fragments" [
    --help(-h)                                          # Show help message and exit
    --query(-q)*: string                                # Filter fragments matching query strings
    --aliases                                           # Show only fragments that have an alias
    --json                                              # Format output as JSON
]

# List stored fragments and aliases.
export extern "llm fragments list" [
    --help(-h)                                          # Show help message and exit
    --query(-q)*: string                                # Filter fragments matching query strings
    --aliases                                           # Show only fragments that have an alias
    --json                                              # Format output as JSON
]

# Assign an alias to a fragment file, URL or hash.
export extern "llm fragments set" [
    --help(-h)                                          # Show help message and exit
    alias: string                                       # Fragment alias name
    fragment: path                                      # File path, URL, or hash
]

# Show the full text content of a stored fragment.
export extern "llm fragments show" [
    --help(-h)                                          # Show help message and exit
    alias_or_hash: string                               # Fragment alias or content hash
]

# Remove a fragment alias.
export extern "llm fragments remove" [
    --help(-h)                                          # Show help message and exit
    alias: string                                       # Fragment alias to delete
]

# List registered fragment loader plugins.
export extern "llm fragments loaders" [
    --help(-h)                                          # Show help message and exit
]

# List installed llm plugins.
export extern "llm plugins" [
    --help(-h)                                          # Show help message and exit
    --all                                               # Include built-in default plugins
    --hook*: string@$LLM_PLUGIN_HOOKS | string          # Filter plugins implementing this hook
]

# Install llm plugins or Python packages into llm's environment.
@example "Install a plugin from PyPI" "llm install <plugin_name>"
@example "Upgrade a plugin to its latest version" "llm install -U <plugin_name>"
@example "Install a local plugin in editable mode" "llm install -e <path_to_plugin_directory>"
@example "Reinstall a plugin even if it is already up to date" "llm install --force-reinstall <plugin_name>"
@example "Include pre-release versions when installing a plugin" "llm install --pre <plugin_name>"
@example "Install packages from PyPI into the same environment as LLM" "llm install <package1> <package2>"
export extern "llm install" [
    --help(-h)                                          # Show help message and exit
    --upgrade(-U)                                       # Upgrade packages to the latest version
    --editable(-e): path                                # Install a local plugin project in editable mode
    --force-reinstall                                   # Reinstall packages even if already up to date
    --no-cache-dir                                      # Disable the pip download cache
    --pre                                               # Include pre-release and development versions
    ...packages: string                                 # PyPI package names, git URLs or wheel paths
]

# Uninstall Python packages from llm's environment.
export extern "llm uninstall" [
    --help(-h)                                          # Show help message and exit
    --yes(-y)                                           # Skip interactive confirmation
    ...packages: string                                 # Package names to uninstall
]

# Embed content and return or store the embedding vector.
export extern "llm embed" [
    --help(-h)                                          # Show help message and exit
    --input(-i): path                                   # File to read content from (`-` for stdin)
    --model(-m): llm-embed-id # Embedding model ID or alias
    --key: string@$LLM_KEYS | string                # Stored key alias or raw API key
    --store                                             # Store raw text alongside the vector in SQLite
    --database(-d): path                                # Path to embeddings SQLite database
    --content(-c): string                               # Literal text content to embed
    --binary                                            # Read input as binary bytes
    --attachment(-a)*: path                             # Attachment path or URL for multimodal embeddings
    --attachment-type(--at)*: (source: path, mimetype: llm-mimetype)      # Attachment with explicit MIME type
    --metadata: string                                  # JSON object metadata to store with the row
    --format(-f): string@$LLM_EMBED_OUTPUT_FORMATS      # Vector output serialization format
    collection?: string                                 # Collection name to store the vector in
    id?: string                                         # Document ID within the collection
]

# Store embeddings for multiple records or files in one batch.
export extern "llm embed-multi" [
    --help(-h)                                          # Show help message and exit
    --format: string@$LLM_EMBED_INPUT_FORMATS           # Structured input file format
    --files*: (dir: directory, pattern: string)         # Directory and glob pattern of files to embed
    --attachment(-a)*: path                             # Attachment path or URL
    --attachment-type(--at)*: (source: path, mimetype: llm-mimetype)      # Attachment with explicit MIME type
    --encoding*: string                                 # Text encodings to try when reading --files
    --binary                                            # Treat matched --files as binary inputs
    --sql: string                                       # SQL query returning id and text columns to embed
    --attach*: (alias: string, db: path)                # Attach an external SQLite database (alias, path)
    --batch-size: int                                   # Number of items per embedding batch call
    --prefix: string                                    # Prefix prepended to stored document IDs
    --model(-m): llm-embed-id # Embedding model ID or alias
    --key: string@$LLM_KEYS | string                # Stored key alias or raw API key
    --prepend: string                                   # String prepended to every text before embedding
    --store                                             # Store raw text alongside vectors in SQLite
    --database(-d): path                                # Path to embeddings SQLite database
    collection: string                                  # Target collection name
    input_path?: path                                   # JSON, CSV, TSV or NL-JSON input file (`-` for stdin)
]

# Find similar records in an embedding collection by ID or query content.
export extern "llm similar" [
    --help(-h)                                          # Show help message and exit
    --input(-i): path                                   # File to embed as the similarity query
    --content(-c): string                               # Text string to embed as the similarity query
    --binary                                            # Treat query input as binary bytes
    --attachment(-a)*: path                             # Multimodal query attachment
    --attachment-type(--at)*: (source: path, mimetype: llm-mimetype)      # Attachment with explicit MIME type
    --number(-n): int                                   # Number of nearest neighbors to return
    --plain(-p)                                         # Format output as plain text instead of JSON
    --database(-d): path                                # Path to embeddings SQLite database
    --prefix: string                                    # Restrict search to IDs starting with this prefix
    collection: string                                  # Embedding collection name to query
    id?: string                                         # Existing item ID to search neighbors around
]

# Inspect and configure embedding models (defaults to `list`).
export extern "llm embed-models" [
    --help(-h)                                          # Show help message and exit
    --query(-q)*: string                                # Filter embedding models matching query strings
]

# List registered embedding models.
export extern "llm embed-models list" [
    --help(-h)                                          # Show help message and exit
    --query(-q)*: string                                # Filter embedding models matching query strings
]

# Show or set the default embedding model.
export extern "llm embed-models default" [
    --help(-h)                                          # Show help message and exit
    --remove-default                                    # Clear the configured default embedding model
    model?: llm-embed-id    # Embedding model ID or alias
]

# View and manage embedding collections (defaults to `list`).
export extern "llm collections" [
    --help(-h)                                          # Show help message and exit
    --database(-d): path                                # Path to embeddings SQLite database
    --json                                              # Format collection list as JSON
]

# List embedding collections and entry counts.
export extern "llm collections list" [
    --help(-h)                                          # Show help message and exit
    --database(-d): path                                # Path to embeddings SQLite database
    --json                                              # Format collection list as JSON
]

# Output the path to embeddings.db.
export extern "llm collections path" [
    --help(-h)                                          # Show help message and exit
]

# Delete an embedding collection from the database.
export extern "llm collections delete" [
    --help(-h)                                          # Show help message and exit
    --database(-d): path                                # Path to embeddings SQLite database
    collection: string                                  # Collection name to delete
]

# Commands for working with OpenAI and OpenAI-compatible APIs.
export extern "llm openai" [
    --help(-h)                                          # Show help message and exit
]

# List models available from the live OpenAI API.
export extern "llm openai models" [
    --help(-h)                                          # Show help message and exit
    --json                                              # Format output as JSON
    --key: string@$LLM_KEYS | string                # OpenAI API key or stored key alias
]

# Query or register OpenAI-compatible HTTP endpoints (defaults to `prompt`).
export extern "llm openai endpoint" [
    --help(-h)                                          # Show help message and exit
    ...llm-openai-endpoint-prompt-flags
    url?: string                                        # OpenAI-compatible base URL
    prompt?: string                                     # Prompt text to send
]

# Run a prompt against an OpenAI-compatible endpoint URL.
export extern "llm openai endpoint prompt" [
    --help(-h)                                          # Show help message and exit
    ...llm-openai-endpoint-prompt-flags
    url: string                                         # OpenAI-compatible base URL
    prompt?: string                                     # Prompt text to send
]

# Save an OpenAI-compatible endpoint into extra-openai-models.yaml.
export extern "llm openai endpoint add" [
    --help(-h)                                          # Show help message and exit
    (--model(-m): string)                               # Remote model name expected by the API (required)
    --id: string                                        # Local model ID to register in llm
    --alias*: string                                    # Model alias (repeatable)
    --key: string@$LLM_KEYS | string                # Name of stored key in keys.json
    --header(-H)*: (name: string, value: string)        # Extra HTTP header name and value
    --responses                                         # Use the Responses API instead of Chat Completions
    --completion                                        # Use the legacy Completions API
    --supports-tools                                    # Declare tool-calling support
    --supports-schema                                   # Declare structured JSON Schema support
    --vision                                            # Declare image attachment support
    --audio                                             # Declare audio attachment support
    --reasoning                                         # Mark model as a reasoning model
    --service-tier                                      # Enable service_tier model option
    --no-stream                                         # Mark model as non-streaming
    --api-type: string                                  # Azure OpenAI api_type
    --api-version: string                               # Azure OpenAI api_version
    --api-engine: string                                # Azure OpenAI api_engine
    --replace                                           # Overwrite an existing entry with the same ID
    url: string                                         # OpenAI-compatible base URL
]

# List endpoints saved in extra-openai-models.yaml.
export extern "llm openai endpoint list" [
    --help(-h)                                          # Show help message and exit
    --json                                              # Format output as JSON
]

# Remove a saved endpoint from extra-openai-models.yaml.
export extern "llm openai endpoint remove" [
    --help(-h)                                          # Show help message and exit
    model_id: string@llm-extra-openai-models.id # Saved model ID to remove
]

# Output the path to extra-openai-models.yaml.
export extern "llm openai endpoint path" [
    --help(-h)                                          # Show help message and exit
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
