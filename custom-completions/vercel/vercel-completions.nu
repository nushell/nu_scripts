# Nushell completion module for Vercel CLI (vercel / vc)

const VERCEL_REGIONS = {
  arn1: "Stockholm, Sweden"
  bom1: "Mumbai, India"
  cdg1: "Paris, France"
  cle1: "Cleveland, USA"
  cpt1: "Cape Town, South Africa"
  dub1: "Dublin, Ireland"
  fra1: "Frankfurt, Germany"
  gru1: "Sao Paulo, Brazil"
  hkg1: "Hong Kong"
  hnd1: "Tokyo, Japan"
  iad1: "Washington, D.C., USA"
  icn1: "Seoul, South Korea"
  kix1: "Osaka, Japan"
  lhr1: "London, United Kingdom"
  pdx1: "Portland, USA"
  sfo1: "San Francisco, USA"
  sin1: "Singapore"
  syd1: "Sydney, Australia"
}

const VERCEL_TARGETS = {
  production: "Production deployment environment"
  preview: "Preview branch/PR deployment environment"
  development: "Local development environment"
}

const VERCEL_TEMPLATES = {
  nextjs: "Next.js App Router starter"
  sveltekit: "SvelteKit full-stack starter"
  astro: "Astro content & islands starter"
  nuxt: "Nuxt 3 Vue starter"
  remix: "Remix full-stack web starter"
  vite: "Vite frontend starter"
  turborepo: "Turborepo monorepo starter"
  hono: "Hono edge web framework"
}

def load-vercel-json [local_config?: string]: nothing -> record {
  let target = (if ($local_config | default "" | is-not-empty) {
    $local_config | path expand
  } else {
    "vercel.json"
  })
  if not ($target | path exists) {
    return {}
  }
  try { open $target } catch { {} }
}

@refresh --watch [.vercel/project.json vercel.json]
def vercel-project-meta [--local-config: string]: nothing -> table<project: string, org: string, description: string> {
  let vjson = (load-vercel-json $local_config)
  let pfile = (".vercel" | path join "project.json")
  let pjson = (if ($pfile | path exists) {
    try { open $pfile } catch { {} }
  } else {
    {}
  })
  let proj_name = ($pjson.projectName? | default ($vjson.name? | default ($pjson.projectId? | default "")) | into string)
  let org_id = ($pjson.orgId? | default "" | into string)
  if ($proj_name | is-empty) and ($org_id | is-empty) {
    []
  } else {
    [{
      project: (if ($proj_name | is-not-empty) { $proj_name } else { "linked-project" })
      org: $org_id
      description: $"Linked Vercel project [($org_id)]"
    }]
  }
}

@refresh --watch [vercel.json]
def vercel-env-keys [--local-config: string]: nothing -> table<key: string, description: string> {
  let doc = (load-vercel-json $local_config)
  mut seen = []
  mut rows = []
  for entry in (($doc.env? | default {}) | transpose k v) {
    let k = ($entry.k | into string)
    $seen = ($seen | append $k)
    $rows = ($rows | append {key: $k, description: "Runtime env var in vercel.json"})
  }
  for entry in (($doc.build?.env? | default {}) | transpose k v) {
    let k = ($entry.k | into string)
    if not ($k in $seen) {
      $seen = ($seen | append $k)
      $rows = ($rows | append {key: $k, description: "Build env var in vercel.json"})
    }
  }
  $rows
}

@refresh --watch [vercel.json]
def vercel-configured-regions [--local-config: string]: nothing -> table<region: string, description: string> {
  let doc = (load-vercel-json $local_config)
  mut rows = []
  for r in ($doc.regions? | default []) {
    let reg = ($r | into string)
    if ($reg | is-not-empty) {
      $rows = ($rows | append {region: $reg, description: "Configured region in vercel.json"})
    }
  }
  $rows
}

type vc-env-key = string@vercel-env-keys.key | string
type vc-kv = [key: vc-env-key "=" value: string]
type vc-region = string@vercel-configured-regions.region | string@$VERCEL_REGIONS | string
type vc-target = string@$VERCEL_TARGETS | string
type vc-project = string@vercel-project-meta.project | string

