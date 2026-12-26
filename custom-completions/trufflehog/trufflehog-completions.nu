# Completions for TruffleHog v3 credential scanner and analyzer

const TRUFFLEHOG_RESULTS = {
  verified: "Credentials confirmed valid via live API verification"
  unknown: "Credentials whose verification failed due to an error"
  unverified: "Detected credentials that were not verified"
  filtered_unverified: "Unverified credentials that would otherwise be filtered"
}

const TRUFFLEHOG_LOG_LEVELS = {
  "-1": "Disable logging completely"
  "0": "Info-level logging (default)"
  "1": "Verbose level 1"
  "2": "Verbose level 2"
  "3": "Verbose level 3"
  "4": "Verbose level 4"
  "5": "Debug-level logging"
}

const TRUFFLEHOG_SYSLOG_PROTOCOLS = {
  udp: "Listen for syslog datagrams over UDP"
  tcp: "Listen for syslog connections over TCP"
}

const TRUFFLEHOG_SYSLOG_FORMATS = {
  rfc3164: "BSD syslog protocol format (RFC 3164)"
  rfc5424: "IETF syslog protocol format (RFC 5424)"
}

const TRUFFLEHOG_ANALYZERS = {
  airbrake: "Analyze Airbrake API key permissions"
  airtableoauth: "Analyze Airtable OAuth token permissions"
  airtablepat: "Analyze Airtable personal access token permissions"
  anthropic: "Analyze Anthropic API key permissions"
  asana: "Analyze Asana token permissions"
  baseten: "Analyze Baseten API key permissions"
  bitbucket: "Analyze Bitbucket credential permissions"
  databricks: "Analyze Databricks token permissions"
  datadog: "Analyze Datadog API and application key permissions"
  digitalocean: "Analyze DigitalOcean token permissions"
  dockerhub: "Analyze Docker Hub personal access token permissions"
  dropbox: "Analyze Dropbox token permissions"
  elevenlabs: "Analyze ElevenLabs API key permissions"
  fastly: "Analyze Fastly API token permissions"
  figma: "Analyze Figma token permissions"
  github: "Analyze GitHub classic or fine-grained token permissions"
  gitlab: "Analyze GitLab token permissions"
  groq: "Analyze Groq API key permissions"
  huggingface: "Analyze HuggingFace token permissions"
  jira: "Analyze Jira token permissions"
  launchdarkly: "Analyze LaunchDarkly API key permissions"
  mailchimp: "Analyze Mailchimp API key permissions"
  mailgun: "Analyze Mailgun API key permissions"
  monday: "Analyze Monday.com API token permissions"
  mux: "Analyze Mux token permissions"
  mysql: "Analyze MySQL connection credential privileges"
  netlify: "Analyze Netlify personal access token permissions"
  ngrok: "Analyze ngrok API key permissions"
  notion: "Analyze Notion integration token permissions"
  openai: "Analyze OpenAI API key permissions"
  opsgenie: "Analyze Opsgenie API key permissions"
  plaid: "Analyze Plaid client secret and access token permissions"
  planetscale: "Analyze PlanetScale service token permissions"
  postgres: "Analyze PostgreSQL connection credential privileges"
  posthog: "Analyze PostHog API key permissions"
  postman: "Analyze Postman API key permissions"
  privatekey: "Analyze SSH or TLS private key properties"
  sendgrid: "Analyze SendGrid API key scopes"
  shopify: "Analyze Shopify token permissions"
  slack: "Analyze Slack token scopes"
  sourcegraph: "Analyze Sourcegraph access token permissions"
  square: "Analyze Square access token permissions"
  stripe: "Analyze Stripe secret or restricted key permissions"
  twilio: "Analyze Twilio account SID and key permissions"
  xai: "Analyze xAI API key permissions"
}

type trufflehog-verifier-map = [detector: string "=" endpoint: string]
type trufflehog-host-port = [host: string ":" port: int]
type trufflehog-git-uri = ["https://" rest: text | "http://" rest: text | "ssh://" rest: text | "file://" path_part: path | "git@" rest: text | path]

