# Nushell completion module for Supabase CLI (supabase)

const SUPABASE_OUTPUTS = {
  pretty: "Human-readable formatted output"
  json: "JSON structured output"
  toml: "TOML configuration output"
  yaml: "YAML structured output"
  env: "Dotenv KEY=VALUE variable output"
}

const SUPABASE_REGIONS = {
  us-west-1: "West US (North California)"
  us-east-1: "East US (North Virginia)"
  us-east-2: "East US (Ohio)"
  ca-central-1: "Canada (Central)"
  eu-west-1: "West EU (Ireland)"
  eu-west-2: "West EU (London)"
  eu-west-3: "West EU (Paris)"
  eu-central-1: "Central EU (Frankfurt)"
  eu-central-2: "Central EU (Zurich)"
  eu-north-1: "North EU (Stockholm)"
  ap-southeast-1: "Southeast Asia (Singapore)"
  ap-northeast-1: "Northeast Asia (Tokyo)"
  ap-northeast-2: "Northeast Asia (Seoul)"
  ap-south-1: "South Asia (Mumbai)"
  ap-southeast-2: "Oceania (Sydney)"
  sa-east-1: "South America (Sao Paulo)"
}

const SUPABASE_CONTAINERS = {
  db: "Local PostgreSQL database container"
  gotrue: "Supabase Auth (GoTrue) container"
  realtime: "Supabase Realtime Elixir container"
  storage-api: "Supabase Storage API container"
  imgproxy: "Storage image transformation proxy"
  kong: "Kong API gateway container"
  mailpit: "Local SMTP testing server (Inbucket/Mailpit)"
  postgrest: "PostgREST automatic REST API container"
  pgadmin-schema-diff: "Schema diff helper container"
  migra: "Schema migration diff engine"
  postgres-meta: "Postgres metadata management service"
  studio: "Supabase Studio local web dashboard"
  edge-runtime: "Deno Edge Functions runtime container"
  logflare: "Supabase Analytics Logflare server"
  vector: "Vector log router container"
  supavisor: "Supavisor Postgres connection pooler"
}

const SUPABASE_TEMPLATES = {
  nextjs: "Next.js App Router with Supabase Auth & SSR"
  react: "React + Vite + Supabase starter"
  sveltekit: "SvelteKit + Supabase starter"
  flutter: "Flutter mobile + Supabase starter"
  expo: "Expo React Native + Supabase starter"
  nuxtjs: "Nuxt 3 + Supabase starter"
  remix: "Remix + Supabase SSR starter"
  astro: "Astro + Supabase starter"
}

def load-supabase-config []: nothing -> record {
  let cfg = ("supabase" | path join "config.toml")
  if not ($cfg | path exists) {
    return {}
  }
  try { open $cfg } catch { {} }
}

@refresh --watch [supabase/config.toml supabase/.temp/project-ref]
def supabase-project-refs []: nothing -> table<ref: string, description: string> {
  mut seen = []
  mut rows = []
  let ref_file = ("supabase" | path join ".temp" "project-ref")
  if ($ref_file | path exists) {
    let linked = (try { open --raw $ref_file | str trim } catch { "" })
    if ($linked | is-not-empty) {
      $seen = ($seen | append $linked)
      $rows = ($rows | append {ref: $linked, description: "Linked project ref (supabase/.temp/project-ref)"})
    }
  }
  let doc = (load-supabase-config)
  let pid = ($doc.project_id? | default "" | into string)
  if ($pid | is-not-empty) and not ($pid in $seen) {
    $rows = ($rows | append {ref: $pid, description: "project_id from supabase/config.toml"})
  }
  $rows
}

