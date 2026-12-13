# Nushell completion module for Cloudflare Workers Wrangler v3/v4 CLI

const WRANGLER_COMPAT_FLAGS = {
  nodejs_compat: "Enable Node.js built-in module compatibility layer"
  nodejs_compat_v2: "Enable enhanced Node.js compatibility v2"
  nodejs_als: "Enable Node.js AsyncLocalStorage API"
  streams_enable_constructors: "Allow standard ReadableStream/WritableStream constructors"
  transformstream_enable_standard_constructor: "Allow standard TransformStream constructor"
  export_commonjs_default: "Export default on CommonJS Worker modules"
  no_nodejs_compat_v2: "Opt out of Node.js compatibility v2"
}

const WRANGLER_R2_LOCATIONS = {
  wnam: "Western North America"
  enam: "Eastern North America"
  weur: "Western Europe"
  eeur: "Eastern Europe"
  apac: "Asia-Pacific"
  oc: "Oceania"
}

def load-wrangler-config [config_path?: string]: nothing -> record {
  let candidates = (if ($config_path | default "" | is-not-empty) {
    [($config_path | path expand)]
  } else {
    ["wrangler.jsonc" "wrangler.json" "wrangler.toml"]
  })
  for f in $candidates {
    if ($f | path exists) {
      if ($f | str ends-with ".toml") {
        return (try { open $f } catch { {} })
      } else {
        let raw = (try { open --raw $f } catch { "" })
        if ($raw | is-not-empty) {
          return (try { $raw | from json } catch { {} })
        }
      }
    }
  }
  {}
}

@refresh --watch [wrangler.toml wrangler.json wrangler.jsonc]
def wrangler-envs [--config: string]: nothing -> table<env: string, description: string> {
  let doc = (load-wrangler-config $config)
  let envs = ($doc.env? | default {})
  mut rows = []
  for entry in ($envs | transpose k v) {
    let name = ($entry.k | into string)
    let wname = ($entry.v.name? | default "" | into string)
    let suffix = (if ($wname | is-not-empty) { $" [worker: ($wname)]" } else { "" })
    $rows = ($rows | append {
      env: $name
      description: $"Wrangler environment [env.($name)]($suffix)"
    })
  }
  $rows
}

def collect-scope-bindings [scope: record, env_label: string]: nothing -> list<record> {
  mut rows = []
  for kv in ($scope.kv_namespaces? | default []) {
    let b = ($kv.binding? | default "" | into string)
    let id = ($kv.id? | default "" | into string)
    if ($b | is-not-empty) {
      $rows = ($rows | append {kind: "kv_binding", value: $b, description: $"KV binding [($env_label)] id=($id)"})
    }
    if ($id | is-not-empty) {
      $rows = ($rows | append {kind: "kv_id", value: $id, description: $"KV namespace ID for ($b) [($env_label)]"})
    }
  }
  for r2 in ($scope.r2_buckets? | default []) {
    let b = ($r2.binding? | default "" | into string)
    let bkt = ($r2.bucket_name? | default "" | into string)
    if ($bkt | is-not-empty) {
      $rows = ($rows | append {kind: "r2", value: $bkt, description: $"R2 bucket bound to ($b) [($env_label)]"})
    }
  }
  for d1 in ($scope.d1_databases? | default []) {
    let b = ($d1.binding? | default "" | into string)
    let db = ($d1.database_name? | default "" | into string)
    if ($db | is-not-empty) {
      $rows = ($rows | append {kind: "d1", value: $db, description: $"D1 database bound to ($b) [($env_label)]"})
    }
    if ($b | is-not-empty) and ($b != $db) {
      $rows = ($rows | append {kind: "d1", value: $b, description: $"D1 binding for ($db) [($env_label)]"})
    }
  }
  for qp in ($scope.queues?.producers? | default []) {
    let q = ($qp.queue? | default "" | into string)
    if ($q | is-not-empty) {
      $rows = ($rows | append {kind: "queue", value: $q, description: $"Queue producer [($env_label)]"})
    }
  }
  for qc in ($scope.queues?.consumers? | default []) {
    let q = ($qc.queue? | default "" | into string)
    if ($q | is-not-empty) {
      $rows = ($rows | append {kind: "queue", value: $q, description: $"Queue consumer [($env_label)]"})
    }
  }
  for vec in ($scope.vectorize? | default []) {
    let idx = ($vec.index_name? | default "" | into string)
    if ($idx | is-not-empty) {
      $rows = ($rows | append {kind: "vectorize", value: $idx, description: $"Vectorize index [($env_label)]"})
    }
  }
  for hd in ($scope.hyperdrive? | default []) {
    let hid = ($hd.id? | default "" | into string)
    let b = ($hd.binding? | default "" | into string)
    if ($hid | is-not-empty) {
      $rows = ($rows | append {kind: "hyperdrive", value: $hid, description: $"Hyperdrive config ($b) [($env_label)]"})
    }
  }
  for wf in ($scope.workflows? | default []) {
    let wn = ($wf.name? | default "" | into string)
    if ($wn | is-not-empty) {
      $rows = ($rows | append {kind: "workflow", value: $wn, description: $"Cloudflare Workflow [($env_label)]"})
    }
  }
  for vr in (($scope.vars? | default {}) | transpose k v) {
    let k = ($vr.k | into string)
    if ($k | is-not-empty) {
      $rows = ($rows | append {kind: "var", value: $k, description: $"Configured var in ($env_label)"})
    }
  }
  $rows
}

