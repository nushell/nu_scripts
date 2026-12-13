# Completions for tea (official Gitea CLI)

const TEA_OUTPUT_FORMATS = {
  simple: "Space-separated plain output"
  table: "Formatted ASCII table output"
  csv: "Comma-separated values"
  tsv: "Tab-separated values"
  yaml: "YAML document output"
  json: "JSON document output"
}

const TEA_STATES = {
  open: "Open items only (default)"
  closed: "Closed items only"
  all: "Both open and closed items"
}

const TEA_ISSUE_KINDS = {
  issues: "Issues only (default)"
  pulls: "Pull requests only"
  all: "Both issues and pull requests"
}

const TEA_NOTIFICATION_STATES = {
  unread: "Unread notifications"
  pinned: "Pinned notifications"
  read: "Read notifications"
}

const TEA_HTTP_METHODS = {
  GET: "Fetch resource"
  POST: "Create resource or trigger action"
  PUT: "Replace resource"
  PATCH: "Partially update resource"
  DELETE: "Delete resource"
}

const TEA_VISIBILITIES = {
  public: "Visible to everyone"
  limited: "Visible to authenticated users only"
  private: "Visible to organization or invited members only"
}

const TEA_MERGE_STYLES = {
  merge: "Create a merge commit"
  rebase: "Rebase commits onto base branch"
  "rebase-merge": "Rebase commits and create a merge commit"
  squash: "Squash commits into a single commit"
  "manually-merged": "Record PR as manually merged"
}

const TEA_REPO_TYPES = {
  fork: "Forked repositories only"
  mirror: "Mirror repositories only"
  source: "Non-fork, non-mirror source repositories"
}

const TEA_WEBHOOK_TYPES = {
  gitea: "Standard Gitea JSON webhook"
  gogs: "Gogs-compatible webhook"
  slack: "Slack incoming webhook"
  discord: "Discord webhook"
  dingtalk: "DingTalk webhook"
  telegram: "Telegram bot webhook"
  msteams: "Microsoft Teams webhook"
  feishu: "Feishu / Lark webhook"
  matrix: "Matrix room webhook"
  wechatwork: "WeChat Work webhook"
  packagist: "Packagist package update webhook"
}

const TEA_OPEN_TARGETS = {
  issues: "Open repository issues page"
  pulls: "Open repository pull requests page"
  releases: "Open repository releases page"
  commits: "Open commit history for current branch or tag"
  branches: "Open repository branches page"
  wiki: "Open repository wiki"
  activity: "Open repository activity feed"
  settings: "Open repository settings page"
  labels: "Open repository labels page"
  milestones: "Open repository milestones page"
}

const TEA_MIGRATE_SERVICES = {
  git: "Plain Git repository"
  github: "GitHub repository (with metadata)"
  gitea: "Gitea repository (with metadata)"
  gitlab: "GitLab repository (with metadata)"
  gogs: "Gogs repository"
  onedev: "OneDev repository"
  gitbucket: "GitBucket repository"
  codebase: "Codebase repository"
}

type tea-api-string-field = [key: string "=" val: text]
type tea-api-typed-field = [key: string "=" val: ["@-" | "@" file: path | "true" | "false" | "null" | text]]
type tea-api-header = [header: string ":" val: text]
type tea-api-data = ["@-" | "@" file: path | text]
type tea-workflow-input = [key: string "=" val: text]

@refresh 30sec
def tea-logins [] {
  let xdg = ($env.XDG_CONFIG_HOME? | default (($env.HOME? | default "~") | path expand | path join ".config"))
  let cfg = ($xdg | path join "tea" "config.yml")
  if not ($cfg | path exists) {
    return []
  }
  try {
    let data = (open $cfg)
    $data.logins? | default [] | each {|l|
      {value: ($l.name? | default ""), description: ($l.url? | default "Gitea login")}
    } | where ($it.value | is-not-empty)
  } catch {
    []
  }
}

@refresh 1min --watch [.git/config]
def tea-git-remotes [] {
  try {
    ^git remote | lines | where ($it | is-not-empty)
  } catch {
    []
  }
}

@refresh 1min --watch [.git/HEAD .git/refs .git/packed-refs]
def tea-git-branches [] {
  try {
    ^git for-each-ref --format="%(refname:short)" refs/heads | lines | where ($it | is-not-empty)
  } catch {
    []
  }
}

@refresh 1min --watch [.git/refs/tags .git/packed-refs]
def tea-git-tags [] {
  try {
    ^git for-each-ref --format="%(refname:short)" refs/tags | lines | where ($it | is-not-empty)
  } catch {
    []
  }
}

type tea-login-output-flags = (
  --login(-l): string@tea-logins.value                  # Use a configured Gitea login
  --output(-o): string@$TEA_OUTPUT_FORMATS              # Output rendering format
)

type tea-login-repo-flags = (
  --login(-l): string@tea-logins.value                  # Use a configured Gitea login
  --repo(-r): string                                    # Local repo path or owner/repo slug
  --remote(-R): string@tea-git-remotes                  # Discover Gitea repo from Git remote
)

type tea-default-flags = (
  --repo(-r): string                                    # Local repo path or owner/repo slug
  --remote(-R): string@tea-git-remotes                  # Discover Gitea repo from Git remote
  --login(-l): string@tea-logins.value                  # Use a configured Gitea login
  --output(-o): string@$TEA_OUTPUT_FORMATS              # Output rendering format
)

