# Nushell completion module for Netlify CLI (netlify / ntl)

const NETLIFY_STD_CONTEXTS = {
  production: "Main production branch deploy context"
  deploy-preview: "Pull/merge request deploy preview context"
  branch-deploy: "Non-production Git branch deploy context"
  dev: "Local Netlify CLI dev environment context"
}

const NETLIFY_ENV_SCOPES = {
  builds: "Available during CI/CD build execution"
  functions: "Available to Serverless and Edge Functions"
  runtime: "Available at runtime to SSR and Edge handlers"
  post-processing: "Available during post-build snippet/asset processing"
  any: "Available across all Netlify execution scopes"
}

const NETLIFY_API_METHODS = {
  getCurrentUser: "Retrieve currently authenticated Netlify user"
  listSites: "List all sites accessible to current user"
  getSite: "Get metadata for a specific site_id"
  createSite: "Create a new Netlify site"
  deleteSite: "Delete a site permanently"
  listSiteDeploys: "List recent deploys for a site"
  getSiteDeploy: "Retrieve details of a specific deploy"
  cancelSiteDeploy: "Cancel an in-progress deploy"
  restoreSiteDeploy: "Roll back or publish a specific deploy"
  listAccountsForUser: "List teams/accounts for authenticated user"
  listEnvVars: "List team or site environment variables"
  getDnsZones: "List Netlify DNS zones"
}

def load-netlify-toml [config_path?: string]: nothing -> record {
  let target = (if ($config_path | default "" | is-not-empty) {
    $config_path | path expand
  } else {
    "netlify.toml"
  })
  if not ($target | path exists) {
    return {}
  }
  try { open $target } catch { {} }
}

@refresh --watch [netlify.toml]
def netlify-contexts [--config: string]: nothing -> table<context: string, description: string> {
  let doc = (load-netlify-toml $config)
  let ctx_tbl = ($doc.context? | default {})
  mut rows = []
  for entry in ($ctx_tbl | transpose k v) {
    let name = ($entry.k | into string)
    if ($name | is-not-empty) {
      $rows = ($rows | append {
        context: $name
        description: $"Deploy context [context.($name)] in netlify.toml"
      })
    }
  }
  $rows
}

@refresh --watch [netlify.toml]
def netlify-env-keys [--config: string]: nothing -> table<key: string, description: string> {
  let doc = (load-netlify-toml $config)
  mut seen = []
  mut rows = []
  for entry in (($doc.build?.environment? | default {}) | transpose k v) {
    let k = ($entry.k | into string)
    $seen = ($seen | append $k)
    $rows = ($rows | append {key: $k, description: "[build.environment] in netlify.toml"})
  }
  for ctx in (($doc.context? | default {}) | transpose cname cval) {
    let env_map = ($ctx.cval.environment? | default {})
    for entry in ($env_map | transpose k v) {
      let k = ($entry.k | into string)
      if not ($k in $seen) {
        $seen = ($seen | append $k)
        $rows = ($rows | append {key: $k, description: $"[context.($ctx.cname).environment] in netlify.toml"})
      }
    }
  }
  $rows
}

@refresh --watch [.netlify/state.json]
def netlify-linked-sites []: nothing -> table<site: string, description: string> {
  let state_file = (".netlify" | path join "state.json")
  if not ($state_file | path exists) {
    return []
  }
  let doc = (try { open $state_file } catch { {} })
  let site_id = ($doc.siteId? | default "" | into string)
  if ($site_id | is-empty) {
    []
  } else {
    [{site: $site_id, description: "Linked siteId from .netlify/state.json"}]
  }
}

@refresh --watch [netlify.toml netlify/functions netlify/edge-functions]
def netlify-functions []: nothing -> table<name: string, description: string> {
  let doc = (load-netlify-toml)
  let cfg_dir = ($doc.functions?.directory? | default ($doc.build?.functions? | default "netlify/functions") | into string)
  let edge_dir = ($doc.build?.edge_functions? | default "netlify/edge-functions" | into string)
  mut seen = []
  mut rows = []
  for dir_info in [[$cfg_dir "Serverless Function"] [$edge_dir "Edge Function"]] {
    let d = ($dir_info | get 0)
    let label = ($dir_info | get 1)
    if ($d | path exists) {
      let entries = (try { %ls $d } catch { [] })
      for item in $entries {
        let base = ($item.name | path basename)
        if ($base | str starts-with ".") or ($base | str starts-with "_") {
          continue
        }
        let slug = (if $item.type == "dir" {
          $base
        } else {
          $base | path parse | get stem
        })
        if ($slug | is-not-empty) and not ($slug in $seen) {
          $seen = ($seen | append $slug)
          $rows = ($rows | append {
            name: $slug
            description: $"($label) in ($d)"
          })
        }
      }
    }
  }
  $rows
}

