# Completions for Charmbracelet `mods` (LLM on the command line for pipelines),
# written in the completion language.
#
# APIs, models, roles and MCP servers come from mods.yml (names only), and `--api` narrows
# `--model`.
# Load with `use mods-completions.nu *`.

const MODS_THEMES = {
    charm: "Default Charm pink/indigo form theme"
    catppuccin: "Catppuccin pastel form theme"
    dracula: "Dracula dark purple form theme"
    base16: "Terminal ANSI Base16 form theme"
}

const MODS_FORMATS = {
    markdown: "Format response as Markdown without enclosing backticks"
    json: "Format response as JSON without enclosing backticks"
}

const MODS_DURATION_UNITS = {
    ns: "Nanoseconds"
    us: "Microseconds"
    ms: "Milliseconds"
    s: "Seconds"
    m: "Minutes"
    h: "Hours"
    d: "Days"
    w: "Weeks"
    mo: "Months"
    y: "Years"
}

const MODS_SHELLS = {
    bash: "Generate Bash completion script"
    fish: "Generate Fish completion script"
    powershell: "Generate PowerShell completion script"
    zsh: "Generate Zsh completion script"
}

const MODS_BUILTIN_MODELS = [
    [name api description];
    ["gpt-5" "openai" "OpenAI GPT-5 flagship model"]
    ["gpt-5-mini" "openai" "OpenAI GPT-5 mini"]
    ["gpt-5-nano" "openai" "OpenAI GPT-5 nano"]
    ["gpt-5-codex" "openai" "OpenAI GPT-5 Codex"]
    ["gpt-4o" "openai" "OpenAI GPT-4o"]
    ["gpt-4o-mini" "openai" "OpenAI GPT-4o mini"]
    ["4o" "openai" "Alias for OpenAI gpt-4o"]
    ["4o-mini" "openai" "Alias for OpenAI gpt-4o-mini"]
    ["o3" "openai" "OpenAI o3 reasoning model"]
    ["o3-pro" "openai" "OpenAI o3-pro reasoning model"]
    ["o3-mini" "openai" "OpenAI o3-mini reasoning model"]
    ["o1" "openai" "OpenAI o1 reasoning model"]
    ["claude-sonnet-4-20250514" "anthropic" "Anthropic Claude Sonnet 4"]
    ["sonnet-4" "anthropic" "Alias for Anthropic Claude Sonnet 4"]
    ["claude-opus-4-1-20250805" "anthropic" "Anthropic Claude Opus 4.1"]
    ["opus" "anthropic" "Alias for Anthropic Claude Opus 4.1"]
    ["claude-3-7-sonnet-latest" "anthropic" "Anthropic Claude 3.7 Sonnet"]
    ["haiku" "anthropic" "Alias for Anthropic Claude 3.5 Haiku"]
    ["gemini-2.0-flash-001" "google" "Google Gemini 2.0 Flash"]
    ["gemini-2.0-flash-lite" "google" "Google Gemini 2.0 Flash Lite"]
    ["gemini-1.5-pro-latest" "google" "Google Gemini 1.5 Pro"]
    ["gemini" "google" "Alias for Google Gemini Pro"]
    ["llama3.2:3b" "ollama" "Ollama Llama 3.2 3B"]
    ["llama3:70b" "ollama" "Ollama Llama 3 70B"]
    ["llama-3.3-70b-versatile" "groq" "Groq Llama 3.3 70B Versatile"]
    ["qwen-2.5-coder-32b" "groq" "Groq Qwen 2.5 Coder 32B"]
    ["deepseek-chat" "deepseek" "DeepSeek V3 Chat"]
    ["deepseek-reasoner" "deepseek" "DeepSeek R1 Reasoner"]
    ["r1" "deepseek" "Alias for DeepSeek R1 Reasoner"]
    ["mistral-large-latest" "mistral" "Mistral Large"]
    ["command-r-plus" "cohere" "Cohere Command R+"]
    ["llama-3.1-sonar-large-128k-online" "perplexity" "Perplexity Sonar Large Online"]
    ["llama3.1-70b" "cerebras" "Cerebras Llama 3.1 70B"]
    ["DeepSeek-R1" "sambanova" "SambaNova DeepSeek R1"]
    ["ggml-gpt4all-j" "localai" "LocalAI GPT4All-J"]
    ["openai/gpt-4.1" "github-models" "GitHub Models OpenAI GPT-4.1"]
    ["xai/grok-3" "github-models" "GitHub Models xAI Grok 3"]
    ["gpt-4" "azure" "Azure OpenAI GPT-4"]
    ["openchat/openchat-3.5-1210" "runpod" "RunPod OpenChat 3.5"]
]