@refresh 1min --watch [.git/HEAD .git/refs .git/packed-refs]
def trufflehog-git-refs [] {
  let branches = (try { ^git for-each-ref --format="%(refname:short)\tbranch" refs/heads refs/remotes } catch { "" }
    | lines
    | where ($it | is-not-empty)
    | each {|line|
        let p = ($line | split row "\t")
        {value: ($p | get 0), description: "Git branch"}
      })
  let tags = (try { ^git for-each-ref --format="%(refname:short)\ttag" refs/tags } catch { "" }
    | lines
    | where ($it | is-not-empty)
    | each {|line|
        let p = ($line | split row "\t")
        {value: ($p | get 0), description: "Git tag"}
      })
  $branches | append $tags
}

# Find and verify credentials across repositories, cloud storage, and services
@global
export extern trufflehog [
  --log-level: string@$TRUFFLEHOG_LOG_LEVELS          # Logging verbosity (-1 disabled, 0..5)
  --[no-]debug                                        # Run in debug mode (log-level 5)
  --[no-]trace                                        # Deprecated alias for --debug
  --[no-]profile                                      # Start pprof and fgprof server on :18066
  --[no-]local-dev                                    # Disable overseer updater for local dev
  --[no-]json(-j)                                     # Output findings in JSON format
  --[no-]json-legacy                                  # Use pre-v3.0 JSON output format
  --[no-]github-actions                               # Output in GitHub Actions annotation format
  --[no-]sarif                                        # Output findings in SARIF format
  --concurrency: int                                  # Number of concurrent scanner workers
  --[no-]no-verification                              # Skip live credential verification
  --[no-]only-verified                                # Only output verified credentials
  --results: list<string@$TRUFFLEHOG_RESULTS>         # Result categories to output
  --deduplication-cache-size: int                     # Max entries in deduplication cache
  --[no-]no-color                                     # Disable colorized output
  --[no-]no-colour                                    # Alias for --no-color
  --[no-]allow-verification-overlap                   # Allow overlapping detector verification
  --[no-]filter-unverified                            # Emit at most one unverified hit per chunk
  --filter-entropy: float                             # Minimum Shannon entropy for unverified hits
  --[no-]no-ignore-tag                                # Ignore inline trufflehog:ignore comments
  --[no-]scan-entire-chunk                            # Scan full chunk rather than matched spans
  --max-decode-depth: int                             # Maximum recursive decoder depth
  --[no-]compare-detection-strategies                 # Compare span detection strategies
  --config: path                                      # Path to TruffleHog YAML config file
  --[no-]print-avg-detector-time                      # Print mean execution time per detector
  --[no-]no-update                                    # Disable automatic update checks
  --[no-]fail                                         # Exit with code 183 when findings exist
  --[no-]fail-on-scan-errors                          # Exit with code 1 on any scan error
  --verifier*: trufflehog-verifier-map                # Custom verification endpoint (DET=URL)
  --[no-]custom-verifiers-only                        # Use only custom verification endpoints
  --detector-timeout: duration                        # Max scan duration per detector chunk
  --archive-max-size: filesize                        # Maximum archive size to extract
  --archive-max-depth: int                            # Maximum nested archive extraction depth
  --archive-timeout: duration                         # Maximum time spent extracting an archive
  --include-detectors: string                         # Comma-separated detector names/IDs to run
  --exclude-detectors: string                         # Comma-separated detector names/IDs to skip
  --output-report: path                               # Write scan job report to file
  --[no-]no-verification-cache                        # Disable verification result caching
  --[no-]force-skip-binaries                          # Always skip binary files
  --[no-]force-skip-archives                          # Always skip archive files
  --git-clone-timeout: duration                       # Maximum duration for git clone operations
  --[no-]git-low-memory-scan                          # Reduce memory usage during git scans
  --[no-]skip-additional-refs                         # Skip extra git refs outside branches/tags
  --user-agent-suffix: string                         # Suffix appended to HTTP User-Agent
  --[no-]drop-unverified-jwt-results                  # Drop unverified error-free JWT matches
  --help(-h)                                          # Show context-sensitive help
  --version                                           # Show application version
]