type tea-page-flags = (
  --page(-p): int                                       # Result page number
  (--limit: int | -lm: int)?                            # Max items per page
)

type tea-issue-pr-common-flags = (
  --title(-t): string                                   # Issue or PR title
  --description(-d): string                             # Issue or PR body text
  --description-file: ["-" | path]                      # Read body from file ('-' for stdin)
  --referenced-version(-v): string@tea-git-tags         # Commit hash or tag to reference
  --milestone(-m): string                               # Milestone name to assign
  --deadline(-D): string                                # Deadline timestamp
  ...tea-login-repo-flags
)

type tea-issue-pr-create-flags = (
  --assignees(-a): list<string>                         # Comma-separated usernames to assign
  --labels(-L): list<string>                            # Comma-separated labels to assign
  ...tea-issue-pr-common-flags
)

type tea-issue-pr-edit-flags = (
  --set-assignees: list<string>                         # Replace all assignees with list
  --add-assignees(-a): list<string>                     # Add comma-separated assignees
  --remove-assignees: list<string>                      # Remove comma-separated assignees
  --add-labels(-L): list<string>                        # Add comma-separated labels
  --remove-labels: list<string>                         # Remove comma-separated labels
  ...tea-issue-pr-common-flags
)

type tea-issue-list-flags = (
  --state: string@$TEA_STATES                           # Filter by state (open, closed, all)
  --kind(-K): string@$TEA_ISSUE_KINDS                   # Return issues, pulls, or all
  --keyword(-k): string                                 # Filter by search keyword
  --fields(-f): list<string>                            # Comma-separated fields to print
  --labels(-L): list<string>                            # Filter by comma-separated labels
  --milestones(-m): list<string>                        # Filter by comma-separated milestones
  --author(-A): string                                  # Filter by author username
  --assignee(-a): string                                # Filter by assignee username
  --mentions(-M): string                                # Filter by mentioned username
  (--owner: string | --org: string)?                    # Filter by repository owner/org
  --from(-F): string                                    # Activity after date
  --until(-u): string                                   # Activity before date
  ...tea-page-flags
  ...tea-default-flags
)

type tea-pr-list-flags = (
  --state: string@$TEA_STATES                           # Filter by state (open, closed, all)
  --fields(-f): list<string>                            # Comma-separated fields to print
  ...tea-page-flags
  ...tea-default-flags
)

type tea-notification-flags = (
  --states(-s): list<string@$TEA_NOTIFICATION_STATES>   # Notification states to include
  --types(-t): list<string>                             # Subject types to include
  --mine(-m)                                            # Show across all your repositories
  ...tea-page-flags
  ...tea-default-flags
)

type tea-repo-list-flags = (
  --watched(-w)                                         # List watched repositories
  --starred(-s)                                         # List starred repositories
  --owner(-O): string                                   # Filter by owner or organization
  --fields(-f): list<string>                            # Comma-separated fields to print
  --type(-T): string@$TEA_REPO_TYPES                    # Filter by repo type
  ...tea-page-flags
  ...tea-login-output-flags
)

type tea-branch-flags = (
  --fields(-f): list<string>                            # Comma-separated fields to print
  ...tea-page-flags
  ...tea-default-flags
)

type tea-wiki-write-flags = (
  --title(-t): string                                   # Wiki page title
  --content(-c): string                                 # Wiki page Markdown content
  --message(-m): string                                 # Wiki commit message
  ...tea-login-repo-flags
)

# Interact with Gitea repositories, issues, pull requests, and actions
export extern tea [
  --help(-h)                                            # Show help for tea
  --version(-v)                                         # Show tea version
]

# Log in to a Gitea server
@example "Log into a Gitea server" 'tea login add --name "<name>" --url "<url>" --token "<token>"'
export extern "tea logins(login)" [
  --help(-h)                                            # Show command help
  login_name?: string@tea-logins.value                  # Optional Gitea login name
]

# List Gitea logins
export extern "tea logins list(ls)" [
  --output(-o): string@$TEA_OUTPUT_FORMATS              # Output rendering format
  --help(-h)                                            # Show command help
]

# Add a Gitea login
export extern "tea logins add" [
  --name: string                                       # Set name
  --url: string                                        # Set url
  --no-version-check                                   # Set no-version-check
  --token: string                                      # Set token
  --user: string                                       # User for basic auth (will create token)
  --password: string                                   # Set password
  --otp: string                                        # OTP token for auth, if necessary
  --scopes: list<string>                               # Token scopes to add when creating a new token, separate...
  --ssh-key: path                                      # Set ssh-key
  --insecure                                           # Set insecure
  --ssh-agent-principal: string                        # Set ssh-agent-principal
  --ssh-agent-key: string                              # Set ssh-agent-key
  --git-credentials                                    # Set git-credentials
  --oauth                                              # Set oauth
  --client-id: string                                  # OAuth client ID (for use with --oauth)
  --redirect-url: string                               # OAuth redirect URL (for use with --oauth)
  --help(-h)                                            # Show command help
]

# Edit Gitea logins
export extern "tea logins edit(e)" [
  --output(-o): string@$TEA_OUTPUT_FORMATS              # Output rendering format
  --help(-h)                                            # Show command help
]

# Remove a Gitea login
export extern "tea logins delete(rm)" [
  --help(-h)                                            # Show command help
  login_name: string@tea-logins.value                   # Configured Gitea login name
]

