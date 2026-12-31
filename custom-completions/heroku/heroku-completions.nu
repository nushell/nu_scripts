# Nushell completion module for Heroku CLI (space and colon topic commands)

const HEROKU_REGIONS = {
  us: "United States (Common Runtime, Virginia)"
  eu: "Europe (Common Runtime, Ireland)"
  virginia: "Private Space US East (Virginia)"
  oregon: "Private Space US West (Oregon)"
  dublin: "Private Space EU West (Dublin)"
  frankfurt: "Private Space EU Central (Frankfurt)"
  sydney: "Private Space Asia Pacific (Sydney)"
  tokyo: "Private Space Asia Pacific (Tokyo)"
  singapore: "Private Space Asia Pacific (Singapore)"
  montreal: "Private Space Canada (Montreal)"
}

const HEROKU_STACKS = {
  heroku-24: "Ubuntu 24.04 Noble based Heroku stack"
  heroku-22: "Ubuntu 22.04 Jammy based Heroku stack"
  heroku-20: "Ubuntu 20.04 Focal based Heroku stack"
  container: "Docker container runtime stack"
}

const HEROKU_DYNO_SIZES = {
  eco: "Shared Eco dyno (sleeps after 30m idle)"
  basic: "Basic 512MB single dyno"
  standard-1x: "Standard 1X (512MB RAM)"
  standard-2x: "Standard 2X (1GB RAM)"
  performance-m: "Dedicated Performance-M (2.5GB RAM)"
  performance-l: "Dedicated Performance-L (14GB RAM)"
  performance-l-ram: "Memory-optimized Performance-L-RAM (30GB RAM)"
  performance-xl: "Dedicated Performance-XL (62GB RAM)"
  performance-2xl: "Dedicated Performance-2XL (126GB RAM)"
  private-s: "Private Space Small dyno"
  private-m: "Private Space Medium dyno"
  private-l: "Private Space Large dyno"
  shield-s: "Shield Private Space Small dyno"
  shield-m: "Shield Private Space Medium dyno"
  shield-l: "Shield Private Space Large dyno"
}

const HEROKU_PIPELINES_STAGES = {
  test: "Automated CI/review testing stage"
  review: "Ephemeral PR review stage"
  development: "Development integration stage"
  staging: "Pre-production staging stage"
  production: "Live production stage"
}

def resolve-git-config-path []: nothing -> string {
  if not (".git" | path exists) {
    return ""
  }
  let git_type = (try { ".git" | path type } catch { "" })
  if $git_type == "dir" {
    let p = (".git" | path join "config")
    if ($p | path exists) { $p } else { "" }
  } else if $git_type == "file" {
    let raw = (try { open --raw ".git" | str trim } catch { "" })
    if ($raw | str starts-with "gitdir:") {
      let dir = ($raw | str replace "gitdir:" "" | str trim)
      let p = ($dir | path join "config")
      if ($p | path exists) { $p } else { "" }
    } else {
      ""
    }
  } else {
    ""
  }
}

def extract-heroku-app-from-url [url: string]: nothing -> string {
  let u = ($url | str trim)
  if ($u | str contains "git.heroku.com/") {
    $u | split row "git.heroku.com/" | last | str replace -r '\.git$' "" | split row "/" | first
  } else if ($u | str contains "heroku.com:") {
    $u | split row "heroku.com:" | last | str replace -r '\.git$' "" | split row "/" | first
  } else if ($u | str contains "heroku.com/") {
    $u | split row "heroku.com/" | last | str replace -r '\.git$' "" | split row "/" | first
  } else {
    ""
  }
}

@refresh --watch [.git/config]
def heroku-git-remotes []: nothing -> table<remote: string, app: string, description: string> {
  let cfg_path = (resolve-git-config-path)
  if ($cfg_path | is-empty) {
    return []
  }
  let raw = (try { open --raw $cfg_path } catch { "" })
  mut cur_remote = ""
  mut rows = []
  for raw_line in ($raw | lines) {
    let line = ($raw_line | str trim)
    if ($line | is-empty) or ($line | str starts-with "#") or ($line | str starts-with ";") {
      continue
    }
    if ($line | str starts-with "[") and ($line | str ends-with "]") {
      let sec = ($line | str substring 1..<-1 | str trim)
      if ($sec | str starts-with 'remote "') and ($sec | str ends-with '"') {
        $cur_remote = ($sec | str replace 'remote "' "" | str substring 0..<-1)
      } else {
        $cur_remote = ""
      }
    } else if ($cur_remote | is-not-empty) and ($line | str contains "=") {
      let parts = ($line | split row -n 2 "=")
      let k = ($parts | get 0 | str trim)
      let v = ($parts | get 1 | str trim)
      if $k == "url" {
        let app = (extract-heroku-app-from-url $v)
        if ($app | is-not-empty) or ($cur_remote | str contains "heroku") {
          let desc = (if ($app | is-not-empty) {
            $"Heroku git remote -> app ($app)"
          } else {
            "Heroku git remote"
          })
          $rows = ($rows | append {
            remote: $cur_remote
            app: (if ($app | is-not-empty) { $app } else { $cur_remote })
            description: $desc
          })
        }
      }
    }
  }
  $rows
}