type vercel-deploy-flags = (
  project_path?: directory # Directory or project root to deploy
  --prod # Create a production deployment directly
  --target: vc-target # Target environment (production, preview, or custom)
  --prebuilt # Deploy prebuilt .vercel/output Build Output API artifacts
  --archive: string@[tgz] # Compress deployment files into an archive before upload
  --env(-e)*: vc-kv # Runtime environment variable KEY=VALUE
  --build-env(-b)*: vc-kv # Build-time environment variable KEY=VALUE
  --meta(-m)*: [key: string "=" value: string] # Deployment metadata KEY=VALUE
  --regions: list<vc-region> # Serverless function regions
  --public # Make deployment source and logs publicly viewable
  --force(-f) # Force new build bypassing build cache
  --with-cache # Retain build cache when using --force
  --no-wait # Do not wait for deployment build completion
  --logs(-l) # Print build logs in terminal
  --guidance # Show post-deployment next steps
  --skip-domain # Disable automatic alias assignment on deploy
)

# Vercel cloud deployment CLI (deploys current directory when called without subcommand)
@global [--cwd --token --scope --local-config --global-config --debug --no-color --yes]
@example "Deploy the current directory to production" "vercel --prod"
@example "Deploy a directory" "vercel <path_to_project>"
@example "Deploy with environment variables" "vercel -e <ENV>=<var>"
@example "Build with environment variables" "vercel -b <ENV>=<var>"
@example "Set default regions to enable the deployment on" "vercel --regions <region_id>"
export extern vercel [
  --cwd: directory@cwd # Working directory for project lookup and commands
  --token(-t): string # Vercel authentication bearer token
  --scope(-S): string@vercel-project-meta.org | string # Team slug or organization ID scope
  --local-config(-A): path # Path to local vercel.json file
  --global-config(-Q): directory # Path to global .vercel configuration directory
  --debug(-d) # Print verbose debug output
  --no-color # Disable ANSI color sequences
  --yes(-y) # Skip confirmation prompts and accept defaults
  --version(-v) # Print Vercel CLI version
  ...vercel-deploy-flags
]

export alias vc = vercel

# Perform a deployment to Vercel
export extern "vercel deploy" [...vercel-deploy-flags]

# Start local Vercel development server
export extern "vercel dev" [
  dir?: directory # Project directory to serve
  --listen(-l): [host: string ":" port: int] | int | string # Listen host:port or port
  --port(-p): int # Local HTTP port
]

# Build project locally into .vercel/output (Build Output API v3)
export extern "vercel build" [
  --prod # Build using production environment settings
  --target: vc-target # Target custom environment
  --output: directory # Output directory path
  --standalone # Package standalone functions bundle
]

# Initialize a starter project from an official Vercel template
export extern "vercel init" [
  template?: string@$VERCEL_TEMPLATES | string # Example template slug
  dir?: directory # Destination directory
  --force(-f) # Overwrite destination directory if non-empty
]

# Link local directory to a Vercel Project
export extern "vercel link" [
  path?: directory # Project directory to link
  --project(-p): vc-project # Explicit Vercel project name
  --repo # Link entire Git repository and monorepo projects
]

# Pull latest environment variables and project settings from Vercel
export extern "vercel pull" [
  path?: directory # Target directory
  --environment: vc-target # Target environment to pull settings from
  --git-branch: string # Specific git branch for preview env vars
]

# Rebuild and redeploy an existing deployment URL or ID
export extern "vercel redeploy" [
  deployment_url: string # Existing deployment URL or ID
  --no-wait # Return without waiting for rebuild completion
]

# Instantly roll back production alias to a previous deployment
export extern "vercel rollback" [
  deployment_id?: string # Deployment ID/URL or subcommand (status)
  --timeout: string # Maximum wait duration (e.g. 3m)
]

# Promote an existing preview deployment to production
export extern "vercel promote" [
  deployment_id?: string # Deployment URL or ID to promote
  --timeout: string # Maximum wait duration
]

