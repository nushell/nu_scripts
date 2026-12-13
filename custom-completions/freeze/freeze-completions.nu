# Completions for freeze (generate images of code and terminal output).
# Load with `use custom-completions/freeze/freeze-completions.nu *`.

const FREEZE_CONFIGS = {
    default: "Saved user config if present, otherwise built-in base preset"
    base: "Clean minimal screenshot without window chrome"
    full: "macOS-style terminal window screenshot with drop shadow"
    user: "User configuration at $XDG_CONFIG_HOME/freeze/user.json"
}

const FREEZE_THEMES = {
    charm: "Charm signature dark syntax theme (default)"
    abap: "ABAP syntax highlighting style"
    algol: "Algol monochrome style"
    algol_nu: "Algol no-underline style"
    arduino: "Arduino IDE syntax style"
    autumn: "Warm autumn light theme"
    average: "Balanced dark syntax theme"
    "base16-snazzy": "Base16 Snazzy dark theme"
    borland: "Classic Borland IDE light theme"
    bw: "Black-and-white monochrome style"
    "catppuccin-frappe": "Catppuccin Frappe medium-dark pastel theme"
    "catppuccin-latte": "Catppuccin Latte light pastel theme"
    "catppuccin-macchiato": "Catppuccin Macchiato deep pastel theme"
    "catppuccin-mocha": "Catppuccin Mocha dark pastel theme"
    colorful: "Vibrant light syntax style"
    "doom-one": "Doom Emacs One dark theme"
    "doom-one2": "Doom Emacs One variant dark theme"
    dracula: "Dracula dark purple theme"
    emacs: "GNU Emacs light syntax style"
    evergarden: "Evergarden forest dark theme"
    friendly: "High-legibility light syntax style"
    fruity: "Fruity high-contrast dark theme"
    github: "GitHub light code theme"
    "github-dark": "GitHub dark code theme"
    gruvbox: "Gruvbox retro warm dark theme"
    "gruvbox-light": "Gruvbox retro warm light theme"
    hr_high_contrast: "HackerRank high-contrast dark theme"
    hrdark: "HackerRank dark syntax theme"
    igor: "Igor Pro light syntax style"
    lovelace: "Ada Lovelace clean light style"
    manni: "Manni soft light syntax style"
    "modus-operandi": "Modus Operandi WCAG AAA light theme"
    "modus-vivendi": "Modus Vivendi WCAG AAA dark theme"
    monokai: "Monokai classic dark theme"
    monokailight: "Monokai light variant theme"
    murphy: "Murphy light syntax style"
    native: "Native dark terminal syntax theme"
    nord: "Nord arctic bluish dark theme"
    nordic: "Nordic deep arctic dark theme"
    onedark: "Atom One Dark syntax theme"
    onesenterprise: "1C:Enterprise light syntax style"
    "paraiso-dark": "Paraiso warm dark syntax theme"
    "paraiso-light": "Paraiso warm light syntax theme"
    pastie: "Pastie clean light style"
    perldoc: "Perldoc warm light theme"
    pygments: "Default Pygments light style"
    rainbow_dash: "Rainbow Dash bright light theme"
    "rose-pine": "Rose Pine Soho dark theme"
    "rose-pine-dawn": "Rose Pine Dawn light theme"
    "rose-pine-moon": "Rose Pine Moon dark theme"
    rrt: "RRT minimal dark green theme"
    "solarized-dark": "Solarized dark precision theme"
    "solarized-dark256": "Solarized 256-color dark theme"
    "solarized-light": "Solarized light precision theme"
    swapoff: "Swapoff dark cyan/yellow theme"
    tango: "Tango desktop light palette"
    "tokyonight-day": "Tokyo Night Day light theme"
    "tokyonight-moon": "Tokyo Night Moon dark theme"
    "tokyonight-night": "Tokyo Night deep dark theme"
    "tokyonight-storm": "Tokyo Night Storm slate dark theme"
    trac: "Trac wiki light syntax style"
    vim: "Classic Vim dark syntax style"
    vs: "Visual Studio light theme"
    vulcan: "Vulcan dark charcoal theme"
    witchhazel: "Witch Hazel dark purple theme"
    xcode: "Apple Xcode light theme"
    "xcode-dark": "Apple Xcode dark theme"
}