@refresh --watch [.git/config]
def heroku-apps []: nothing -> table<app: string, description: string> {
  mut seen = []
  mut rows = []
  let env_app = ($env.HEROKU_APP? | default "")
  if ($env_app | is-not-empty) {
    $seen = ($seen | append $env_app)
    $rows = ($rows | append {app: $env_app, description: "HEROKU_APP environment variable"})
  }
  for r in (heroku-git-remotes) {
    if ($r.app | is-not-empty) and not ($r.app in $seen) {
      $seen = ($seen | append $r.app)
      $rows = ($rows | append {app: $r.app, description: $"Heroku app from git remote '($r.remote)'"})
    }
  }
  $rows
}

@refresh --watch [Procfile]
def heroku-procfile-types [--procfile: string]: nothing -> table<process: string, description: string> {
  let target = (if ($procfile | default "" | is-not-empty) { $procfile } else { "Procfile" })
  if not ($target | path exists) {
    return []
  }
  let raw = (try { open --raw $target } catch { "" })
  mut rows = []
  for raw_line in ($raw | lines) {
    let line = ($raw_line | str trim)
    if ($line | is-empty) or ($line | str starts-with "#") {
      continue
    }
    if ($line | str contains ":") {
      let parts = ($line | split row -n 2 ":")
      let proc = ($parts | get 0 | str trim)
      let cmd = ($parts | get 1 | str trim)
      if ($proc | is-not-empty) and not ($proc | str contains " ") {
        $rows = ($rows | append {
          process: $proc
          description: $"Procfile process: ($cmd)"
        })
      }
    }
  }
  $rows
}

type hk-app = string@heroku-apps.app | string
type hk-remote = string@heroku-git-remotes.remote | string
type hk-proc = string@heroku-procfile-types.process | string@[web worker release clock] | string
type hk-dyno-size = string@$HEROKU_DYNO_SIZES | string
type hk-kv = [key: string "=" value: string]
type hk-scale-spec = [process: hk-proc "=" count: int (":" size: hk-dyno-size)?]

# Heroku Platform-as-a-Service CLI
@global
export extern heroku [
  --app(-a): hk-app # Target Heroku app name
  --remote(-r): hk-remote # Git remote name pointing to Heroku app
  --version(-v) # Show Heroku CLI version
]

# Log in with your Heroku credentials
export extern "heroku login" [
  --browser: string # Browser binary to open OAuth flow in
  --interactive(-i) # Log in via interactive email/password prompt
  --expires-in(-e): int # Session token expiration in seconds
]

# Clear local Heroku authentication credentials
export extern "heroku logout" []

# Display the current logged-in Heroku user email
export extern "heroku whoami(auth:whoami)" []

# Display current status of the Heroku platform
export extern "heroku status" [
  --json # Format platform status as JSON
]

# Show Heroku CLI version and runtime architecture
export extern "heroku version" [
  --json # Output version details as JSON
]

# Display autocomplete installation instructions
export extern "heroku autocomplete" [
  shell?: string@[bash zsh powershell] # Target shell name
  --refresh-cache(-r) # Refresh completion cache only
]

# Display help for Heroku CLI commands and topics
export extern "heroku help" [
  command?: string # Topic or command name
  --all(-n) # Include all nested subcommands
]

# Display recent application log output
@example "Show logs for an app" "heroku logs --app <app_name>"
export extern "heroku logs" [
  --num(-n): int # Number of log lines to fetch
  --dyno(-d --ps -p): hk-proc # Only show output from this dyno or process type
  --source(-s): string@[app heroku] # Only show output from this log source
  --tail(-t) # Continually stream logs in real time
  --force-colors # Force ANSI color output even when piped
]

# Run a one-off process inside a Heroku dyno
@example "Run a one-off process inside a dyno (Heroku virtual machine)" "heroku run <process_name> --app <app_name>"
export extern "heroku run" [
  ...command: string # Command and arguments to run in one-off dyno
  --size(-s): hk-dyno-size # Dyno size to allocate
  --type: hk-proc # Use command definition from this Procfile process type
  --exit-code(-x) # Pass through exit code of remote process
  --env(-e): string # Semicolon-separated KEY=VAL environment variables
  --no-tty # Force the command to not run in a tty
  --no-notify # Disable desktop notification when command finishes
]

type hk-run-detached = (
  ...command: string
  --size(-s): hk-dyno-size
  --tail(-t)
  --type: hk-proc
  --env(-e): string
)
export extern "heroku run:detached" [...hk-run-detached]

