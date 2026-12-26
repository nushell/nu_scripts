# Completions for gitui (blazing fast terminal-ui for Git), in the completion language.
# Load with `use custom-completions/gitui/gitui-completions.nu *`.

# Discover `.ron` theme files inside gitui's config directory (`~/.config/gitui`).
@refresh 30sec
def gitui-themes []: nothing -> table<name: string, description: string> {
    let base = if ($env.XDG_CONFIG_HOME? | default '' | is-not-empty) {
        $env.XDG_CONFIG_HOME | path join 'gitui'
    } else if ($env.HOME? | default '' | is-not-empty) {
        $env.HOME | path join '.config' 'gitui'
    } else { '' }
    let found = if ($base != '') and ($base | path exists) {
        try {
            %ls $base
            | where type == file and ($it.name | str ends-with '.ron')
            | each {|row|
                let fname = ($row.name | path basename)
                {name: $fname, description: "Theme file in gitui config directory"}
            }
        } catch { [] }
    } else { [] }
    [{name: "theme.ron", description: "Default gitui theme filename"}]
    | append $found
    | uniq-by name
}

# Blazing fast terminal UI for Git written in Rust.
@example "Specify the filename of the color theme loaded from the config directory (defaults to `theme.ron`)" "gitui -t <theme2_ron>"
@example "Store logging output into a specific file" "gitui --logfile <path_to_file>"
@example "Inspect a specific file inside the repository in the current directory" "gitui -f <path_to_file>"
@example "Use notify-based filesystem watcher instead of tick-based update" "gitui --watcher"
@example "Generate a bug report" "gitui --bugreport"
@example "Use a specific Git directory" "gitui -d <path_to_directory>"
@example "Use a specific working directory" "gitui -w <path_to_directory>"
export extern gitui [
    --theme(-t): string@gitui-themes.name # Theme filename in gitui config directory
    --directory(-d): directory@cwd # Git directory (.git or repository path)
    --workdir(-w): directory # Working tree directory (GIT_WORK_TREE)
    --file(-f): path # Select file in the files tab on startup
    --key-bindings(-k): path # Custom keybindings RON file
    --key-symbols(-s): path # Custom key symbols RON file
    --logging(-l) # Write log output to cache directory
    --logfile: path # Write log output to specified file
    --watcher # Use notify-based filesystem watcher
    --bugreport # Print bug report diagnostics and exit
    --help(-h) # Print help information
    --version(-V) # Print version information
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