@refresh --watch [wrangler.toml wrangler.json wrangler.jsonc]
def wrangler-bindings [--config: string, -e: string]: nothing -> table<kind: string, value: string, description: string> {
  let doc = (load-wrangler-config $config)
  if ($doc | is-empty) {
    return []
  }
  mut raw_rows = (collect-scope-bindings $doc "default")
  let envs = ($doc.env? | default {})
  let sel_env = ($e | default "")
  if ($sel_env | is-not-empty) {
    let sub = ($envs | get -o $sel_env | default {})
    if ($sub | is-not-empty) {
      $raw_rows = ((collect-scope-bindings $sub $"env.($sel_env)") | append $raw_rows)
    }
  } else {
    for entry in ($envs | transpose k v) {
      $raw_rows = ($raw_rows | append (collect-scope-bindings $entry.v $"env.($entry.k)"))
    }
  }
  mut seen = []
  mut dedup = []
  for r in $raw_rows {
    let sig = $"($r.kind):($r.value)"
    if not ($sig in $seen) {
      $seen = ($seen | append $sig)
      $dedup = ($dedup | append $r)
    }
  }
  $dedup
}

type wr-env = string@wrangler-envs.env | string
type wr-kv-binding = string@wrangler-bindings.value(kind: kv_binding) | string
type wr-kv-id = string@wrangler-bindings.value(kind: kv_id) | string
type wr-r2-bucket = string@wrangler-bindings.value(kind: r2) | string
type wr-r2-object-path = [bucket: wr-r2-bucket "/" key: text] | string
type wr-d1-db = string@wrangler-bindings.value(kind: d1) | string
type wr-queue = string@wrangler-bindings.value(kind: queue) | string
type wr-vectorize = string@wrangler-bindings.value(kind: vectorize) | string
type wr-hyperdrive = string@wrangler-bindings.value(kind: hyperdrive) | string
type wr-workflow = string@wrangler-bindings.value(kind: workflow) | string
type wr-var-name = string@wrangler-bindings.value(kind: var) | string
type wr-var-kv = [key: wr-var-name ":" value: string] | [key: wr-var-name "=" value: string]

# Cloudflare Workers & Developer Platform CLI (v3/v4)
@global
export extern wrangler [
  --config(-c): path # Path to wrangler.toml, wrangler.json, or wrangler.jsonc
  --env(-e): wr-env # Environment under [env.<name>] to target
  --env-file*: path # Path to .env file to load variables from
  --cwd: directory@cwd # Run Wrangler as if started in this directory
  --experimental-json-config # Support JSON/JSONC configuration features
  --version(-v) # Show Wrangler version number
]

# Initialize a new Cloudflare Worker or Wrangler configuration
@example "Initialize a project with a skeleton configuration" "wrangler init <project_name>"
export extern "wrangler init" [
  name?: string # Name of the Worker project directory
  --yes(-y) # Accept default initialization settings
  --from-dash: string # Fetch existing Worker code and bindings from Cloudflare dashboard
]

