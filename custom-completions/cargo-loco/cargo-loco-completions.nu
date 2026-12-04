# Completions for cargo-loco, the CLI of a Loco app (flags from `cargo loco --help`), in the
# completion language. `cargo loco` is the cargo alias (`run --`) every Loco app defines.
# Load with `use cargo-loco-completions.nu *`.

# --- Sources --------------------------------------------------------------------------------------

# The nearest directory, from here up, that holds `file`; null when there is none.
def loco-find-up [file: string]: nothing -> any {
    mut dir = $env.PWD
    loop {
        if ($dir | path join $file | path exists) { return $dir }
        let parent = $dir | path dirname
        if $parent == $dir { return null }
        $dir = $parent
    }
}

# A Loco config file as a record. The files are Tera templates: `{{ … }}` reads as null and
# `{% … %}` tags are dropped. {} when the file is missing or unreadable.
def loco-config [file: path]: nothing -> record {
    try {
        open --raw $file
        | str replace --all --regex '\{%.*?%\}' ''
        | str replace --all --regex '\{\{.*?\}\}' 'null'
        | from yaml | default {}
    } catch { {} }
}

# The scheduler's jobs, by name: from the `--config` file, else from the `scheduler` section of
# the environment's config (config/<env>.local.yaml or config/<env>.yaml).
def loco-scheduler-jobs [environment?: string, config?: string]: nothing -> table<name: string, job: any> {
    let jobs = if ($config | is-not-empty) {
        loco-config $config | get -o jobs
    } else {
        let root = loco-find-up Cargo.toml
        if $root == null { return [] }
        let name = $environment | default ($env.LOCO_ENV? | default development)
        let file = [$"($name).local.yaml" $"($name).yaml"] | each {|f| $root | path join config $f }
        | where ($it | path exists) | get -o 0
        if $file == null { return [] }
        loco-config $file | get -o scheduler.jobs
    }
    $jobs | default {} | transpose name job
}

const LOCO_JOB_STATUSES = [[value description];
    [queued "Waiting for a worker"]
    [processing "Taken by a worker"]
    [completed "Finished successfully"]
    [failed "Finished with an error"]
    [cancelled "Cancelled (jobs cancel)"]
]

const LOCO_DEPLOYMENTS = [[value description];
    [docker "A Dockerfile and .dockerignore"]
    [nginx "An nginx reverse-proxy configuration"]
    [lambda "An AWS Lambda deployment"]
]

const LOCO_OAUTH_PROVIDERS = [[value description];
    [github "Sign in with GitHub"]
    [google "Sign in with Google"]
]

# The column types of `name:type` model fields.
const LOCO_FIELD_TYPES = [[value description];
    [string "String"]
    [text "Long text"]
    [uuid "UUID"]
    [bool "Boolean (cannot be unique)"]
    [date "Date"]
    [time "Time of day"]
    [date_time "Date and time"]
    [tstz "Timestamp with time zone (cannot be unique)"]
    [json "JSON (cannot be unique: use jsonb)"]
    [jsonb "Binary JSON"]
    [blob "Binary data"]
    [money "Money (Decimal)"]
    [decimal "Decimal"]
    [decimal_len "Decimal with precision and scale (decimal_len:P:S)"]
    [float "32-bit float"]
    [double "64-bit float"]
    [small_int "16-bit integer"]
    [small_unsigned "16-bit integer"]
    [int "64-bit integer"]
    [big_int "64-bit integer"]
    [unsigned "Unsigned 64-bit integer"]
    [big_unsigned "Unsigned 64-bit integer"]
    [var_binary "Variable-length binary (var_binary:N)"]
    [binary_len "Fixed-length binary (binary_len:N)"]
    [enum "One of the listed values (enum:a,b,c)"]
    [array "An array of string, int, big_int, float, double or bool (array:int)"]
    [references "A foreign key, not null (references:FIELD names it)"]
    ["references?" "A nullable foreign key (references?:FIELD names it)"]
]

const LOCO_FIELD_FLAGS = [[value description];
    ["!" "Not null"]
    ["^" "Unique and not null"]
]