# Roll back to an older application release
type hk-rollback-body = (
  release?: string # Release version identifier (e.g. v12)
)
export extern "heroku rollback" [...hk-rollback-body]

# Run Heroku app locally using Procfile and .env
type hk-local-start = (
  process?: hk-proc # Optional Procfile process type or formation
  --procfile(-f): path # Use alternate Procfile path
  --env(-e): path # Path to .env environment file
  --port(-p): int # Base listening PORT variable
)
export extern "heroku local" [...hk-local-start]
export extern "heroku local start" [...hk-local-start]
export extern "heroku local:start" [...hk-local-start]

type hk-local-run = (
  ...command: string # Command to execute with local .env variables loaded
  --env(-e): path # Alternate .env file path
  --port(-p): int # PORT environment value
)
export extern "heroku local run" [...hk-local-run]
export extern "heroku local:run" [...hk-local-run]

export extern "heroku local version" []
export extern "heroku local:version" []

# Manage Heroku applications
export extern "heroku apps" [--all(-A), --json, --org(-o): string, --personal(-p), --space(-s): string, --team(-t): string]

type hk-apps-create = (
  app?: string # Optional unique Heroku application name
  --addons: list<string> # Comma-separated add-ons to provision
  --buildpack(-b): string # Initial buildpack URL or shorthand
  --no-remote # Do not add a git remote to the current repository
  --region: string@$HEROKU_REGIONS | string # Geographic deployment region
  --space: string # Private Space name
  --stack(-s): string@$HEROKU_STACKS | string # Runtime stack
  --internal-routing # Restrict Private Space app to internal routing
  --team(-t): string # Team owner name
  --json # Output created app metadata in JSON
)
export extern "heroku create" [...hk-apps-create]
export extern "heroku apps create" [...hk-apps-create]
export extern "heroku apps:create" [...hk-apps-create]

type hk-apps-destroy = (
  --confirm(-c): hk-app # Bypass prompt by confirming app name
)
@example "Permanently destroy an app" "heroku destroy --app <app_name>"
export extern "heroku destroy" [...hk-apps-destroy]
export extern "heroku apps destroy" [...hk-apps-destroy]
export extern "heroku apps:destroy" [...hk-apps-destroy]

type hk-apps-errors = (--json, --hours: int, --router, --dyno)
export extern "heroku apps errors" [...hk-apps-errors]
export extern "heroku apps:errors" [...hk-apps-errors]

type hk-apps-favorites = (--json)
export extern "heroku apps favorites" [...hk-apps-favorites]
export extern "heroku apps:favorites" [...hk-apps-favorites]
export extern "heroku apps favorites add" []
export extern "heroku apps:favorites:add" []
export extern "heroku apps favorites remove" []
export extern "heroku apps:favorites:remove" []

type hk-apps-info = (--shell(-s), --extended(-x), --json)
export extern "heroku info" [...hk-apps-info]
export extern "heroku apps info" [...hk-apps-info]
export extern "heroku apps:info" [...hk-apps-info]

export extern "heroku apps join" []
export extern "heroku apps:join" []
export extern "heroku apps leave" []
export extern "heroku apps:leave" []
export extern "heroku apps lock" []
export extern "heroku apps:lock" []
export extern "heroku apps unlock" []
export extern "heroku apps:unlock" []

type hk-apps-open = (path?: string)
export extern "heroku open" [...hk-apps-open]
export extern "heroku apps open" [...hk-apps-open]
export extern "heroku apps:open" [...hk-apps-open]

type hk-apps-rename = (newname: string, --ssh-git)
export extern "heroku apps rename" [...hk-apps-rename]
export extern "heroku apps:rename" [...hk-apps-rename]

export extern "heroku apps stacks" [--json]
export extern "heroku apps:stacks" [--json]
type hk-stacks-set = (stack: string@$HEROKU_STACKS | string)
export extern "heroku apps stacks set" [...hk-stacks-set]
export extern "heroku apps:stacks:set" [...hk-stacks-set]
export extern "heroku stack:set" [...hk-stacks-set]

type hk-apps-transfer = (recipient: string, --locked(-l), --bulk)
export extern "heroku apps transfer" [...hk-apps-transfer]
export extern "heroku apps:transfer" [...hk-apps-transfer]