# Start a local server for developing your Worker with workerd
@example "Start a local development server" "wrangler dev --host <hostname>"
export extern "wrangler dev" [
  script?: path # Entrypoint script path overriding config main
  --name: string # Name of the Worker
  --compatibility-date: string # Workers runtime compatibility date (YYYY-MM-DD)
  --compatibility-flags: ...string@$WRANGLER_COMPAT_FLAGS | string # Runtime compatibility flags
  --latest # Use the latest version of the Workers runtime
  --ip: string # IP address for local workerd HTTP listener
  --port: int # Port for local workerd HTTP listener
  --inspector-port: int # Port for Chrome DevTools V8 inspector
  --routes: ...string # Routes to bind when running --remote
  --host: string # Hostheader override for upstream requests
  --local-protocol: string@[http https] # Protocol served locally
  --upstream-protocol: string@[http https] # Protocol used to contact upstream origin
  --assets: directory # Static assets directory
  --site: directory # Workers Sites legacy asset directory
  --var*: wr-var-kv # Inject environment variable binding key:value
  --define*: [key: string ":" value: string] # Compile-time esbuild define replacement
  --alias*: [mod: string ":" target: string] # Module import alias replacement
  --jsx-factory: string # Custom JSX element factory
  --jsx-fragment: string # Custom JSX fragment factory
  --tsconfig: path # Custom tsconfig.json path
  --minify # Minify bundled JavaScript output
  --persist-to: directory # Directory for local KV/R2/D1/DO state persistence
  (--local | --remote)? # Run locally in workerd or remotely on Cloudflare edge
  --test-scheduled # Expose /__scheduled endpoint to test Cron Triggers
  --log-level: string@[debug info log warn error none] # Console verbosity level
  --show-interactive-dev-session: bool # Toggle interactive hotkey footer
  --live-reload # Reload HTML automatically on asset edits
]

# Deploy your Worker to Cloudflare
@example "Publish the worker script" "wrangler publish"
export extern "wrangler deploy(publish)" [
  script?: path # Entrypoint Worker script path
  --name: string # Worker name override
  --compatibility-date: string # Runtime compatibility date (YYYY-MM-DD)
  --compatibility-flags: ...string@$WRANGLER_COMPAT_FLAGS | string # Runtime compatibility flags
  --latest # Use latest Workers runtime date
  --assets: directory # Static assets directory to upload
  --var*: wr-var-kv # Set plain-text variable bindings
  --define*: [key: string ":" value: string] # Build-time constant replacements
  --alias*: [mod: string ":" target: string] # Build-time module aliases
  --triggers(--schedule --schedules)*: string # Cron trigger expressions
  --routes*: string # Route patterns to bind
  --domains*: string # Custom domains to attach
  --jsx-factory: string # Custom JSX factory
  --jsx-fragment: string # Custom JSX fragment
  --tsconfig: path # Custom tsconfig.json file
  --minify # Minify bundled Worker output
  --keep-vars # Preserve dashboard-configured variables not in config
  --no-bundle # Skip internal esbuild bundling
  --outdir: directory # Write bundled artifacts to directory
  --outfile: path # Write bundled script to file
  --dry-run # Bundle and validate without uploading to Cloudflare
  --metafile: path # Output esbuild bundle analysis metafile
  --upload-source-maps # Upload source maps for stack trace symbolication
  --dispatch-namespace: string # Workers for Platforms dispatch namespace
  --containers-rollout: string@[immediate gradual] # Rollout mode for attached Containers
]

# Inspect Worker deployment history
export extern "wrangler deployments" []
export extern "wrangler deployments list" [--name: string, --format: string@[pretty json]]
export extern "wrangler deployments status" [--name: string, --format: string@[pretty json]]
export extern "wrangler deployments view" [deployment_id?: string, --name: string]

# Roll back a Worker to a previous version deployment
export extern "wrangler rollback" [
  version_id?: string # Target Worker version UUID to roll back to
  --name: string # Worker name
  --message(-m): string # Reason recorded for rollback
  --yes(-y) # Skip rollback confirmation prompt
]

# Delete an entire Worker and its routes from Cloudflare
export extern "wrangler delete" [
  script?: path # Optional script path to infer Worker name
  --name: string # Explicit Worker name to delete
  --dry-run # Validate without deleting
  --force # Delete without confirmation prompt
]

