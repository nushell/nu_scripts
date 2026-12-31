# Completions for aider (AI pair programming in your terminal), written in the completion language.
# Load with `use aider-completions.nu *`.

const AIDER_MODEL_ALIASES = {
    sonnet: "Anthropic Claude Sonnet (claude-sonnet-4-6)"
    haiku: "Anthropic Claude Haiku (claude-haiku-4-5)"
    opus: "Anthropic Claude Opus (claude-opus-4-7)"
    "4o": "OpenAI GPT-4o (gpt-4o)"
    "4": "OpenAI GPT-4 (gpt-4-0613)"
    "4-turbo": "OpenAI GPT-4 Turbo (gpt-4-1106-preview)"
    "35turbo": "OpenAI GPT-3.5 Turbo (gpt-3.5-turbo)"
    "35-turbo": "OpenAI GPT-3.5 Turbo (gpt-3.5-turbo)"
    "3": "OpenAI GPT-3.5 Turbo (gpt-3.5-turbo)"
    deepseek: "DeepSeek Chat (deepseek/deepseek-chat)"
    r1: "DeepSeek Reasoner (deepseek/deepseek-reasoner)"
    flash: "Google Gemini Flash (gemini/gemini-flash-latest)"
    "flash-lite": "Google Gemini 2.5 Flash Lite (gemini/gemini-2.5-flash-lite)"
    gemini: "Google Gemini 3 Pro Preview (gemini/gemini-3-pro-preview)"
    "gemini-2.5-pro": "Google Gemini 2.5 Pro (gemini/gemini-2.5-pro)"
    "gemini-3-pro-preview": "Google Gemini 3 Pro Preview (gemini/gemini-3-pro-preview)"
    "gemini-exp": "Google Gemini experimental Pro (gemini/gemini-2.5-pro-exp-03-25)"
    grok3: "xAI Grok 3 Beta (xai/grok-3-beta)"
    quasar: "OpenRouter Quasar Alpha"
    optimus: "OpenRouter Optimus Alpha"
}

const AIDER_PROVIDERS = {
    anthropic: "Anthropic API (ANTHROPIC_API_KEY)"
    openai: "OpenAI API (OPENAI_API_KEY)"
    gemini: "Google Gemini API (GEMINI_API_KEY)"
    deepseek: "DeepSeek API (DEEPSEEK_API_KEY)"
    openrouter: "OpenRouter API (OPENROUTER_API_KEY)"
    groq: "Groq API (GROQ_API_KEY)"
    xai: "xAI API (XAI_API_KEY)"
    cohere: "Cohere API (COHERE_API_KEY)"
    mistral: "Mistral API (MISTRAL_API_KEY)"
    fireworks_ai: "Fireworks AI API (FIREWORKS_AI_API_KEY)"
    together_ai: "Together AI API (TOGETHER_AI_API_KEY)"
    bedrock: "AWS Bedrock credentials"
    vertex_ai: "Google Vertex AI credentials"
}

const AIDER_EDIT_FORMATS = {
    code: "Edit files directly using the model's default edit format"
    architect: "Two-step architect planning plus editor model edits"
    ask: "Discuss and answer questions about code without editing files"
    help: "Ask questions about using and configuring aider"
    diff: "Search/replace edit blocks"
    "diff-fenced": "Fenced search/replace edit blocks"
    udiff: "Unified diff patches"
    "udiff-simple": "Simplified unified diff patches"
    whole: "Rewrite entire edited files"
    patch: "Apply structured patch hunks"
    func: "Single whole-file function-call format"
    context: "Identify relevant context blocks before editing"
    "editor-diff": "Editor sub-model search/replace blocks"
    "editor-diff-fenced": "Editor sub-model fenced search/replace blocks"
    "editor-whole": "Editor sub-model whole-file replacement"
}

const AIDER_MAP_REFRESH = {
    auto: "Refresh repo map automatically based on cache and file changes"
    always: "Rebuild repo map on every turn"
    files: "Refresh repo map only when chat files change"
    manual: "Only refresh repo map when explicitly requested"
}

const AIDER_REASONING_EFFORTS = {
    minimal: "Minimal reasoning effort"
    low: "Low reasoning effort"
    medium: "Balanced reasoning effort"
    high: "Deep reasoning effort"
    xhigh: "Maximum extended reasoning effort"
}

const AIDER_THINKING_TOKENS = {
    "0": "Disable extended thinking tokens"
    "1024": "1,024 thinking token budget"
    "4096": "4,096 thinking token budget"
    "8k": "8,192 thinking token budget"
    "16k": "16,384 thinking token budget"
    "32k": "32,768 thinking token budget"
}