# Find credentials in a Git repository
@requires [--no-cleanup] [--clone-path]
@example "Scan a Git repository for verified secrets" "trufflehog git <https_github_com_trufflesecurity_test_keys> --only-verified"
@example "Scan a GitHub repository for verified keys and get JSON output" "trufflehog git <https_github_com_trufflesecurity_test_keys> --only-verified --json"
export extern "trufflehog git" [
  --include-paths(-i): path                           # File of regexes for paths to include
  --exclude-paths(-x): path                           # File of regexes for paths to exclude
  --exclude-globs: list<glob>                         # Comma-separated globs excluded in git log
  --since-commit: string@trufflehog-git-refs          # Commit or ref to start scanning from
  --branch: string@trufflehog-git-refs                # Specific branch to scan
  --max-depth: int                                    # Maximum commit depth to scan
  --[no-]bare                                         # Scan a bare Git repository
  --clone-path: directory                             # Directory where repo should be cloned
  --[no-]no-cleanup                                   # Keep cloned directory (requires --clone-path)
  --[no-]trust-local-git-config                       # Trust repository-local git config
  --[no-]allow                                        # No-op compatibility flag
  --[no-]entropy                                      # No-op compatibility flag
  --[no-]regex                                        # No-op compatibility flag
  uri: trufflehog-git-uri                             # Git repo URI (https://, file://, ssh://)
]

# Find credentials in GitHub repositories, orgs, issues, PRs, and gists
@requires [--no-cleanup] [--clone-path]
@example "Scan a GitHub organization for verified secrets" "trufflehog github --org <trufflesecurity> --only-verified"
@example "Scan a GitHub repository along with its Issues and Pull Requests" "trufflehog github --repo <https_github_com_trufflesecurity_test_keys> --issue-comments --pr-comments"
export extern "trufflehog github" [
  --endpoint: string                                  # GitHub API endpoint URL
  --repo*: string                                     # GitHub repository URL to scan
  --org*: string                                      # GitHub organization name to scan
  --token: string                                     # GitHub personal access token
  --[no-]include-forks                                # Include forked repositories
  --[no-]include-members                              # Include org member repositories
  --include-repos*: string                            # Org repo full-name or glob to include
  --[no-]include-wikis                                # Include repository wikis
  --exclude-repos*: string                            # Org repo full-name or glob to exclude
  --include-paths(-i): path                           # File of regexes for paths to include
  --exclude-paths(-x): path                           # File of regexes for paths to exclude
  --[no-]issue-comments                               # Scan issue descriptions and comments
  --[no-]pr-comments                                  # Scan pull request descriptions and comments
  --[no-]gist-comments                                # Scan gist comments
  --comments-timeframe: int                           # Past days of comments to review
  --[no-]use-graphql                                  # Use GitHub GraphQL API for comments
  --[no-]auth-in-url                                  # Embed token in clone URL instead of header
  --clone-path: directory                             # Custom directory for temporary clones
  --[no-]no-cleanup                                   # Keep cloned directory (requires --clone-path)
  --[no-]ignore-gists                                 # Skip scanning gists
  --[no-]exclude-archived                             # Skip archived repositories
]

# Run experimental GitHub scans such as hidden object discovery
export extern "trufflehog github-experimental" [
  --[no-]object-discovery                             # Discover unreferenced/hidden GitHub objects
  --token: string                                     # GitHub personal access token
  --repo: string                                      # GitHub repository .git URL to scan
  --collision-threshold: int                          # Short-SHA collision threshold
  --[no-]delete-cached-data                           # Delete cached data after scan finishes
]

# Find credentials in GitLab repositories and groups
@requires [--no-cleanup] [--clone-path]
export extern "trufflehog gitlab" [
  --endpoint: string                                  # GitLab base URL
  --repo*: string                                     # GitLab repository URL to scan
  --token: string                                     # GitLab personal access token
  --group-id*: string                                 # GitLab group ID (includes subgroups)
  --include-paths(-i): path                           # File of regexes for paths to include
  --exclude-paths(-x): path                           # File of regexes for paths to exclude
  --include-repos*: string                            # Repo full-name or glob to include
  --exclude-repos*: string                            # Repo full-name or glob to exclude
  --[no-]auth-in-url                                  # Embed token in clone URL instead of header
  --clone-path: directory                             # Custom directory for temporary clones
  --[no-]no-cleanup                                   # Keep cloned directory (requires --clone-path)
]