# Get or Set Default Login
export extern "tea logins default" [
  --output(-o): string@$TEA_OUTPUT_FORMATS              # Output rendering format
  --help(-h)                                            # Show command help
  login_name: string@tea-logins.value                   # Configured Gitea login name
]

# Act as a git credential helper for stored Gitea logins
export extern "tea logins helper(git-credential)" [
  --login: string@tea-logins.value                     # Set login
  --help(-h)                                            # Show command help
]

# No-op git credential store/erase handler
export extern "tea logins helper store(erase)" [--help(-h)]

# Register tea as git credential helper in ~/.gitconfig
export extern "tea logins helper setup" [--help(-h)]

# Return stored Gitea token for a URL via git credential protocol
export extern "tea logins helper get" [
  --login(-l): string@tea-logins.value                  # Specific Gitea login to use
  --help(-h)                                            # Show command help
]

# Refresh an OAuth token
export extern "tea logins oauth-refresh" [
  --help(-h)                                            # Show command help
  login_name?: string@tea-logins.value                  # Optional Gitea login name
]

# Show authentication status for Gitea logins
export extern "tea logins status" [
  --output(-o): string@$TEA_OUTPUT_FORMATS              # Output rendering format
  --help(-h)                                            # Show command help
  login_name?: string@tea-logins.value                  # Optional Gitea login name
]

# Log out from a Gitea server
export extern "tea logout" [
  --help(-h)                                            # Show command help
  login_name: string@tea-logins.value                   # Configured Gitea login name
]

# Show current logged in user
export extern "tea whoami" [
  --help(-h)                                            # Show command help
]

# List, create and update issues
export extern "tea issues(issue i)" [
  --comments                                           # Whether to display comments (will prompt if not provide...
  ...tea-issue-list-flags
  --help(-h)                                            # Show command help
  issue_index?: string                                      # Optional <issue index>
]

# List issues of the repository
@example "Display a list of issues" "tea issues ls"
@example "Display a list of issues for a specific repository" 'tea issues ls --repo "<repository>"'
export extern "tea issues list(ls)" [
  ...tea-issue-list-flags
  --help(-h)                                            # Show command help
]

# Create an issue on repository
@example "Create a new issue" 'tea issues create --title "<title>" --body "<body>"'
export extern "tea issues create(c)" [
  ...tea-issue-pr-create-flags
  --help(-h)                                            # Show command help
]

# Edit one or more issues
export extern "tea issues edit(e)" [
  ...tea-issue-pr-edit-flags
  --help(-h)                                            # Show command help
  ...items: string                                      # Command arguments
]

# Change state of one or more issues to 'open'
export extern "tea issues reopen(open)" [
  ...tea-default-flags
  --help(-h)                                            # Show command help
  ...items: string                                      # Command arguments
]

# Change state of one ore more issues to 'closed'
export extern "tea issues close" [
  ...tea-default-flags
  --help(-h)                                            # Show command help
  ...items: string                                      # Command arguments
]

# Manage and checkout pull requests
export extern "tea pulls(pull pr)" [
  --comments                                           # Whether to display comments (will prompt if not provide...
  ...tea-pr-list-flags
  --help(-h)                                            # Show command help
  pull_index?: string                                      # Optional <pull index>
]

# List pull requests of the repository
@example "Display a list of open pull requests" "tea pulls ls"
export extern "tea pulls list(ls)" [
  ...tea-pr-list-flags
  --help(-h)                                            # Show command help
]

# Locally check out the given PR
export extern "tea pulls checkout(co)" [
  --branch                                             # Set branch
  ...tea-default-flags
  --help(-h)                                            # Show command help
  pull_index: string                                     # pull index
]

# Deletes local & remote feature-branches for a closed pull r...
export extern "tea pulls clean" [
  --ignore-sha                                         # Find the local branch by name instead of commit hash (l...
  ...tea-default-flags
  --help(-h)                                            # Show command help
  pull_index: string                                     # pull index
]

# Create a pull-request
export extern "tea pulls create(c)" [
  --head: string@tea-git-branches                      # Branch name of the PR source (default is current one)....
  --base: string@tea-git-branches                      # Set base
  --allow-maintainer-edits                             # Set allow-maintainer-edits
  --agit                                               # Create an agit flow pull request
  --topic: string                                      # Topic name for agit flow pull request
  --draft                                              # Create as a draft
  ...tea-issue-pr-create-flags
  --help(-h)                                            # Show command help
]

# Change state of one or more pull requests to 'closed'
export extern "tea pulls close" [
  ...tea-default-flags
  --help(-h)                                            # Show command help
  ...items: string                                      # Command arguments
]

# Change state of one or more pull requests to 'open'
export extern "tea pulls reopen(open)" [
  ...tea-default-flags
  --help(-h)                                            # Show command help
  ...items: string                                      # Command arguments
]

# Edit one or more pull requests
export extern "tea pulls edit(e)" [
  --add-reviewers: list<string>                        # Set add-reviewers
  --remove-reviewers: list<string>                     # Comma-separated list of usernames to remove from reviewers
  --draft                                              # Mark as draft
  --ready                                              # Mark as ready for review
  ...tea-issue-pr-edit-flags
  --help(-h)                                            # Show command help
  ...items: string                                      # Command arguments
]

# Interactively review a pull request
export extern "tea pulls review" [
  ...tea-default-flags
  --help(-h)                                            # Show command help
  pull_index: string                                     # pull index
]