@refresh --watch [supabase/functions supabase/config.toml]
def supabase-function-slugs []: nothing -> table<slug: string, description: string> {
  mut seen = []
  mut rows = []
  let fn_dir = ("supabase" | path join "functions")
  if ($fn_dir | path exists) {
    let entries = (try { %ls $fn_dir | where type == dir } catch { [] })
    for item in $entries {
      let slug = ($item.name | path basename)
      if ($slug | str starts-with ".") or ($slug | str starts-with "_") {
        continue
      }
      $seen = ($seen | append $slug)
      $rows = ($rows | append {
        slug: $slug
        description: $"Supabase Edge Function [supabase/functions/($slug)]"
      })
    }
  }
  let doc = (load-supabase-config)
  for entry in (($doc.functions? | default {}) | transpose k v) {
    let slug = ($entry.k | into string)
    if ($slug | is-not-empty) and not ($slug in $seen) {
      $seen = ($seen | append $slug)
      $rows = ($rows | append {
        slug: $slug
        description: $"Edge Function configured in supabase/config.toml"
      })
    }
  }
  $rows
}

@refresh --watch [supabase/migrations]
def supabase-migration-versions []: nothing -> table<version: string, description: string> {
  let mig_dir = ("supabase" | path join "migrations")
  if not ($mig_dir | path exists) {
    return []
  }
  let files = (try { %ls $mig_dir | where type == file } catch { [] })
  mut rows = []
  for f in $files {
    let base = ($f.name | path basename)
    if ($base | str ends-with ".sql") and ($base | str contains "_") {
      let parts = ($base | str replace -r '\.sql$' "" | split row -n 2 "_")
      let ver = ($parts | get 0)
      let label = ($parts | get 1)
      if ($ver | is-not-empty) {
        $rows = ($rows | append {
          version: $ver
          description: $"Migration ($label) [($base)]"
        })
      }
    }
  }
  $rows
}

type sb-project-ref = string@supabase-project-refs.ref | string
type sb-func-slug = string@supabase-function-slugs.slug | string
type sb-migration-ver = string@supabase-migration-versions.version | string
type sb-kv = [key: string "=" value: string]

type sb-db-conn-flags = (
  --db-url: string # Direct Postgres connection URI
  --linked # Connect to the linked remote Supabase database
  --local # Connect to the local Supabase Docker Postgres container
  --password(-p): string # Database password for linked remote project
)

type sb-proj-flag = (
  --project-ref: sb-project-ref # 20-character Supabase project reference ID
)

# Supabase open-source Backend-as-a-Service CLI
@global
export extern supabase [
  --workdir: directory@cwd # Path to a Supabase project directory
  --debug # Output debug logs to stderr
  --create-ticket # Create a support ticket automatically on crash/error
  --experimental # Enable experimental CLI subcommands and features
  --network-id: string # Custom Docker network ID for local containers
  --output(-o): string@$SUPABASE_OUTPUTS # Output format of status and resource variables
  --profile: string # Named profile to use when connecting to Supabase API
  --yes # Answer yes to all interactive confirmation prompts
  --version(-v) # Print Supabase CLI version
]

# Initialize a local Supabase project configuration (supabase/config.toml)
export extern "supabase init" [
  --force # Overwrite existing supabase/config.toml
  --with-intellij-settings[=]: bool # Generate Deno settings for IntelliJ/WebStorm
  --with-vscode-settings[=]: bool # Generate Deno settings for Visual Studio Code
  --use-orioledb # Configure OrioleDB storage engine in config.toml
]

# Bootstrap a Supabase project from an official starter template
export extern "supabase bootstrap" [
  template?: string@$SUPABASE_TEMPLATES | string # Starter template name
  --password(-p): string # Postgres database password for created remote project
]

# Authenticate using an access token or interactive browser flow
export extern "supabase login" [
  --token: string # Supabase personal access token (sbp_...)
  --name: string # Token label stored on Supabase dashboard
  --no-browser # Do not open web browser automatically
]

# Log out and delete locally stored access tokens
export extern "supabase logout" []

