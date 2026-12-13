# Completions for Gitleaks v8 secret scanner

const GITLEAKS_REPORT_FORMATS = {
  json: "JSON findings array"
  csv: "Comma-separated values report"
  junit: "JUnit XML test report"
  sarif: "SARIF 2.1.0 static analysis report"
  template: "Custom Go text/template report"
}

const GITLEAKS_LOG_LEVELS = {
  trace: "Finest-grained trace logging"
  debug: "Verbose debug logging"
  info: "Standard informational logging (default)"
  warn: "Warnings and errors only"
  err: "Error and fatal logs (short alias)"
  error: "Error and fatal logs"
  fatal: "Fatal errors only"
}

const GITLEAKS_PLATFORMS = {
  github: "Generate commit links for GitHub"
  gitlab: "Generate commit links for GitLab"
  azuredevops: "Generate commit links for Azure DevOps"
  bitbucket: "Generate commit links for Bitbucket"
  gitea: "Generate commit links for Gitea"
  none: "Disable remote SCM link generation"
}

const GITLEAKS_DIAG_PROFILES = {
  cpu: "Write CPU profile to cpu.pprof"
  mem: "Write heap memory profile to mem.pprof"
  trace: "Write execution trace to trace.out"
}

const GITLEAKS_SHELLS = {
  bash: "Generate Bash completion script"
  zsh: "Generate Zsh completion script"
  fish: "Generate Fish completion script"
  powershell: "Generate PowerShell completion script"
}

# The rule ids of gitleaks's default configuration.
const GITLEAKS_BUILTIN_RULES = [
    "1password-secret-key" "1password-service-account-token" adafruit-api-key adobe-client-id
    adobe-client-secret age-secret-key airtable-api-key airtable-personnal-access-token
    algolia-api-key alibaba-access-key-id alibaba-secret-key anthropic-admin-api-key
    anthropic-api-key artifactory-api-key artifactory-reference-token asana-client-id
    asana-client-secret atlassian-api-token authress-service-client-access-key aws-access-token
    aws-amazon-bedrock-api-key-long-lived aws-amazon-bedrock-api-key-short-lived
    azure-ad-client-secret beamer-api-token bitbucket-client-id bitbucket-client-secret
    bittrex-access-key bittrex-secret-key cisco-meraki-api-key clickhouse-cloud-api-secret-key
    clojars-api-token cloudflare-api-key cloudflare-global-api-key cloudflare-origin-ca-key
    codecov-access-token cohere-api-token coinbase-access-token confluent-access-token
    confluent-secret-key contentful-delivery-api-token curl-auth-header curl-auth-user
    databricks-api-token datadog-access-token defined-networking-api-token
    digitalocean-access-token digitalocean-pat digitalocean-refresh-token discord-api-token
    discord-client-id discord-client-secret doppler-api-token droneci-access-token
    dropbox-api-token dropbox-long-lived-api-token dropbox-short-lived-api-token duffel-api-token
    dynatrace-api-token easypost-api-token easypost-test-api-token etsy-access-token
    facebook-access-token facebook-page-access-token facebook-secret fastly-api-token
    finicity-api-token finicity-client-secret finnhub-access-token flickr-access-token
    flutterwave-encryption-key flutterwave-public-key flutterwave-secret-key flyio-access-token
    frameio-api-token freemius-secret-key freshbooks-access-token gcp-api-key gcp-service-account
    generic-api-key github-app-token github-fine-grained-pat github-oauth github-pat
    github-refresh-token gitlab-cicd-job-token gitlab-deploy-token
    gitlab-feature-flag-client-token gitlab-feed-token gitlab-incoming-mail-token
    gitlab-kubernetes-agent-token gitlab-oauth-app-secret gitlab-pat gitlab-pat-routable
    gitlab-ptt gitlab-rrt gitlab-runner-authentication-token
    gitlab-runner-authentication-token-routable gitlab-scim-token gitlab-session-cookie
    gitter-access-token gocardless-api-token grafana-api-key grafana-cloud-api-token
    grafana-service-account-token harness-api-key hashicorp-tf-api-token hashicorp-tf-password
    heroku-api-key heroku-api-key-v2 hubspot-api-key huggingface-access-token
    huggingface-organization-api-token infracost-api-token intercom-api-key intra42-client-secret
    jfrog-api-key jfrog-identity-token jwt jwt-base64 kraken-access-token kubernetes-secret-yaml
    kucoin-access-token kucoin-secret-key launchdarkly-access-token linear-api-key
    linear-client-secret linkedin-client-id linkedin-client-secret lob-api-key lob-pub-api-key
    looker-client-id looker-client-secret mailchimp-api-key mailgun-private-api-token
    mailgun-pub-key mailgun-signing-key mapbox-api-token mattermost-access-token
    maxmind-license-key messagebird-api-token messagebird-client-id microsoft-teams-webhook
    netlify-access-token new-relic-browser-api-token new-relic-insert-key new-relic-user-api-id
    new-relic-user-api-key notion-api-token npm-access-token nuget-config-password
    nytimes-access-token octopus-deploy-api-key okta-access-token openai-api-key
    openshift-user-token perplexity-api-key pkcs12-file plaid-api-token plaid-client-id
    plaid-secret-key planetscale-api-token planetscale-oauth-token planetscale-password
    postman-api-token prefect-api-token private-key privateai-api-token pulumi-api-token
    pypi-upload-token rapidapi-access-token readme-api-token rubygems-api-token scalingo-api-token
    sendbird-access-id sendbird-access-token sendgrid-api-token sendinblue-api-token
    sentry-access-token sentry-org-token sentry-user-token settlemint-application-access-token
    settlemint-personal-access-token settlemint-service-access-token shippo-api-token
    shopify-access-token shopify-custom-access-token shopify-private-app-access-token
    shopify-shared-secret sidekiq-secret sidekiq-sensitive-url slack-app-token slack-bot-token
    slack-config-access-token slack-config-refresh-token slack-legacy-bot-token slack-legacy-token
    slack-legacy-workspace-token slack-user-token slack-webhook-url snyk-api-token sonar-api-token
    sourcegraph-access-token square-access-token square-secret squarespace-access-token
    stripe-access-token sumologic-access-id sumologic-access-token telegram-bot-api-token
    travisci-access-token trello-access-token twilio-api-key twitch-api-token
    twitter-access-secret twitter-access-token twitter-api-key twitter-api-secret
    twitter-bearer-token typeform-api-token vault-batch-token vault-service-token
    yandex-access-token yandex-api-key yandex-aws-access-token zendesk-secret-key
]