type ntl-context = string@netlify-contexts.context | string@$NETLIFY_STD_CONTEXTS | string
type ntl-site = string@netlify-linked-sites.site | string
type ntl-env-key = string@netlify-env-keys.key | string
type ntl-func = string@netlify-functions.name | string

# Netlify Jamstack & Edge platform CLI
@global
export extern netlify [
  --auth(-a): string # Netlify personal access token
  --cwd: directory@cwd # Working directory to execute command from
  --filter(-f): string # Monorepo workspace package name or path filter
  --json # Output results as JSON
  --silent # Silence CLI informational log banners
  --debug # Print debugging information
  --httpProxy: string # HTTP proxy server address
  --httpProxyCertificateFilename: path # CA certificate file for HTTP proxy
  --telemetry-disable # Opt out of Netlify CLI usage telemetry
  --telemetry-enable # Opt in to Netlify CLI usage telemetry
  --version(-v) # Print Netlify CLI version
]

export alias ntl = netlify

# Configure continuous deployment for a new or existing site
export extern "netlify init" [
  --force # Reinitialize continuous deployment even if site is already linked
  --manual # Configure webhooks and deploy keys manually
  --git-remote-name: string # Git remote name to use (defaults to origin)
]

# Link a local repo or project folder to an existing site on Netlify
export extern "netlify link" [
  --id: ntl-site # Explicit Netlify site ID to link
  --name: string # Explicit Netlify site subdomain name to link
  --git-remote-name: string # Match repository URL from specific git remote
]

# Unlink a local folder from a Netlify site
export extern "netlify unlink" []

# Print status information about the linked Netlify account and site
export extern "netlify status" [
  --verbose # Include full site metadata and webhook URLs
]

# Switch your active Netlify user account
export extern "netlify switch" []

# Login to your Netlify account
export extern "netlify login" [
  --new # Login to a brand-new Netlify session
]

# Logout of your Netlify account
export extern "netlify logout" []

# Create a new deploy from the contents of a folder
export extern "netlify deploy" [
  --dir(-d): directory # Specify a static publish folder to deploy
  --functions(-f): directory # Specify a compiled functions folder to deploy
  --prod(-p) # Deploy directly to the live production site URL
  --prod-if-unlocked(--prodIfUnlocked) # Deploy to production if unlocked, otherwise draft
  --alias: string # Specify a deploy alias string (branch preview URL)
  --branch(-b): string # Same as --alias, sets deploy branch identifier
  --context: ntl-context # Build context when running --build
  --build # Run Netlify Build locally before deploying assets
  --message(-m): string # Short message to include in the deploy log
  --site(-s): ntl-site # Explicit site ID or name to deploy to
  --open(-o) # Open deployed site URL in browser after upload
  --skip-functions-cache # Ignore cached function artifacts from prior builds
  --timeout: int # Timeout in seconds to wait for deploy readiness
  --trigger # Trigger a remote CI build on Netlify without uploading local files
]

# Run Netlify Build locally including Build Plugins
export extern "netlify build" [
  --context: ntl-context # Specify build deploy context (production, deploy-preview, or branch)
  --dry # Run build in dry-run mode listing steps without executing them
  --offline # Run build without fetching remote API configuration
]

# Local dev server with Netlify redirects, Edge Functions, and Functions
export extern "netlify dev" [
  --command(-c): string # Application framework dev command override
  --context: ntl-context # Environment variable deploy context
  --dir(-d): directory # Static files folder path
  --functions(-f): directory # Serverless functions folder path
  --port(-p): int # Local Netlify Dev proxy port (default 8888)
  --target-port(--targetPort): int # Upstream framework server port
  --framework: string@["#auto" "#static" "#custom"] | string # Framework detection mode
  --live?: string # Expose local server via public Netlify Live tunnel
  --offline # Work offline without querying Netlify API
  --[no-]open # Open site in default browser on startup
  --geo: string@[cache mock update off] # Geolocation data behavior for Edge Functions
  --country: string # Two-letter ISO 3166 country code for --geo=mock
  --edge-inspect # Enable V8 inspector on Deno Edge Functions
  --edge-inspect-brk # Break before Edge Function user code starts
]