# Link local workspace to a remote Supabase project
@example "Link the current directory to a remote Supabase project" "supabase link --project-ref <project_id>"
export extern "supabase link" [
  ...sb-proj-flag
  --password(-p): string # Remote database password
  --skip-pooler # Use direct IPv6 Postgres connection instead of Supavisor
]

# Unlink the currently linked remote Supabase project
export extern "supabase unlink" []

# Start local Supabase development containers
export extern "supabase start" [
  --exclude(-x)*: list<string@$SUPABASE_CONTAINERS> # Containers to exclude from startup
  --ignore-health-check # Ignore unhealthy container status checks on startup
]

# Stop local Supabase development containers
export extern "supabase stop" [
  --no-backup # Delete local Docker database and storage volumes on stop
  --project-id: string # Stop containers of a specific local project ID
  --all # Stop local Supabase containers across all workspaces
]

# Show URLs, keys, and container status of local Supabase stack
export extern "supabase status" [
  --override-name*: sb-kv # Override exported variable names (e.g. api.url=API_URL)
]

# Show versions of all Supabase service Docker images
export extern "supabase services" []

# Generate shell completion scripts
@example "Generate the autocompletion script for a specific shell" "supabase completion <bash_fish_zsh>"
export extern "supabase completion" [
  shell?: string@[bash zsh fish powershell]
]

# Run pgTAP database tests and scaffold test files
export extern "supabase test" []
export extern "supabase test db" [
  ...paths: path # pgTAP SQL test files or directories
  ...sb-db-conn-flags
]
export extern "supabase test new" [
  name: string # Name of new test file
  --template(-t): string@[pgtap] # Test framework template
]

# Manage local and remote Postgres databases, diffs, dumps, and pushes
export extern "supabase db" []
export extern "supabase db diff" [
  ...sb-db-conn-flags
  --file(-f): string # Save generated DDL diff to supabase/migrations/<timestamp>_<file>.sql
  --schema(-s)*: list<string> # Comma-separated Postgres schemas to diff
  --use-migra # Use migra diff engine
  --use-pgadmin # Use pgAdmin schema diff engine
  --use-pg-schema # Use pg-schema-diff engine
  --shadow-port: int # Custom port for shadow Postgres container
]
export extern "supabase db dump" [
  ...sb-db-conn-flags
  --file(-f): path # Output file path for SQL dump
  --data-only # Dump table data INSERTs/COPY only without schema
  --role-only # Dump cluster roles only
  --schema(-s)*: list<string> # Specific schemas to include
  --exclude(-x)*: list<string> # Specific schemas.tables to exclude
  --use-copy # Emit COPY statements instead of INSERTs for --data-only
  --keep-comments # Preserve SQL comments in output dump
  --dry-run # Print pg_dump command without executing
]
export extern "supabase db lint" [
  ...sb-db-conn-flags
  --schema(-s)*: list<string> # Schemas to check with plpgsql_check
  --level: string@[warning error] # Minimum diagnostic severity threshold
  --fail-on: string@[none warning error] # Exit non-zero threshold
]
export extern "supabase db pull" [
  migration_name?: string # Optional migration name suffix (default remote_schema)
  ...sb-db-conn-flags
  --schema(-s)*: list<string> # Schemas to pull from remote database
]
export extern "supabase db push" [
  ...sb-db-conn-flags
  --dry-run # Print pending migrations without applying them
  --include-all # Include migrations predating current remote history timestamp
  --include-roles # Apply custom roles from supabase/roles.sql
  --include-seed # Run seed SQL after applying migrations
]
export extern "supabase db reset" [
  ...sb-db-conn-flags
  --no-seed # Skip running supabase/seed.sql after reset
  --version: sb-migration-ver # Reset up to a specific migration version only
  --last: int # Reset the last N applied migrations
]
export extern "supabase db start" [
  --from-backup: path # Initialize local Postgres container from physical backup
]
export extern "supabase db branch" []
export extern "supabase db branch create" [branch_name: string]
export extern "supabase db branch delete" [branch_name: string]
export extern "supabase db branch list" []
export extern "supabase db branch switch" [branch_name: string]