# Start a live log tailing session for a deployed Worker
export extern "wrangler tail" [
  worker?: string # Name of deployed Worker to stream logs from
  --format: string@[json pretty] # Log output format
  --status*: string@[ok error canceled] # Filter events by invocation outcome
  --header: string # Filter requests matching HTTP header
  --method*: string@[GET POST PUT PATCH DELETE HEAD OPTIONS] # Filter by HTTP request method
  --search: string # Substring filter on console.log payloads
  --sampling-rate: float # Fraction of requests to sample (0.0 to 1.0)
  --ip*: string # Filter by client IP address (or 'self')
  --version-id: string # Filter logs to a specific Worker Version UUID
]

# Generate TypeScript Env ambient binding types from Wrangler configuration
export extern "wrangler types" [
  path?: path # Output .d.ts file path (default worker-configuration.d.ts)
  --env-interface: string # Name of generated TypeScript interface (default Env)
  --include-runtime: bool # Generate full workerd runtime types alongside Env
  --include-env: bool # Generate Env bindings interface
  --strict-vars: bool # Generate literal union types for vars
  --check # Exit non-zero if existing types file is out of date
]

# Validate Worker configuration and startup compatibility
export extern "wrangler check" []
export extern "wrangler check startup" [--args: string, --worker-bundle: path]

# Authenticate, inspect user session, open docs, and configure telemetry
export extern "wrangler login" [
  --scopes-list # List all OAuth scopes Wrangler can request
  --scopes: ...string # Specific OAuth scopes to authorize
  --browser: bool # Automatically open system browser for OAuth flow
  --callback-host: string # Local OAuth callback bind address
  --callback-port: int # Local OAuth callback listen port
]
export extern "wrangler logout" []
export extern "wrangler whoami" [--account: string]
export extern "wrangler docs" [query?: string, --yes(-y)]

export extern "wrangler telemetry" []
export extern "wrangler telemetry status" []
export extern "wrangler telemetry enable" []
export extern "wrangler telemetry disable" []

# Manage encrypted Worker Secrets
export extern "wrangler secret" []
export extern "wrangler secret put" [
  key: wr-var-name # Secret variable name
  --name: string # Worker name override
]
export extern "wrangler secret delete" [
  key: wr-var-name # Secret variable name to remove
  --name: string # Worker name override
  --force # Skip confirmation prompt
]
export extern "wrangler secret list" [
  --name: string # Worker name override
  --format: string@[json pretty] # Output format
]
export extern "wrangler secret bulk" [
  file?: path # JSON or .dev.vars file of KEY=VALUE secrets (omit for stdin)
  --name: string # Worker name override
]

# Manage Workers KV Namespaces, Keys, and Bulk operations
export extern "wrangler kv" []
export extern "wrangler kv namespace" []
export extern "wrangler kv namespace create" [namespace: string, --preview]
export extern "wrangler kv namespace list" []
export extern "wrangler kv namespace delete" [--binding: wr-kv-binding, --namespace-id: wr-kv-id, --preview: bool]
export extern "wrangler kv namespace rename" [old_name?: string, --namespace-id: wr-kv-id, --new-name: string]

type wr-kv-loc-flags = (
  --binding: wr-kv-binding # KV binding name from Wrangler config
  --namespace-id: wr-kv-id # Explicit KV namespace 32-hex ID
  --preview: bool # Target preview namespace instead of production
  (--local | --remote)? # Operate on local persistence or Cloudflare edge
  --persist-to: directory # Custom directory for local KV storage
)
export extern "wrangler kv key" []
export extern "wrangler kv key put" [
  key: string # Key name to write
  value?: string # Inline string value (omit when using --path)
  ...wr-kv-loc-flags
  --path: path # Read value bytes from local file
  --ttl: int # Time-to-live in seconds (minimum 60)
  --expiration: int # Unix epoch expiration timestamp
  --metadata: string # Arbitrary JSON metadata string attached to key
]
export extern "wrangler kv key get" [
  key: string # Key name to read
  ...wr-kv-loc-flags
  --text # Decode value as UTF-8 text instead of raw bytes
]
export extern "wrangler kv key list" [
  ...wr-kv-loc-flags
  --prefix: string # Only list keys beginning with prefix
]
export extern "wrangler kv key delete" [
  key: string # Key name to delete
  ...wr-kv-loc-flags
]

export extern "wrangler kv bulk" []
export extern "wrangler kv bulk put" [filename: path, ...wr-kv-loc-flags, --ttl: int, --expiration: int, --metadata: string]
export extern "wrangler kv bulk delete" [filename: path, ...wr-kv-loc-flags, --force(-f)]