const AIDER_VOICE_FORMATS = {
    wav: "Uncompressed WAV audio (default)"
    mp3: "MP3 audio (requires ffmpeg)"
    webm: "WebM audio (requires ffmpeg)"
}

const AIDER_VOICE_LANGUAGES = {
    auto: "Detect spoken language automatically"
    en: "English"
    es: "Spanish"
    fr: "French"
    de: "German"
    it: "Italian"
    pt: "Portuguese"
    ja: "Japanese"
    ko: "Korean"
    zh: "Chinese"
    ru: "Russian"
}

const AIDER_LINE_ENDINGS = {
    platform: "Use the operating system's native line endings"
    lf: "Unix LF (\\n) line endings"
    crlf: "Windows CRLF (\\r\\n) line endings"
}

const AIDER_CODE_THEMES = {
    default: "Default Pygments syntax theme"
    monokai: "Monokai dark syntax theme"
    "solarized-dark": "Solarized Dark syntax theme"
    "solarized-light": "Solarized Light syntax theme"
    dracula: "Dracula dark syntax theme"
    nord: "Nord syntax theme"
    "github-dark": "GitHub Dark syntax theme"
    "one-dark": "One Dark syntax theme"
}

const AIDER_ENCODINGS = {
    "utf-8": "UTF-8 text encoding (default)"
    "utf-8-sig": "UTF-8 with BOM"
    "utf-16": "UTF-16 text encoding"
    "latin-1": "ISO-8859-1 / Latin-1 encoding"
    cp1252: "Windows-1252 encoding"
    ascii: "7-bit US-ASCII encoding"
}

const AIDER_SHELLS = {
    bash: "Print Bash completion script"
    zsh: "Print Zsh completion script"
    tcsh: "Print tcsh completion script"
}

const AIDER_LINT_LANGS = {
    python: "Python files"
    rust: "Rust files"
    typescript: "TypeScript files"
    javascript: "JavaScript files"
    go: "Go files"
    c: "C files"
    cpp: "C++ files"
    ruby: "Ruby files"
    java: "Java files"
}

# `provider=key` pair setting `<PROVIDER>_API_KEY`.
type aider-api-key = [(provider: string@$AIDER_PROVIDERS | provider: string) "=" key: text]

# `ENV_VAR=value` environment assignment.
type aider-env-var = [name: string@env "=" value: text]

# `alias:model` custom model alias definition.
type aider-model-alias = [alias: string ":" (model: string@$AIDER_MODEL_ALIASES | model: string)]

# Optional `lang: cmd` or plain `cmd` linter specification.
type aider-lint-spec = [(language: string@$AIDER_LINT_LANGS ":")? cmd: text]