export extern "supabase db remote" []
export extern "supabase db remote changes" [...sb-db-conn-flags, --schema(-s): list<string>]
export extern "supabase db remote commit" [...sb-db-conn-flags, --schema(-s): list<string>]

# Manage ordered SQL migration files and remote migration history
export extern "supabase migration" []
export extern "supabase migration new" [
  migration_name: string # Descriptive name for the new migration SQL file
]
export extern "supabase migration list" [...sb-db-conn-flags]
export extern "supabase migration up" [
  ...sb-db-conn-flags
  --include-all # Apply out-of-order pending migrations
]
export extern "supabase migration down" [
  ...sb-db-conn-flags
  --last: int # Roll back last N migrations
]
export extern "supabase migration fetch" [...sb-db-conn-flags]
export extern "supabase migration repair" [
  ...versions: sb-migration-ver # Migration timestamp versions to mark applied/reverted
  ...sb-db-conn-flags
  --status: string@[applied reverted] # Target migration history status
]
export extern "supabase migration squash" [
  ...sb-db-conn-flags
  --version: sb-migration-ver # Squash migrations up to this version timestamp
]

# Seed storage buckets configured in supabase/config.toml
export extern "supabase seed" []
export extern "supabase seed buckets" [
  --linked # Seed buckets on linked remote project
  --local # Seed buckets on local Storage container
  --dry-run # Preview bucket and object uploads without writing
]

# Generate code types, JWT keys, and asymmetric signing keys
export extern "supabase gen" []
export extern "supabase gen keys" [
  ...sb-proj-flag
  --override-name*: sb-kv # Custom variable name mappings
]
export extern "supabase gen signing-key" [
  --algorithm: string@[ES256 RS256] # JWK asymmetric signing algorithm
  --append # Append generated key to existing signing_keys.json array
  --write-to: path # File path to write JWK private key
]

type sb-gen-types-flags = (
  ...sb-db-conn-flags
  --project-id: sb-project-ref # Generate types from remote Supabase project ID
  --schema(-s)*: list<string> # Database schemas to include (default public)
  --postgrest-v9-compat # Generate PostgREST v9 compatible definitions
)
export extern "supabase gen types" [
  ...sb-gen-types-flags
  --lang: string@[typescript go swift csharp] # Target language
  --swift-access-control: string@[internal public package] # Swift type visibility modifier
]
export extern "supabase gen types typescript" [...sb-gen-types-flags]
export extern "supabase gen types go" [...sb-gen-types-flags]
export extern "supabase gen types swift" [...sb-gen-types-flags, --swift-access-control: string@[internal public package]]
export extern "supabase gen types csharp" [...sb-gen-types-flags]

# Manage and serve Deno Edge Functions
export extern "supabase functions" []
export extern "supabase functions new" [
  function_name: string # Slug for new Edge Function under supabase/functions/<slug>
]
export extern "supabase functions list" [...sb-proj-flag]
export extern "supabase functions delete" [
  function_name: sb-func-slug # Edge Function slug to delete remotely
  ...sb-proj-flag
]
export extern "supabase functions download" [
  function_name?: sb-func-slug # Edge Function slug to download
  ...sb-proj-flag
  --legacy-bundle # Download legacy eszip bundle
  --use-api # Download source files via Management API
]
export extern "supabase functions deploy" [
  ...function_names: sb-func-slug # Edge Function slug(s) to deploy (omit to deploy all)
  ...sb-proj-flag
  --no-verify-jwt # Allow unauthenticated HTTP requests without Supabase JWT
  --import-map: path # Path to Deno import_map.json or deno.json
  --jobs: int # Maximum concurrent function bundle deployments
  --prune # Delete remote functions absent from local supabase/functions/
  --use-api # Bundle remotely via Supabase Management API without Docker
  --use-docker # Force local Docker bundling
]
export extern "supabase functions serve" [
  function_name?: sb-func-slug # Optional single Edge Function slug to serve
  --env-file: path # Path to .env file loaded into Deno runtime
  --no-verify-jwt # Disable Authorization Bearer JWT verification locally
  --import-map: path # Path to import_map.json or deno.json
  --inspect # Enable V8 inspector for Chrome/VS Code debugging
  --inspect-mode: string@[run brk wait] # V8 debugger pause behavior
  --inspect-main # Allow debugging main supervisor isolate
]