# Approve a pull request
export extern "tea pulls approve(lgtm a)" [
  ...tea-default-flags
  --help(-h)                                            # Show command help
  pull_index: string                                     # pull index
  comment?: string                                     # <comment>
]

# Request changes to a pull request
export extern "tea pulls reject" [
  ...tea-default-flags
  --help(-h)                                            # Show command help
  pull_index: string                                     # pull index
  reason: string                                     # reason
]

# Merge a pull request
export extern "tea pulls merge(m)" [
  --style: string@$TEA_MERGE_STYLES                    # Set style
  --title: string                                      # Set title
  --message: string                                    # Set message
  ...tea-default-flags
  --help(-h)                                            # Show command help
  pull_index: string                                     # pull index
]

# Reply to a pull request review comment
export extern "tea pulls reply" [
  ...tea-default-flags
  --help(-h)                                            # Show command help
  pull_index: string                                     # pull index
  comment_id: string                                     # comment id
  reply?: string                                     # <reply>
]

# List review comments on a pull request
export extern "tea pulls review-comments(rc)" [
  ...tea-default-flags
  --help(-h)                                            # Show command help
  pull_index: string                                     # pull index
]

# Resolve a review comment on a pull request
export extern "tea pulls resolve" [
  ...tea-default-flags
  --help(-h)                                            # Show command help
  comment_id: string                                     # comment id
]

# Unresolve a review comment on a pull request
export extern "tea pulls unresolve" [
  ...tea-default-flags
  --help(-h)                                            # Show command help
  comment_id: string                                     # comment id
]

# Manage issue labels
export extern "tea labels(label)" [
  --help(-h)                                            # Show command help
]

# List labels
export extern "tea labels list(ls)" [
  --save                                               # Set save
  --org: string                                        # List organization labels
  --exclude-org                                        # Exclude organization labels from the list
  ...tea-page-flags
  ...tea-default-flags
  --help(-h)                                            # Show command help
]

# Create a label
export extern "tea labels create(c)" [
  --name: string                                       # label name
  --color: string                                      # label color value
  --description: string                                # label description
  --file: path                                         # indicate a label file
  ...tea-default-flags
  --help(-h)                                            # Show command help
]

# Update a label
export extern "tea labels update" [
  --id: int                                            # label id
  --name: string                                       # label name
  --color: string                                      # label color value
  --description: string                                # label description
  ...tea-default-flags
  --help(-h)                                            # Show command help
]

# Delete a label
export extern "tea labels delete(rm)" [
  --id: int                                            # label id
  ...tea-default-flags
  --help(-h)                                            # Show command help
]

# List and create milestones
export extern "tea milestones(milestone ms)" [
  --help(-h)                                            # Show command help
  milestone_name?: string                                      # Optional <milestone name>
]

# List milestones of the repository
export extern "tea milestones list(ls)" [
  --state: string@$TEA_STATES                          # Filter by milestone state (all|open|closed)
  ...tea-page-flags
  ...tea-default-flags
  --help(-h)                                            # Show command help
]

# Create an milestone on repository
export extern "tea milestones create(c)" [
  --title: string                                      # Set title
  --description: string                                # Set description
  --deadline: string                                   # Set deadline
  --state: string@$TEA_STATES                          # set milestone state (default is open)
  ...tea-default-flags
  --help(-h)                                            # Show command help
]

# Change state of one or more milestones to 'closed'
export extern "tea milestones close" [
  --force                                              # Set force
  ...tea-default-flags
  --help(-h)                                            # Show command help
  ...items: string                                      # Command arguments
]

# delete a milestone
export extern "tea milestones delete(rm)" [
  ...tea-default-flags
  --help(-h)                                            # Show command help
  milestone_name: string                                     # milestone name
]

# Change state of one or more milestones to 'open'
export extern "tea milestones reopen(open)" [
  ...tea-default-flags
  --help(-h)                                            # Show command help
  ...items: string                                      # Command arguments
]

# manage issue/pull of an milestone
export extern "tea milestones issues(i)" [
  --state: string@$TEA_STATES                          # Filter by issue state (all|open|closed)
  --kind: string@$TEA_ISSUE_KINDS                      # Filter by kind (issue|pull)
  ...tea-page-flags
  ...tea-default-flags
  --help(-h)                                            # Show command help
  milestone_name: string                                     # milestone name
]

# Add an issue/pull to an milestone
export extern "tea milestones issues add(a)" [
  ...tea-default-flags
  --help(-h)                                            # Show command help
  milestone_name: string                                     # milestone name
  issue_pull_index: string                                     # issue/pull index
]

# Remove an issue/pull to an milestone
export extern "tea milestones issues remove(r)" [
  ...tea-default-flags
  --help(-h)                                            # Show command help
  milestone_name: string                                     # milestone name
  issue_pull_index: string                                     # issue/pull index
]

# Manage releases
export extern "tea releases(release r)" [
  ...tea-default-flags
  --help(-h)                                            # Show command help
]

# List Releases
export extern "tea releases list(ls)" [
  ...tea-page-flags
  ...tea-default-flags
  --help(-h)                                            # Show command help
]