type gitleaks-report-dest = ["-" | path]
type gitleaks-diagnostics = ["http" | list<string@$GITLEAKS_DIAG_PROFILES>]

@refresh 30sec --watch [.gitleaks.toml]
def gitleaks-rules [--config: path] {
  let builtins = ($GITLEAKS_BUILTIN_RULES | each {|id| {id: $id, description: "Default rule"} })
  let cfg_file = if ($config | is-not-empty) and ($config | path exists) {
    $config
  } else if (($env.GITLEAKS_CONFIG? | default "") | is-not-empty) and ($env.GITLEAKS_CONFIG | path exists) {
    $env.GITLEAKS_CONFIG
  } else if (".gitleaks.toml" | path exists) {
    ".gitleaks.toml"
  } else {
    ""
  }
  if ($cfg_file | is-empty) {
    return $builtins
  }
  let custom = (try {
    let parsed = (open $cfg_file)
    $parsed.rules? | default [] | each {|r|
      {
        id: ($r.id? | default "")
        description: ($r.description? | default "Custom .gitleaks.toml rule")
      }
    } | where ($it.id | is-not-empty)
  } catch {
    []
  })
  $custom | append $builtins | uniq-by id
}

# Scan code, directories, stdin, and Git history for hardcoded secrets
@global
export extern gitleaks [
  --config(-c): path                                    # Path to Gitleaks TOML config file
  --exit-code: int                                      # Exit code when leaks are encountered
  --report-path(-r): gitleaks-report-dest               # Output report file ('-' for stdout)
  --report-format(-f): string@$GITLEAKS_REPORT_FORMATS  # Output report format
  --report-template: path                               # Go template file for template format
  --baseline-path(-b): path                             # Baseline JSON report of ignored findings
  --log-level(-l): string@$GITLEAKS_LOG_LEVELS          # Zerolog verbosity level
  --verbose(-v)                                         # Show verbose finding details
  --no-color                                            # Disable ANSI color output
  --max-target-megabytes: int                           # Skip files larger than N megabytes
  --ignore-gitleaks-allow                               # Ignore inline gitleaks:allow comments
  --redact[=]: int                                      # Redact secrets 0..100% (default 100)
  --no-banner                                           # Suppress startup ASCII banner
  --enable-rule*: list<string@gitleaks-rules.id>        # Restrict scan to specific rule IDs
  --gitleaks-ignore-path(-i): path                      # Path to .gitleaksignore file or folder
  --max-decode-depth: int                               # Max recursive base64/hex/percent depth
  --max-archive-depth: int                              # Max nested archive traversal depth
  --timeout: int                                        # Command timeout in seconds
  --diagnostics: gitleaks-diagnostics                   # Enable pprof http or cpu,mem,trace
  --diagnostics-dir: directory                          # Output directory for pprof profiles
  --help(-h)                                            # Display help for gitleaks
  --version                                             # Display gitleaks version
]