# Manage Cloudflare R2 Object Storage buckets and objects
export extern "wrangler r2" []
export extern "wrangler r2 bucket" []
export extern "wrangler r2 bucket create" [
  name: string # R2 bucket name
  --location: string@$WRANGLER_R2_LOCATIONS # Bucket data location hint
  --storage-class(-s): string@[Standard InfrequentAccess] # Default object storage class
  --jurisdiction(-J): string@[eu fedramp] # Regulatory data residency jurisdiction
]
export extern "wrangler r2 bucket list" [--jurisdiction(-J): string@[eu fedramp]]
export extern "wrangler r2 bucket info" [bucket: wr-r2-bucket, --jurisdiction(-J): string@[eu fedramp], --json]
export extern "wrangler r2 bucket delete" [bucket: wr-r2-bucket, --jurisdiction(-J): string@[eu fedramp]]

export extern "wrangler r2 bucket cors" []
export extern "wrangler r2 bucket cors list" [bucket: wr-r2-bucket]
export extern "wrangler r2 bucket cors set" [bucket: wr-r2-bucket, --file: path, --force(-y)]
export extern "wrangler r2 bucket cors delete" [bucket: wr-r2-bucket, --force(-y)]

export extern "wrangler r2 bucket lifecycle" []
export extern "wrangler r2 bucket lifecycle list" [bucket: wr-r2-bucket]
export extern "wrangler r2 bucket lifecycle add" [bucket: wr-r2-bucket, name?: string, prefix?: string, --expire-days: int, --ia-transition-days: int, --abort-multipart-days: int, --force(-y)]
export extern "wrangler r2 bucket lifecycle remove" [bucket: wr-r2-bucket, --name: string]
export extern "wrangler r2 bucket lifecycle set" [bucket: wr-r2-bucket, --file: path, --force(-y)]

export extern "wrangler r2 bucket notification" []
export extern "wrangler r2 bucket notification list" [bucket: wr-r2-bucket]
export extern "wrangler r2 bucket notification create" [bucket: wr-r2-bucket, --event-types: ...string@[object-create object-delete], --queue: wr-queue, --prefix: string, --suffix: string]
export extern "wrangler r2 bucket notification delete" [bucket: wr-r2-bucket, --queue: wr-queue, --rule: string]

export extern "wrangler r2 bucket domain" []
export extern "wrangler r2 bucket domain list" [bucket: wr-r2-bucket]
export extern "wrangler r2 bucket domain get" [bucket: wr-r2-bucket, --domain: string]
export extern "wrangler r2 bucket domain add" [bucket: wr-r2-bucket, --domain: string, --zone-id: string, --min-tls: string@[1.0 1.1 1.2 1.3], --force(-y)]
export extern "wrangler r2 bucket domain remove" [bucket: wr-r2-bucket, --domain: string, --force(-y)]
export extern "wrangler r2 bucket domain update" [bucket: wr-r2-bucket, --domain: string, --min-tls: string@[1.0 1.1 1.2 1.3]]

export extern "wrangler r2 bucket catalog" []
export extern "wrangler r2 bucket catalog get" [bucket: wr-r2-bucket]
export extern "wrangler r2 bucket catalog enable" [bucket: wr-r2-bucket]
export extern "wrangler r2 bucket catalog disable" [bucket: wr-r2-bucket]

export extern "wrangler r2 bucket sippy" []
export extern "wrangler r2 bucket sippy get" [bucket: wr-r2-bucket]
export extern "wrangler r2 bucket sippy enable" [bucket: wr-r2-bucket, --provider: string@[aws gcs], --bucket: string, --region: string, --access-key-id: string, --secret-access-key: string]
export extern "wrangler r2 bucket sippy disable" [bucket: wr-r2-bucket]

export extern "wrangler r2 object" []
export extern "wrangler r2 object get" [
  object_path: wr-r2-object-path # Bucket/key object path
  --file(-f): path # Destination file path
  --pipe(-p) # Stream object payload directly to stdout
  (--local | --remote)? # Local persistence vs Cloudflare R2 edge
  --persist-to: directory
  --jurisdiction(-J): string@[eu fedramp]
]
export extern "wrangler r2 object put" [
  object_path: wr-r2-object-path # Bucket/key object path
  --file(-f): path # Source file to upload
  --pipe(-p) # Read payload from stdin
  --content-type(--ct): string # Content-Type MIME header
  --content-disposition(--cd): string # Content-Disposition header
  --content-encoding(--ce): string # Content-Encoding header
  --content-language(--cl): string # Content-Language header
  --cache-control(--cc): string # Cache-Control header
  --expires: string # Expires HTTP timestamp
  --storage-class(-s): string@[Standard InfrequentAccess] # Object storage tier
  (--local | --remote)?
  --persist-to: directory
  --jurisdiction(-J): string@[eu fedramp]
]
export extern "wrangler r2 object delete" [
  object_path: wr-r2-object-path # Bucket/key object path
  (--local | --remote)?
  --persist-to: directory
  --jurisdiction(-J): string@[eu fedramp]
]