# AI pair programming in your terminal.
@at-most-one [--dark-mode --light-mode]
@example "Start a new project or work with an existing code base" "aider --model <model_name> --api-key <your_api_key>"
@example "Add new features or test cases to specific files" "aider <path_to_file1> <path_to_file2>"
@example "Describe a bug and let `aider` fix it" 'aider <path_to_file> --describe "<bug_description>"'
@example "Refactor code in a specific file" "aider <path_to_file> --refactor"
@example "Update documentation" "aider <path_to_file> --update-docs"
@example "Display help" "aider --help"
export extern aider [
    --help(-h)                                                      # Show help message and exit
    --version                                                       # Show the version number and exit
    --model: string@$AIDER_MODEL_ALIASES | string                   # Model to use for the main chat
    --openai-api-key: string                                        # Specify the OpenAI API key
    --anthropic-api-key: string                                     # Specify the Anthropic API key
    --openai-api-base: string                                       # Specify the API base URL
    --openai-api-type: string                                       # Deprecated OpenAI API type
    --openai-api-version: string                                    # Deprecated OpenAI API version
    --openai-api-deployment-id: string                              # Deprecated OpenAI deployment ID
    --openai-organization-id: string                                # Deprecated OpenAI organization ID
    --set-env*: aider-env-var                                       # Set an environment variable (ENV_VAR_NAME=value)
    --api-key*: aider-api-key                                       # Set a provider API key (provider=key)
    --list-models(--models): string@$AIDER_MODEL_ALIASES | string   # List known models matching the partial model name
    --model-settings-file: path                                     # YAML file with model settings for unknown models
    --model-metadata-file: path                                     # JSON file with context window and cost metadata
    --alias*: aider-model-alias                                     # Add a model alias (ALIAS:MODEL)
    --reasoning-effort: string@$AIDER_REASONING_EFFORTS | string    # Set the reasoning_effort API parameter
    --thinking-tokens: string@$AIDER_THINKING_TOKENS | string       # Set the thinking token budget (0 disables)
    --[no-]verify-ssl                                               # Verify SSL certificates when connecting to models
    --timeout: float                                                # Timeout in seconds for API calls
    --edit-format: string@$AIDER_EDIT_FORMATS                       # Edit format the LLM should use
    --chat-mode: string@$AIDER_EDIT_FORMATS                         # Chat mode or edit format
    --architect                                                     # Use architect edit format for the main chat
    --[no-]auto-accept-architect                                    # Automatically accept architect changes
    --weak-model: string@$AIDER_MODEL_ALIASES | string              # Model for commit messages and chat history summarization
    --editor-model: string@$AIDER_MODEL_ALIASES | string            # Model for editor tasks in architect mode
    --editor-edit-format: string@$AIDER_EDIT_FORMATS                # Edit format for the editor model
    --[no-]show-model-warnings                                      # Warn when models lack metadata
    --[no-]check-model-accepts-settings                             # Check if model accepts reasoning_effort or thinking_tokens
    --max-chat-history-tokens: int                                  # Soft token limit for chat history before summarization
    --[no-]cache-prompts                                            # Enable prompt caching
    --cache-keepalive-pings: int                                    # Number of 5-minute pings to keep prompt cache warm
    --map-tokens: int                                               # Token budget for the repository map (0 disables)
    --map-refresh: string@$AIDER_MAP_REFRESH                        # How often the repository map is refreshed
    --map-multiplier-no-files: float                                # Repo-map token multiplier when no files are in chat
    --input-history-file: path                                      # Chat input history file
    --chat-history-file: path                                       # Chat transcript history Markdown file
    --[no-]restore-chat-history                                     # Restore previous chat history messages on launch
    --llm-history-file: path                                        # Log raw LLM conversation payloads to this file
    --dark-mode                                                     # Use colors tuned for a dark terminal background
    --light-mode                                                    # Use colors tuned for a light terminal background
    --[no-]pretty                                                   # Enable pretty, colorized output
    --[no-]stream                                                   # Enable streaming LLM responses
    --user-input-color: string                                      # Color for user input prompts
    --tool-output-color: string                                     # Color for tool output
    --tool-error-color: string                                      # Color for tool error messages
    --tool-warning-color: string                                    # Color for tool warning messages
    --assistant-output-color: string                                # Color for assistant output
    --completion-menu-color: string                                 # Text color for the completion menu
    --completion-menu-bg-color: string                              # Background color for the completion menu
    --completion-menu-current-color: string                         # Text color for the selected completion item
    --completion-menu-current-bg-color: string                      # Background color for the selected completion item
    --code-theme: string@$AIDER_CODE_THEMES | string                # Pygments Markdown code block theme
    --show-diffs                                                    # Show diffs when committing changes
    --[no-]git                                                      # Look for and use a git repository
    --[no-]gitignore                                                # Add .aider* entries to .gitignore
    --[no-]add-gitignore-files                                      # Allow adding files listed in .gitignore to editing scope
    --aiderignore: path                                             # Path to the .aiderignore file
    --subtree-only                                                  # Restrict repo map and files to the current git subtree
    --[no-]auto-commits                                             # Automatically commit LLM code changes
    --[no-]dirty-commits                                            # Commit pre-existing dirty working tree changes first
    --[no-]attribute-author                                         # Attribute aider changes in git author name
    --[no-]attribute-committer                                      # Attribute aider commits in git committer name
    --[no-]attribute-commit-message-author                          # Prefix commit messages with 'aider: ' when aider authored changes
    --[no-]attribute-commit-message-committer                       # Prefix all commit messages with 'aider: '
    --[no-]attribute-co-authored-by                                 # Add Co-authored-by trailer to aider commit messages
    --[no-]git-commit-verify                                        # Run git pre-commit hooks instead of passing --no-verify
    --commit                                                        # Commit all pending changes with a generated message and exit
    --commit-prompt: string                                         # Custom prompt template for commit message generation
    --[no-]dry-run                                                  # Perform a dry run without modifying files
    --skip-sanity-check-repo                                        # Skip the git repository sanity check on startup
    --[no-]watch-files                                              # Watch repository files for AI coding comments
    --lint                                                          # Lint and fix provided or dirty files
    --lint-cmd*: aider-lint-spec                                    # Lint command, optionally prefixed by language (`python: ruff check`)
    --[no-]auto-lint                                                # Automatically run linters after edits
    --test-cmd: string                                              # Shell command to run the test suite
    --[no-]auto-test                                                # Automatically run tests after edits
    --test                                                          # Run tests, fix failures and exit
    --[no-]analytics                                                # Enable session analytics
    --analytics-log: path                                           # Log analytics events to a file
    --analytics-disable                                             # Permanently disable analytics
    --analytics-posthog-host: string                                # Custom PostHog host URL
    --analytics-posthog-project-api-key: string                     # Custom PostHog project API key
    --just-check-update                                             # Check for updates and report status via exit code
    --[no-]check-update                                             # Check for new aider versions on launch
    --[no-]show-release-notes                                       # Show release notes on first run of a new version
    --install-main-branch                                           # Install the latest development version from main
    --upgrade(--update)                                             # Upgrade aider to the latest release from PyPI
    --message(-m --msg): string                                     # Send a single message, apply edits and exit
    --message-file(-f): path                                        # Read a single message from a file, apply edits and exit
    --[no-]gui                                                      # Run aider in the browser UI
    --[no-]browser                                                  # Alias for --[no-]gui
    --[no-]copy-paste                                               # Enable automatic clipboard sync with a web LLM UI
    --apply: path                                                   # Apply edits from a file instead of starting chat
    --apply-clipboard-edits                                         # Apply edits currently on the clipboard
    --exit                                                          # Run startup tasks and exit immediately
    --show-repo-map                                                 # Print the repository map and exit
    --show-prompts                                                  # Print the system prompts and exit
    --voice-format: string@$AIDER_VOICE_FORMATS                     # Audio recording format for voice input
    --voice-language: string@$AIDER_VOICE_LANGUAGES | string        # ISO 639-1 language code for voice transcription
    --voice-input-device: string                                    # Audio input device name for voice recording
    --disable-playwright                                            # Never prompt to install or use Playwright for URL scraping
    --file*: path                                                   # Add an editable file to the chat session
    --read*: path                                                   # Add a read-only reference file to the chat session
    --vim                                                           # Enable vi keybindings at the prompt
    --chat-language: string@$AIDER_VOICE_LANGUAGES | string         # Natural language to use in chat replies
    --commit-language: string@$AIDER_VOICE_LANGUAGES | string       # Natural language to use in generated commit messages
    --yes-always                                                    # Automatically confirm every prompt
    --verbose(-v)                                                   # Enable verbose diagnostic output
    --load: path                                                    # Load and execute /commands from a file on launch
    --encoding: string@$AIDER_ENCODINGS | string                    # File encoding for reading and writing source files
    --line-endings: string@$AIDER_LINE_ENDINGS                      # Line ending style when writing files
    --config(-c): path                                              # Path to .aider.conf.yml configuration file
    --env-file: path                                                # Path to .env file to load
    --[no-]suggest-shell-commands                                   # Allow the LLM to suggest shell commands
    --[no-]fancy-input                                              # Use prompt_toolkit input with history and completion
    --[no-]multiline                                                # Enable multi-line prompt mode (Meta-Enter submits)
    --[no-]notifications                                            # Notify when LLM responses finish
    --notifications-command: string                                 # Custom command to run for desktop notifications
    --[no-]detect-urls                                              # Detect URLs in chat and offer to scrape them
    --editor: string                                                # Editor command used by /editor
    --shell-completions: string@$AIDER_SHELLS                       # Print shell completion script and exit
    --opus                                                          # Deprecated shortcut for Claude Opus
    --sonnet                                                        # Deprecated shortcut for Claude Sonnet
    --haiku                                                         # Deprecated shortcut for Claude Haiku
    --4(-4)                                                         # Deprecated shortcut for GPT-4
    --4o                                                            # Deprecated shortcut for GPT-4o
    --mini                                                          # Deprecated shortcut for GPT-4o-mini
    --4-turbo                                                       # Deprecated shortcut for GPT-4 Turbo
    --35turbo                                                       # Deprecated shortcut for GPT-3.5 Turbo
    --35-turbo                                                      # Deprecated shortcut for GPT-3.5 Turbo
    --3(-3)                                                         # Deprecated shortcut for GPT-3.5 Turbo
    --deepseek                                                      # Deprecated shortcut for DeepSeek Chat
    --o1-mini                                                       # Deprecated shortcut for o1-mini
    --o1-preview                                                    # Deprecated shortcut for o1-preview
    ...files: path                                                  # Files to edit in the chat session
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