# Manage Heroku Marketplace Add-ons
export extern "heroku addons" [--all(-A), --json]
type hk-addons-create = (service_plan: string, --name: string, --as: string, --confirm: string, --wait)
export extern "heroku addons create" [...hk-addons-create]
export extern "heroku addons:create" [...hk-addons-create]
type hk-addons-attach = (addon_name: string, --as: string, --confirm: string, --credential: string)
export extern "heroku addons attach" [...hk-addons-attach]
export extern "heroku addons:attach" [...hk-addons-attach]
type hk-addons-detach = (attachment_name: string)
export extern "heroku addons detach" [...hk-addons-detach]
export extern "heroku addons:detach" [...hk-addons-detach]
type hk-addons-destroy = (...addons: string, --force(-f), --confirm(-c): string, --wait)
export extern "heroku addons destroy" [...hk-addons-destroy]
export extern "heroku addons:destroy" [...hk-addons-destroy]
type hk-addons-docs = (addon: string, --show-url)
export extern "heroku addons docs" [...hk-addons-docs]
export extern "heroku addons:docs" [...hk-addons-docs]
type hk-addons-info = (addon: string)
export extern "heroku addons info" [...hk-addons-info]
export extern "heroku addons:info" [...hk-addons-info]
type hk-addons-open = (addon: string, --show-url)
export extern "heroku addons open" [...hk-addons-open]
export extern "heroku addons:open" [...hk-addons-open]
type hk-addons-plans = (service: string, --json)
export extern "heroku addons plans" [...hk-addons-plans]
export extern "heroku addons:plans" [...hk-addons-plans]
type hk-addons-rename = (addon_name: string, new_name: string)
export extern "heroku addons rename" [...hk-addons-rename]
export extern "heroku addons:rename" [...hk-addons-rename]
export extern "heroku addons services" [--json]
export extern "heroku addons:services" [--json]
type hk-addons-upgrade = (addon: string, plan?: string)
export extern "heroku addons upgrade" [...hk-addons-upgrade]
export extern "heroku addons:upgrade" [...hk-addons-upgrade]
type hk-addons-wait = (addon?: string, --wait-interval: int)
export extern "heroku addons wait" [...hk-addons-wait]
export extern "heroku addons:wait" [...hk-addons-wait]

# Manage application config vars
export extern "heroku config" [--shell(-s), --json(-j)]
type hk-config-get = (...keys: string, --shell(-s))
export extern "heroku config get" [...hk-config-get]
export extern "heroku config:get" [...hk-config-get]
type hk-config-set = (...vars: hk-kv)
export extern "heroku config set" [...hk-config-set]
export extern "heroku config:set" [...hk-config-set]
type hk-config-unset = (...keys: string)
export extern "heroku config unset" [...hk-config-unset]
export extern "heroku config:unset" [...hk-config-unset]
type hk-config-edit = (key?: string)
export extern "heroku config edit" [...hk-config-edit]
export extern "heroku config:edit" [...hk-config-edit]

# Manage dynos and formation scaling
@example "List dynos (Heroku virtual machines) for an app" "heroku ps --app <app_name>"
export extern "heroku ps" [--json, --extended(-x)]
type hk-ps-scale = (...formations: hk-scale-spec)
export extern "heroku ps scale" [...hk-ps-scale]
export extern "heroku ps:scale" [...hk-ps-scale]
type hk-ps-type = (...types: hk-dyno-size | [proc: hk-proc "=" size: hk-dyno-size])
export extern "heroku ps type" [...hk-ps-type]
export extern "heroku ps:type" [...hk-ps-type]
type hk-ps-restart = (dyno?: hk-proc, --dyno-name(-d): string, --process-type(-p): hk-proc)
export extern "heroku ps restart" [...hk-ps-restart]
export extern "heroku ps:restart" [...hk-ps-restart]
type hk-ps-stop = (dyno?: hk-proc, --dyno-name(-d): string, --process-type(-p): hk-proc)
export extern "heroku ps stop" [...hk-ps-stop]
export extern "heroku ps:stop" [...hk-ps-stop]
export extern "heroku ps kill" [...hk-ps-stop]
export extern "heroku ps:kill" [...hk-ps-stop]
type hk-ps-exec = (...command: string, --dyno(-d): string, --ssh, --status)
export extern "heroku ps exec" [...hk-ps-exec]
export extern "heroku ps:exec" [...hk-ps-exec]
type hk-ps-copy = (file: string, --dyno(-d): string, --output(-o): path)
export extern "heroku ps copy" [...hk-ps-copy]
export extern "heroku ps:copy" [...hk-ps-copy]
type hk-ps-wait = (--type(-t): hk-proc, --wait-interval(-w): int, --with-run(-R))
export extern "heroku ps wait" [...hk-ps-wait]
export extern "heroku ps:wait" [...hk-ps-wait]
export extern "heroku ps autoscale" []
export extern "heroku ps autoscale enable" [--min: int, --max: int, --p95: int, --notifications]
export extern "heroku ps:autoscale:enable" [--min: int, --max: int, --p95: int, --notifications]
export extern "heroku ps autoscale disable" []
export extern "heroku ps:autoscale:disable" []