# The environments of the app: config/<env>.yaml.
@refresh --watch [config]
def loco-environments []: nothing -> table<value: string, description: string> {
    let root = loco-find-up Cargo.toml
    if $root == null { return [] }
    let dir = $root | path join config
    if not ($dir | path exists) { return [] }
    ls $dir | where type == file and ($it.name | str ends-with '.yaml')
    | each {|f|
            let name = $f.name | path basename | str replace --regex '(\.local)?\.yaml$' ''
            {value: $name, description: ($f.name | path relative-to $root)}
        }
    | uniq-by value
}

# The app's tasks (src/tasks/*.rs): the name each declares in its TaskInfo, with its detail.
@refresh --watch [src/tasks]
def loco-tasks []: nothing -> table<value: string, description: string> {
    let root = loco-find-up Cargo.toml
    if $root == null { return [] }
    let dir = $root | path join src tasks
    if not ($dir | path exists) { return [] }
    ls $dir | where type == file and ($it.name | str ends-with '.rs') and ($it.name | path basename) != mod.rs
    | each {|f|
            let text = try { open --raw $f.name } catch { '' }
            let name = $text | parse --regex 'name:\s*"(?<v>[^"]+)"' | get -o 0.v
            let detail = $text | parse --regex 'detail:\s*"(?<v>[^"]*)"' | get -o 0.v
            {value: ($name | default ($f.name | path parse | get stem)), description: ($detail | default '')}
        }
}

# The scheduler's jobs, described by their schedule and what they run.
@refresh --watch [config]
def loco-jobs [--environment: string, --config: string]: nothing -> table<value: string, description: string> {
    loco-scheduler-jobs $environment $config
    | each {|j| {value: $j.name, description: $"($j.job.schedule? | default '') · ($j.job.run? | default '')"} }
}

# The tags of the scheduler's jobs, described by the jobs that carry them.
@refresh --watch [config]
def loco-job-tags [--environment: string, --config: string]: nothing -> table<value: string, description: string> {
    loco-scheduler-jobs $environment $config
    | each {|j| $j.job.tags? | default [] | each {|tag| {tag: $tag, job: $j.name} } } | flatten
    | group-by tag | items {|tag, rows| {value: $tag, description: ($rows.job | str join ', ')} }
}

