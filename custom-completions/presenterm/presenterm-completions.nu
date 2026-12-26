# Completions for presenterm (terminal slideshow presentation tool).
# Load with `use custom-completions/presenterm/presenterm-completions.nu *`.

const PRESENTERM_THEMES = {
    dark: "Default dark presentation theme"
    light: "Default light presentation theme"
    "catppuccin-latte": "Catppuccin Latte light pastel theme"
    "catppuccin-frappe": "Catppuccin Frappe medium-dark pastel theme"
    "catppuccin-macchiato": "Catppuccin Macchiato deep pastel theme"
    "catppuccin-mocha": "Catppuccin Mocha dark pastel theme"
    "gruvbox-dark": "Gruvbox retro warm dark theme"
    "terminal-dark": "Dark theme preserving terminal palette and background"
    "terminal-light": "Light theme preserving terminal palette and background"
    "tokyonight-storm": "Tokyo Night Storm dark theme"
    "tokyonight-moon": "Tokyo Night Moon dark theme"
    "tokyonight-day": "Tokyo Night Day light theme"
    "tokyonight-night": "Tokyo Night deep dark theme"
}

const PRESENTERM_IMAGE_PROTOCOLS = {
    auto: "Auto-detect best terminal image protocol (default)"
    iterm2: "iTerm2 inline image protocol"
    "iterm2-multipart": "iTerm2 multipart inline image protocol"
    "kitty-local": "Kitty graphics protocol using shared local filesystem"
    "kitty-remote": "Kitty graphics protocol over escape sequences"
    sixel: "DEC Sixel bitmap graphics protocol"
    "ascii-blocks": "Unicode half-block character fallback"
}

# Run Markdown slideshows and interactive code presentations in the terminal.
@requires [--output --export-temporary-path] [--export-pdf --export-html]
@example "Display a presentation" "presenterm <path_to_slides_md>"
@example "Display a presentation with a specific theme" "presenterm --theme <dark_light_tokyonight-storm> <path_to_slides_md>"
@example "List all available themes" "presenterm --list-themes"
@example "Export a presentation to PDF" "presenterm --export-pdf --output <path_to_output_pdf> <path_to_slides_md>"
@example "Display a presentation with code snippet execution enabled" "presenterm --enable-snippet-execution <path_to_slides_md>"
@example "Validate that presentation content fits within the terminal" "presenterm --validate-overflows <path_to_slides_md>"
export extern presenterm [
    (
        path: path                                          # Markdown presentation file to open
        | --list-themes                                     # Launch interactive built-in theme preview
        | --current-theme                                   # Print active theme name and exit
        | --acknowledgements                                # Print third-party acknowledgements and exit
        | --list-comment-commands                           # Print supported HTML comment commands
        | --generate-config-file-schema                     # Print JSON schema for config.yaml
        | --help(-h)                                        # Print help information
        | --version(-V)                                     # Print version information
    )
    (
        --export-pdf(-e)                                    # Export presentation as a PDF document
        | --export-html(-E)                                 # Export presentation as standalone HTML
    )?
    --export-temporary-path: directory                      # Temporary directory used during export
    --output(-o): path                                      # Output file path for PDF or HTML export
    --present(-p)                                           # Run in fullscreen presentation mode
    --theme(-t): string@$PRESENTERM_THEMES | string       # Built-in or custom presentation theme
    --image-protocol: string@$PRESENTERM_IMAGE_PROTOCOLS    # Terminal graphics protocol for images
    --validate-overflows                                    # Fail if any slide overflows terminal screen
    --validate-snippets                                     # Validate code block syntax and attributes
    --enable-snippet-execution(-x)                          # Allow interactive `+exec` code execution
    --enable-snippet-execution-replace(-X)                  # Allow automatic `+exec_replace` execution
    --config-file(-c): path                                 # Custom YAML configuration file path
    (
        --publish-speaker-notes(-P)                         # Broadcast speaker note events to listeners
        | --listen-speaker-notes(-l)                        # Display speaker notes from active presenter
    )?
    --start-slide(-i)                                       # Save current slide on exit and resume on start
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