# Manage application releases
export extern "heroku releases" [--num(-n): int, --json]
type hk-releases-info = (release?: string, --json, --shell(-s))
export extern "heroku releases info" [...hk-releases-info]
export extern "heroku releases:info" [...hk-releases-info]
type hk-releases-output = (release?: string, --stream(-s))
export extern "heroku releases output" [...hk-releases-output]
export extern "heroku releases:output" [...hk-releases-output]
export extern "heroku releases rollback" [...hk-rollback-body]
export extern "heroku releases:rollback" [...hk-rollback-body]

# Manage custom domains and SSL/TLS certificates
export extern "heroku domains" [--json]
type hk-domains-add = (hostname: string, --cert(-c): string, --json, --wait)
export extern "heroku domains add" [...hk-domains-add]
export extern "heroku domains:add" [...hk-domains-add]
export extern "heroku domains clear" []
export extern "heroku domains:clear" []
type hk-domains-info = (hostname: string)
export extern "heroku domains info" [...hk-domains-info]
export extern "heroku domains:info" [...hk-domains-info]
export extern "heroku domains remove" [...hk-domains-info]
export extern "heroku domains:remove" [...hk-domains-info]
type hk-domains-wait = (hostname?: string)
export extern "heroku domains wait" [...hk-domains-wait]
export extern "heroku domains:wait" [...hk-domains-wait]

export extern "heroku certs" []
type hk-certs-add = (crt: path, key: path)
export extern "heroku certs add" [...hk-certs-add]
export extern "heroku certs:add" [...hk-certs-add]
type hk-certs-update = (crt: path, key: path, --name: string, --confirm: string)
export extern "heroku certs update" [...hk-certs-update]
export extern "heroku certs:update" [...hk-certs-update]
type hk-certs-name = (--name: string, --endpoint: string)
export extern "heroku certs info" [...hk-certs-name]
export extern "heroku certs:info" [...hk-certs-name]
export extern "heroku certs remove" [...hk-certs-name]
export extern "heroku certs:remove" [...hk-certs-name]
export extern "heroku certs key" []
export extern "heroku certs:key" []
export extern "heroku certs rollback" []
export extern "heroku certs:rollback" []
type hk-certs-generate = (domain: string, --selfsigned, --subject: string, --owner: string, --country: string, --area: string, --city: string, --now)
export extern "heroku certs generate" [...hk-certs-generate]
export extern "heroku certs:generate" [...hk-certs-generate]
export extern "heroku certs auto" []
export extern "heroku certs:auto" []
export extern "heroku certs auto enable" [--wait]
export extern "heroku certs:auto:enable" [--wait]
export extern "heroku certs auto disable" []
export extern "heroku certs:auto:disable" []
export extern "heroku certs auto refresh" []
export extern "heroku certs:auto:refresh" []

# Manage Heroku Postgres databases
export extern "heroku pg" []
type hk-pg-db = (database?: string)
export extern "heroku pg info" [...hk-pg-db]
export extern "heroku pg:info" [...hk-pg-db]
export extern "heroku pg bloat" [...hk-pg-db]
export extern "heroku pg:bloat" [...hk-pg-db]
export extern "heroku pg blocking" [...hk-pg-db]
export extern "heroku pg:blocking" [...hk-pg-db]
export extern "heroku pg diagnose" [database?: string, --json]
export extern "heroku pg:diagnose" [database?: string, --json]
type hk-pg-kill = (pid: int, database?: string, --force(-f))
export extern "heroku pg kill" [...hk-pg-kill]
export extern "heroku pg:kill" [...hk-pg-kill]
export extern "heroku pg killall" [...hk-pg-db]
export extern "heroku pg:killall" [...hk-pg-db]
export extern "heroku pg locks" [database?: string, --truncate(-t)]
export extern "heroku pg:locks" [database?: string, --truncate(-t)]
export extern "heroku pg outliers" [database?: string, --reset, --truncate(-t), --num(-n): int]
export extern "heroku pg:outliers" [database?: string, --reset, --truncate(-t), --num(-n): int]
export extern "heroku pg promote" [database: string, --force(-f)]
export extern "heroku pg:promote" [database: string, --force(-f)]
export extern "heroku pg ps" [database?: string, --verbose(-v)]
export extern "heroku pg:ps" [database?: string, --verbose(-v)]
type hk-pg-psql = (database?: string, --command(-c): string, --credential: string, --file(-f): path)
export extern "heroku psql" [...hk-pg-psql]
export extern "heroku pg psql" [...hk-pg-psql]
export extern "heroku pg:psql" [...hk-pg-psql]
type hk-pg-transfer = (source: string, target: string, --exclude-table-data: string)
export extern "heroku pg pull" [...hk-pg-transfer]
export extern "heroku pg:pull" [...hk-pg-transfer]
export extern "heroku pg push" [...hk-pg-transfer]
export extern "heroku pg:push" [...hk-pg-transfer]
export extern "heroku pg reset" [database?: string, --confirm(-c): string, --extensions(-e): string]
export extern "heroku pg:reset" [database?: string, --confirm(-c): string, --extensions(-e): string]
export extern "heroku pg settings" [...hk-pg-db]
export extern "heroku pg:settings" [...hk-pg-db]
export extern "heroku pg unfollow" [database: string, --confirm(-c): string]
export extern "heroku pg:unfollow" [database: string, --confirm(-c): string]
export extern "heroku pg upgrade" [database?: string, --version(-v): string, --confirm(-c): string]
export extern "heroku pg:upgrade" [database?: string, --version(-v): string, --confirm(-c): string]
export extern "heroku pg vacuum-stats" [...hk-pg-db]
export extern "heroku pg:vacuum-stats" [...hk-pg-db]
export extern "heroku pg wait" [database?: string, --wait-interval: int, --no-notify]
export extern "heroku pg:wait" [database?: string, --wait-interval: int, --no-notify]

