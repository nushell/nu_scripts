# Completions for Fabric (`fabric`), written in the completion language.
#
# Patterns, contexts, sessions, strategies and extensions complete from ~/.config/fabric (or
# $FABRIC_CONFIG_DIR).
# Load with `use fabric-completions.nu *`.

const FABRIC_VENDORS = {
    OpenAI: "OpenAI API"
    Anthropic: "Anthropic Claude API"
    Gemini: "Google Gemini API"
    Ollama: "Local Ollama server"
    OpenRouter: "OpenRouter API"
    Groq: "Groq LPU API"
    Mistral: "Mistral AI API"
    DeepSeek: "DeepSeek API"
    GrokAI: "xAI Grok API"
    "LM Studio": "Local LM Studio OpenAI-compatible server"
    Azure: "Azure OpenAI Service"
    Bedrock: "AWS Bedrock"
    VertexAI: "Google Cloud Vertex AI"
    Perplexity: "Perplexity Sonar API"
    Together: "Together AI API"
    Fireworks: "Fireworks AI API"
}

const FABRIC_COMMON_MODELS = {
    "claude-sonnet-4-6": "Anthropic Claude Sonnet 4.6"
    "claude-opus-4-7": "Anthropic Claude Opus 4.7"
    "claude-haiku-4-5": "Anthropic Claude Haiku 4.5"
    "gpt-4o": "OpenAI GPT-4o"
    "gpt-4o-mini": "OpenAI GPT-4o mini"
    "gpt-4.1": "OpenAI GPT-4.1"
    "o3": "OpenAI o3"
    "o4-mini": "OpenAI o4-mini"
    "gemini-2.5-pro": "Google Gemini 2.5 Pro"
    "gemini-2.5-flash": "Google Gemini 2.5 Flash"
    "deepseek-chat": "DeepSeek V3 Chat"
    "deepseek-reasoner": "DeepSeek R1 Reasoner"
}

const FABRIC_IMAGE_SIZES = {
    auto: "Automatic aspect ratio selection (default)"
    "1024x1024": "Square 1024x1024 image"
    "1536x1024": "Landscape 1536x1024 image"
    "1024x1536": "Portrait 1024x1536 image"
}

const FABRIC_IMAGE_QUALITIES = {
    auto: "Automatic image quality (default)"
    low: "Fast low-detail generation"
    medium: "Balanced image quality"
    high: "Maximum fidelity generation"
}

const FABRIC_IMAGE_BACKGROUNDS = {
    opaque: "Opaque background (default)"
    transparent: "Transparent alpha background (PNG/WebP only)"
}

const FABRIC_THINKING_LEVELS = {
    off: "Disable extended thinking"
    low: "Low reasoning budget"
    medium: "Balanced reasoning budget"
    high: "High reasoning budget"
    "1024": "1,024 thinking token budget"
    "4096": "4,096 thinking token budget"
    "8192": "8,192 thinking token budget"
    "16384": "16,384 thinking token budget"
}

const FABRIC_GEMINI_VOICES = {
    Kore: "Gemini TTS Kore voice (default)"
    Charon: "Gemini TTS Charon voice"
    Puck: "Gemini TTS Puck voice"
    Fenrir: "Gemini TTS Fenrir voice"
    Aoede: "Gemini TTS Aoede voice"
    Zephyr: "Gemini TTS Zephyr voice"
    Leda: "Gemini TTS Leda voice"
    Orus: "Gemini TTS Orus voice"
}

const FABRIC_TRANSCRIBE_MODELS = {
    "whisper-1": "OpenAI Whisper v2-large transcription model"
    "gpt-4o-mini-transcribe": "OpenAI GPT-4o mini speech-to-text"
    "gpt-4o-transcribe": "OpenAI GPT-4o high-accuracy speech-to-text"
}