# Display detailed information about a deployment
export extern "vercel inspect" [
  url: string # Deployment URL or ID to inspect
  --timeout: string # Wait timeout if deployment is still building
  --wait # Block until deployment finishes building
  --logs # Display build logs instead of summary
  --json # Format inspection result as JSON
]

# Stream or query runtime and build logs for a deployment
export extern "vercel logs" [
  url_or_id: string # Deployment URL or deployment ID
  --json(-j) # Output each log entry as newline-delimited JSON
  --follow(-f) # Stream live log output
  --limit(-n): int # Maximum log entries to return
  --since: string # Start timestamp or relative age
  --until: string # End timestamp
  --output(-o): string@[raw short] # Log display formatting
]

# List recent deployments for a project
export extern "vercel list(ls)" [
  app?: vc-project # Optional project name
  --meta(-m)*: [key: string "=" value: string] # Filter by deployment metadata
  --policy(-p)*: [key: string "=" value: string] # Filter by retention policy
  --environment: string@[production preview] # Filter by deployment target
  --status: string@[BUILDING ERROR INITIALIZING QUEUED READY CANCELED] # Filter by build state
  --next(-N): int # Pagination cursor timestamp
  --prod # Show production deployments only
]

# Remove deployments or projects
@example "Remove a deployment" "vercel remove <project_name>"
export extern "vercel remove(rm)" [
  ...targets: string # Deployment URLs, IDs, or project names
  --safe(-s) # Skip deployments with active custom aliases
  --hard # Remove associated project metadata permanently
]

# Open the linked Vercel project dashboard in the default browser
export extern "vercel open" []

# Authenticate with your Vercel account
export extern "vercel login" [
  email_or_team?: string # Email address or SAML team slug
  --github # Authenticate using GitHub OAuth
  --gitlab # Authenticate using GitLab OAuth
  --bitbucket # Authenticate using Bitbucket OAuth
  --oob # Out-of-band authentication without opening browser
]

# Log out and revoke local CLI token
export extern "vercel logout" []

# Show the username of the currently authenticated user
export extern "vercel whoami" []

# Switch active team scope
export extern "vercel switch" [
  scope?: string # Team slug to activate
]

# Display CLI help
export extern "vercel help" [command?: string]

# Manage Vercel project Environment Variables
export extern "vercel env" []
export extern "vercel env add" [
  name?: vc-env-key # Environment variable name
  environment?: vc-target # Target environment (production, preview, development)
  git_branch?: string # Optional branch restriction for preview
  --force # Overwrite variable if already defined
  --sensitive # Mark variable as sensitive (unreadable after creation)
]
export extern "vercel env ls(list)" [
  environment?: vc-target # Filter by environment
  git_branch?: string # Filter preview variables by branch
]
export extern "vercel env pull" [
  file?: path # Output .env file path (defaults to .env.local)
  --environment: vc-target # Environment to export
  --git-branch: string # Preview git branch
]
export extern "vercel env rm(remove)" [
  name?: vc-env-key # Variable name to delete
  environment?: vc-target # Target environment
  git_branch?: string # Preview branch
]

# Manage custom domain names
export extern "vercel domains" []
export extern "vercel domains ls" [--limit: int, --next(-N): int]
export extern "vercel domains inspect" [domain: string]
export extern "vercel domains add" [domain: string, project?: vc-project, --force(-f)]
export extern "vercel domains rm" [domain: string]
export extern "vercel domains buy" [domain: string]
export extern "vercel domains move" [domain: string, destination: string]
export extern "vercel domains transfer-in" [domain: string, --code: string]
export extern "vercel domains verify" [domain: string]

# Manage Vercel DNS records
export extern "vercel dns" []
export extern "vercel dns ls" [domain?: string, --limit: int, --next(-N): int]
export extern "vercel dns add" [
  domain: string # Parent domain name
  name: string # Subdomain name (@ for apex)
  record_type: string@[A AAAA ALIAS CAA CNAME MX SRV TXT NS] # DNS record type
  ...values: string # Record value (or priority + value for MX/SRV)
]
export extern "vercel dns rm" [record_id: string]
export extern "vercel dns import" [domain: string, zonefile: path]