# Find credentials in local files and directories
@example "Scan individual files or directories" "trufflehog filesystem <path_to_file_or_directory1> <path_to_file_or_directory2>"
export extern "trufflehog filesystem" [
  --directory*: directory                             # Directory path to scan
  --include-paths(-i): path                           # File of regexes for paths to include
  --exclude-paths(-x): path                           # File of regexes for paths to exclude
  --max-symlink-depth(-s): int                        # Maximum symlink depth to follow
  ...paths: path                                      # Files or directories to scan
]

# Find credentials in AWS S3 or S3-compatible buckets
@at-most-one [--bucket --ignore-bucket]
@at-most-one [--include-extension --exclude-extension]
@example "Scan an S3 bucket for verified keys" "trufflehog s3 --bucket <bucket_name> --only-verified"
@example "Scan S3 buckets using IAM Roles" "trufflehog s3 --role-arn <iam_role_arn>"
export extern "trufflehog s3" [
  --key: string                                       # AWS access key ID
  --secret: string                                    # AWS secret access key
  --session-token: string                             # AWS temporary session token
  --role-arn*: string                                 # IAM role ARN to assume
  --[no-]cloud-environment                            # Authenticate via ambient IAM role
  --bucket*: string                                   # S3 bucket name to scan
  --ignore-bucket*: string                            # S3 bucket name to skip
  --max-object-size: filesize                         # Skip objects larger than this size
  --endpoint: string                                  # Custom S3-compatible endpoint URL
  --region: string                                    # AWS signing region
  --include-prefix*: string                           # Only scan object keys with prefix
  --exclude-prefix*: string                           # Skip object keys with prefix
  --include-extension*: string                        # Only scan file extension (without dot)
  --exclude-extension*: string                        # Skip file extension (without dot)
]

# Find credentials in Google Cloud Storage buckets
@at-most-one [--without-auth --project-id]
export extern "trufflehog gcs" [
  --project-id: string                                # GCS project ID
  --[no-]cloud-environment                            # Use Application Default Credentials
  --service-account: path                             # Path to service account JSON key
  --[no-]without-auth                                 # Scan public buckets unauthenticated
  --api-key: string                                   # Google Cloud API key
  --include-buckets(-I)*: list<glob>                  # Bucket names or globs to scan
  --exclude-buckets(-X)*: list<glob>                  # Bucket names or globs to exclude
  --include-objects(-i)*: list<glob>                  # Object names or globs to scan
  --exclude-objects(-x)*: list<glob>                  # Object names or globs to exclude
  --max-object-size: filesize                         # Skip objects larger than this size
]

# Listen for syslog messages and scan them for credentials
export extern "trufflehog syslog" [
  --address: trufflehog-host-port                     # Listen host:port (e.g. 127.0.0.1:514)
  --protocol: string@$TRUFFLEHOG_SYSLOG_PROTOCOLS     # Transport protocol (udp or tcp)
  --cert: path                                        # Path to TLS certificate
  --key: path                                         # Path to TLS private key
  --format: string@$TRUFFLEHOG_SYSLOG_FORMATS         # Syslog wire format (rfc3164 or rfc5424)
]

# Find credentials in CircleCI build logs
export extern "trufflehog circleci" [
  --token: string                                     # CircleCI personal API token
  --[no-]all-org-projects                             # Scan all org projects, not just followed
  --[no-]all-history                                  # Scan full history beyond 90 days
]

# Find credentials in Docker container images and registries
@example "Scan a Docker image for verified secrets" "trufflehog docker --image <trufflesecurity_secrets> --only-verified"
export extern "trufflehog docker" [
  --image*: string                                    # Image ref (registry, docker://, file://)
  --token: string                                     # Docker registry bearer token
  --exclude-paths: list<string>                       # Comma-separated container paths to skip
  --namespace: string                                 # Registry namespace or user to enumerate
  --registry-token: string                            # Access token for private namespace images
]