# Manage remote Edge Function secrets
export extern "supabase secrets" []
export extern "supabase secrets list" [...sb-proj-flag]
export extern "supabase secrets set" [
  ...secrets: sb-kv # NAME=VALUE secret pairs
  ...sb-proj-flag
  --env-file: path # Load secrets from dotenv file
]
export extern "supabase secrets unset" [
  ...names: string # Secret variable names to remove
  ...sb-proj-flag
]

# Manage Supabase cloud Projects and Organizations
export extern "supabase projects" []
export extern "supabase projects list" []
export extern "supabase projects api-keys" [...sb-proj-flag]
export extern "supabase projects create" [
  project_name: string # Human-readable project name
  --org-id: string # Organization ID owning the project
  --db-password: string # Initial Postgres database password
  --region: string@$SUPABASE_REGIONS # Cloud region for database hosting
  --size: string@[micro small medium large xlarge 2xlarge 4xlarge 8xlarge 12xlarge 16xlarge] # Compute instance size
]
export extern "supabase projects delete" [
  project_ref: sb-project-ref # Project reference ID to permanently delete
]

export extern "supabase orgs" []
export extern "supabase orgs list" []
export extern "supabase orgs create" [name: string]

# Manage Supabase Preview Branches
export extern "supabase branches" []
export extern "supabase branches list" [...sb-proj-flag]
export extern "supabase branches create" [name?: string, ...sb-proj-flag, --git-branch: string, --persistent, --region: string@$SUPABASE_REGIONS, --size: string]
export extern "supabase branches get" [branch_id: string, ...sb-proj-flag]
export extern "supabase branches update" [branch_id: string, ...sb-proj-flag, --name: string, --git-branch: string, --persistent: bool, --status: string]
export extern "supabase branches delete" [branch_id: string, ...sb-proj-flag]
export extern "supabase branches disable" [...sb-proj-flag]
export extern "supabase branches pause" [branch_id: string, ...sb-proj-flag]
export extern "supabase branches unpause" [branch_id: string, ...sb-proj-flag]

# Manage Custom Domains, Vanity Subdomains, SSL, Network Controls, Backups, Postgres Config, Snippets, SSO, and Encryption
export extern "supabase domains" []
export extern "supabase domains create" [...sb-proj-flag, --custom-hostname: string]
export extern "supabase domains get" [...sb-proj-flag]
export extern "supabase domains reverify" [...sb-proj-flag]
export extern "supabase domains activate" [...sb-proj-flag]
export extern "supabase domains delete" [...sb-proj-flag]

export extern "supabase vanity-subdomains" []
export extern "supabase vanity-subdomains check-availability" [...sb-proj-flag, --desired-subdomain: string]
export extern "supabase vanity-subdomains activate" [...sb-proj-flag, --desired-subdomain: string]
export extern "supabase vanity-subdomains get" [...sb-proj-flag]
export extern "supabase vanity-subdomains delete" [...sb-proj-flag]

export extern "supabase ssl-enforcement" []
export extern "supabase ssl-enforcement get" [...sb-proj-flag]
export extern "supabase ssl-enforcement update" [...sb-proj-flag, (--enable-db-ssl-enforcement | --disable-db-ssl-enforcement)]

