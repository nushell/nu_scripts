# Completions for cargo-shuttle, the CLI of the Shuttle platform, in the completion language.
# Load with `use cargo-shuttle-completions.nu *`.

# --- Sources --------------------------------------------------------------------------------------

const CARGO_SHUTTLE_OUTPUT_MODES = {
    normal: "Tables and text (default)"
    json: "JSON"
}

const CARGO_SHUTTLE_TEMPLATES = {
    axum: "Axum web framework"
    "actix-web": "Actix Web framework"
    rocket: "Rocket web framework"
    loco: "Loco web framework"
    salvo: "Salvo web framework"
    poem: "Poem web framework"
    poise: "Poise Discord bot framework"
    rama: "Rama service framework"
    serenity: "Serenity Discord bot framework"
    tower: "Tower service"
    warp: "Warp web framework"
    none: "No framework"
}

const CARGO_SHUTTLE_RESOURCES = {
    "database::shared::postgres": "Shared PostgreSQL database"
    "database::aws_rds::postgres": "AWS RDS PostgreSQL"
    "database::aws_rds::mysql": "AWS RDS MySQL"
    "database::aws_rds::mariadb": "AWS RDS MariaDB"
    secrets: "The project's secrets"
    container: "A container resource"
}

const CARGO_SHUTTLE_SHELLS = {
    bash: "Bash"
    elvish: "Elvish"
    fish: "fish"
    powershell: "PowerShell"
    zsh: "Zsh"
}

# The directory above `--working-directory` or the working directory that holds Shuttle.toml or .shuttle/config.toml.
def cargo-shuttle-root [working_directory?: string]: nothing -> string {
    mut at = if ($working_directory | is-empty) { $env.PWD } else { $working_directory }
    loop {
        if (($at | path join "Shuttle.toml") | path exists) or (($at | path join ".shuttle/config.toml") | path exists) {
            return $at
        }
        let up = $at | path dirname
        if $up == $at { break }
        $at = $up
    }
    if ($working_directory | is-empty) { $env.PWD } else { $working_directory }
}

# The project name of Shuttle.toml, and the package name of Cargo.toml.
@refresh --watch [Shuttle.toml shuttle.toml Cargo.toml]
def cargo-shuttle-project-names [--working-directory: string]: nothing -> table<value: string, description: string> {
    let root = cargo-shuttle-root $working_directory
    let shuttle_rows = ["Shuttle.toml" "shuttle.toml"] | each {|fn|
        let p = $root | path join $fn
        if ($p | path exists) {
            try {
                let name = open $p | get -o name | default ""
                if ($name | is-empty) { null } else { {value: $name, description: $"Project name in ($fn)"} }
            } catch { null }
        } else { null }
    } | compact
    let cargo_p = $root | path join Cargo.toml
    let cargo_rows = if ($cargo_p | path exists) {
        try {
            let name = open $cargo_p | get -o package.name | default ""
            if ($name | is-empty) { [] } else { [{value: $name, description: "Crate name in Cargo.toml"}] }
        } catch { [] }
    } else { [] }
    ($shuttle_rows ++ $cargo_rows) | uniq-by value
}

# The linked project ID (`proj_...`) of .shuttle/config.toml or Shuttle.toml.
@refresh --watch [.shuttle/config.toml Shuttle.toml]
def cargo-shuttle-project-ids [--working-directory: string]: nothing -> table<value: string, description: string> {
    let root = cargo-shuttle-root $working_directory
    let internal = $root | path join ".shuttle/config.toml"
    let from_internal = if ($internal | path exists) {
        try {
            let id = open $internal | get -o id | default ""
            if ($id | is-empty) { [] } else { [{value: $id, description: "Linked project ID in .shuttle/config.toml"}] }
        } catch { [] }
    } else { [] }
    let from_shuttle = if (($root | path join "Shuttle.toml") | path exists) {
        try {
            let id = open ($root | path join "Shuttle.toml") | get -o id | default ""
            if ($id | is-empty) { [] } else { [{value: $id, description: "Project ID in Shuttle.toml"}] }
        } catch { [] }
    } else { [] }
    ($from_internal ++ $from_shuttle) | uniq-by value
}

# The secrets files (Secrets.toml, Secrets.dev.toml, ...) of the project.
@refresh --watch [Secrets.toml Secrets.dev.toml Shuttle.toml]
def cargo-shuttle-secrets-files [--working-directory: string]: nothing -> table<value: string, description: string> {
    let root = cargo-shuttle-root $working_directory
    try {
        glob ($root | path join "Secrets*.toml") | each {|f|
            {value: ($f | path relative-to $env.PWD | default $f), description: "Shuttle secrets file"}
        }
    } catch { [] }
}