const FREEZE_LANGUAGES = {
    ansi: "ANSI terminal escape sequence output"
    bash: "Bourne Again SHell script"
    c: "C source code"
    cpp: "C++ source code"
    csharp: "C# source code"
    css: "Cascading Style Sheets"
    diff: "Unified diff / patch"
    dockerfile: "Container Dockerfile"
    elixir: "Elixir source code"
    fish: "Fish shell script"
    go: "Go source code"
    graphql: "GraphQL schema or query"
    haskell: "Haskell source code"
    html: "HTML markup"
    java: "Java source code"
    javascript: "JavaScript source code"
    json: "JSON document"
    julia: "Julia source code"
    kotlin: "Kotlin source code"
    lua: "Lua script"
    makefile: "GNU Make build file"
    markdown: "Markdown document"
    nix: "Nix expression"
    nushell: "Nushell script"
    ocaml: "OCaml source code"
    perl: "Perl script"
    php: "PHP script"
    powershell: "PowerShell script"
    python: "Python source code"
    r: "R statistical script"
    ruby: "Ruby source code"
    rust: "Rust source code"
    scala: "Scala source code"
    shell: "POSIX shell script"
    sql: "SQL query"
    swift: "Swift source code"
    toml: "TOML configuration"
    tsx: "TypeScript JSX"
    typescript: "TypeScript source code"
    vim: "Vimscript"
    xml: "XML document"
    yaml: "YAML document"
    zig: "Zig source code"
}

# 1-based line slice (`start` or `start,end`; negative end offsets allowed).
type freeze-lines = [
    start: int ("," end: int)?
]

# CSS-style 1-, 2-, or 4-side box spacing (`all`, `v,h`, or `top,right,bottom,left`).
type freeze-spacing = [
    top: number ("," right: number ("," bottom: number "," left: number)?)?
]

# Generate SVG, PNG, and WebP screenshots of source code and terminal output.
@example "Generate an image of code based on a file" "freeze <path_to_file>"
@example "Specify the output path" "freeze <path_to_file> -o <path_to_output_image_png>"
@example "Generate an image of terminal output" "freeze -x <command>"
@example "Interactively customize the output image" "freeze <path_to_file> -i"
@example "Select a theme for syntax highlighting" "freeze <path_to_file> -t <dracula>"
@example "Use a base configuration template" "freeze <path_to_file> -c <base_full_user>"
@example "Capture a specific range of line numbers" "freeze <path_to_file> --lines <start>,<end>"
@example "Show line numbers" "freeze <path_to_file> --show-line-numbers"
export extern freeze [
    --output(-o): path                                  # Output image path (.svg, .png, or .webp)
    --config(-c): string@$FREEZE_CONFIGS | path         # Built-in config preset or JSON file path
    --window[=]: bool                                   # Render macOS-style window control buttons
    --background(-b): string                            # Window background fill color (e.g. #171717)
    --margin(-m): freeze-spacing                        # Outer window margin (1, 2, or 4 values)
    --padding(-p): freeze-spacing                       # Inner code padding (1, 2, or 4 values)
    --width(-W): number                                 # Explicit image width in pixels
    --height(-H): number                                # Explicit image height in pixels
    --language(-l): string@$FREEZE_LANGUAGES | string   # Syntax language override (or 'ansi')
    --theme(-t): string@$FREEZE_THEMES | string         # Chroma syntax highlighting theme
    --wrap(-w): int                                     # Wrap long lines at character width
    --execute(-x): string@(script sh)                   # Execute command in PTY and screenshot output
    --execute.timeout: string                           # PTY command execution timeout (default 10s)
    --interactive(-i)[=]: bool                          # Launch interactive TUI configuration form
    --border.radius(-r): number                         # Window corner radius in pixels
    --border.width: number                              # Window outline stroke width in pixels
    --border.color: string                              # Window outline color (e.g. #515151)
    --shadow.blur: number                               # Drop shadow Gaussian blur radius
    --shadow.x: number                                  # Drop shadow horizontal X offset
    --shadow.y: number                                  # Drop shadow vertical Y offset
    --font.family: string                               # Code font family (default JetBrains Mono)
    --font.file: path                                   # Font file to embed (.ttf, .woff, .woff2)
    --font.size: number                                 # Code font size in pixels (default 14)
    --[no-]font.ligatures                               # Enable or disable programming font ligatures
    --line-height: number                               # Line height relative to font size (default 1.2)
    --lines: freeze-lines                               # Capture line range as start or start,end
    --show-line-numbers[=]: bool                        # Render 1-based line numbers in left gutter
    --version(-v)                                       # Display freeze version and exit
    --help(-h)                                          # Display usage help and exit
    input?: path                                        # Source file to screenshot (or '-' for stdin)
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