export extern "heroku pg backups" []
export extern "heroku pg:backups" []
export extern "heroku pg backups capture" [database?: string, --verbose(-v), --wait-interval: int]
export extern "heroku pg:backups:capture" [database?: string, --verbose(-v), --wait-interval: int]
export extern "heroku pg backups info" [backup_id?: string]
export extern "heroku pg:backups:info" [backup_id?: string]
export extern "heroku pg backups download" [backup_id?: string, --output(-o): path]
export extern "heroku pg:backups:download" [backup_id?: string, --output(-o): path]
export extern "heroku pg backups restore" [backup?: string, database?: string, --confirm(-c): string, --verbose(-v)]
export extern "heroku pg:backups:restore" [backup?: string, database?: string, --confirm(-c): string, --verbose(-v)]
export extern "heroku pg backups delete" [backup_id: string, --confirm(-c): string]
export extern "heroku pg:backups:delete" [backup_id: string, --confirm(-c): string]
export extern "heroku pg backups schedule" [database?: string, --at: string]
export extern "heroku pg:backups:schedule" [database?: string, --at: string]
export extern "heroku pg backups schedules" []
export extern "heroku pg:backups:schedules" []
export extern "heroku pg backups unschedule" [database?: string]
export extern "heroku pg:backups:unschedule" [database?: string]
export extern "heroku pg backups url" [backup_id?: string]
export extern "heroku pg:backups:url" [backup_id?: string]

export extern "heroku pg credentials" [database?: string]
export extern "heroku pg:credentials" [database?: string]
export extern "heroku pg credentials url" [database?: string, --name: string]
export extern "heroku pg:credentials:url" [database?: string, --name: string]
export extern "heroku pg credentials rotate" [database?: string, --name: string, --all, --force]
export extern "heroku pg:credentials:rotate" [database?: string, --name: string, --all, --force]
export extern "heroku pg links" [database?: string]
export extern "heroku pg:links" [database?: string]
export extern "heroku pg maintenance" [database?: string]
export extern "heroku pg:maintenance" [database?: string]

# Manage Heroku Data for Redis instances
export extern "heroku redis" []
type hk-redis-db = (database?: string)
export extern "heroku redis info" [database?: string, --json]
export extern "heroku redis:info" [database?: string, --json]
export extern "heroku redis cli" [database?: string, --confirm(-c): string]
export extern "heroku redis:cli" [database?: string, --confirm(-c): string]
export extern "heroku redis credentials" [database?: string, --reset]
export extern "heroku redis:credentials" [database?: string, --reset]
export extern "heroku redis keyspace-notifications" [database?: string, --config(-c): string]
export extern "heroku redis:keyspace-notifications" [database?: string, --config(-c): string]
export extern "heroku redis maintenance" [database?: string, --window(-w): string, --run, --force(-f)]
export extern "heroku redis:maintenance" [database?: string, --window(-w): string, --run, --force(-f)]
export extern "heroku redis maxmemory" [database?: string, --policy(-p): string@[noeviction allkeys-lru volatile-lru allkeys-random volatile-random volatile-ttl allkeys-lfu volatile-lfu]]
export extern "heroku redis:maxmemory" [database?: string, --policy(-p): string@[noeviction allkeys-lru volatile-lru allkeys-random volatile-random volatile-ttl allkeys-lfu volatile-lfu]]
export extern "heroku redis promote" [database: string]
export extern "heroku redis:promote" [database: string]
export extern "heroku redis stats-reset" [database?: string, --confirm(-c): string]
export extern "heroku redis:stats-reset" [database?: string, --confirm(-c): string]
export extern "heroku redis timeout" [database?: string, --seconds(-s): int]
export extern "heroku redis:timeout" [database?: string, --seconds(-s): int]
export extern "heroku redis upgrade" [database?: string, --version(-v): string, --confirm(-c): string]
export extern "heroku redis:upgrade" [database?: string, --version(-v): string, --confirm(-c): string]
export extern "heroku redis wait" [database?: string, --wait-interval: int]
export extern "heroku redis:wait" [database?: string, --wait-interval: int]