# Manage SSL/TLS certificates
export extern "vercel certs" []
export extern "vercel certs ls" [--limit: int, --next(-N): int]
export extern "vercel certs issue" [...cnames: string, --challenge-only, --crt: path, --key: path, --ca: path]
export extern "vercel certs rm" [id_or_cn: string]

# Manage deployment domain aliases
export extern "vercel alias" [
  deployment?: string # Deployment URL (when invoking `vercel alias <url> <domain>`)
  custom_domain?: string # Custom alias domain
]
export extern "vercel alias set" [deployment_url: string, custom_domain: string]
export extern "vercel alias ls" [--limit: int, --next(-N): int, --json]
export extern "vercel alias rm" [alias_domain: string]

# Manage Vercel Projects
export extern "vercel project" []
export extern "vercel project ls" [--json, --update-required, --next(-N): int]
export extern "vercel project add" [name: string]
export extern "vercel project rm" [name: vc-project]

# Manage Vercel Teams
export extern "vercel teams" []
export extern "vercel teams ls(list)" [--next(-N): int]
export extern "vercel teams add" []
export extern "vercel teams switch" [slug?: string]
export extern "vercel teams invite" [...emails: string]

# Manage Git repository integration
export extern "vercel git" []
export extern "vercel git connect" [git_url?: string]
export extern "vercel git disconnect" []

# Manage legacy Vercel Secrets
export extern "vercel secrets" []
export extern "vercel secrets ls" []
export extern "vercel secrets add" [name: string, value: string]
export extern "vercel secrets rename" [old_name: string, new_name: string]
export extern "vercel secrets rm" [name: string]

# Manage Marketplace Integrations and Integration Resources
export extern "vercel integration" []
export extern "vercel integration add" [integration_name: string]
export extern "vercel integration discover" [--json]
export extern "vercel integration guide" [integration: string]
export extern "vercel integration list(ls)" [project?: vc-project, --all, --json]
export extern "vercel integration open" [name: string]
export extern "vercel integration remove(rm)" [integration: string]

export extern "vercel integration-resource" []
export extern "vercel integration-resource delete(rm)" [resource: string, --disconnect-all]
export extern "vercel integration-resource disconnect" [resource: string, project?: vc-project, --all]
export extern "vercel integration-resource unlink" [resource: string, project?: vc-project]

# Manage Vercel Blob object storage stores and objects
export extern "vercel blob" []
export extern "vercel blob list(ls)" [--limit: int, --cursor: string, --prefix: string, --mode: string@[expanded folded], --rw-token: string]
export extern "vercel blob put" [path_to_file: path, --pathname: string, --add-random-suffix: bool, --content-type: string, --cache-control-max-age: int, --force, --rw-token: string]
export extern "vercel blob del(rm)" [...urls_or_pathnames: string, --rw-token: string]
export extern "vercel blob copy(cp)" [from_url_or_pathname: string, to_pathname: string, --add-random-suffix: bool, --content-type: string, --cache-control-max-age: int, --rw-token: string]
export extern "vercel blob create-store" [name: string, --region: vc-region]
export extern "vercel blob get-store" [store_id: string]
export extern "vercel blob list-stores" []
export extern "vercel blob empty-store" [store_id?: string, --rw-token: string]
export extern "vercel blob remove-store" [store_id: string]

# Binary-search deployments to pinpoint when a bug was introduced
export extern "vercel bisect" [
  --good(-g): string # Known working deployment URL
  --bad(-b): string # Known broken deployment URL
  --path(-p): string # URL subpath to test on each deployment
  --open(-o) # Open each candidate URL in browser automatically
  --run(-r): string # Automated shell test script
]

# Purge Vercel Edge / Data Cache
export extern "vercel cache" []
export extern "vercel cache purge" [
  --type: string@[cdn data all] # Cache tier to purge
]

# List custom deployment environments (targets)
export extern "vercel target" []
export extern "vercel target ls(list)" []

# Configure Vercel CLI usage telemetry
export extern "vercel telemetry" []
export extern "vercel telemetry status" []
export extern "vercel telemetry enable" []
export extern "vercel telemetry disable" []

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