# Scan a Git repository's history or working tree diff for secrets
export extern "gitleaks git" [
  --platform: string@$GITLEAKS_PLATFORMS                # Target SCM platform for commit links
  --staged                                              # Scan staged index changes with git diff
  --pre-commit                                          # Scan uncommitted working tree via git diff
  --log-opts: string                                    # Extra options forwarded to git log
  repo?: directory@cwd                                  # Path to Git repository (default '.')
]

# Scan directories or individual files for secrets without Git history
export extern "gitleaks dir(file directory)" [
  --follow-symlinks                                     # Follow symbolic links to files
  target?: path                                         # Directory or file to scan (default '.')
]

# Scan streamed content from standard input for secrets
export extern "gitleaks stdin" []

# Detect secrets in a repository, directory, or pipe (legacy command)
@example "Scan a remote repository" "gitleaks detect --repo-url <https_github_com_username_repository_git>"
@example "Scan a local directory" "gitleaks detect -s <path_to_repository>"
@example "Output scan results to a JSON file" "gitleaks detect -s <path_to_repository> --report <path_to_report_json>"
@example "Use a custom rules file" "gitleaks detect -s <path_to_repository> --config-path <path_to_config_toml>"
@example "Start scanning from a specific commit" "gitleaks detect -s <path_to_repository> --log-opts <--since_commit_id>"
export extern "gitleaks detect" [
  --no-git                                              # Treat target as plain directory
  --pipe                                                # Read content to scan from stdin
  --follow-symlinks                                     # Follow symbolic links when scanning files
  --source(-s): path                                    # Path to repository or directory
  --log-opts: string                                    # Extra options forwarded to git log
  --platform: string@$GITLEAKS_PLATFORMS                # Target SCM platform for commit links
]

# Scan uncommitted or staged Git changes for secrets (legacy command)
@example "Scan uncommitted changes before a commit" "gitleaks protect --staged"
@example "Display verbose output indicating which parts were identified as leaks during the scan" "gitleaks protect --staged --verbose"
export extern "gitleaks protect" [
  --staged                                              # Scan staged changes in Git index
  --log-opts: string                                    # Extra options forwarded to git log
  --source(-s): path                                    # Path to Git repository
]

# Print the Gitleaks version string
export extern "gitleaks version" []

# Generate shell completion scripts for Gitleaks
export extern "gitleaks completion" [
  shell?: string@$GITLEAKS_SHELLS                       # Target shell
]

# Generate Bash completion script
export extern "gitleaks completion bash" [
  --no-descriptions                                     # Disable completion descriptions
]

# Generate Zsh completion script
export extern "gitleaks completion zsh" [
  --no-descriptions                                     # Disable completion descriptions
]

# Generate Fish completion script
export extern "gitleaks completion fish" [
  --no-descriptions                                     # Disable completion descriptions
]

# Generate PowerShell completion script
export extern "gitleaks completion powershell" [
  --no-descriptions                                     # Disable completion descriptions
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