# Resolve path to mods.yml ($MODS_CONFIG_FILE, XDG config, or platform default).
def mods-config-file []: nothing -> path {
    if ($env.MODS_CONFIG_FILE? | is-not-empty) {
        $env.MODS_CONFIG_FILE | path expand
    } else if $nu.os-info.name == "macos" {
        let xdg = (($env.XDG_CONFIG_HOME? | default ($nu.home-dir | path join ".config")) | path join "mods" "mods.yml")
        if ($xdg | path exists) {
            $xdg
        } else {
            $nu.home-dir | path join "Library" "Application Support" "mods" "mods.yml"
        }
    } else if $nu.os-info.name == "windows" {
        ($env.LOCALAPPDATA? | default ($nu.home-dir | path join "AppData" "Local")) | path join "mods" "mods.yml"
    } else {
        ($env.XDG_CONFIG_HOME? | default ($nu.home-dir | path join ".config")) | path join "mods" "mods.yml"
    }
}

# Models and APIs from mods.yml merged with built-in template APIs (joins `--api` and `--model`).
@refresh 5sec
export def mods-models []: nothing -> table<name: string, api: string, description: string> {
    let custom = try {
        let cfg = (open (mods-config-file))
        $cfg.apis? | default {}
        | items {|api_name, api_cfg|
            $api_cfg.models? | default {}
            | items {|model_name, model_cfg|
                let primary = [{name: $model_name, api: $api_name, description: $"($api_name) model"}]
                let aliases = ($model_cfg.aliases? | default [] | each {|al|
                    {name: ($al | into string), api: $api_name, description: $"($api_name) alias for ($model_name)"}
                })
                $primary ++ $aliases
            }
            | flatten
        }
        | flatten
    } catch { [] }
    $custom ++ $MODS_BUILTIN_MODELS | uniq-by name
}

# System roles defined under `roles:` in mods.yml.
@refresh 5sec
export def mods-roles []: nothing -> table<name: string, description: string> {
    let custom = try {
        open (mods-config-file)
        | get -o roles
        | default {}
        | items {|role_name, lines|
            let preview = (($lines | default [] | first 1 | get -o 0) | default "Configured system role")
            {name: $role_name, description: ($preview | into string)}
        }
    } catch { [] }
    $custom ++ [{name: "default", description: "Default role"}] | uniq-by name
}

# MCP servers defined under `mcp-servers:` in mods.yml.
@refresh 5sec
export def mods-mcp-servers []: nothing -> table<name: string, description: string> {
    try {
        open (mods-config-file)
        | get -o "mcp-servers"
        | default {}
        | items {|srv_name, cfg|
            {name: $srv_name, description: "MCP server in mods.yml"}
        }
    } catch { [] }
}

# Go + caarlos0/duration compound duration sequence (e.g. `14d`, `2w`, `1mo`, `24h30m`).
type mods-duration = [(amount: int unit: string@$MODS_DURATION_UNITS)+]

