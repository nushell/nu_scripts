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

# The subcommands, for `help`.
const LOCO_COMMANDS = {
    start: "Start the app"
    db: "Perform database operations"
    routes: "Describe all the application's endpoints"
    middleware: "Describe all the application's middlewares"
    task: "Run a task of the app"
    jobs: "Manage the jobs queue"
    scheduler: "Run the scheduler"
    generate: "Generate code from Loco's templates"
    doctor: "Validate and diagnose the configuration"
    version: "Display the app's version"
    watch: "Watch the app and restart it on changes"
}

const LOCO_JOB_STATUSES = {
    queued: "Waiting for a worker"
    processing: "Taken by a worker"
    completed: "Finished successfully"
    failed: "Finished with an error"
    cancelled: "Cancelled (jobs cancel)"
}

const LOCO_DEPLOYMENTS = {
    docker: "A Dockerfile and .dockerignore"
    nginx: "An nginx reverse-proxy configuration"
    lambda: "An AWS Lambda deployment"
}

const LOCO_OAUTH_PROVIDERS = {
    github: "Sign in with GitHub"
    google: "Sign in with Google"
}

# The column types of `name:type` model fields.
const LOCO_FIELD_TYPES = {
    string: "String"
    text: "Long text"
    uuid: "UUID"
    bool: "Boolean (cannot be unique)"
    date: "Date"
    time: "Time of day"
    date_time: "Date and time"
    tstz: "Timestamp with time zone (cannot be unique)"
    json: "JSON (cannot be unique: use jsonb)"
    jsonb: "Binary JSON"
    blob: "Binary data"
    money: "Money (Decimal)"
    decimal: "Decimal"
    decimal_len: "Decimal with precision and scale (decimal_len:P:S)"
    float: "32-bit float"
    double: "64-bit float"
    small_int: "16-bit integer"
    small_unsigned: "16-bit integer"
    int: "64-bit integer"
    big_int: "64-bit integer"
    unsigned: "Unsigned 64-bit integer"
    big_unsigned: "Unsigned 64-bit integer"
    var_binary: "Variable-length binary (var_binary:N)"
    binary_len: "Fixed-length binary (binary_len:N)"
    enum: "One of the listed values (enum:a,b,c)"
    array: "An array of string, int, big_int, float, double or bool (array:int)"
    references: "A foreign key, not null (references:FIELD names it)"
    "references?": "A nullable foreign key (references?:FIELD names it)"
}

# The element types of `array` fields.
const LOCO_ARRAY_TYPES = {
    string: "Strings"
    int: "64-bit integers"
    big_int: "64-bit integers"
    float: "32-bit floats"
    double: "64-bit floats"
    bool: "Booleans"
}

const LOCO_FIELD_FLAGS = {
    "!": "Not null"
    "^": "Unique and not null"
}