# Create a release
export extern "tea releases create(c)" [
  --tag: string@tea-git-tags                           # Tag name. If the tag does not exist yet, it will be cre...
  --target: string@tea-git-tags                        # Target branch name or commit hash. Defaults to the defa...
  --title: string                                      # Set title
  --note: string                                       # Set note
  --note-file: path                                    # Set note-file
  --draft                                              # Set draft
  --prerelease                                         # Set prerelease
  --asset*: string                                     # Set asset
  ...tea-default-flags
  --help(-h)                                            # Show command help
  tag?: string                                      # Optional <tag>
]

# Delete one or more releases
export extern "tea releases delete(rm)" [
  --confirm                                            # Set confirm
  --delete-tag                                         # Also delete the git tag for this release
  ...tea-default-flags
  --help(-h)                                            # Show command help
  ...release_tags: string@tea-git-tags                  # Release tags
]

# Edit one or more releases
export extern "tea releases edit(e)" [
  --tag: string@tea-git-tags                           # Change Tag
  --target: string@tea-git-tags                        # Change Target
  --title: string                                      # Set title
  --note: string                                       # Set note
  --draft: string                                      # Set draft
  --prerelease: string                                 # Set prerelease
  ...tea-default-flags
  --help(-h)                                            # Show command help
  ...release_tags: string@tea-git-tags                  # Release tags
]

# Manage release assets
export extern "tea releases assets(asset a)" [
  ...tea-default-flags
  --help(-h)                                            # Show command help
]

# List Release Attachments
export extern "tea releases assets list(ls)" [
  ...tea-page-flags
  ...tea-default-flags
  --help(-h)                                            # Show command help
  release_tag: string@tea-git-tags                      # Target release tag
]

# Create one or more release attachments
export extern "tea releases assets create(c)" [
  ...tea-default-flags
  --help(-h)                                            # Show command help
  release_tag: string@tea-git-tags                      # Target release tag
  ...assets: path                                       # Asset files to upload
]

# Delete one or more release attachments
export extern "tea releases assets delete(rm)" [
  --confirm                                            # Set confirm
  ...tea-default-flags
  --help(-h)                                            # Show command help
  release_tag: string@tea-git-tags                      # Target release tag
  ...attachments: string                                # Attachment names to delete
]

# Operate on tracked times of a repository's issues & pulls
export extern "tea times(time t)" [
  --help(-h)                                            # Show command help
  username_issue?: string                                      # Optional username | issue
]

# Track spent time on an issue
export extern "tea times add(a)" [
  ...tea-login-repo-flags
  --help(-h)                                            # Show command help
  issue: string                                         # Issue index
  spent: duration                                       # Duration spent (e.g. 1h25m)
]

# Delete a single tracked time on an issue
export extern "tea times delete(rm)" [
  ...tea-login-repo-flags
  --help(-h)                                            # Show command help
  issue: string                                         # Issue index
  time_id: int                                          # Tracked time entry ID
]

# Reset tracked time on an issue
export extern "tea times reset" [
  ...tea-login-repo-flags
  --help(-h)                                            # Show command help
  issue: string                                         # Issue index
]

# List tracked times on issues & pulls
export extern "tea times list(ls)" [
  --from: string                                       # Set from
  --until: string                                      # Set until
  --total                                              # Set total
  --mine                                               # Set mine
  ...tea-page-flags
  ...tea-default-flags
  --help(-h)                                            # Show command help
  username_issue?: string                                      # Optional username | issue
]

# List, create, delete organizations
export extern "tea organizations(organization org)" [
  --help(-h)                                            # Show command help
  organization?: string                                      # Optional <organization>
]

# List Organizations
export extern "tea organizations list(ls)" [
  ...tea-page-flags
  ...tea-default-flags
  --help(-h)                                            # Show command help
]

# Create an organization
export extern "tea organizations create(c)" [
  --login(-l): string@tea-logins.value                  # Use a configured Gitea login
  --full-name: string                                  # Set full-name
  --description: string                                # Set description
  --website: string                                    # Set website
  --location: string                                   # Set location
  --visibility: string@$TEA_VISIBILITIES               # Set visibility
  --repo-admins-can-change-team-access                 # Set repo-admins-can-change-team-access
  --help(-h)                                            # Show command help
  organization_name: string                                     # organization name
]

# Delete users Organizations
export extern "tea organizations delete(rm)" [
  --login(-l): string@tea-logins.value                  # Use a configured Gitea login
  --remote(-R): string@tea-git-remotes                  # Discover Gitea repo from Git remote
  --help(-h)                                            # Show command help
  organization_name: string                                     # organization name
]

# Manage repositories
export extern "tea repos(repo)" [
  ...tea-repo-list-flags
  --help(-h)                                            # Show command help
  repo_owner_repo_name?: string                                      # Optional <repo owner>/<repo name>
]

# List repositories you have access to
@example "Display all repositories" "tea repos ls"
export extern "tea repos list(ls)" [
  ...tea-repo-list-flags
  --help(-h)                                            # Show command help
]

# Find any repo on an Gitea instance
export extern "tea repos search(s)" [
  --topic                                              # Set topic
  --owner: string                                      # Set owner
  --private: string                                    # Filter private repos (true|false)
  --archived: string                                   # Filter archived repos (true|false)
  ...tea-page-flags
  ...tea-login-output-flags
  --help(-h)                                            # Show command help
  search_term?: string                                      # Optional <search term>
]