# Manage Heroku Pipelines and Review Apps
export extern "heroku pipelines" [--json]
type hk-pipe-add = (pipeline: string, --stage(-s): string@$HEROKU_PIPELINES_STAGES)
export extern "heroku pipelines add" [...hk-pipe-add]
export extern "heroku pipelines:add" [...hk-pipe-add]
type hk-pipe-create = (name?: string, --stage(-s): string@$HEROKU_PIPELINES_STAGES, --team(-t): string)
export extern "heroku pipelines create" [...hk-pipe-create]
export extern "heroku pipelines:create" [...hk-pipe-create]
type hk-pipe-connect = (name: string, --repo(-r): string)
export extern "heroku pipelines connect" [...hk-pipe-connect]
export extern "heroku pipelines:connect" [...hk-pipe-connect]
type hk-pipe-name = (pipeline: string)
export extern "heroku pipelines destroy" [...hk-pipe-name]
export extern "heroku pipelines:destroy" [...hk-pipe-name]
export extern "heroku pipelines diff" []
export extern "heroku pipelines:diff" []
export extern "heroku pipelines info" [pipeline: string, --json]
export extern "heroku pipelines:info" [pipeline: string, --json]
export extern "heroku pipelines open" [...hk-pipe-name]
export extern "heroku pipelines:open" [...hk-pipe-name]
type hk-pipe-promote = (--to(-t): list<string>)
export extern "heroku pipelines promote" [...hk-pipe-promote]
export extern "heroku pipelines:promote" [...hk-pipe-promote]
export extern "heroku pipelines remove" []
export extern "heroku pipelines:remove" []
type hk-pipe-rename = (pipeline: string, name: string)
export extern "heroku pipelines rename" [...hk-pipe-rename]
export extern "heroku pipelines:rename" [...hk-pipe-rename]
export extern "heroku pipelines setup" [name?: string, repo?: string, --team(-t): string, --yes(-y)]
export extern "heroku pipelines:setup" [name?: string, repo?: string, --team(-t): string, --yes(-y)]
export extern "heroku pipelines transfer" [owner: string, --pipeline(-p): string, --confirm(-c): string]
export extern "heroku pipelines:transfer" [owner: string, --pipeline(-p): string, --confirm(-c): string]
export extern "heroku pipelines update" [--stage(-s): string@$HEROKU_PIPELINES_STAGES]
export extern "heroku pipelines:update" [--stage(-s): string@$HEROKU_PIPELINES_STAGES]

export extern "heroku reviewapps" []
type hk-reviewapps-enable = (--pipeline(-p): string, --autodeploy, --autodestroy, --wait-for-ci)
export extern "heroku reviewapps enable" [...hk-reviewapps-enable]
export extern "heroku reviewapps:enable" [...hk-reviewapps-enable]
export extern "heroku reviewapps disable" [--pipeline(-p): string, --no-autodestroy]
export extern "heroku reviewapps:disable" [--pipeline(-p): string, --no-autodestroy]

# Manage Private Spaces and their registry, buildpacks, keys, drains and access
export extern "heroku spaces" [--json, --team(-t): string]
export extern "heroku spaces create" [--space: string, --team(-t): string, --region: string@$HEROKU_REGIONS | string, --cidr: string, --shield]
export extern "heroku spaces:create" [--space: string, --team(-t): string, --region: string@$HEROKU_REGIONS | string, --cidr: string, --shield]
export extern "heroku spaces destroy" [--space: string, --confirm: string]
export extern "heroku spaces:destroy" [--space: string, --confirm: string]
export extern "heroku spaces info" [--space: string, --json]
export extern "heroku spaces:info" [--space: string, --json]

export extern "heroku container" []
export extern "heroku container login" [--verbose(-v)]
export extern "heroku container:login" [--verbose(-v)]
export extern "heroku container logout" [--verbose(-v)]
export extern "heroku container:logout" [--verbose(-v)]
type hk-container-proc = (...process_types: hk-proc, --recursive(-R), --arg: list<hk-kv>, --context-path: directory)
export extern "heroku container push" [...hk-container-proc]
export extern "heroku container:push" [...hk-container-proc]
export extern "heroku container pull" [...process_types: hk-proc, --verbose(-v)]
export extern "heroku container:pull" [...process_types: hk-proc, --verbose(-v)]
export extern "heroku container release" [...process_types: hk-proc, --verbose(-v)]
export extern "heroku container:release" [...process_types: hk-proc, --verbose(-v)]
export extern "heroku container rm" [...process_types: hk-proc]
export extern "heroku container:rm" [...process_types: hk-proc]
export extern "heroku container run" [process_type: hk-proc, ...command: string, --port(-p): int]
export extern "heroku container:run" [process_type: hk-proc, ...command: string, --port(-p): int]

