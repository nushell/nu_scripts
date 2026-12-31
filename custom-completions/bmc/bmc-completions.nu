# Completions for botmaker-cli (bmc) 0.1.18, in the completion language.
# Load with `use bmc-completions.nu *`.

# Client actions: those `.bmc` (or `../.bmc`) tracks, and the scripts (*.js) up to two levels below
# the current directory. `open` and `glob` are traced, so a change to either refreshes the list.
def bmc-client-actions []: nothing -> table<value: string, description: string> {
    let manifest_path = if (".bmc" | path exists) {
        ".bmc"
    } else if ("../.bmc" | path exists) {
        "../.bmc"
    } else {
        null
    }
    let tracked = if $manifest_path != null {
        try {
            open --raw $manifest_path
            | from json
            | get -o cas
            | default []
            | each {|ca|
                let kind = $ca.type? | default "USER"
                let file = $ca.filename? | default ""
                {value: ($ca.name? | default $file), description: $"($kind): ($file)"}
            }
            | where value != ""
        } catch { [] }
    } else { [] }
    let local_js = try {
        glob **/*.js --depth 2
        | each {|f| {value: ($f | path parse | get stem), description: ($f | path relative-to $env.PWD)} }
    } catch { [] }
    $tracked ++ $local_js | uniq-by value
}

# The named changes `bmc diff` compares.
const BMC_DIFF_CODES = {
    Lc: "Local changes: local snapshot vs working file"
    In: "Incoming changes: local vs remote"
    Nv: "New version was published remotely"
    Un: "Remote has unpublished changes"
    Na: "Local script not added to workspace"
    Nc: "New client action created remotely"
    Rl: "Client action file removed locally"
    Rr: "Client action removed on remote"
    Rn: "Client action was renamed"
    Tc: "Client action type changed"
}

# The states a two-letter `bmc diff` code compares: upper case remote, lower case local.
const BMC_STATE_LETTERS = {
    P: "Remote published code"
    U: "Remote unpublished code"
    N: "Remote name"
    T: "Remote type"
    p: "Local published snapshot"
    u: "Local unpublished snapshot"
    f: "Local working file"
    n: "Local name"
    t: "Local type"
    X: "Empty (null) side"
}

# A `bmc diff` code: a named change (`Lc`, `In`, …) or two states (`pf`, `pP`, …).
type bmc-diff-code = string@$BMC_DIFF_CODES
    | [left: string@$BMC_STATE_LETTERS right: string@$BMC_STATE_LETTERS]

# Botmaker's command-line client: run, sync and publish client actions.
export extern bmc [
    (
        --version    # Show version number
        | --help(-h)  # Show help
    )
]

# Run a client action script locally.
export extern "bmc run(r)" [
    source: string@bmc-client-actions                     # Client action name or script file
    --var(-v)*: (name: string, value: string)   # Set a context variable (name value)
    --param(-p)*: (name: string, value: string) # Set an action parameter (name value)
    --volatile                                            # Do not persist context variable changes
    --endpoint                                            # Force running as an HTTP endpoint action
    --port: int                                      # Local port for endpoint actions (default 7070)
    --help(-h)                                            # Show help
]

# Import a business (download its bot's code) with its API token.
export extern "bmc import(i)" [
    api-token: string  # API token of the business
    --help(-h)              # Show help
]

# Load a customer's context (impersonate their variables locally).
export extern "bmc set-customer(c)" [
    customer-id: string  # Customer identifier (`rnd` for a blank context)
    --help(-h)                # Show help
]

# Show the status of the changes, of all client actions or one.
export extern "bmc status(s)" [
    ca-name?: string@bmc-client-actions  # Client action to inspect
    --help(-h)                           # Show help
]

# Compare two states of a client action.
export extern "bmc diff(d)" [
    ca-name: string@bmc-client-actions  # Client action to compare
    code: bmc-diff-code                 # 2-letter change code (e.g. Lc, In, pf, pP)
    --vs-code(-v)                       # Open the diff in VS Code (`code -d`)
    --help(-h)                          # Show help
]

# List client actions tracked in the workspace.
export extern "bmc list(ls)" [
    --help(-h)  # Show help
]

# Pull incoming changes, of all client actions or one.
export extern "bmc pull" [
    ca-name?: string@bmc-client-actions  # Client action to pull
    --help(-h)                           # Show help
]

# Create a new client action.
export extern "bmc new(n)" [
    ca-name: string  # Name of the new client action
    --vs-code(-v)         # Open the new file in VS Code
    --endpoint(-e)        # Create as an ENDPOINT action instead of USER
    --help(-h)            # Show help
]

# Push the local changes, of all client actions or one.
export extern "bmc push" [
    ca-name?: string@bmc-client-actions  # Client action to push (omit for all)
    --publish(-b)                        # Push and publish in a single step
    --help(-h)                           # Show help
]

# Publish a client action's changes.
export extern "bmc publish" [
    ca-name: string@bmc-client-actions  # Client action to publish
    --help(-h)                          # Show help
]

# Rename an existing client action.
export extern "bmc rename" [
    ca-old-name: string@bmc-client-actions  # Client action to rename
    ca-new-name: string  # Its new name
    --help(-h)                          # Show help
]