# Login options
type cargo-shuttle-login-flags = (
    (
        --prompt  # Ask for the API key instead of opening a browser
        | --api-key: string  # Log in with this API key
    )?
)

# Deployment tracking options
type cargo-shuttle-tracking-flags = (
    --no-follow(--nf)  # Don't follow the deployment's progress
    --raw  # Leave out timestamps and log origins
)

# --- cargo shuttle --------------------------------------------------------------------------------

# Build, run and deploy Rust services on Shuttle.
@global
export extern "cargo shuttle" [
    --offline  # Make no network requests that aren't needed
    --debug  # Print debug logs
    --output: string@$CARGO_SHUTTLE_OUTPUT_MODES  # Output format
    --working-directory(--wd): directory@cwd    # Directory of the project
    --name: string@cargo-shuttle-project-names  # Name of the project
    --id: string@cargo-shuttle-project-ids  # ID of the project (`proj_...`)
]

# Print help or the version.
export extern "cargo shuttle" [
    (
        --help(-h)  # Print help
        | --version(-V)  # Print the version
    )
]

# Create a project from a starter template or a git repository.
@at-most-one [--template --from]
@at-most-one [--template --subfolder]
@requires [--subfolder] [--from]
export extern "cargo shuttle init(i)" [
    path?: directory  # Directory for the project (default: .)
    --template(-t): string@$CARGO_SHUTTLE_TEMPLATES  # Starter template
    --from: string  # Template repository or directory
    --subfolder: string  # Directory of the template inside `--from`
    --force-name  # Don't check the project name
    --create-project  # Also create the project on Shuttle
    --no-git  # Don't create a git repository
    ...cargo-shuttle-login-flags
    --help(-h)  # Print help
]

# Run the service locally.
export extern "cargo shuttle run(r)" [
    --port(-p): int  # Port to listen on (default: 8000)
    --external  # Listen on 0.0.0.0 instead of localhost
    --raw  # Leave out timestamps and log origins
    --secrets: path@cargo-shuttle-secrets-files  # Secrets file to use
    --release(-r)  # Build with the release profile
    --bacon  # Rebuild and rerun on changes, with bacon
    --help(-h)  # Print help
]

# Build the project locally.
export extern "cargo shuttle build(b)" [
    --output-archive: path  # Write the deployment archive here instead of building
    --release(-r)  # Build with the release profile
    --bacon  # Rebuild on changes, with bacon
    --help(-h)  # Print help
]

# Deploy the project.
export extern "cargo shuttle deploy(d)" [
    --allow-dirty(--ad)     # Deploy with uncommitted changes
    --output-archive: path  # Write the deployment archive here instead of uploading
    --secrets: path@cargo-shuttle-secrets-files  # Secrets file (default: Secrets.toml)
    ...cargo-shuttle-tracking-flags
    --help(-h)  # Print help
]

# --- cargo shuttle deployment ---------------------------------------------------------------------

# Manage deployments.
export extern "cargo shuttle deployment(depl)" [
    --help(-h)  # Print help
]

# List deployments for the current service.
export extern "cargo shuttle deployment list(ls)" [
    --page: int  # Page to show (default: 1)
    --limit(--per-page): int  # Deployments per page (default: 10)
    --raw  # Print the table without borders
    --help(-h)  # Print help
]

# View the status of a deployment.
export extern "cargo shuttle deployment status(stat)" [
    deployment?: string  # Deployment ID (default: the running one)
    --help(-h)  # Print help
]

# Redeploy a previous deployment.
export extern "cargo shuttle deployment redeploy" [
    deployment?: string  # Deployment ID
    ...cargo-shuttle-tracking-flags
    --help(-h)  # Print help
]

# Stop the running deployment.
export extern "cargo shuttle deployment stop" [
    ...cargo-shuttle-tracking-flags
    --help(-h)  # Print help
]

# Show the status of the running deployment.
export extern "cargo shuttle status" [
    --help(-h)  # Print help
]

# Stop the running deployment.
export extern "cargo shuttle stop" [
    ...cargo-shuttle-tracking-flags
    --help(-h)  # Print help
]