# Create a repository
export extern "tea repos create(c)" [
  --name: string                                       # Set name
  --owner: string                                      # Set owner
  --private                                            # make repo private
  --description: string                                # Set description
  --init                                               # initialize repo
  --labels: string                                     # name of label set to add
  --gitignores: string                                 # Set gitignores
  --license: string                                    # add license (need --init)
  --readme: string                                     # use readme template (need --init)
  --branch: string@tea-git-branches                    # use custom default branch (need --init)
  --template                                           # make repo a template repo
  --trustmodel: string                                 # select trust model (committer,collaborator,collaborator...
  --object-format: string                              # select git object format (sha1,sha256)
  ...tea-login-output-flags
  --help(-h)                                            # Show command help
]

# Create a repository based on an existing template
export extern "tea repos create-from-template(ct)" [
  --template: string                                   # Set template
  --name: string                                       # Set name
  --owner: string                                      # Set owner
  --private                                            # make new repo private
  --description: string                                # Set description
  --content                                            # copy git content from template
  --githooks                                           # copy git hooks from template
  --avatar                                             # copy repo avatar from template
  --labels                                             # copy repo labels from template
  --topics                                             # copy topics from template
  --webhooks                                           # copy webhooks from template
  ...tea-login-output-flags
  --help(-h)                                            # Show command help
]

# Fork an existing repository
export extern "tea repos fork(f)" [
  --owner: string                                      # Set owner
  ...tea-login-repo-flags
  --help(-h)                                            # Show command help
]

# Migrate a repository
export extern "tea repos migrate(m)" [
  --name: string                                       # Name of the repository
  --owner: string                                      # Owner of the repository
  --clone-url: string                                  # Clone URL of the repository
  --service: string@$TEA_MIGRATE_SERVICES              # Set service
  --mirror                                             # Mirror the repository
  --private                                            # Make the repository private
  --template                                           # Make the repository a template
  --wiki                                               # Copy the wiki
  --issues                                             # Copy the issues
  --labels                                             # Copy the lables
  --pull-requests                                      # Copy the pull requests
  --releases                                           # Copy the releases
  --milestones                                         # Copy the milestones
  --mirror-interval: string                            # Interval to mirror the repository.
  --lfs                                                # Copy the LFS objects
  --lfs-endpoint: string                               # LFS endpoint to use
  --auth-user: string                                  # Username to use for authentication.
  --auth-password: string                              # Password to use for authentication.
  --auth-token: string                                 # Token to use for authentication.
  ...tea-login-output-flags
  --help(-h)                                            # Show command help
]

# Delete an existing repository
export extern "tea repos delete(rm)" [
  --name: string                                       # Set name
  --owner: string                                      # Set owner
  --force                                              # Set force
  ...tea-login-output-flags
  --help(-h)                                            # Show command help
]

# Edit repository properties
export extern "tea repos edit(e)" [
  --name: string                                       # New name of the repository
  --description: string                                # Set description
  --website: string                                    # New website URL of the repository
  --private: string                                    # Set private [true/false]
  --template: string                                   # Set template [true/false]
  --archived: string                                   # Set archived [true/false]
  --default-branch: string@tea-git-branches            # Set default branch
  ...tea-default-flags
  --help(-h)                                            # Show command help
]

# Consult branches
export extern "tea branches(branch b)" [
  --comments                                           # Whether to display comments (will prompt if not provide...
  ...tea-branch-flags
  --help(-h)                                            # Show command help
  branch_name?: string                                      # Optional <branch name>
]

# List branches of the repository
export extern "tea branches list(ls)" [
  ...tea-branch-flags
  --help(-h)                                            # Show command help
]

# Protect branches
export extern "tea branches protect(P)" [
  ...tea-branch-flags
  --help(-h)                                            # Show command help
  ...branches: string@tea-git-branches                  # Branch names
]

# Unprotect branches
export extern "tea branches unprotect(U)" [
  ...tea-branch-flags
  --help(-h)                                            # Show command help
  ...branches: string@tea-git-branches                  # Branch names
]

# Rename a branch
export extern "tea branches rename(rn)" [
  ...tea-branch-flags
  --help(-h)                                            # Show command help
  old_branch: string@tea-git-branches                   # Existing branch name
  new_branch: string                                    # New branch name
]

# Manage repository actions
export extern "tea actions(action)" [
  --repo: string                                       # repository to operate on
  --login: string@tea-logins.value                     # gitea login instance to use
  --output: string@$TEA_OUTPUT_FORMATS                 # Set output
  --help(-h)                                            # Show command help
]

# Manage repository action secrets
export extern "tea actions secrets(secret)" [
  --help(-h)                                            # Show command help
]

# List action secrets
export extern "tea actions secrets list(ls)" [
  ...tea-page-flags
  ...tea-default-flags
  --help(-h)                                            # Show command help
]

# Create an action secret
export extern "tea actions secrets create(add set)" [
  --file: path                                         # read secret value from file
  --stdin                                              # read secret value from stdin
  ...tea-default-flags
  --help(-h)                                            # Show command help
  secret_name: string                                     # secret-name
  secret_value?: string                                     # secret-value
]

# Delete an action secret
export extern "tea actions secrets delete(remove rm)" [
  --confirm                                            # Set confirm
  ...tea-default-flags
  --help(-h)                                            # Show command help
  secret_name: string                                     # secret-name
]

# Manage repository action variables
export extern "tea actions variables(variable vars var)" [
  --help(-h)                                            # Show command help
]

# List action variables
export extern "tea actions variables list(ls)" [
  --name: string                                       # show specific variable by name
  ...tea-default-flags
  --help(-h)                                            # Show command help
]