const FABRIC_LANGUAGES = {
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

const FABRIC_BUILTIN_STRATEGIES = {
    cot: "Chain-of-Thought step-by-step reasoning"
    cod: "Chain-of-Draft concise reasoning"
    tot: "Tree-of-Thoughts multi-branch exploration"
    aot: "Atom-of-Thought decomposition"
    ltm: "Least-to-Most subproblem ordering"
    reflexion: "Self-reflection and iterative critique"
    "self-consistency": "Majority-vote multi-path reasoning"
    "self-refine": "Draft, critique and refine output"
}

const FABRIC_DEBUG_LEVELS = {
    "0": "Off (default)"
    "1": "Basic lifecycle logging"
    "2": "Detailed configuration and plugin logging"
    "3": "Verbose execution trace"
    "4": "HTTP wire payloads"
}

# Resolve Fabric's config directory ($FABRIC_CONFIG_DIR or ~/.config/fabric).
def fabric-config-dir []: nothing -> path {
    if ($env.FABRIC_CONFIG_DIR? | is-not-empty) {
        $env.FABRIC_CONFIG_DIR | path expand
    } else if ($env.XDG_CONFIG_HOME? | is-not-empty) {
        $env.XDG_CONFIG_HOME | path expand | path join "fabric"
    } else {
        $nu.home-dir | path join ".config" "fabric"
    }
}

# Installed Fabric patterns from ~/.config/fabric/patterns/<pattern>/system.md.
@refresh 5sec
export def fabric-patterns []: nothing -> table<name: string, description: string> {
    let dir = (fabric-config-dir | path join "patterns")
    try {
        %ls $dir
        | where type == dir
        | each {|d|
            let name = ($d.name | path basename)
            {name: $name, description: "Fabric pattern"}
        }
    } catch { [] }
}

# Saved Fabric contexts from ~/.config/fabric/contexts.
@refresh 5sec
export def fabric-contexts []: nothing -> table<name: string, description: string> {
    let dir = (fabric-config-dir | path join "contexts")
    try {
        %ls $dir
        | where type == file
        | each {|f|
            let base = ($f.name | path basename)
            let name = ($base | str replace --regex '\.md$' '')
            {name: $name, description: $"Fabric context (($base))"}
        }
    } catch { [] }
}

# Saved Fabric chat sessions from ~/.config/fabric/sessions/*.json.
@refresh 5sec
export def fabric-sessions []: nothing -> table<name: string, description: string> {
    let dir = (fabric-config-dir | path join "sessions")
    try {
        %ls $dir
        | where type == file
        | each {|f|
            let base = ($f.name | path basename)
            let name = ($base | str replace --regex '\.json$' '')
            {name: $name, description: $"Saved session (($base))"}
        }
    } catch { [] }
}

# Prompting strategies from ~/.config/fabric/strategies/*.json plus common strategy names.
@refresh 5sec
export def fabric-strategies []: nothing -> table<name: string, description: string> {
    let custom = try {
        %ls (fabric-config-dir | path join "strategies")
        | where type == file
        | each {|f|
            let stem = ($f.name | path parse | get stem)
            {name: $stem, description: "Installed Fabric strategy"}
        }
    } catch { [] }
    $custom ++ ($FABRIC_BUILTIN_STRATEGIES | transpose name description) | uniq-by name
}

# Registered template extensions in ~/.config/fabric/extensions.
@refresh 5sec
export def fabric-extensions []: nothing -> table<name: string, description: string> {
    let dir = (fabric-config-dir | path join "extensions")
    try {
        %ls $dir
        | each {|f|
            let stem = ($f.name | path parse | get stem)
            {name: $stem, description: "Registered Fabric extension"}
        }
    } catch { [] }
}

# Pattern variable assignment (`key:value` or `#key:value`).
type fabric-variable = [key: string ":" value: text]

# Open-ended framework for augmenting humans using AI patterns.
@at-most-one [--extract --extract-last]
@at-most-one [--serve --serveOllama]
@at-most-one [--print-prompt --dry-run]
@at-most-one [--print-prompt --output-session]
@at-most-one [--print-prompt --workflow]
@requires [--image-size --image-quality --image-compression --image-background] [--image-file]
@example "Run the setup to configure fabric" "fabric -S"
@example "List all available patterns" "fabric -l"
@example "Run a pattern with input from a file" "open --raw <path_to_input_file> | fabric -p <pattern_name>"
@example "Run a pattern on a YouTube video URL" 'fabric -y "<https_www_youtube_com_watch_v_video_id>" -p <pattern_name>'
@example "Chain patterns together by piping output from one to another" "fabric -p <pattern1> | fabric -p <pattern2>"
@example "Run a custom user-defined pattern" "fabric -p <custom_pattern_name>"
@example "Run a pattern and save the output to a file" "fabric -p <pattern_name> -o <path_to_output_file>"
@example "Run a pattern with the specified variables" 'fabric -p <pattern_name> -v "<variable_name>:<value>"'
export extern fabric [
    --help(-h)                                                              # Show help message and exit
    --version                                                               # Print current Fabric version
    --pattern(-p): string@fabric-patterns.name                              # Choose a pattern from the available patterns
    --workflow: path                                                        # Run a sequence of patterns from a YAML or JSON workflow file
    --variable(-v)*: fabric-variable                                        # Pattern variable assignment (e.g. `#role:expert`)
    --context(-C): string@fabric-contexts.name                              # Choose a context from ~/.config/fabric/contexts
    --session: string@fabric-sessions.name                                  # Choose or create a persistent chat session
    --attachment(-a)*: path                                                 # Attachment file path or URL for multimodal models
    --setup(-S)                                                             # Run interactive setup for Fabric vendors and plugins
    --temperature(-t): float                                                # Sampling temperature (default 0.7)
    --topp(-T): float                                                       # Nucleus sampling top-p cutoff (default 0.9)
    --stream(-s)                                                            # Stream model tokens as they arrive
    --presencepenalty(-P): float                                            # Presence penalty (default 0.0)
    --raw(-r)                                                               # Send requests without overriding model default sampling options
    --frequencypenalty(-F): float                                           # Frequency penalty (default 0.0)
    --listpatterns(-l)                                                      # List all available patterns
    --readpattern: string@fabric-patterns.name                              # Print the raw contents of a named pattern
    --listmodels(-L)                                                        # List all available models across configured vendors
    --listcontexts(-x)                                                      # List all available contexts
    --listsessions(-X)                                                      # List all saved chat sessions
    --updatepatterns(-U)                                                    # Download and update community patterns
    --copy(-c)                                                              # Copy the response to the system clipboard
    --model(-m): string@$FABRIC_COMMON_MODELS | string                      # Model name or ID to query
    --vendor(-V): string@$FABRIC_VENDORS | string                           # Specify the AI vendor supplying --model
    --modelContextLength: int                                               # Override model context window length (Ollama)
    --maxTokens: int                                                        # Maximum output tokens to generate (0 uses vendor default)
    --output(-o): path                                                      # Write output to a file
    --output-session                                                        # Write the entire session transcript to --output
    --extract                                                               # Output only the first fenced code block
    --extract-last                                                          # Output only the last fenced code block
    --latest(-n): int                                                       # List the N most recently updated patterns
    --changeDefaultModel(-d)                                                # Interactively change the default vendor and model
    --youtube(-y): string                                                   # YouTube video or playlist URL to extract from
    --playlist                                                              # Prefer playlist extraction over single video when URL has both
    --transcript                                                            # Extract YouTube video transcript (default for --youtube)
    --transcript-with-timestamps                                            # Extract YouTube transcript with timestamps
    --visual                                                                # Extract visual text from YouTube video via FFmpeg and OCR
    --visual-sensitivity: float                                             # Scene-change detection sensitivity 0.0-1.0 (default 0.4)
    --visual-fps: int                                                       # Fixed frame extraction rate per second instead of scene detection
    --comments                                                              # Extract YouTube video comments
    --metadata                                                              # Output YouTube video metadata
    --yt-dlp-args: string                                                   # Extra CLI flags forwarded to yt-dlp
    --spotify: string                                                       # Spotify podcast or episode URL to extract metadata from
    --language(-g): string@$FABRIC_LANGUAGES | string                       # Output language code (e.g. en, es, zh)
    --scrape_url(-u): string                                                # Scrape a webpage URL to Markdown via Jina AI
    --scrape_question(-q): string                                           # Search a question via Jina AI
    --serply_search: string                                                 # Search Google via Serply and pass results to chat
    --parallel_search: string                                               # Search the web via Parallel and pass excerpts to chat
    --firecrawl_search: string                                              # Search the web via Firecrawl and pass Markdown pages to chat
    --searchapi_search: string                                              # Search Google via SearchApi and pass results to chat
    --sofya_search: string                                                  # Search the web via Sofya and pass Markdown pages to chat
    --specstream_search: string                                             # Search the web via SpecStream and pass passages to chat
    --contextdev_search: string                                             # Search the web via Context.dev and pass passages to chat
    --keenable_search: string                                               # Search the web via Keenable without an API key
    --seed(-e): int                                                         # Deterministic random seed for generation
    --wipecontext(-w): string@fabric-contexts.name                          # Delete a named context from ~/.config/fabric/contexts
    --wipesession(-W): string@fabric-sessions.name                          # Delete a named session from ~/.config/fabric/sessions
    --printcontext: string@fabric-contexts.name                             # Print the contents of a saved context
    --printsession: string@fabric-sessions.name                             # Print the transcript of a saved session
    --print-prompt                                                          # Print the rendered prompt without calling any model
    --readability                                                           # Clean HTML input into readable article text
    --htmlReadability                                                       # Legacy alias for --readability
    --input-has-vars                                                        # Expand pattern variables inside user input too
    --no-variable-replacement                                               # Disable template variable substitution in patterns
    --dry-run                                                               # Show what would be sent to the model without calling the API
    --serve                                                                 # Start the Fabric REST API server
    --serveOllama                                                           # Start the Fabric REST API server with Ollama-compatible routes
    --address: string                                                       # Bind address for --serve (default 127.0.0.1:8080)
    --api-key: string                                                       # API key securing Fabric REST server endpoints
    --cors-origins*: string                                                 # Allowed CORS browser origins for --serve (repeatable)
    --config: path                                                          # Path to YAML configuration file
    --listextensions                                                        # List all registered template extensions
    --addextension: path                                                    # Register a template extension from a YAML config file
    --rmextension: string@fabric-extensions.name                            # Remove a registered extension by name
    --strategy: string@fabric-strategies.name                               # Apply a prompting strategy (e.g. cot, tot, reflexion)
    --liststrategies                                                        # List all available prompting strategies
    --listvendors                                                           # List all configured AI vendors
    --shell-complete-list                                                   # Emit raw unformatted lists for shell completion
    --search                                                                # Enable native model web search tool
    --search-location: string                                               # IANA timezone/location hint for model web search
    --image-file: path                                                      # Save generated image to this file (.png, .jpg, .webp)
    --image-size: string@$FABRIC_IMAGE_SIZES                                # Generated image dimensions (requires --image-file)
    --image-quality: string@$FABRIC_IMAGE_QUALITIES                         # Generated image quality tier (requires --image-file)
    --image-compression: int                                                # JPEG/WebP compression 0-100 (requires --image-file)
    --image-background: string@$FABRIC_IMAGE_BACKGROUNDS                    # Generated image background opacity (requires --image-file)
    --suppress-think                                                        # Strip reasoning blocks enclosed in thinking tags
    --think-start-tag: string                                               # Opening tag for thinking blocks (default `<think>`)
    --think-end-tag: string                                                 # Closing tag for thinking blocks (default `</think>`)
    --disable-responses-api                                                 # Use Chat Completions instead of OpenAI Responses API
    --transcribe-file: path                                                 # Audio or video file to transcribe
    --transcribe-model: string@$FABRIC_TRANSCRIBE_MODELS | string           # Speech-to-text model for --transcribe-file
    --split-media-file                                                      # Split media files over 25 MB via ffmpeg before transcription
    --voice: string@$FABRIC_GEMINI_VOICES | string                          # TTS voice name (e.g. Kore, Charon, Puck)
    --list-gemini-voices                                                    # List all available Gemini TTS voices
    --list-transcription-models                                             # List all available speech transcription models
    --notification                                                          # Send a desktop notification when execution finishes
    --notification-command: string                                          # Custom shell command to invoke for notifications
    --thinking: string@$FABRIC_THINKING_LEVELS | string                     # Reasoning effort tier or token budget
    --show-metadata                                                         # Print input/output token metadata to stderr
    --debug: string@$FABRIC_DEBUG_LEVELS                                    # Debug verbosity level (0-4)
    ...message: string                                                      # Prompt message words sent to chat
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