# Print the build and deployment logs.
@at-most-one [--head --tail --all]
export extern "cargo shuttle logs" [
    deployment?: string  # Deployment ID (default: the running one)
    --latest(-l)  # The latest deployment's logs
    --follow(-f)  # Follow the logs
    --raw  # Leave out timestamps and log origins
    --head: int  # The first lines
    --tail: int  # The last lines
    --all  # Every line
    --all-deployments  # The logs of every deployment
    --help(-h)  # Print help
]

# --- cargo shuttle project ------------------------------------------------------------------------

# Manage projects.
export extern "cargo shuttle project(proj)" [
    --help(-h)  # Print help
]

# Create the project on Shuttle.
export extern "cargo shuttle project create(start)" [
    --help(-h)  # Print help
]

# Change the project.
export extern "cargo shuttle project update(upd)" [
    --help(-h)  # Print help
]

# Rename the project, and its default subdomain.
export extern "cargo shuttle project update name" [
    new_name: string  # New project name
    --help(-h)  # Print help
]

# Show the status of the project.
export extern "cargo shuttle project status(stat)" [
    --help(-h)  # Print help
]

# List your projects.
export extern "cargo shuttle project list(ls)" [
    --raw  # Output table without borders
    --help(-h)  # Print help
]

# Delete the project and its resources.
export extern "cargo shuttle project delete(rm)" [
    --yes(-y)  # Skip confirmation prompt
    --help(-h)  # Print help
]

# Link this directory to a project.
export extern "cargo shuttle project link" [
    --help(-h)  # Print help
]

# --- cargo shuttle resource -----------------------------------------------------------------------

# Manage the project's resources.
export extern "cargo shuttle resource(res)" [
    --help(-h)  # Print help
]

# List the project's resources.
export extern "cargo shuttle resource list(ls)" [
    --show-secrets  # Show secrets such as database passwords
    --raw  # Output table without borders
    --help(-h)  # Print help
]

# Delete a resource.
export extern "cargo shuttle resource delete(rm)" [
    resource: string@$CARGO_SHUTTLE_RESOURCES  # Resource type
    --yes(-y)  # Skip confirmation prompt
    --help(-h)  # Print help
]

# Dump the data of a resource.
export extern "cargo shuttle resource dump" [
    resource: string@$CARGO_SHUTTLE_RESOURCES  # Resource type
    --help(-h)  # Print help
]

# --- cargo shuttle certificate --------------------------------------------------------------------

# Manage the certificates of custom domains.
export extern "cargo shuttle certificate(cert)" [
    --help(-h)  # Print help
]

# Add a certificate for a custom domain.
export extern "cargo shuttle certificate add" [
    domain: string  # Custom domain name
    --help(-h)  # Print help
]

# List the project's certificates.
export extern "cargo shuttle certificate list(ls)" [
    --raw  # Output table without borders
    --help(-h)  # Print help
]

# Delete the certificate of a custom domain.
export extern "cargo shuttle certificate delete(rm)" [
    domain: string  # Custom domain name
    --yes(-y)  # Skip confirmation prompt
    --help(-h)  # Print help
]

# --- Account, auth, completions, upgrade, MCP -----------------------------------------------------

# Show your account.
export extern "cargo shuttle account(acc)" [
    --help(-h)  # Print help
]

# Log in to Shuttle.
export extern "cargo shuttle login" [
    ...cargo-shuttle-login-flags
    --help(-h)  # Print help
]

# Log out of Shuttle.
export extern "cargo shuttle logout" [
    --reset-api-key  # Reset the API key too
    --help(-h)  # Print help
]

# Print completions or the man page.
export extern "cargo shuttle generate" [
    --help(-h)  # Print help
]

# Print the completion script of a shell.
export extern "cargo shuttle generate shell" [
    shell: string@$CARGO_SHUTTLE_SHELLS  # Target shell
    --output-file(-o): path  # Write it here instead of printing it
    --help(-h)  # Print help
]

# Print the man page.
export extern "cargo shuttle generate manpage" [
    --help(-h)  # Print help
]

# Open a GitHub issue with feedback.
export extern "cargo shuttle feedback" [
    --help(-h)  # Print help
]

# Upgrade cargo-shuttle.
export extern "cargo shuttle upgrade" [
    --preview  # Install the latest preview build
    --help(-h)  # Print help
]

# Shuttle's MCP server.
export extern "cargo shuttle mcp" [
    --help(-h)  # Print help
]

# Start the MCP server on stdio.
export extern "cargo shuttle mcp start" [
    --help(-h)  # Print help
]