# Set an action variable
export extern "tea actions variables set(create update)" [
  --file: path                                         # read variable value from file
  --stdin                                              # read variable value from stdin
  ...tea-default-flags
  --help(-h)                                            # Show command help
  variable_name: string                                     # variable-name
  variable_value?: string                                     # variable-value
]

# Delete an action variable
export extern "tea actions variables delete(remove rm)" [
  --confirm                                            # Set confirm
  ...tea-default-flags
  --help(-h)                                            # Show command help
  variable_name: string                                     # variable-name
]

# Manage workflow runs
export extern "tea actions runs(run)" [
  --help(-h)                                            # Show command help
]

# List workflow runs
export extern "tea actions runs list(ls)" [
  --status: string                                     # Filter by status (success, failure, pending, queued, in...
  --branch: string@tea-git-branches                    # Filter by branch name
  --event: string                                      # Filter by event type (push, pull_request, etc.)
  --actor: string                                      # Filter by actor username (who triggered the run)
  --since: string                                      # Show runs started after this time (e.g., '24h', '2024-0...
  --until: string                                      # Show runs started before this time (e.g., '2024-01-01')
  ...tea-page-flags
  ...tea-default-flags
  --help(-h)                                            # Show command help
]

# View workflow run details
export extern "tea actions runs view(show get)" [
  --jobs                                               # show jobs table
  ...tea-default-flags
  --help(-h)                                            # Show command help
  run_id: string                                     # run-id
]

# Delete or cancel a workflow run
export extern "tea actions runs delete(remove rm cancel)" [
  --confirm                                            # Set confirm
  ...tea-default-flags
  --help(-h)                                            # Show command help
  run_id: string                                     # run-id
]

# View workflow run logs
export extern "tea actions runs logs(log)" [
  --job: string                                        # specific job ID to view logs for (if omitted, shows all...
  --follow                                             # Set follow
  ...tea-default-flags
  --help(-h)                                            # Show command help
  run_id: string                                     # run-id
]

# Manage repository workflows
export extern "tea actions workflows(workflow)" [
  --help(-h)                                            # Show command help
]

# List repository workflows
export extern "tea actions workflows list(ls)" [
  ...tea-default-flags
  --help(-h)                                            # Show command help
]

# View workflow details
export extern "tea actions workflows view(show get)" [
  ...tea-default-flags
  --help(-h)                                            # Show command help
  workflow_id: string                                     # workflow-id
]

# Dispatch a workflow run
export extern "tea actions workflows dispatch(trigger run)" [
  --ref: string@tea-git-branches                       # Set ref
  --input*: tea-workflow-input                         # Set input
  --follow                                             # Set follow
  ...tea-default-flags
  --help(-h)                                            # Show command help
  workflow_id: string                                     # workflow-id
]

# Enable a workflow
export extern "tea actions workflows enable" [
  ...tea-default-flags
  --help(-h)                                            # Show command help
  workflow_id: string                                     # workflow-id
]

# Disable a workflow
export extern "tea actions workflows disable" [
  --confirm                                            # Set confirm
  ...tea-default-flags
  --help(-h)                                            # Show command help
  workflow_id: string                                     # workflow-id
]

# Manage repository wiki pages
export extern "tea wiki" [
  --help(-h)                                            # Show command help
]

# List wiki pages of the repository
export extern "tea wiki list(ls)" [
  ...tea-page-flags
  ...tea-default-flags
  --help(-h)                                            # Show command help
]

# View a wiki page
export extern "tea wiki view" [
  ...tea-default-flags
  --help(-h)                                            # Show command help
  page: string                                     # page
]

# List revisions of a wiki page
export extern "tea wiki revisions(history)" [
  ...tea-page-flags
  ...tea-default-flags
  --help(-h)                                            # Show command help
  page: string                                     # page
]

# Create a wiki page
export extern "tea wiki create(c)" [
  ...tea-wiki-write-flags
  --help(-h)                                            # Show command help
]

# Edit a wiki page
export extern "tea wiki edit(e)" [
  ...tea-wiki-write-flags
  --help(-h)                                            # Show command help
  page: string                                     # page
]

# Delete a wiki page
export extern "tea wiki delete(rm)" [
  ...tea-login-repo-flags
  --help(-h)                                            # Show command help
  page: string                                     # page
]

# Manage webhooks
export extern "tea webhooks(webhook hooks hook)" [
  --repo: string                                       # repository to operate on
  --org: string                                        # organization to operate on
  --global                                             # operate on global webhooks
  --login: string@tea-logins.value                     # gitea login instance to use
  --output: string@$TEA_OUTPUT_FORMATS                 # Set output
  --help(-h)                                            # Show command help
  webhook_id?: string                                      # Optional webhook-id
]

# List webhooks
export extern "tea webhooks list(ls)" [
  ...tea-page-flags
  ...tea-default-flags
  --help(-h)                                            # Show command help
]

# Create a webhook
export extern "tea webhooks create(c)" [
  --type: string@$TEA_WEBHOOK_TYPES                    # webhook type (gitea, gogs, slack, discord, dingtalk, te...
  --secret: string                                     # webhook secret
  --events: list<string>                               # comma separated list of events
  --active                                             # webhook is active
  --branch-filter: string                              # branch filter for push events
  --authorization-header: string                       # authorization header
  ...tea-default-flags
  --help(-h)                                            # Show command help
  webhook_url: string                                     # webhook-url
]

