# Completions for rip / rip2 (MilesCranmer/rip2 and nivekuil/rip), in the completion language.

const RIP_SHELLS = {
    bash: "Bash completion script"
    elvish: "Elvish completion script"
    fish: "Fish completion script"
    nushell: "Nushell completion script"
    powershell: "PowerShell completion script"
    zsh: "Zsh completion script"
}

# List buried items recorded in the active rip graveyard's `.record` log.
def rip-graves [--graveyard: directory]: nothing -> table<grave: string, description: string> {
    let user = ($env | get -o USER | default ($env | get -o USERNAME | default "user"))
    let dir = if ($graveyard | is-not-empty) {
        $graveyard | path expand
    } else if (($env | get -o RIP_GRAVEYARD | default "") | is-not-empty) {
        $env.RIP_GRAVEYARD | path expand
    } else if (($env | get -o GRAVEYARD | default "") | is-not-empty) {
        $env.GRAVEYARD | path expand
    } else if (($env | get -o XDG_DATA_HOME | default "") | is-not-empty) {
        $env.XDG_DATA_HOME | path expand | path join "graveyard"
    } else {
        $"/tmp/graveyard-($user)"
    }

    let rec_path = ($dir | path join ".record")
    if not ($rec_path | path exists) {
        return []
    }

    let raw = try { open --raw $rec_path } catch { return [] }
    $raw
    | lines
    | where {|line| ($line | is-not-empty) and ($line != "Time\tOriginal\tDestination") }
    | reverse
    | each {|line|
        let cols = ($line | split row "\t")
        if ($cols | length) >= 3 {
            let ts = ($cols | get 0)
            let orig = ($cols | get 1)
            let dest = ($cols | get 2)
            {grave: $dest, description: $"from ($orig) (($ts))"}
        } else {
            null
        }
    }
    | compact
    | uniq-by grave
}

# Safe and ergonomic alternative to rm that moves deleted files into a graveyard.
@at-most-one [--force --inspect]
@example "Remove files or directories from specified locations and place them in the graveyard" "rip <path_to_file_or_directory1> <path_to_file_or_directory2>"
@example "Interactively remove files or directories, with a prompt before every removal" "rip -i <path_to_file_or_directory1> <path_to_file_or_directory2>"
@example "List all files and directories in the graveyard that were originally within the current directory" "rip -s"
@example "Permanently delete every file and directory in the graveyard" "rip -d"
@example "Put back the files and directories which were affected by the most recent removal" "rip -u"
@example "Put back every file and directory that is listed by `rip --seance`" "rip -s -u"
export extern rip [
    --graveyard: directory                          # Directory where deleted files rest
    --inspect(-i)                                   # Print file info and prompt before burying each target
    --force(-f)                                     # Non-interactive mode without confirmation prompts
    ...targets: path                                # Files and directories to move to the graveyard
]

# List files buried from the current working directory.
export extern rip [
    --graveyard: directory                          # Directory where deleted files rest
    (--seance(-s))                                  # Print files deleted under the current directory
]

# Restore the last buried file, seance matches, or a specified grave path.
export extern rip [
    --graveyard: directory                          # Directory where deleted files rest
    --seance(-s)                                    # Restore all files deleted under current directory
    --force(-f)                                     # Overwrite existing paths without prompting
    (--unbury(-u)?: string@rip-graves.grave)        # Restore specified grave path or most recent removal
]

# Restore multiple specified grave paths from the graveyard.
export extern rip [
    --graveyard: directory                          # Directory where deleted files rest
    --seance(-s)                                    # Also restore files deleted under current directory
    --force(-f)                                     # Overwrite existing paths without prompting
    (--unbury(-u): ...string@rip-graves.grave)      # Grave paths in the graveyard to restore
]

# Permanently delete (unlink) the entire graveyard.
export extern rip [
    --graveyard: directory                          # Directory where deleted files rest
    --force(-f)                                     # Skip confirmation prompt before unlinking graveyard
    (--decompose(-d))                               # Permanently unlink the entire graveyard directory
]

# Print rip help or version information.
export extern rip [
    (
        --help(-h)                                  # Print help information
        | --version(-V)                             # Print version information
    )
]

# Generate shell completion script for rip.
export extern "rip completions" [
    shell: string@$RIP_SHELLS                       # Target shell
    --help(-h)                                      # Print help information
]

# Print the active graveyard path (or CWD's graveyard subdirectory with -s).
export extern "rip graveyard" [
    --seance(-s)                                    # Print graveyard subdirectory for current directory
    --help(-h)                                      # Print help information
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