# Manage Cloudflare D1 serverless SQLite databases
export extern "wrangler d1" []
export extern "wrangler d1 create" [
  name: string # D1 database name
  --location: string@$WRANGLER_R2_LOCATIONS # Primary database region hint
]
export extern "wrangler d1 list" [--json]
export extern "wrangler d1 info" [name: wr-d1-db, --json]
export extern "wrangler d1 delete" [name: wr-d1-db, --skip-confirmation(-y)]
export extern "wrangler d1 execute" [
  database: wr-d1-db # D1 database name or binding
  --command: string # Inline SQL statement(s) to execute
  --file: path # Path to .sql file to execute
  (--local | --remote)? # Execute against local SQLite or remote D1
  --persist-to: directory # Custom directory for local SQLite state
  --json # Format SQL result rows as JSON
  --yes(-y) # Skip confirmation prompts
]
export extern "wrangler d1 export" [
  name: wr-d1-db # D1 database name or binding
  --output: path # Output .sql dump file path
  (--local | --remote)?
  --no-schema # Export table data only (skip CREATE TABLE)
  --no-data # Export DDL schema only (skip INSERT rows)
  --table*: string # Export specific table(s) only
]
export extern "wrangler d1 insights" [
  name: wr-d1-db
  --time-period: string # Lookback window (e.g. 1d, 7d)
  --sort-by: string@[time reads writes rowsRead rowsWritten count]
  --sort-type: string@[sum avg]
  --sort-direction: string@[ASC DESC]
  --limit: int
  --json
]
export extern "wrangler d1 migrations" []
export extern "wrangler d1 migrations create" [database: wr-d1-db, message: string]
export extern "wrangler d1 migrations list" [database: wr-d1-db, (--local | --remote)?, --persist-to: directory]
export extern "wrangler d1 migrations apply" [database: wr-d1-db, (--local | --remote)?, --persist-to: directory]

export extern "wrangler d1 time-travel" []
export extern "wrangler d1 time-travel info" [database: wr-d1-db, --timestamp: string, --json]
export extern "wrangler d1 time-travel restore" [database: wr-d1-db, (--bookmark: string | --timestamp: string), --json]

# Manage Cloudflare Queues
export extern "wrangler queues" []
export extern "wrangler queues list" [--page: int]
export extern "wrangler queues create" [name: string, --delivery-delay-secs: int, --message-retention-period-secs: int]
export extern "wrangler queues update" [name: wr-queue, --delivery-delay-secs: int, --message-retention-period-secs: int]
export extern "wrangler queues delete" [name: wr-queue]
export extern "wrangler queues info" [name: wr-queue]
export extern "wrangler queues pause-delivery" [name: wr-queue]
export extern "wrangler queues resume-delivery" [name: wr-queue]
export extern "wrangler queues consumer" []
export extern "wrangler queues consumer add" [queue_name: wr-queue, script_name: string, --batch-size: int, --batch-timeout: int, --message-retries: int, --dead-letter-queue: string, --max-concurrency: int, --retry-delay-secs: int]
export extern "wrangler queues consumer remove" [queue_name: wr-queue, script_name: string]
export extern "wrangler queues consumer http" []
export extern "wrangler queues consumer http add" [queue_name: wr-queue, --batch-size: int, --message-retries: int, --dead-letter-queue: string, --visibility-timeout-ms: int, --retry-delay-secs: int]
export extern "wrangler queues consumer http remove" [queue_name: wr-queue]
export extern "wrangler queues consumer worker" []
export extern "wrangler queues consumer worker add" [queue_name: wr-queue, script_name: string, --batch-size: int, --batch-timeout: int, --message-retries: int, --dead-letter-queue: string]
export extern "wrangler queues consumer worker remove" [queue_name: wr-queue, script_name: string]