# Delete a webhook
export extern "tea webhooks delete(rm)" [
  --confirm                                            # Set confirm
  ...tea-default-flags
  --help(-h)                                            # Show command help
  webhook_id: string                                     # webhook-id
]

# Update a webhook
export extern "tea webhooks update(edit u)" [
  --url: string                                        # webhook URL
  --secret: string                                     # webhook secret
  --events: list<string>                               # comma separated list of events
  --active                                             # webhook is active
  --inactive                                           # webhook is inactive
  --branch-filter: string                              # branch filter for push events
  --authorization-header: string                       # authorization header
  ...tea-default-flags
  --help(-h)                                            # Show command help
  webhook_id: string                                     # webhook-id
]

# Manage comments on issues and pull requests
export extern "tea comments(comment c)" [
  --description(-d): string                             # Comment body text
  ...tea-default-flags
  --help(-h)                                            # Show command help
  issue_pr_index: string                                     # issue / pr index
  comment_body?: string                                     # <comment body>
]

# Add a comment to an issue or pull request
export extern "tea comments add(a)" [
  --description: string                                # Set description
  ...tea-default-flags
  --help(-h)                                            # Show command help
  issue_pr_index: string                                     # issue / pr index
  comment_body?: string                                     # <comment body>
]

# List comments on an issue or pull request
export extern "tea comments list(ls)" [
  ...tea-page-flags
  ...tea-default-flags
  --help(-h)                                            # Show command help
  issue_pr_index: string                                     # issue / pr index
]

# Edit the body of an existing comment
export extern "tea comments edit(e)" [
  --description: string                                # Set description
  ...tea-default-flags
  --help(-h)                                            # Show command help
  comment_id: string                                     # comment id
  new_body?: string                                     # <new body>
]

# Delete one or more comments by ID
export extern "tea comments delete(rm)" [
  ...tea-default-flags
  --help(-h)                                            # Show command help
  ...items: string                                      # Command arguments
]

# Open something of the repository in web browser
export extern "tea open(o)" [
  ...tea-login-repo-flags
  --help(-h)                                            # Show command help
  target?: [string@$TEA_OPEN_TARGETS | string]          # Page name or issue/PR number
]

# Show notifications
export extern "tea notifications(notification n)" [
  ...tea-notification-flags
  --help(-h)                                            # Show command help
]

# List notifications
export extern "tea notifications ls(list)" [
  ...tea-notification-flags
  --help(-h)                                            # Show command help
]

# Mark all filtered or a specific notification as read
export extern "tea notifications read(r)" [
  ...tea-notification-flags
  --help(-h)                                            # Show command help
  target?: ["all" | string]                             # Notification ID or all
]

# Mark all filtered or a specific notification as unread
export extern "tea notifications unread(u)" [
  ...tea-notification-flags
  --help(-h)                                            # Show command help
  target?: ["all" | string]                             # Notification ID or all
]

# Mark all filtered or a specific notification as pinned
export extern "tea notifications pin(p)" [
  ...tea-notification-flags
  --help(-h)                                            # Show command help
  target?: ["all" | string]                             # Notification ID or all
]

# Unpin all pinned or a specific notification
export extern "tea notifications unpin" [
  ...tea-notification-flags
  --help(-h)                                            # Show command help
  target?: ["all" | string]                             # Notification ID or all
]

# Clone a repository locally
export extern "tea clone(C)" [
  --login(-l): string@tea-logins.value                  # Use a configured Gitea login
  --depth: int                                         # Set depth
  --help(-h)                                            # Show command help
  repo_slug: string                                     # Repo slug or URL to clone
  target_dir?: directory                                # Destination directory
]

# Manage SSH public keys
export extern "tea ssh-keys(ssh-key)" [
  --help(-h)                                            # Show command help
]

# List SSH keys
export extern "tea ssh-keys list(ls)" [
  ...tea-page-flags
  ...tea-login-output-flags
  --help(-h)                                            # Show command help
]

# Add an SSH public key
export extern "tea ssh-keys add" [
  --title: string                                      # Set title
  ...tea-login-output-flags
  --help(-h)                                            # Show command help
  key_file: path                                        # Path to SSH public key file
]

# Delete an SSH key
export extern "tea ssh-keys delete(rm)" [
  --confirm                                            # Set confirm
  ...tea-login-output-flags
  --help(-h)                                            # Show command help
  key_id: string                                     # key-id
]

# Operations requiring admin access on the Gitea instance
export extern "tea admin(a)" [
  --help(-h)                                            # Show command help
]

# Make an authenticated API request
@at-most-one [--data --field]
@at-most-one [--data --Field]
export extern "tea api" [
  --method(-X): string@$TEA_HTTP_METHODS                # HTTP request method
  --field(-f)*: tea-api-string-field                    # String body field (key=value)
  --Field(-F)*: tea-api-typed-field                     # Typed/file body field (key=val/@file)
  --header(-H)*: tea-api-header                         # Custom HTTP header (key:value)
  --data(-d): tea-api-data                              # Raw JSON payload or @file/@-
  --include(-i)                                         # Print HTTP status and headers
  --output(-o): ["-" | path]                            # Write response body to file
  ...tea-login-repo-flags
  --help(-h)                                            # Show help for api
  endpoint: string                                      # Gitea API endpoint path
]

# Generate man page
export extern "tea man" [
  --out(-o): path                                       # Output path for generated man page
  --help(-h)                                            # Show command help
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