export extern "supabase network-bans" []
export extern "supabase network-bans get" [...sb-proj-flag]
export extern "supabase network-bans remove" [...sb-proj-flag, --db-unban-ip*: string]

export extern "supabase network-restrictions" []
export extern "supabase network-restrictions get" [...sb-proj-flag]
export extern "supabase network-restrictions update" [...sb-proj-flag, --db-allow-cidr*: string, --bypass-cidr-checks]

export extern "supabase backups" []
export extern "supabase backups list" [...sb-proj-flag]
export extern "supabase backups restore" [...sb-proj-flag, (--pitr-timestamp: int | --backup-id: int)?]

export extern "supabase postgres-config" []
export extern "supabase postgres-config get" [...sb-proj-flag]
export extern "supabase postgres-config update" [...sb-proj-flag, --config*: sb-kv, --replace-existing-overrides]
export extern "supabase postgres-config delete" [...sb-proj-flag, --config*: string]

export extern "supabase snippets" []
export extern "supabase snippets list" [...sb-proj-flag]
export extern "supabase snippets download" [snippet_id: string, ...sb-proj-flag]

export extern "supabase sso" []
export extern "supabase sso list" [...sb-proj-flag]
export extern "supabase sso info" [provider_id: string, ...sb-proj-flag]
export extern "supabase sso add" [...sb-proj-flag, --type: string@[saml], --metadata-file: path, --metadata-url: string, --domains*: string, --attribute-mapping-file: path, --skip-url-validation]
export extern "supabase sso update" [provider_id: string, ...sb-proj-flag, --metadata-file: path, --metadata-url: string, --domains*: string, --attribute-mapping-file: path]
export extern "supabase sso remove" [provider_id: string, ...sb-proj-flag]

export extern "supabase encryption" []
export extern "supabase encryption get-root-key" [...sb-proj-flag]
export extern "supabase encryption update-root-key" [...sb-proj-flag]

# Inspect Postgres health, index usage, locks, bloat, and query outliers
export extern "supabase inspect" []
export extern "supabase inspect report" [
  ...sb-db-conn-flags
  --output-dir: directory # Directory to save CSV inspection report files
]

type sb-inspect-db-cmd = (
  ...sb-db-conn-flags
  --schema(-s)*: list<string> # Filter inspection to specific schemas
)
export extern "supabase inspect db" []
export extern "supabase inspect db bloat" [...sb-inspect-db-cmd]
export extern "supabase inspect db blocking" [...sb-inspect-db-cmd]
export extern "supabase inspect db cache-hit" [...sb-inspect-db-cmd]
export extern "supabase inspect db calls" [...sb-inspect-db-cmd]
export extern "supabase inspect db db-stats" [...sb-inspect-db-cmd]
export extern "supabase inspect db index-sizes" [...sb-inspect-db-cmd]
export extern "supabase inspect db index-usage" [...sb-inspect-db-cmd]
export extern "supabase inspect db locks" [...sb-inspect-db-cmd]
export extern "supabase inspect db long-running-queries" [...sb-inspect-db-cmd]
export extern "supabase inspect db outliers" [...sb-inspect-db-cmd]
export extern "supabase inspect db replication-slots" [...sb-inspect-db-cmd]
export extern "supabase inspect db role-connections" [...sb-inspect-db-cmd]
export extern "supabase inspect db seq-scans" [...sb-inspect-db-cmd]
export extern "supabase inspect db table-index-sizes" [...sb-inspect-db-cmd]
export extern "supabase inspect db table-record-counts" [...sb-inspect-db-cmd]
export extern "supabase inspect db table-sizes" [...sb-inspect-db-cmd]
export extern "supabase inspect db total-index-size" [...sb-inspect-db-cmd]
export extern "supabase inspect db total-table-sizes" [...sb-inspect-db-cmd]
export extern "supabase inspect db unused-indexes" [...sb-inspect-db-cmd]
export extern "supabase inspect db vacuum-stats" [...sb-inspect-db-cmd]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
