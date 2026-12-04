# Completions for botmaker-cli (bmc), in the completion language.
# Load with `use bmc-completions.nu *`.

# Client action scripts (*.js) up to two levels below the current directory: the script's name,
# and the file it lives in. `glob` is traced, so a new or removed script refreshes the list.
@refresh once
def bmc-client-actions []: nothing -> table<value: string, description: string> {
    try {
        glob **/*.js --depth 2
        | each {|f| {value: ($f | path basename), description: ($f | path relative-to $env.PWD)} }
        | uniq-by value
    } catch {
        []
    }
}

# Botmaker's command-line client: run, sync and publish client actions.
export extern bmc [
    --version  # Show the version number
    --help  # Show help
]

# Run a client action script locally.
export extern "bmc run" [
    source: string@bmc-client-actions  # Client action to run
    --help  # Show help
]

# Import a business (download its bot's code) with its API token.
export extern "bmc import" [
    api-token: string@none  # API token of the business
    --help  # Show help
]

# Load a customer's context (impersonate their variables locally).
export extern "bmc set-customer" [
    customer-id: string@none  # Customer identifier
    --help  # Show help
]

# Show the status of the changes, of all client actions or one.
export extern "bmc status" [
    ca-name?: string@bmc-client-actions  # Client action to check
    --help  # Show help
]

# Compare a client action's states.
export extern "bmc diff" [
    ca-name: string@bmc-client-actions  # Client action to compare
    code: path  # File to compare against
    --vs-code(-v)  # Open the diff in VS Code
    --help  # Show help
]

# Pull incoming changes, of all client actions or one.
export extern "bmc pull" [
    ca-name?: string@bmc-client-actions  # Client action to pull
    --help  # Show help
]

# Create a new client action.
export extern "bmc new" [
    ca-name: string@none  # Name of the new client action
    --help  # Show help
]

# Push the local changes, of all client actions or one.
export extern "bmc push" [
    ca-name?: string@bmc-client-actions  # Client action to push
    --help  # Show help
]

# Publish a client action's changes.
export extern "bmc publish" [
    ca-name: string@bmc-client-actions  # Client action to publish
    --help  # Show help
]

# Rename a client action.
export extern "bmc rename" [
    ca-old-name: string@bmc-client-actions  # Client action to rename
    ca-new-name: string@none  # Its new name
    --help  # Show help
]