# Manage Cloudflare Vectorize vector database indexes
export extern "wrangler vectorize" []
export extern "wrangler vectorize create" [
  name: string # Vectorize index name
  --dimensions: int # Vector embedding dimensionality
  --metric: string@[euclidean cosine dot-product] # Distance similarity metric
  --preset: string # Pre-configured Workers AI/OpenAI model preset
  --description: string # Index description
  --json
]
export extern "wrangler vectorize delete" [name: wr-vectorize, --force]
export extern "wrangler vectorize get" [name: wr-vectorize, --json]
export extern "wrangler vectorize info" [name: wr-vectorize, --json]
export extern "wrangler vectorize list" [--json]
export extern "wrangler vectorize insert" [name: wr-vectorize, --file: path, --batch-size: int, --json]
export extern "wrangler vectorize upsert" [name: wr-vectorize, --file: path, --batch-size: int, --json]
export extern "wrangler vectorize query" [name: wr-vectorize, (--vector: ...float | --vector-id: string)?, --top-k: int, --return-values, --return-metadata: string@[all indexed none], --namespace: string, --filter: string, --json]
export extern "wrangler vectorize get-by-ids" [name: wr-vectorize, --ids: ...string, --json]
export extern "wrangler vectorize delete-by-ids" [name: wr-vectorize, --ids: ...string, --json]
export extern "wrangler vectorize create-metadata-index" [name: wr-vectorize, --property-name: string, --type: string@[string number boolean], --json]
export extern "wrangler vectorize delete-metadata-index" [name: wr-vectorize, --property-name: string, --json]
export extern "wrangler vectorize list-metadata-index" [name: wr-vectorize, --json]

# Manage Cloudflare Hyperdrive database connection accelerators
export extern "wrangler hyperdrive" []
export extern "wrangler hyperdrive create" [
  name: string
  --connection-string: string # PostgreSQL or MySQL connection URI
  --origin-host: string
  --origin-port: int
  --origin-scheme: string@[postgres postgresql mysql]
  --database: string
  --origin-user: string
  --origin-password: string
  --caching-disabled
  --max-age: int
  --swr: int
]
export extern "wrangler hyperdrive delete" [id: wr-hyperdrive]
export extern "wrangler hyperdrive get" [id: wr-hyperdrive]
export extern "wrangler hyperdrive list" []
export extern "wrangler hyperdrive update" [id: wr-hyperdrive, --name: string, --connection-string: string, --caching-disabled, --max-age: int, --swr: int]

# Manage Cloudflare Pages projects, Functions, and deployments
export extern "wrangler pages" []
export extern "wrangler pages dev" [
  directory?: directory # Static output directory to serve
  --
  ...command: string # Optional framework dev server command
]
export extern "wrangler pages deploy" [
  directory?: directory # Directory of static assets to deploy
  --project-name: string # Cloudflare Pages project name
  --branch: string # Git branch name for preview/production selection
  --commit-hash: string # Git commit SHA metadata
  --commit-message: string # Git commit message metadata
  --commit-dirty: bool # Workspace dirty indicator
  --upload-source-maps # Upload Functions source maps
  --no-bundle # Skip bundling Pages Functions
]
export extern "wrangler pages functions" []
export extern "wrangler pages functions build" [directory?: directory, --outfile: path, --outdir: directory, --minify, --sourcemap, --build-metadata-path: path]
export extern "wrangler pages functions optimize-routes" [--build-output-directory: directory, --output-routes-path: path, --base-path: string]
export extern "wrangler pages project" []
export extern "wrangler pages project list" [--json]
export extern "wrangler pages project create" [project_name: string, --production-branch: string, --compatibility-date: string, --compatibility-flags: ...string]
export extern "wrangler pages project delete" [project_name: string, --yes(-y)]
export extern "wrangler pages project upload" [directory: directory]
export extern "wrangler pages deployment" []
export extern "wrangler pages deployment list" [--project-name: string, --environment: string@[production preview], --json]
export extern "wrangler pages deployment create" [directory?: directory, --project-name: string, --branch: string]
export extern "wrangler pages deployment tail" [deployment?: string, --project-name: string, --environment: string@[production preview], --format: string@[json pretty]]
export extern "wrangler pages download" []
export extern "wrangler pages download config" [project_name?: string, --force]
export extern "wrangler pages secret" []
export extern "wrangler pages secret put" [key: string, --project-name(-p): string]
export extern "wrangler pages secret bulk" [file?: path, --project-name(-p): string]
export extern "wrangler pages secret delete" [key: string, --project-name(-p): string, --force]
export extern "wrangler pages secret list" [--project-name(-p): string]

