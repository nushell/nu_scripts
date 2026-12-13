# Completions for lazydocker (jesseduffield/lazydocker: main.go).

# Read project directory name and local docker-compose project hints without executing docker
@refresh 15sec
def lazydocker-projects []: nothing -> list<string> {
    let cwd_name = ($env.PWD | path basename)
    mut names = [$cwd_name]
    let env_file = ($env.PWD | path join ".env")
    if ($env_file | path exists) {
        let found = try {
            open --raw $env_file
            | lines
            | parse --regex '^\s*COMPOSE_PROJECT_NAME\s*=\s*["'']?(?<name>[^"''#\s]+)'
            | get name
        } catch { [] }
        $names = ($names | append $found)
    }
    $names | where ($it | is-not-empty) | uniq
}

# Interactive terminal UI for Docker and Docker Compose
@example "Display the current default configuration" "lazydocker --config"
@example "Run Lazydocker in debug mode" "lazydocker --debug"
@example "Specify an alternate Docker Compose file" "lazydocker --file <path_to_docker-compose_yml>"
@example "Display help" "lazydocker --help"
@example "Display version" "lazydocker --version"
export extern lazydocker [
    --config(-c)                          # Print the current default YAML configuration and exit
    --debug(-d)                           # Enable verbose debug logging
    --file(-f)*: path                     # Alternate Docker Compose file(s) to load
    --project(-p): string@lazydocker-projects # Docker Compose project name override
    --version                             # Print lazydocker version and build metadata
    --help(-h)                            # Display usage help
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