# The templates `generate override` can copy: the files and directories under src/templates of
# the loco-gen crate that Cargo.lock pins, from cargo's registry.
@refresh --watch [Cargo.lock]
def loco-templates []: nothing -> table<value: string, description: string> {
    let lock = loco-find-up Cargo.lock
    if $lock == null { return [] }
    let version = try {
        open --raw ($lock | path join Cargo.lock) | from toml | get package | where name == loco-gen | get -o 0.version
    } catch { null }
    if $version == null { return [] }
    let registry = $env.CARGO_HOME? | default ($nu.home-dir | path join .cargo) | path join registry src
    if not ($registry | path exists) { return [] }
    let templates = ls $registry | get name | each {|r| $r | path join $"loco-gen-($version)" src templates }
    | where ($it | path exists) | get -o 0
    if $templates == null { return [] }
    glob ($templates | path join '**' '*')
    | each {|p|
            let kind = if ($p | path type) == dir { 'All the templates under it' } else { 'Template' }
            {value: ($p | path relative-to $templates | str replace --all '\' '/'), description: $kind}
        }
    | where value != '' | sort-by value
}

# A model field: `name:type`, the type optionally marked `!` (not null) or `^` (unique) and
# followed by `:`-separated parameters (`price:decimal_len!:8:2`, `state:enum:draft,live`).
type loco-field = [column: string@none ":" type: string@$LOCO_FIELD_TYPES (string@$LOCO_FIELD_FLAGS)* (":" param: string@none)*]

# --- cargo loco -----------------------------------------------------------------------------------

# The CLI of a Loco app.
export extern "cargo loco" [
    --environment(-e): string@loco-environments  # The environment (default: LOCO_ENV, else development)
]

# Help or version instead of a command. Declared last: declared first, it keeps `cargo loco -e x`
# from reaching the subcommands.
export extern "cargo loco" [
    (
        --help(-h)  # Print help
        | --version(-V)  # Print version
    )
]

# Start the app.
@alias [s]
@at-most-one [--all --scheduler]
export extern "cargo loco start" [
    (
        --worker(-w)[=]: list<string@none>  # Start a worker only (=tag1,tag2: only the jobs with these tags)
        | --server-and-worker(-s)  # Start the server and a worker in the same process
        | --all(-a)  # Start the server, a worker and the scheduler in the same process
    )?
    --scheduler  # Also run the scheduler
    --binding(-b): string@none  # The address the server binds to
    --port(-p): int@none  # The port the server listens on
    --no-banner(-n)  # Do not display the banner
    --environment(-e): string@loco-environments  # The environment (default: LOCO_ENV, else development)
    --help(-h)  # Print help
]

# Watch the app and restart it on changes.
@alias [w]
export extern "cargo loco watch" [
    (
        --worker(-w)[=]: list<string@none>  # Start a worker only (=tag1,tag2: only the jobs with these tags)
        | --server-and-worker(-s)  # Start the server and a worker in the same process
    )?
    --scheduler  # Also run the scheduler
    --environment(-e): string@loco-environments  # The environment (default: LOCO_ENV, else development)
    --help(-h)  # Print help
]

# Describe all the application's endpoints.
export extern "cargo loco routes" [
    --environment(-e): string@loco-environments  # The environment (default: LOCO_ENV, else development)
    --help(-h)  # Print help
]

# Describe all the application's middlewares.
export extern "cargo loco middleware" [
    --config(-c)  # Also print each middleware's configuration
    --environment(-e): string@loco-environments  # The environment (default: LOCO_ENV, else development)
    --help(-h)  # Print help
]

# Run a task of the app.
@alias [t]
export extern "cargo loco task" [
    name?: string@loco-tasks  # The task to run (none: list the tasks)
    ...params: string@none  # Arguments for the task, passed through (key:value pairs are readable as vars)
    --environment(-e): string@loco-environments  # The environment (default: LOCO_ENV, else development)
    --help(-h)  # Print help
]

# Run the scheduler.
export extern "cargo loco scheduler" [
    (
        --name(-n): string@loco-jobs  # Run only this job
        | --tag(-t): string@loco-job-tags  # Run only the jobs with this tag
    )?
    --config(-c): path  # A dedicated scheduler config file (default: the scheduler section of the environment's config)
    --list(-l)  # List the configured jobs
    --environment(-e): string@loco-environments  # The environment (default: LOCO_ENV, else development)
    --help(-h)  # Print help
]

# Validate and diagnose the configuration.
export extern "cargo loco doctor" [
    --config(-c)  # Print the current configuration
    --production(-p)  # Check the production environment, skipping development-only checks (deprecated: -e production)
    --environment(-e): string@loco-environments  # The environment (default: LOCO_ENV, else development)
    --help(-h)  # Print help
]

# Display the app's version.
export extern "cargo loco version" [
    --environment(-e): string@loco-environments  # The environment (default: LOCO_ENV, else development)
    --help(-h)  # Print help
]

# --- cargo loco db --------------------------------------------------------------------------------

# Perform database operations (apps with the with-db feature).
export extern "cargo loco db" [
    --environment(-e): string@loco-environments  # The environment (default: LOCO_ENV, else development)
    --help(-h)  # Print help
]

# Create the database.
export extern "cargo loco db create" [
    --environment(-e): string@loco-environments  # The environment (default: LOCO_ENV, else development)
    --help(-h)  # Print help
]

# Run the pending migrations (up).
export extern "cargo loco db migrate" [
    --environment(-e): string@loco-environments  # The environment (default: LOCO_ENV, else development)
    --help(-h)  # Print help
]

# Roll back migrations (one by default).
export extern "cargo loco db down" [
    steps?: int@none  # How many migrations to roll back (default: 1)
    --environment(-e): string@loco-environments  # The environment (default: LOCO_ENV, else development)
    --help(-h)  # Print help
]

# Drop all tables, then reapply all migrations.
export extern "cargo loco db reset" [
    --environment(-e): string@loco-environments  # The environment (default: LOCO_ENV, else development)
    --help(-h)  # Print help
]

# Show the status of the migrations.
export extern "cargo loco db status" [
    --environment(-e): string@loco-environments  # The environment (default: LOCO_ENV, else development)
    --help(-h)  # Print help
]

# Generate the entity .rs files from the database schema (debug builds).
export extern "cargo loco db entities" [
    --environment(-e): string@loco-environments  # The environment (default: LOCO_ENV, else development)
    --help(-h)  # Print help
]

# Truncate the data in all tables (without dropping them).
export extern "cargo loco db truncate" [
    --environment(-e): string@loco-environments  # The environment (default: LOCO_ENV, else development)
    --help(-h)  # Print help
]

# Seed the database with initial data, or dump its tables to files.
export extern "cargo loco db seed" [
    --reset(-r)  # Clear all data in the database before seeding
    --dump(-d)  # Dump all database tables to files
    --dump-tables: list<string@none>  # Dump only these tables (a,b,c)
    --from: directory  # The folder with the seed files (default: src/fixtures)
    --environment(-e): string@loco-environments  # The environment (default: LOCO_ENV, else development)
    --help(-h)  # Print help
]

# Dump the database schema.
export extern "cargo loco db schema" [
    --environment(-e): string@loco-environments  # The environment (default: LOCO_ENV, else development)
    --help(-h)  # Print help
]

# --- cargo loco jobs ------------------------------------------------------------------------------

# Manage the jobs queue (apps with the worker feature).
export extern "cargo loco jobs" [
    --environment(-e): string@loco-environments  # The environment (default: LOCO_ENV, else development)
    --help(-h)  # Print help
]

# Cancel the jobs with a name, setting their status to cancelled.
export extern "cargo loco jobs cancel" [
    --name: string@none  # The name of the jobs to cancel (required)
    --environment(-e): string@loco-environments  # The environment (default: LOCO_ENV, else development)
    --help(-h)  # Print help
]

# Delete the jobs that are completed or cancelled.
export extern "cargo loco jobs tidy" [
    --environment(-e): string@loco-environments  # The environment (default: LOCO_ENV, else development)
    --help(-h)  # Print help
]

# Delete jobs by their age in days.
export extern "cargo loco jobs purge" [
    --max-age: int@none  # Delete the jobs older than this many days (default: 90)
    --status: list<string@$LOCO_JOB_STATUSES>  # The statuses to delete (default: completed,failed,cancelled)
    --dump: path  # Save the jobs to this file before deleting them
    --environment(-e): string@loco-environments  # The environment (default: LOCO_ENV, else development)
    --help(-h)  # Print help
]

# Save the details of all jobs to files in a folder.
export extern "cargo loco jobs dump" [
    --status: list<string@$LOCO_JOB_STATUSES>  # Save only the jobs with these statuses
    --folder(-f): directory  # The folder to save the job files to (default: .)
    --environment(-e): string@loco-environments  # The environment (default: LOCO_ENV, else development)
    --help(-h)  # Print help
]

# Import jobs from a file.
export extern "cargo loco jobs import" [
    --file(-f): path  # The file with the job details to import (required)
    --environment(-e): string@loco-environments  # The environment (default: LOCO_ENV, else development)
    --help(-h)  # Print help
]

# Move failed jobs back to queued so they run again.
export extern "cargo loco jobs retry" [
    --id: string@none  # Retry only this job (default: every failed job)
    --environment(-e): string@loco-environments  # The environment (default: LOCO_ENV, else development)
    --help(-h)  # Print help
]

# Move jobs stranded in processing by a crashed worker back to queued.
export extern "cargo loco jobs requeue" [
    --from-age: int@none  # Only the jobs processing for longer than this many minutes (default: 0)
    --environment(-e): string@loco-environments  # The environment (default: LOCO_ENV, else development)
    --help(-h)  # Print help
]

# --- cargo loco generate --------------------------------------------------------------------------

# Generate code from Loco's templates (debug builds).
@alias [g]
export extern "cargo loco generate" [
    --environment(-e): string@loco-environments  # The environment (default: LOCO_ENV, else development)
    --help(-h)  # Print help
]

# Generate a model, its migration and a test.
export extern "cargo loco generate model" [
    name: string@none  # The name of the model
    ...fields: [field: loco-field]  # The fields, as name:type (title:string! hits:int author:references)
    --without-tz  # Leave out the created_at and updated_at timestamps
    --environment(-e): string@loco-environments  # The environment (default: LOCO_ENV, else development)
    --help(-h)  # Print help
]

# Generate a migration (CreatePosts, AddNameToUsers, RemoveAgeFromUsers, AddUserRefToPosts, ...).
export extern "cargo loco generate migration" [
    name: string@none  # The name of the migration; its form picks what it does
    ...fields: [field: loco-field]  # The fields, as name:type (title:string! hits:int)
    --without-tz  # Leave out the created_at and updated_at timestamps
    --environment(-e): string@loco-environments  # The environment (default: LOCO_ENV, else development)
    --help(-h)  # Print help
]

# Generate a CRUD scaffold: a model and a controller.
export extern "cargo loco generate scaffold" [
    name: string@none  # The name of the resource
    ...fields: [field: loco-field]  # The fields, as name:type (title:string! user:references)
    --without-tz  # Leave out the created_at and updated_at timestamps
    --no-auth  # Generate public routes (by default the handlers require a JWT)
    --environment(-e): string@loco-environments  # The environment (default: LOCO_ENV, else development)
    --help(-h)  # Print help
]

# Generate a controller and its test.
export extern "cargo loco generate controller" [
    name: string@none  # The name of the controller
    ...actions: string@none  # The actions to generate (list remove update)
    --auth  # Require a JWT in every generated handler (by default they are public)
    --environment(-e): string@loco-environments  # The environment (default: LOCO_ENV, else development)
    --help(-h)  # Print help
]

# Generate a task.
export extern "cargo loco generate task" [
    name: string@none  # The name of the task
    --environment(-e): string@loco-environments  # The environment (default: LOCO_ENV, else development)
    --help(-h)  # Print help
]

# Generate a configuration template for the scheduler's jobs.
export extern "cargo loco generate scheduler" [
    --environment(-e): string@loco-environments  # The environment (default: LOCO_ENV, else development)
    --help(-h)  # Print help
]

# Generate a background worker.
export extern "cargo loco generate worker" [
    name: string@none  # The name of the worker
    --environment(-e): string@loco-environments  # The environment (default: LOCO_ENV, else development)
    --help(-h)  # Print help
]

# Generate a mailer.
export extern "cargo loco generate mailer" [
    name: string@none  # The name of the mailer
    --environment(-e): string@loco-environments  # The environment (default: LOCO_ENV, else development)
    --help(-h)  # Print help
]

# Generate a notifier: a notification delivered in the background to Slack, webhooks and email.
export extern "cargo loco generate notifier" [
    name: string@none  # The name of the notifier
    --environment(-e): string@loco-environments  # The environment (default: LOCO_ENV, else development)
    --help(-h)  # Print help
]

# Generate a data loader.
export extern "cargo loco generate data" [
    name: string@none  # The name of the data loader
    --environment(-e): string@loco-environments  # The environment (default: LOCO_ENV, else development)
    --help(-h)  # Print help
]

# Generate OAuth sign-in for a provider: a controller, its config and the auth_oauth feature.
export extern "cargo loco generate oauth" [
    provider: string@$LOCO_OAUTH_PROVIDERS  # The provider (another name, such as okta, is a generic OAuth2/OIDC provider)
    --environment(-e): string@loco-environments  # The environment (default: LOCO_ENV, else development)
    --help(-h)  # Print help
]

# Generate a deployment infrastructure.
export extern "cargo loco generate deployment" [
    kind: string@$LOCO_DEPLOYMENTS  # The kind of deployment
    --environment(-e): string@loco-environments  # The environment (default: LOCO_ENV, else development)
    --help(-h)  # Print help
]

# Copy generator templates into the app to take control of them (delete a copy to go back).
export extern "cargo loco generate override" [
    template?: string@loco-templates  # The template or directory of templates to copy (. for all)
    --info  # List the templates under it instead of copying them
    --environment(-e): string@loco-environments  # The environment (default: LOCO_ENV, else development)
    --help(-h)  # Print help
]