# The environments of the app: config/<env>.yaml.
@refresh --watch [config]
def loco-environments []: nothing -> table<value: string, description: string> {
    let root = loco-find-up Cargo.toml
    if $root == null { return [] }
    let dir = $root | path join config
    if not ($dir | path exists) { return [] }
    %ls $dir | where type == file and ($it.name | str ends-with '.yaml')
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
    %ls $dir | where type == file and ($it.name | str ends-with '.rs') and ($it.name | path basename) != mod.rs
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
    let templates = %ls $registry | get name | each {|r| $r | path join $"loco-gen-($version)" src templates }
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
# followed by `:`-separated parameters (`tags:array:string`, `price:decimal_len!:8:2`,
# `state:enum:draft,live`).
type loco-field = [column: string ":" (
    "array" (flag: string@$LOCO_FIELD_FLAGS)? ":" item: string@$LOCO_ARRAY_TYPES
    | type: string@$LOCO_FIELD_TYPES (flag: string@$LOCO_FIELD_FLAGS)? (":" param: string)*
)]

# --- cargo loco -----------------------------------------------------------------------------------

# Help
type cargo-loco-flags = (
    --help(-h)  # Print help
)

# The CLI of a Loco app.
@global [--environment]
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
@at-most-one [--all --scheduler]
export extern "cargo loco start(s)" [
    (
        --worker(-w)[=]: list<string>  # Start a worker only (=tag1,tag2: only the jobs with these tags)
        | --server-and-worker(-s)  # Start the server and a worker in the same process
        | --all(-a)  # Start the server, a worker and the scheduler in the same process
    )?
    --scheduler  # Also run the scheduler
    --binding(-b): string  # The address the server binds to
    --port(-p): int  # The port the server listens on
    --no-banner(-n)  # Do not display the banner
    ...cargo-loco-flags
]

# Watch the app and restart it on changes.
export extern "cargo loco watch(w)" [
    (
        --worker(-w)[=]: list<string>  # Start a worker only (=tag1,tag2: only the jobs with these tags)
        | --server-and-worker(-s)  # Start the server and a worker in the same process
    )?
    --scheduler  # Also run the scheduler
    ...cargo-loco-flags
]

# Describe all the application's endpoints.
export extern "cargo loco routes" [
    ...cargo-loco-flags
]

# Describe all the application's middlewares.
export extern "cargo loco middleware" [
    --config(-c)  # Also print each middleware's configuration
    ...cargo-loco-flags
]

# Run a task of the app.
export extern "cargo loco task(t)" [
    name?: string@loco-tasks  # The task to run (none: list the tasks)
    ...params: string  # Arguments for the task, passed through (key:value pairs are readable as vars)
    ...cargo-loco-flags
]

# Run the scheduler.
export extern "cargo loco scheduler" [
    (
        --name(-n): string@loco-jobs  # Run only this job
        | --tag(-t): string@loco-job-tags  # Run only the jobs with this tag
    )?
    --config(-c): path  # Scheduler config file (default: the environment's config)
    --list(-l)  # List the configured jobs
    ...cargo-loco-flags
]

# Validate and diagnose the configuration.
export extern "cargo loco doctor" [
    --config(-c)  # Print the current configuration
    --production(-p)  # Check production, without the development-only checks (deprecated)
    ...cargo-loco-flags
]

# Display the app's version.
export extern "cargo loco version" [
    ...cargo-loco-flags
]

# Print the help of cargo loco or of a subcommand.
export extern "cargo loco help" [
    command?: string@$LOCO_COMMANDS  # The subcommand to describe
]

# --- cargo loco db --------------------------------------------------------------------------------

# Perform database operations (apps with the with-db feature).
export extern "cargo loco db" [
    ...cargo-loco-flags
]

# Create the database.
export extern "cargo loco db create" [
    ...cargo-loco-flags
]

# Run the pending migrations (up).
export extern "cargo loco db migrate" [
    ...cargo-loco-flags
]

# Roll back migrations (one by default).
export extern "cargo loco db down" [
    steps?: int  # How many migrations to roll back (default: 1)
    ...cargo-loco-flags
]

# Drop all tables, then reapply all migrations.
export extern "cargo loco db reset" [
    ...cargo-loco-flags
]

# Show the status of the migrations.
export extern "cargo loco db status" [
    ...cargo-loco-flags
]

# Generate the entity .rs files from the database schema (debug builds).
export extern "cargo loco db entities" [
    ...cargo-loco-flags
]

# Truncate the data in all tables (without dropping them).
export extern "cargo loco db truncate" [
    ...cargo-loco-flags
]

# Seed the database with initial data, or dump its tables to files.
export extern "cargo loco db seed" [
    --reset(-r)  # Clear all data in the database before seeding
    --dump(-d)  # Dump all database tables to files
    --dump-tables: list<string>  # Dump only these tables (a,b,c)
    --from: directory  # The folder with the seed files (default: src/fixtures)
    ...cargo-loco-flags
]

# Dump the database schema.
export extern "cargo loco db schema" [
    ...cargo-loco-flags
]

# --- cargo loco jobs ------------------------------------------------------------------------------

# Manage the jobs queue (apps with the worker feature).
export extern "cargo loco jobs" [
    ...cargo-loco-flags
]

# Cancel the jobs with a name, setting their status to cancelled.
export extern "cargo loco jobs cancel" [
    (--name: string)  # The name of the jobs to cancel
    ...cargo-loco-flags
]

# Delete the jobs that are completed or cancelled.
export extern "cargo loco jobs tidy" [
    ...cargo-loco-flags
]

# Delete jobs by their age in days.
export extern "cargo loco jobs purge" [
    --max-age: int  # Delete the jobs older than this many days (default: 90)
    --status: list<string@$LOCO_JOB_STATUSES>  # The statuses to delete (default: completed,failed,cancelled)
    --dump: path  # Save the jobs to this file before deleting them
    ...cargo-loco-flags
]

# Save the details of all jobs to files in a folder.
export extern "cargo loco jobs dump" [
    --status: list<string@$LOCO_JOB_STATUSES>  # Save only the jobs with these statuses
    --folder(-f): directory  # The folder to save the job files to (default: .)
    ...cargo-loco-flags
]

# Import jobs from a file.
export extern "cargo loco jobs import" [
    (--file(-f): path)  # The file with the job details to import
    ...cargo-loco-flags
]

# Move failed jobs back to queued so they run again.
export extern "cargo loco jobs retry" [
    --id: string  # Retry only this job (default: every failed job)
    ...cargo-loco-flags
]

# Move jobs stranded in processing by a crashed worker back to queued.
export extern "cargo loco jobs requeue" [
    --from-age: int  # Only the jobs processing for longer than this many minutes (default: 0)
    ...cargo-loco-flags
]

# --- cargo loco generate --------------------------------------------------------------------------

# Generate code from Loco's templates (debug builds).
export extern "cargo loco generate(g)" [
    ...cargo-loco-flags
]

# Generate a model, its migration and a test.
export extern "cargo loco generate model" [
    name: string  # The name of the model
    ...fields: [field: loco-field]  # The fields, as name:type (title:string! hits:int author:references)
    --without-tz  # Leave out the created_at and updated_at timestamps
    ...cargo-loco-flags
]

# Generate a migration (CreatePosts, AddNameToUsers, RemoveAgeFromUsers, AddUserRefToPosts, ...).
export extern "cargo loco generate migration" [
    name: string  # The name of the migration; its form picks what it does
    ...fields: [field: loco-field]  # The fields, as name:type (title:string! hits:int)
    --without-tz  # Leave out the created_at and updated_at timestamps
    ...cargo-loco-flags
]

# Generate a CRUD scaffold: a model and a controller.
export extern "cargo loco generate scaffold" [
    name: string  # The name of the resource
    ...fields: [field: loco-field]  # The fields, as name:type (title:string! user:references)
    --without-tz  # Leave out the created_at and updated_at timestamps
    --no-auth  # Generate public routes (by default the handlers require a JWT)
    ...cargo-loco-flags
]

# Generate a controller and its test.
export extern "cargo loco generate controller" [
    name: string  # The name of the controller
    ...actions: string  # The actions to generate (list remove update)
    --auth  # Require a JWT in every generated handler (by default they are public)
    ...cargo-loco-flags
]

# Generate a task.
export extern "cargo loco generate task" [
    name: string  # The name of the task
    ...cargo-loco-flags
]

# Generate a configuration template for the scheduler's jobs.
export extern "cargo loco generate scheduler" [
    ...cargo-loco-flags
]

# Generate a background worker.
export extern "cargo loco generate worker" [
    name: string  # The name of the worker
    ...cargo-loco-flags
]

# Generate a mailer.
export extern "cargo loco generate mailer" [
    name: string  # The name of the mailer
    ...cargo-loco-flags
]

# Generate a notifier: a notification delivered in the background to Slack, webhooks and email.
export extern "cargo loco generate notifier" [
    name: string  # The name of the notifier
    ...cargo-loco-flags
]

# Generate a data loader.
export extern "cargo loco generate data" [
    name: string  # The name of the data loader
    ...cargo-loco-flags
]

# Generate OAuth sign-in for a provider: a controller, its config and the auth_oauth feature.
export extern "cargo loco generate oauth" [
    provider: string@$LOCO_OAUTH_PROVIDERS  # The provider (another name, such as okta, is a generic OAuth2/OIDC provider)
    ...cargo-loco-flags
]

# Generate a deployment infrastructure.
export extern "cargo loco generate deployment" [
    kind: string@$LOCO_DEPLOYMENTS  # The kind of deployment
    ...cargo-loco-flags
]

# Copy generator templates into the app to take control of them (delete a copy to go back).
export extern "cargo loco generate override" [
    template?: string@loco-templates  # The template or directory of templates to copy (. for all)
    --info  # List the templates under it instead of copying them
    ...cargo-loco-flags
]