export extern "heroku buildpacks" []
type hk-bp-mod = (buildpack: string, --index(-i): int)
export extern "heroku buildpacks add" [...hk-bp-mod]
export extern "heroku buildpacks:add" [...hk-bp-mod]
export extern "heroku buildpacks set" [...hk-bp-mod]
export extern "heroku buildpacks:set" [...hk-bp-mod]
export extern "heroku buildpacks remove" [buildpack?: string, --index(-i): int]
export extern "heroku buildpacks:remove" [buildpack?: string, --index(-i): int]
export extern "heroku buildpacks clear" []
export extern "heroku buildpacks:clear" []
export extern "heroku buildpacks info" [buildpack: string]
export extern "heroku buildpacks:info" [buildpack: string]
export extern "heroku buildpacks search" [term?: string, --namespace: string, --name: string]
export extern "heroku buildpacks:search" [term?: string, --namespace: string, --name: string]
export extern "heroku buildpacks versions" [buildpack: string]
export extern "heroku buildpacks:versions" [buildpack: string]

export extern "heroku git" []
type hk-git-clone = (directory?: directory, --ssh-git)
export extern "heroku git clone" [...hk-git-clone]
export extern "heroku git:clone" [...hk-git-clone]
export extern "heroku git remote" [--ssh-git]
export extern "heroku git:remote" [--ssh-git]

export extern "heroku keys" [--long(-l), --json]
export extern "heroku keys add" [key?: path, --yes(-y)]
export extern "heroku keys:add" [key?: path, --yes(-y)]
export extern "heroku keys remove" [key: string]
export extern "heroku keys:remove" [key: string]
export extern "heroku keys clear" []
export extern "heroku keys:clear" []

export extern "heroku drains" [--json]
export extern "heroku drains add" [url: string]
export extern "heroku drains:add" [url: string]
export extern "heroku drains remove" [url: string]
export extern "heroku drains:remove" [url: string]

export extern "heroku maintenance" []
export extern "heroku maintenance on" []
export extern "heroku maintenance:on" []
export extern "heroku maintenance off" []
export extern "heroku maintenance:off" []

export extern "heroku access" [--json]
type hk-access-mod = (email: string, --permissions(-p): list<string@[view deploy manage operate]>)
export extern "heroku access add" [...hk-access-mod]
export extern "heroku access:add" [...hk-access-mod]
export extern "heroku access update" [...hk-access-mod]
export extern "heroku access:update" [...hk-access-mod]
export extern "heroku access remove" [email: string]
export extern "heroku access:remove" [email: string]

export extern "heroku orgs" [--json]
export extern "heroku orgs open" [--team(-t): string]
export extern "heroku orgs:open" [--team(-t): string]
export extern "heroku teams" [--json]

export extern "heroku webhooks" []
type hk-webhooks-add = (--include(-i): string, --level(-l): string@[notify sync], --secret(-s): string, --authorization(-t): string, --url(-u): string)
export extern "heroku webhooks add" [...hk-webhooks-add]
export extern "heroku webhooks:add" [...hk-webhooks-add]
export extern "heroku webhooks update" [id: string, ...hk-webhooks-add]
export extern "heroku webhooks:update" [id: string, ...hk-webhooks-add]
export extern "heroku webhooks remove" [id: string]
export extern "heroku webhooks:remove" [id: string]
export extern "heroku webhooks info" [id: string]
export extern "heroku webhooks:info" [id: string]
export extern "heroku webhooks clear" []
export extern "heroku webhooks:clear" []
export extern "heroku webhooks deliveries" [--status(-s): string]
export extern "heroku webhooks:deliveries" [--status(-s): string]
export extern "heroku webhooks events" []
export extern "heroku webhooks:events" []

export extern "heroku sessions" [--json]
export extern "heroku sessions destroy" [id: string]
export extern "heroku sessions:destroy" [id: string]

export extern "heroku authorizations" [--json]
export extern "heroku authorizations create" [--description(-d): string, --scope(-s): list<string>, --expires-in(-e): int, --short(-S), --json(-j)]
export extern "heroku authorizations:create" [--description(-d): string, --scope(-s): list<string>, --expires-in(-e): int, --short(-S), --json(-j)]
export extern "heroku authorizations info" [id: string, --json(-j)]
export extern "heroku authorizations:info" [id: string, --json(-j)]
export extern "heroku authorizations revoke" [id: string]
export extern "heroku authorizations:revoke" [id: string]
export extern "heroku authorizations rotate" [id: string]
export extern "heroku authorizations:rotate" [id: string]
export extern "heroku authorizations update" [id: string, --description(-d): string, --client-id: string, --client-secret: string]
export extern "heroku authorizations:update" [id: string, --description(-d): string, --client-id: string, --client-secret: string]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