# Manage Cloudflare Workflows, Workers AI, Pipelines, Containers, Certificates, Dispatch Namespaces, and Versions
export extern "wrangler workflows" []
export extern "wrangler workflows list" [--page: int, --per-page: int]
export extern "wrangler workflows describe" [name: wr-workflow]
export extern "wrangler workflows delete" [name: wr-workflow]
export extern "wrangler workflows trigger" [name: wr-workflow, params?: string, --id: string]
export extern "wrangler workflows instances" []
export extern "wrangler workflows instances list" [name: wr-workflow, --status: string@[queued running paused errored terminated complete waiting], --reverse]
export extern "wrangler workflows instances describe" [name: wr-workflow, id?: string]
export extern "wrangler workflows instances pause" [name: wr-workflow, id: string]
export extern "wrangler workflows instances resume" [name: wr-workflow, id: string]
export extern "wrangler workflows instances terminate" [name: wr-workflow, id: string]

export extern "wrangler ai" []
export extern "wrangler ai models" [--task: string, --search: string, --json]
export extern "wrangler ai finetune" []
export extern "wrangler ai finetune list" []
export extern "wrangler ai finetune create" [model_name: string, finetune_name: string, folder_path: directory, --description: string]

export extern "wrangler pipelines" []
export extern "wrangler pipelines list" []
export extern "wrangler pipelines create" [pipeline: string, --r2-bucket: wr-r2-bucket, --secret-access-key: string, --access-key-id: string, --batch-max-mb: int, --batch-max-seconds: int, --compression: string@[none gzip deflate]]
export extern "wrangler pipelines show" [pipeline: string]
export extern "wrangler pipelines update" [pipeline: string, --r2-bucket: wr-r2-bucket, --compression: string@[none gzip deflate]]
export extern "wrangler pipelines delete" [pipeline: string]

export extern "wrangler containers" []
export extern "wrangler containers list" []
export extern "wrangler containers info" [id: string]
export extern "wrangler containers delete" [id: string]
export extern "wrangler containers build" [path: directory, --tag(-t): string, --push(-p), --platform: string]
export extern "wrangler containers push" [tag: string]
export extern "wrangler containers images" []
export extern "wrangler containers images list" []
export extern "wrangler containers images delete" [image: string]

export extern "wrangler cert" []
export extern "wrangler cert upload" []
export extern "wrangler cert upload mtls-certificate" [--cert: path, --key: path, --name: string]
export extern "wrangler cert upload certificate-authority" [--ca-cert: path, --name: string]
export extern "wrangler cert list" []
export extern "wrangler cert delete" [--id: string, --name: string]

export extern "wrangler mtls-certificate" []
export extern "wrangler mtls-certificate upload" [--cert: path, --key: path, --name: string]
export extern "wrangler mtls-certificate list" []
export extern "wrangler mtls-certificate delete" [--id: string, --name: string]

export extern "wrangler dispatch-namespace" []
export extern "wrangler dispatch-namespace list" []
export extern "wrangler dispatch-namespace get" [name: string]
export extern "wrangler dispatch-namespace create" [name: string]
export extern "wrangler dispatch-namespace delete" [name: string]
export extern "wrangler dispatch-namespace rename" [old_name: string, new_name: string]

export extern "wrangler versions" []
export extern "wrangler versions list" [--name: string, --json]
export extern "wrangler versions view" [version_id: string, --name: string, --json]
export extern "wrangler versions upload" [script?: path, --name: string, --tag: string, --message: string, --preview-alias: string, --var*: wr-var-kv]
export extern "wrangler versions deploy" [...version_specs: [version_id: string ("@" pct: int ("%")?)?], --name: string, --message: string, --yes(-y)]
export extern "wrangler versions secret" []
export extern "wrangler versions secret put" [key: wr-var-name, --name: string, --message: string, --tag: string]
export extern "wrangler versions secret bulk" [file?: path, --name: string, --message: string, --tag: string]
export extern "wrangler versions secret delete" [key: wr-var-name, --name: string, --message: string, --tag: string]
export extern "wrangler versions secret list" [--name: string, --latest-version]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