export extern "netlify dev exec" [
  ...command: string # Execute arbitrary command inside Netlify Dev environment
  --context: ntl-context
]

# Build the site for production and serve locally with functions/redirects
export extern "netlify serve" [
  --context: ntl-context # Deploy context to build and emulate
  --dir(-d): directory # Static output folder
  --functions(-f): directory # Functions folder
  --port(-p): int # Local HTTP server port
  --offline # Skip fetching remote settings
]

# Watch for ongoing site deploy progress to finish
export extern "netlify watch" []

# Open settings for the linked site in browser
export extern "netlify open" [--site, --admin]
type ntl-open-empty = ()
export extern "netlify open admin" [...ntl-open-empty]
export extern "netlify open:admin" [...ntl-open-empty]
export extern "netlify open site" [...ntl-open-empty]
export extern "netlify open:site" [...ntl-open-empty]

# Stream deploy and serverless function logs
export extern "netlify logs" []
export extern "netlify logs deploy" []
export extern "netlify logs:deploy" []
type ntl-logs-fn = (
  name?: ntl-func # Serverless function name to stream logs for
  --level(-l)*: string@[trace debug info warn error fatal] # Log levels to display
)
export extern "netlify logs function" [...ntl-logs-fn]
export extern "netlify logs:function" [...ntl-logs-fn]

# Manage Netlify sites
export extern "netlify sites" []
type ntl-sites-create = (
  --name(-n): string # Netlify subdomain name (<name>.netlify.app)
  --account-slug(-a): string # Team account slug
  --with-ci(-c) # Initialize continuous Git deployment
  --manual(-m) # Configure Git webhooks manually
  --disable-linking # Create site without linking current directory
)
export extern "netlify sites create" [...ntl-sites-create]
export extern "netlify sites:create" [...ntl-sites-create]

type ntl-sites-tpl = (
  repository?: string # Template GitHub repository shorthand or URL
  --name(-n): string # New site subdomain name
  --account-slug(-a): string # Account slug
  --with-ci(-c)
)
export extern "netlify sites create-template" [...ntl-sites-tpl]
export extern "netlify sites:create-template" [...ntl-sites-tpl]

type ntl-sites-del = (
  site_id: ntl-site # Site ID to permanently delete
  --force(-f) # Delete without interactive confirmation
)
export extern "netlify sites delete" [...ntl-sites-del]
export extern "netlify sites:delete" [...ntl-sites-del]

export extern "netlify sites list" []
export extern "netlify sites:list" []
export extern "netlify sites search" [query?: string]
export extern "netlify sites:search" [query?: string]

# Control environment variables for the linked site
export extern "netlify env" []
type ntl-env-list = (
  --context: ntl-context # Only show variables in this deploy context
  --scope: string@$NETLIFY_ENV_SCOPES # Only show variables in this execution scope
  --plain # Output plain KEY=VALUE lines
)
export extern "netlify env list" [...ntl-env-list]
export extern "netlify env:list" [...ntl-env-list]

type ntl-env-get = (
  key: ntl-env-key # Environment variable key name
  --context: ntl-context # Specific deploy context value to fetch
  --scope: string@$NETLIFY_ENV_SCOPES # Execution scope filter
)
export extern "netlify env get" [...ntl-env-get]
export extern "netlify env:get" [...ntl-env-get]

type ntl-env-set = (
  key: ntl-env-key # Environment variable key name
  value?: string # Variable value (omit to prompt securely)
  --context: list<ntl-context> # Restrict value to specific deploy contexts
  --scope: list<string@$NETLIFY_ENV_SCOPES> # Restrict value to specific execution scopes
  --secret # Mark variable as secret in Netlify UI and logs
  --force # Bypass existing value confirmation
)
export extern "netlify env set" [...ntl-env-set]
export extern "netlify env:set" [...ntl-env-set]

type ntl-env-unset = (
  key: ntl-env-key # Environment variable key name to delete
  --context: ntl-context # Delete override only from this deploy context
  --force # Delete without confirmation prompt
)
export extern "netlify env unset" [...ntl-env-unset]
export extern "netlify env:unset" [...ntl-env-unset]

type ntl-env-import = (
  file: path # .env file to import variables from
  --replace-existing(-r) # Replace all existing variables instead of merging
)
export extern "netlify env import" [...ntl-env-import]
export extern "netlify env:import" [...ntl-env-import]

