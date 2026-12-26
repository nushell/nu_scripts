# Completions for tealdeer's `tldr`, written in the completion language.
#
# Flags from `tldr --help` (tealdeer 1.9); platforms and languages are fixed tables. Original
# author: DWTW.

const tldr_platforms = {
    linux: "Linux"
    macos: "macOS"
    sunos: "SunOS"
    windows: "Windows"
    android: "Android"
    freebsd: "FreeBSD"
    netbsd: "NetBSD"
    openbsd: "OpenBSD"
    common: "Pages common to every platform"
}

# Config keys `--override-config` can set, with what each holds.
const tldr_config_keys = {
    "display.compact": "Leave out the empty lines (true or false)"
    "display.use_pager": "Page the output (true or false)"
    "updates.auto_update": "Update the cache when it is stale (true or false)"
    "updates.auto_update_interval_hours": "Hours before the cache is stale"
    "updates.archive_source": "Where the pages archive is downloaded from"
    "directories.cache_dir": "The directory of the page cache"
    "directories.custom_pages_dir": "The directory of your own pages and patches"
    "search.languages": "The languages to look pages up in, in order"
}

# A config value to override, `key = value`.
type tldr-config-override = [key: string@$tldr_config_keys (" ")* "=" (" ")* value: string]

# The pages in the local cache (`tldr --list`), for the platforms and language given, if any.
def tldr-list [platform: any, language: any]: nothing -> list<string> {
    let args = (
        ($platform | default [] | each {|p| [--platform $p] } | flatten)
        ++ (if $language != null { [--language $language] } else { [] })
    )
    try {
        ^tldr --list ...$args | complete
        | if $in.exit_code == 0 { $in.stdout | lines } else { [] }
    } catch { [] }
}

# The pages in the local cache that begin with the word being completed. The cache holds
# thousands of pages, more than a completion source keeps, so they are matched here.
@refresh 10min
export def tldr-pages [
    token?: record            # The word being completed (`text`), handed in by completion
    --platform: list<string>  # Only the pages of these platforms
    --language: string        # Only the pages in this language
]: nothing -> list<string> {
    let prefix = $token.text? | default ''
    tldr-list $platform $language | where $it starts-with $prefix
}

# The rest of the names of the pages under the words already given: `git` → `log`,
# `lfs-transfer`, … (tldr joins its words with `-`, so `tldr git log` shows `git-log`).
@refresh 10min
def tldr-subpages [
    command: string            # The first word of the page name
    subcommand?: list<string>  # The words given after it
    token?: record             # The word being completed (`text`), handed in by completion
    --platform: list<string>   # Only the pages of these platforms
    --language: string         # Only the pages in this language
]: nothing -> list<string> {
    let base = ([$command] ++ ($subcommand | default []) | str join '-') + '-'
    let prefix = $base + ($token.text? | default '')
    tldr-list $platform $language | where $it starts-with $prefix
    | each {|page| $page | str substring ($base | str length)..}
}

# The languages the local cache has pages in (its `pages.<lang>` directories).
@refresh 1min
export def tldr-languages []: nothing -> list<string> {
    try {
        let dir = ^tldr --show-paths | complete | get stdout | lines
            | parse --regex '^Pages dir:\s+(?<dir>.+?)\s*$' | get dir.0
        %ls $dir | where type == dir | get name | path basename
        | where $it starts-with 'pages.' | str replace 'pages.' ''
    } catch { [] }
}

# Collaborative cheatsheets for console commands.
@example "Print the tldr page for a specific command (hint: this is how you got here!)" "tldr <command>"
@example "Print the tldr page for a specific subcommand" "tldr <command> <subcommand>"
@example "Print the tldr page for a command in the given language (if available, otherwise fall back to English)" "tldr -L <language_code> <command>"
@example "Print the tldr page for a command from a specific platform" "tldr -p <android_cisco-ios_common_dos_freebsd_linux_netbsd_openbsd_osx_sunos_windows> <command>"
@example "Update the local cache of tldr pages" "tldr -u"
@example "List all pages for the current platform and `common`" "tldr -l"
@example "Print the tldr page for a command and display short options" "tldr --short-options <command>"
@example "Browse tldr pages in a terminal window (`fzf` must be available)" 'tldr -l | fzf --preview "tldr {1} --color=always" --preview-window=right,70% | xargs tldr'
export extern tldr [
    (
        --list(-l)                           # List all commands in the cache
        | --render(-f): path                 # Render a specific markdown file
        | --clear-cache(-c)                  # Clear the local cache
        | --seed-config                      # Create a basic config
        | --show-paths                       # Show file and directory paths used by tealdeer
    )?
    --edit-page                              # Edit custom page with `EDITOR`
    --edit-patch                             # Edit custom patch with `EDITOR`
    --platform(-p)*: string@$tldr_platforms  # Override the operating system (repeatable, in order of preference)
    --language(-L): string@tldr-languages    # Override the language
    (
        --update(-u)                         # Update the local cache
        | --no-auto-update                   # If auto update is configured, disable it for this run
    )?
    --config-path: path                      # Override the config file location
    --override-config: tldr-config-override   # Override a config value after reading the config file (`updates.auto_update = true`)
    --pager                                  # Use a pager to page output
    --raw(-r)                                # Display the raw markdown instead of rendering it
    --quiet(-q)                              # Suppress informational messages
    --color: string@[always auto never]      # Control whether to use color
    (
        --short-options                      # Display the short variants of placeholders
        | --long-options                     # Display the long variants of placeholders
    )?
    command?: string@tldr-pages              # The command to show (e.g. `tar` or `git-log`)
    ...subcommand: string@tldr-subpages      # More words of the command (`git log`)
]

# Print help or the version.
export extern tldr [
    (
        --version(-v)  # Print the version
        | --help(-h)   # Print help
    )
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