# LLM on the command line, built for pipelines.
@at-most-one [--settings --show --show-last --delete --delete-older-than --list --continue --continue-last --reset-settings --mcp-list --mcp-list-tools]
@example "Ask a generic question" 'mods "<write_me_a_poem_about_platypuses>"'
@example "Open settings in your `$EDITOR`" "mods --settings"
@example "Ask for comments on your code, in markdown format" 'open --raw <path_to_file> | mods -f "<what_are_your_thoughts_on_improving_this_code>"'
@example "Ask for help with your documentation, in markdown format" 'open --raw <README_md> | mods -f "<write_a_new_section_to_this_readme_for_a_feature_that_sends_you_a_free_rabbit_if_you_hit_r>"'
@example "Display help" "mods --help"
export extern mods [
    --model(-m): string@mods-models.name            # Model ID or alias to query (narrows when --api is set)
    --ask-model(-M)                                 # Interactively prompt for API and model selection
    --api(-a): string@mods-models.api               # OpenAI-compatible API endpoint alias
    --http-proxy(-x): string                        # HTTP proxy URL for outbound API requests
    --format(-f)                                    # Ask the model to format output as Markdown (or --format-as)
    --format-as: string@$MODS_FORMATS | string      # Target output format when --format is enabled
    --raw(-r)                                       # Print raw unstyled text even when stdout is a TTY
    --prompt(-P)[=]: int                            # Include prompt and stdin in output, optionally truncating stdin to N lines
    --prompt-args(-p)                               # Echo prompt arguments in the rendered output
    --continue(-c): string                          # Continue a saved conversation by title or SHA1 prefix
    --continue-last(-C)                             # Continue from the most recent saved conversation
    --list(-l)                                      # List saved conversations in the local cache
    --title(-t): string                             # Save the current conversation under this title
    --delete(-d)*: string                           # Delete saved conversations by title or SHA1 prefix
    --delete-older-than: mods-duration              # Delete all saved conversations older than this duration (e.g. 14d, 2w, 1mo)
    --show(-s): string                              # Print a saved conversation by title or SHA1 prefix
    --show-last(-S)                                 # Print the most recently saved conversation
    --quiet(-q)                                     # Hide loading spinner and stderr status messages
    --help(-h)                                      # Show help and exit
    --version(-v)                                   # Show version and exit
    --max-retries: int                              # Maximum number of times to retry failed API requests
    --no-limit                                      # Disable client-side max-input-chars truncation
    --max-tokens: int                               # Maximum number of response tokens to generate
    --word-wrap: int                                # Column width for formatted Markdown wrapping (default 80)
    --temp: float                                   # Sampling temperature from 0.0 to 2.0 (-1.0 disables)
    --stop*: string                                 # Up to 4 stop sequences halting token generation
    --topp: float                                   # Nucleus sampling top-p from 0.0 to 1.0 (-1.0 disables)
    --topk: int                                     # Top-K token sampling cutoff (-1 disables)
    --fanciness: int                                # Terminal UI spinner animation fanciness level
    --status-text: string                           # Custom status label shown next to the loading spinner
    --no-cache                                      # Do not persist prompt or response to the conversation cache
    --reset-settings                                # Back up mods.yml and restore default configuration
    --settings                                      # Open mods.yml in $EDITOR
    --dirs                                          # Print configuration and conversation cache directory paths
    --role(-R): string@mods-roles.name              # Predefined system role from mods.yml
    --list-roles                                    # List all roles configured in mods.yml
    --theme: string@$MODS_THEMES                    # Form theme used for interactive prompts
    --editor(-e)                                    # Compose the prompt in $EDITOR when no args or stdin are given
    --mcp-list                                      # List all configured MCP servers
    --mcp-list-tools                                # List tools exposed by enabled MCP servers
    --mcp-disable*: string@mods-mcp-servers.name    # Disable specific MCP servers for this invocation
    ...prompt: string                               # Prompt prefix words combined with any piped stdin
]

# Generate shell completion scripts for mods.
export extern "mods completion" [
    --help(-h)                                      # Show help for completion
    shell: string@$MODS_SHELLS                      # Target shell
]

# Generate roff manpage output for mods.
export extern "mods man" [
    --help(-h)                                      # Show help for man
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
