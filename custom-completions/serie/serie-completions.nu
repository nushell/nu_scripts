# Completions for serie (rich terminal Git commit graph viewer), in the completion language.
# Load with `use custom-completions/serie/serie-completions.nu *`.

const SERIE_PROTOCOLS = {
    auto: "Auto-detect Kitty or iTerm2 graphics protocol"
    iterm: "iTerm2 inline images protocol"
    kitty: "Kitty graphics protocol"
    "kitty-unicode": "Kitty graphics with Unicode placeholders (for tmux)"
}

const SERIE_ORDERS = {
    chrono: "Chronological commit order"
    topo: "Topological commit order"
}

const SERIE_GRAPH_WIDTHS = {
    auto: "Choose double or single cell width automatically"
    double: "Two terminal cells per graph column"
    single: "One terminal cell per graph column"
}

const SERIE_GRAPH_STYLES = {
    rounded: "Rounded corner graph edges"
    angular: "Angular diagonal graph edges"
    curved: "Smooth Bezier curved graph edges"
}

const SERIE_INITIAL_SELECTIONS = {
    latest: "Select the latest commit at the top of the list"
    head: "Select the commit currently checked out at HEAD"
}

# Local and remote branches in the target repository (`--repo(-C): directory@cwd`).
@refresh 1min --watch [.git/HEAD .git/refs .git/packed-refs]
def serie-branches []: nothing -> table<name: string, description: string> {
    let out = try {
        with-env {GIT_TERMINAL_PROMPT: '0'} {
            '' | ^git --no-optional-locks for-each-ref --sort=-committerdate '--format=%(refname)%09%(refname:short)%09%(HEAD)%09%(contents:subject)' refs/heads refs/remotes | complete
        }
    } catch { return [] }
    if $out.exit_code != 0 { return [] }
    $out.stdout
    | lines
    | where $it != ''
    | split column "\t" full name head subject
    | where {|r| not (($r.full | str starts-with 'refs/remotes/') and ($r.full | str ends-with '/HEAD')) }
    | each {|r|
        let kind = if ($r.full | str starts-with 'refs/heads/') { 'branch' } else { 'remote' }
        let cur = if $r.head == '*' { '* ' } else { '' }
        {name: $r.name, description: $"($cur)($kind): ($r.subject)"}
    }
}

# Rich Git commit graph viewer in your terminal using inline image protocols.
export extern serie [
    --repo(-C): directory@cwd # Repository directory to open
    --max-count(-n): int # Maximum number of commits to render
    --protocol(-p): string@$SERIE_PROTOCOLS # Terminal image protocol used to render graph
    --order(-o): string@$SERIE_ORDERS # Commit ordering algorithm
    --graph-width(-g): string@$SERIE_GRAPH_WIDTHS # Commit graph image cell width
    --graph-style(-s): string@$SERIE_GRAPH_STYLES # Commit graph edge rendering style
    (
        --graph-antialias # Enable antialiasing for commit graph images
        | --no-graph-antialias # Disable antialiasing for commit graph images
    )?
    --initial-selection(-i): string@$SERIE_INITIAL_SELECTIONS # Commit selected on startup
    --primary-branch(-b): string@serie-branches.name # Primary branch pinned to leftmost column
    --help(-h) # Print help information
    --version(-V) # Print version information
]