# Find credentials in Travis CI build logs
export extern "trufflehog travisci" [
  --token: string                                     # Travis CI API token
]

# Find credentials in Postman workspaces, collections, and environments
export extern "trufflehog postman" [
  --token: string                                     # Postman API key
  --workspace*: string                                # Deprecated workspace identifier
  --workspace-id*: string                             # Postman workspace UUID to scan
  --collection*: string                               # Deprecated collection identifier
  --collection-id*: string                            # Postman collection UUID to scan
  --environment*: string                              # Postman environment UUID to scan
  --include-collections*: string                      # Deprecated collections to include
  --include-collection-id*: string                    # Collection UUID to include
  --include-environments*: string                     # Environment UUID to include
  --exclude-collections*: string                      # Deprecated collections to exclude
  --exclude-collection-id*: string                    # Collection UUID to exclude
  --exclude-environments*: string                     # Environment UUID to exclude
  --workspace-paths*: path                            # Local workspace export JSON file
  --collection-paths*: path                           # Local collection export JSON file
  --environment-paths*: path                          # Local environment export JSON file
]

# Find credentials in Elasticsearch clusters
export extern "trufflehog elasticsearch" [
  --nodes*: string                                    # Elasticsearch node URLs
  --username: string                                  # Basic auth username
  --password: string                                  # Basic auth password
  --service-token: string                             # Elasticsearch service account token
  --cloud-id: string                                  # Elastic Cloud deployment ID
  --api-key: string                                   # Elasticsearch API key
  --index-pattern: string                             # Index wildcard pattern to search
  --query-json: string                                # Raw Query DSL JSON filter
  --since-timestamp: string                           # Filter docs created since ISO timestamp
  --[no-]best-effort-scan                             # Continuously scan cluster best-effort
]

# Find credentials in Jenkins servers
export extern "trufflehog jenkins" [
  --url: string                                       # Jenkins base URL
  --username: string                                  # Jenkins username
  --password: string                                  # Jenkins password or API token
  --[no-]insecure-skip-verify-tls                     # Skip TLS certificate verification
]

# Find credentials in HuggingFace models, spaces, datasets, and buckets
export extern "trufflehog huggingface" [
  --endpoint: string                                  # HuggingFace Hub base URL
  --model*: string                                    # Model full name (owner/model)
  --space*: string                                    # Space full name (owner/space)
  --dataset*: string                                  # Dataset full name (owner/dataset)
  --bucket*: string                                   # Bucket full name (owner/bucket)
  --org*: string                                      # HuggingFace organization to scan
  --user*: string                                     # HuggingFace username to scan
  --token: string                                     # HuggingFace access token
  --include-models*: string                           # Models to include under --org/--user
  --include-spaces*: string                           # Spaces to include under --org/--user
  --include-datasets*: string                         # Datasets to include under --org/--user
  --include-buckets*: string                          # Buckets to include under --org/--user
  --ignore-models*: string                            # Models to skip under --org/--user
  --ignore-spaces*: string                            # Spaces to skip under --org/--user
  --ignore-datasets*: string                          # Datasets to skip under --org/--user
  --ignore-buckets*: string                           # Buckets to skip under --org/--user
  --[no-]skip-all-models                              # Skip all models under --org/--user
  --[no-]skip-all-spaces                              # Skip all spaces under --org/--user
  --[no-]skip-all-datasets                            # Skip all datasets under --org/--user
  --[no-]skip-all-buckets                             # Skip all buckets under --org/--user
  --[no-]include-discussions                          # Scan discussion threads
  --[no-]include-prs                                  # Scan pull requests
]

# Find credentials from standard input
export extern "trufflehog stdin" []

# Find credentials across multiple sources defined in --config
export extern "trufflehog multi-scan" []

# Find credentials from JSON enumerator files
export extern "trufflehog json-enumerator" [
  ...paths: path                                      # JSON enumerator input files
]

# Interactively analyze API keys for fine-grained permissions
export extern "trufflehog analyze" [
  analyzer?: string@$TRUFFLEHOG_ANALYZERS             # Optional credential provider to analyze
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
