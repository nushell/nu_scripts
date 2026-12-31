# Completions for iamb, written in the completion language.
#
# iamb (https://github.com/ulyssa/iamb) is a Matrix chat client with Vim keybindings. Profiles
# complete from `[profiles.*]` in
# `$XDG_CONFIG_HOME/iamb/config.{toml,json}` (or `<dir>/iamb/config.{toml,json}` when
# `-C`/`--config-directory` is given), `--completions` completes `clap_complete::Shell` targets,
# and the optional positional URI suggests `matrix:` and `https://matrix.to/#/` schemes.

const IAMB_SHELLS = {
    bash: "Generate Bash completion script"
    elvish: "Generate Elvish completion script"
    fish: "Generate fish completion script"
    powershell: "Generate PowerShell completion script"
    zsh: "Generate Zsh completion script"
}

const IAMB_URI_SCHEMES = {
    "matrix:r/": "Open Matrix room alias URI (e.g. matrix:r/room:example.org)"
    "matrix:roomid/": "Open Matrix room ID URI (e.g. matrix:roomid/abc:example.org)"
    "matrix:u/": "Open Matrix direct-message user URI (e.g. matrix:u/alice:example.org)"
    "https://matrix.to/#/": "Open matrix.to permalink for a room, alias, user, or event"
}

# Resolve candidate iamb `config.toml` / `config.json` files from `--config-directory(-C)` or XDG defaults.
def iamb-config-files [config_directory: any]: nothing -> list<string> {
    let explicit = if $config_directory == null {
        ""
    } else if (($config_directory | describe) | str starts-with "list") {
        if ($config_directory | is-empty) { "" } else { $config_directory | last | into string }
    } else {
        $config_directory | into string
    }
    let bases = if $explicit != "" {
        let exp = ($explicit | path expand)
        [($exp | path join "iamb") $exp]
    } else {
        let xdg_base = if ($env.XDG_CONFIG_HOME? | default "") != "" {
            $env.XDG_CONFIG_HOME
        } else {
            $nu.home-dir | path join ".config"
        }
        [
            ($xdg_base | path join "iamb")
            ($nu.home-dir | path join ".config" "iamb")
            ($nu.home-dir | path join "Library" "Application Support" "iamb")
        ]
    }
    $bases
    | uniq
    | each {|dir|
        [($dir | path join "config.toml") ($dir | path join "config.json")]
    }
    | flatten
    | where {|p| $p | path exists }
}

# Discover Matrix profiles from `[profiles.<name>]` in iamb's TOML or JSON config.
def iamb-profiles [--config-directory: any]: nothing -> table<profile: string, description: string> {
    iamb-config-files $config_directory
    | each {|file|
        try {
            let doc = if ($file | str ends-with ".json") {
                open --raw $file | from json
            } else {
                open --raw $file | from toml
            }
            let def_prof = ($doc.default_profile? | default "")
            let profiles = ($doc.profiles? | default {})
            $profiles
            | transpose name cfg
            | each {|row|
                let uid = ($row.cfg.user_id? | default "")
                let url = ($row.cfg.url? | default "")
                let is_def = ($row.name == $def_prof)
                let parts = (
                    [(if $uid != "" { $uid } else { null }) (if $url != "" { $"[($url)]" } else { null }) (if $is_def { "(default)" } else { null })]
                    | compact
                )
                let desc = if ($parts | is-empty) { "iamb Matrix profile" } else { $parts | str join " " }
                {profile: $row.name, description: $desc}
            }
        } catch { [] }
    }
    | flatten
    | uniq-by profile
}

# Matrix chat client for the terminal with Vim keybindings
export extern iamb [
    --completions: string@$IAMB_SHELLS # Print shell completion script to stdout and exit
    --profile(-P): string@iamb-profiles.profile | string # Matrix account profile name from config.toml [profiles]
    --config-directory(-C): directory # Base configuration directory containing iamb/config.toml
    --help(-h) # Print command-line help information and exit
    --version(-V) # Print iamb version information and exit
    uri?: string@$IAMB_URI_SCHEMES | string # Optional matrix: URI or https://matrix.to link to open on startup
]