type ntl-env-clone = (
  --to: ntl-site # Destination site ID
  --from: ntl-site # Source site ID
  --force
)
export extern "netlify env clone" [...ntl-env-clone]
export extern "netlify env:clone" [...ntl-env-clone]
export extern "netlify env migrate" [...ntl-env-clone]
export extern "netlify env:migrate" [...ntl-env-clone]

# Manage Netlify Serverless and Edge Functions
export extern "netlify functions" []
type ntl-fn-build = (--functions(-f): directory, --src(-s): directory)
export extern "netlify functions build" [...ntl-fn-build]
export extern "netlify functions:build" [...ntl-fn-build]

type ntl-fn-create = (
  name?: string # New function name
  --name(-n): string # Function name flag
  --url(-u): string # External template repository URL
  --language(-l): string@[javascript typescript go rust] # Runtime language
)
export extern "netlify functions create" [...ntl-fn-create]
export extern "netlify functions:create" [...ntl-fn-create]

type ntl-fn-invoke = (
  name?: ntl-func # Function name to invoke locally
  --name(-n): ntl-func # Function name via flag
  --functions(-f): directory # Functions directory
  --querystring(-q): string # URL query string parameters
  --payload(-p): string | path # Inline JSON payload or path to JSON file
  --identity # Simulate valid Netlify Identity JWT bearer header
  --no-identity # Simulate anonymous unauthenticated request
  --port: int # Local Netlify Dev port
)
export extern "netlify functions invoke" [...ntl-fn-invoke]
export extern "netlify functions:invoke" [...ntl-fn-invoke]

type ntl-fn-list = (--functions(-f): directory)
export extern "netlify functions list" [...ntl-fn-list]
export extern "netlify functions:list" [...ntl-fn-list]

type ntl-fn-serve = (--functions(-f): directory, --port(-p): int, --offline)
export extern "netlify functions serve" [...ntl-fn-serve]
export extern "netlify functions:serve" [...ntl-fn-serve]

# Manage objects in Netlify Blobs key-value store
export extern "netlify blobs" []
type ntl-blobs-get = (store: string, key: string, --context(-c): string, --output(-o): path)
export extern "netlify blobs get" [...ntl-blobs-get]
export extern "netlify blobs:get" [...ntl-blobs-get]
type ntl-blobs-set = (store: string, key: string, value?: string, --context(-c): string, --input(-i): path)
export extern "netlify blobs set" [...ntl-blobs-set]
export extern "netlify blobs:set" [...ntl-blobs-set]
type ntl-blobs-del = (store: string, key: string, --context(-c): string)
export extern "netlify blobs delete" [...ntl-blobs-del]
export extern "netlify blobs:delete" [...ntl-blobs-del]
type ntl-blobs-list = (store: string, --context(-c): string, --directories(-d), --prefix(-p): string)
export extern "netlify blobs list" [...ntl-blobs-list]
export extern "netlify blobs:list" [...ntl-blobs-list]

# Manage Netlify Add-ons, Large Media (Git LFS), Recipes, Raw API, and Shell Completion
export extern "netlify addons" []
export extern "netlify addons list" []
export extern "netlify addons:list" []
export extern "netlify addons create" [name: string]
export extern "netlify addons:create" [name: string]
export extern "netlify addons config" [name: string]
export extern "netlify addons:config" [name: string]
export extern "netlify addons auth" [name: string]
export extern "netlify addons:auth" [name: string]
export extern "netlify addons delete" [name: string, --force(-f)]
export extern "netlify addons:delete" [name: string, --force(-f)]

export extern "netlify lm" []
export extern "netlify lm info" []
export extern "netlify lm:info" []
export extern "netlify lm install" [--force(-f)]
export extern "netlify lm:install" [--force(-f)]
export extern "netlify lm setup" [--skip-install(-s), --force-install(-f)]
export extern "netlify lm:setup" [--skip-install(-s), --force-install(-f)]
export extern "netlify lm uninstall" []
export extern "netlify lm:uninstall" []

export extern "netlify recipes" [name?: string]
export extern "netlify recipes list" []
export extern "netlify recipes:list" []

export extern "netlify api" [
  apiMethod?: string@$NETLIFY_API_METHODS | string # Netlify OpenAPI operationId
  --data(-d): string # JSON request payload string
  --list # List all available Netlify OpenAPI operationIds
]

export extern "netlify completion" []
export extern "netlify completion generate" []
export extern "netlify completion:generate" []
export extern "netlify completion install" []
export extern "netlify completion:install" []
export extern "netlify completion uninstall" []
export extern "netlify completion:uninstall" []
