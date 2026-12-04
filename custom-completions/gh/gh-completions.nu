# Completions for the GitHub CLI (gh), in the completion language.
#
# Each `export extern` describes one route of `gh` (`gh pr view`, `gh run download`, ...): its
# options, positionals and the rules between them (`@at-most-one`). Values come from providers:
# commands that ask gh itself (`gh pr list --json ...`, `gh label list --json ...`, `gh api ...`),
# git, or gh's config files, and return tables whose first column is what is offered; the other
# columns show beside it. A provider parameter named `repo` (or `owner`, `tag`, `run`, `gist`) is
# bound by name to the `--repo(-R)` flag (or hole) of the line, so `gh pr view -R owner/repo ⌶`
# lists that repository's pull requests. `@expand gh-aliases` lets user aliases (`gh co`) and
# gh's own top-level aliases (`gh cs`) complete like the commands they stand for.
#
# Providers never prompt and never fail loudly: gh runs with prompts disabled, stdin closed and
# stderr captured, and any failure (gh missing, signed out, offline, not a repository) yields an
# empty table. User-facing `export def` commands such as `gh my stars` stay at the end of the file.
#
# Load with `use gh-completions.nu *`.

# --- Helpers --------------------------------------------------------------------------------------

const GH_QUIET_ENV = {GH_PROMPT_DISABLED: '1', GH_NO_UPDATE_NOTIFIER: '1', GH_SPINNER_DISABLED: '1', NO_COLOR: '1'}

# Runs a read-only gh command quietly and parses its JSON output; null when it fails. `repo`
# (`[HOST/]OWNER/REPO`) becomes `GH_REPO`, which gh's commands and `gh api`'s `{owner}/{repo}`
# placeholders follow.
def gh-json [args: list<string>, --repo: string]: nothing -> any {
    let env_vars = $GH_QUIET_ENV | merge (if ($repo | is-empty) { {} } else { {GH_REPO: $repo} })
    try {
        let result = with-env $env_vars { '' | ^gh ...$args | complete }
        if $result.exit_code != 0 { return null }
        $result.stdout | from json
    } catch { null }
}

# A `gh api` GET (never `--cache`d, never a write) reduced by a jq expression.
def gh-api [endpoint: string, jq: string, --repo: string]: nothing -> any {
    gh-json [api $endpoint --jq $jq] --repo $repo
}

# A GraphQL query about the repository (`$owner`/`$repo`), reduced by a jq expression.
def gh-graphql [query: string, jq: string, --repo: string]: nothing -> any {
    gh-json [api graphql -F 'owner={owner}' -F 'repo={repo}' -f $"query=($query)" --jq $jq] --repo $repo
}

# The lines git prints, or none outside a repository.
def gh-git-lines [args: list<string>]: nothing -> list<string> {
    let result = try { ^git ...$args | complete } catch { return [] }
    if $result.exit_code != 0 { return [] }
    $result.stdout | lines
}

# The directory that holds gh's config.yml and hosts.yml.
def gh-config-dir []: nothing -> path {
    if ($env.GH_CONFIG_DIR? | is-not-empty) { return $env.GH_CONFIG_DIR }
    if ($env.XDG_CONFIG_HOME? | is-not-empty) { return ($env.XDG_CONFIG_HOME | path join gh) }
    if $nu.os-info.name == 'windows' and ($env.AppData? | is-not-empty) { return ($env.AppData | path join 'GitHub CLI') }
    $nu.home-dir | path join .config gh
}

# A YAML file of gh's config directory as a record ({} when missing or unreadable).
def gh-config-file [name: string]: nothing -> record {
    let file = gh-config-dir | path join $name
    if not ($file | path exists) { return {} }
    try { open --raw $file | from yaml | default {} } catch { {} }
}

# The installed extensions, from gh's data directory (`gh extension list` would cost a gh start).
def gh-extension-names []: nothing -> list<string> {
    let base = if ($env.XDG_DATA_HOME? | is-not-empty) {
        $env.XDG_DATA_HOME | path join gh
    } else if $nu.os-info.name == 'windows' and ($env.LocalAppData? | is-not-empty) {
        $env.LocalAppData | path join 'GitHub CLI'
    } else {
        $nu.home-dir | path join .local share gh
    }
    let dir = $base | path join extensions
    if not ($dir | path exists) { return [] }
    ls $dir | where type in [dir symlink] | get name | path basename | where $it starts-with 'gh-' | str replace 'gh-' ''
}

# gh's own top-level command aliases. Its subcommand aliases (`gh pr co`, `gh repo ls`) are
# declared with `@alias` on their routes below.
const GH_COMMAND_ALIASES = [[name expansion]; [agent agent-task] [agents agent-task] [agent-tasks agent-task] [at attestation] [cs codespace] [ext extension] [extensions extension] [rs ruleset] [skills skill]]

# --- Commands, aliases and extensions -------------------------------------------------------------

# What a gh alias or command alias stands for, for `@expand`: gh's own top-level aliases, and
# the user's aliases from config.yml (`gh alias set`). A shell alias (`!...`) stands for the gh
# command it runs, if any; one that runs none expands to nothing and gets no completions.
@refresh once
def gh-aliases []: nothing -> table<name: string, expansion: string, description: string> {
    let user = gh-config-file config.yml | get -o aliases | default {} | transpose name definition
    | each {|alias|
            let definition = $alias.definition | into string
            let expansion = if ($definition starts-with '!') {
                let words = $definition | str substring 1.. | split row -r '\s+'
                let start = $words | enumerate | where item == gh | get -o 0.index
                if $start == null { '' } else {
                    $words | skip ($start + 1) | take until {|w| $w in [';' '&&' '||' '|'] } | str join ' '
                }
            } else { $definition }
            {name: $alias.name, expansion: $expansion, description: $"Alias for ($definition)"}
        }
    | where expansion != ''
    $GH_COMMAND_ALIASES | insert description {|row| $"Alias for ($row.expansion)" } | append $user
}

# The user's aliases and installed extensions, offered beside the subcommands gh declares.
@refresh once
def gh-commands []: nothing -> table<command: string, description: string> {
    let aliases = gh-config-file config.yml | get -o aliases | default {} | transpose command definition
    | each {|alias| {command: $alias.command, description: $"Alias for ($alias.definition)"} }
    let extensions = gh-extension-names | each {|name| {command: $name, description: 'Extension'} }
    $aliases | append $extensions
}

# The user's aliases, for `gh alias delete`.
@refresh once
def gh-user-aliases []: nothing -> table<alias: string, description: string> {
    gh-config-file config.yml | get -o aliases | default {} | transpose alias description
}

# The installed gh extensions.
@refresh once
def gh-extensions []: nothing -> table<extension: string, description: string> {
    gh-extension-names | each {|name| {extension: $name, description: 'Extension'} }
}

# --- Pull requests, issues, discussions -----------------------------------------------------------

# The pull requests of the repository, open ones first, then the most recent closed and merged
# ones; `state` is OPEN, CLOSED or MERGED.
@refresh 30sec
def gh-prs [--repo: string]: nothing -> table<pr: string, description: string, state: string> {
    gh-json [pr list --state all --limit 100 --json number,title,headRefName,state,author,isDraft] --repo $repo
    | default []
    | each {|pr|
            let draft = if $pr.isDraft { ' (draft)' } else { '' }
            {pr: ($pr.number | into string), description: $"($pr.title) [($pr.headRefName)] by ($pr.author.login)($draft)", state: $pr.state}
        }
    | sort-by -c {|a, b| $a.state == OPEN and $b.state != OPEN }
}

# The issues of the repository, open ones first; `state` is OPEN or CLOSED.
@refresh 30sec
def gh-issues [--repo: string]: nothing -> table<issue: string, description: string, state: string> {
    gh-json [issue list --state all --limit 100 --json number,title,state,author] --repo $repo
    | default []
    | each {|issue| {issue: ($issue.number | into string), description: $"($issue.title) by ($issue.author.login)", state: $issue.state} }
    | sort-by -c {|a, b| $a.state == OPEN and $b.state != OPEN }
}

# The recent discussions of the repository.
@refresh 1min
def gh-discussions [--repo: string]: nothing -> table<discussion: string, description: string> {
    gh-json [discussion list --limit 50 --json number,title,category] --repo $repo
    | default []
    | each {|d| {discussion: ($d.number | into string), description: $"($d.title) \(($d.category.name? | default ''))"} }
}

# --- Repositories, branches, commits --------------------------------------------------------------

# The GitHub remotes of the current repository, then the repositories of the signed-in account.
@refresh 1min --watch [.git/config]
def gh-repos []: nothing -> table<full_name: string, description: string> {
    let remotes = gh-git-lines [remote --verbose]
        | parse -r '^(?<remote>\S+)\s+\S*github\.com[:/](?<repo>[^/\s]+/[^/\s]+?)(?:\.git)?/?\s'
        | uniq-by repo
        | each {|it| {full_name: $it.repo, description: $"git remote ($it.remote)"} }
    let mine = gh-json [repo list --limit 100 --json nameWithOwner,description]
        | default []
        | each {|repo| {full_name: $repo.nameWithOwner, description: ($repo.description | default '')} }
    $remotes | append $mine | uniq-by full_name
}

# The local and remote-tracking branches with their last commit, or the branches of `--repo` on
# GitHub.
@refresh 1min --watch [.git/HEAD .git/refs .git/packed-refs]
def gh-branches [--repo: string]: nothing -> table<branch: string, description: string> {
    if ($repo | is-empty) {
        let local = gh-git-lines [for-each-ref '--format=%(refname:lstrip=2)%09%(contents:subject)' refs/heads]
        let remote = gh-git-lines [for-each-ref '--format=%(refname:lstrip=3)%09%(contents:subject)' refs/remotes]
        let branches = $local | append $remote | split column -n 2 "\t" branch description
            | where branch != HEAD | uniq-by branch
        if ($branches | is-not-empty) { return $branches }
    }
    gh-api 'repos/{owner}/{repo}/branches?per_page=100' '[.[] | {branch: .name, description: .commit.sha[0:7]}]' --repo $repo
    | default []
}

# Branches as the refs that `gh cache` filters by.
@refresh 1min --watch [.git/HEAD .git/refs .git/packed-refs]
def gh-cache-refs [--repo: string]: nothing -> table<ref: string, description: string> {
    gh-branches --repo $repo | each {|b| {ref: $"refs/heads/($b.branch)", description: $b.description} }
}

# The recent commits of the current repository.
@refresh --watch [.git/HEAD .git/refs .git/packed-refs]
def gh-commits []: nothing -> table<commit: string, description: string> {
    gh-git-lines [log -n 50 '--format=%h%x09%s'] | split column -n 2 "\t" commit description
}

# The topics of `--repo`, or of the current repository.
@refresh 1min
def gh-topics [--repo: string]: nothing -> table<topic: string> {
    gh-api 'repos/{owner}/{repo}/topics' '[.names[] | {topic: .}]' --repo $repo | default []
}

# The issue templates of the current repository, by name.
@refresh --watch [.git/HEAD .github/ISSUE_TEMPLATE]
def gh-issue-templates []: nothing -> table<template: string, description: string> {
    let root = gh-git-lines [rev-parse --show-toplevel] | get -o 0
    if $root == null { return [] }
    let dir = $root | path join .github ISSUE_TEMPLATE
    if not ($dir | path exists) { return [] }
    ls $dir | where type == 'file' | get name
    | where {|f| ($f | path parse | get extension) in [md yml yaml] and ($f | path basename) != 'config.yml' }
    | each {|f|
            let name = try { open --raw $f | lines | where $it =~ '^name:' | get -o 0 } catch { null }
            if $name != null {
                {template: ($name | str replace -r '^name:\s*' '' | str trim -c '"' | str trim -c "'"), description: ($f | path basename)}
            }
        }
}

# --- Repository metadata --------------------------------------------------------------------------

# `@me` and the users that can be assigned in the repository.
@refresh 1min
def gh-users [--repo: string]: nothing -> table<login: string, description: string> {
    let users = gh-api 'repos/{owner}/{repo}/assignees?per_page=100' '[.[] | {login, description: .type}]' --repo $repo
    [{login: '@me', description: 'The authenticated user'}] | append ($users | default [])
}

# The labels of the repository.
@refresh 1min
def gh-labels [--repo: string]: nothing -> table<label: string, description: string> {
    gh-json [label list --limit 200 --json name,description] --repo $repo
    | default []
    | each {|label| {label: $label.name, description: ($label.description | default '')} }
}

# The milestones of the repository, by title.
@refresh 1min
def gh-milestones [--repo: string]: nothing -> table<milestone: string, description: string> {
    gh-api 'repos/{owner}/{repo}/milestones?state=all&per_page=100' '[.[] | {milestone: .title, description: "\(.state) \(.due_on // "")"}]' --repo $repo
    | default []
}

# The projects of the repository, by title.
@refresh 1min
def gh-projects [--repo: string]: nothing -> table<project: string, description: string> {
    let query = 'query($owner: String!, $repo: String!) { repository(owner: $owner, name: $repo) { projectsV2(first: 50) { nodes { title number } } } }'
    gh-graphql $query '[.data.repository.projectsV2.nodes[] | {project: .title, description: "Project \(.number)"}]' --repo $repo
    | default []
}

# The projects of `--owner` (or of the signed-in user), by number.
@refresh 1min
def gh-owner-projects [--owner: string]: nothing -> table<number: string, description: string> {
    gh-json [project list --owner ($owner | default '@me') --format json --limit 50]
    | get -o projects | default []
    | each {|project| {number: ($project.number | into string), description: $project.title} }
}

# The projects of `--source-owner`, for `gh project copy`.
@refresh 1min
def gh-source-projects [--source-owner: string]: nothing -> table<number: string, description: string> {
    gh-owner-projects --owner $source_owner
}

# The deployment environments of the repository.
@refresh 1min
def gh-environments [--repo: string]: nothing -> table<environment: string> {
    gh-api 'repos/{owner}/{repo}/environments' '[.environments[] | {environment: .name}]' --repo $repo | default []
}

# The Actions secrets of the repository.
@refresh 1min
def gh-secrets [--repo: string]: nothing -> table<secret: string, description: string> {
    gh-json [secret list --json name,updatedAt] --repo $repo
    | default []
    | each {|secret| {secret: $secret.name, description: $"Updated ($secret.updatedAt)"} }
}

# The Actions variables of the repository, with their values.
@refresh 1min
def gh-variables [--repo: string]: nothing -> table<variable: string, description: string> {
    gh-json [variable list --json name,value] --repo $repo
    | default []
    | each {|var| {variable: $var.name, description: $var.value} }
}

# The rulesets of the repository.
@refresh 1min
def gh-rulesets [--repo: string]: nothing -> table<ruleset: string, description: string> {
    gh-api 'repos/{owner}/{repo}/rulesets?per_page=100' '[.[] | {ruleset: (.id | tostring), description: "\(.name) (\(.enforcement))"}]' --repo $repo
    | default []
}

# The deploy keys of the repository.
@refresh 1min
def gh-deploy-keys [--repo: string]: nothing -> table<deploy-key: string, description: string> {
    gh-json [repo deploy-key list --json id,title,readOnly] --repo $repo
    | default []
    | each {|key| {deploy-key: ($key.id | into string), description: $"($key.title)(if $key.readOnly { ' (read-only)' } else { '' })"} }
}

# The autolinks of the repository.
@refresh 1min
def gh-autolinks [--repo: string]: nothing -> table<autolink: string, description: string> {
    gh-json [repo autolink list --json id,keyPrefix,urlTemplate] --repo $repo
    | default []
    | each {|link| {autolink: ($link.id | into string), description: $"($link.keyPrefix) -> ($link.urlTemplate)"} }
}

# --- Releases -------------------------------------------------------------------------------------

# The releases of the repository, by tag.
@refresh 1min
def gh-releases [--repo: string]: nothing -> table<tag: string, description: string> {
    gh-json [release list --limit 50 --json tagName,name,isDraft,isPrerelease,isLatest] --repo $repo
    | default []
    | each {|release|
            let kind = if $release.isDraft { ' (draft)' } else if $release.isPrerelease { ' (pre-release)' } else if $release.isLatest { ' (latest)' } else { '' }
            {tag: $release.tagName, description: $"($release.name | default '')($kind)"}
        }
}

# The assets of the release named by `tag`.
@refresh 1min
def gh-release-assets [tag: string, --repo: string]: nothing -> table<asset: string, description: string> {
    gh-json [release view $tag --json assets] --repo $repo
    | get -o assets | default []
    | each {|asset| {asset: $asset.name, description: ($asset.size | into filesize | into string)} }
}

# --- Actions --------------------------------------------------------------------------------------

# The workflows of the repository, by file name (which `gh workflow` and `--workflow` accept).
@refresh 1min
def gh-workflows [--repo: string]: nothing -> table<workflow: string, description: string> {
    gh-json [workflow list --all --limit 100 --json name,path,state] --repo $repo
    | default []
    | each {|wf| {workflow: ($wf.path | path basename), description: $"($wf.name) \(($wf.state)\)"} }
}

# The recent workflow runs of the repository.
@refresh 30sec
def gh-runs [--repo: string]: nothing -> table<run: string, description: string> {
    gh-json [run list --limit 30 --json databaseId,displayTitle,workflowName,headBranch,status,conclusion] --repo $repo
    | default []
    | each {|run|
            let result = if ($run.conclusion | is-empty) { $run.status } else { $run.conclusion }
            {run: ($run.databaseId | into string), description: $"($run.workflowName): ($run.displayTitle) [($run.headBranch)] ($result)"}
        }
}

# The jobs of the workflow run `run`.
@refresh 30sec
def gh-run-jobs [run: string, --repo: string]: nothing -> table<job: string, description: string> {
    gh-json [run view $run --json jobs] --repo $repo
    | get -o jobs | default []
    | each {|job|
            let result = if ($job.conclusion | is-empty) { $job.status } else { $job.conclusion }
            {job: ($job.databaseId | into string), description: $"($job.name) ($result)"}
        }
}

# The artifacts of the workflow run `run`, or of the repository.
@refresh 1min
def gh-artifacts [run?: string, --repo: string]: nothing -> table<artifact: string, description: string> {
    let endpoint = if $run == null { 'repos/{owner}/{repo}/actions/artifacts?per_page=100' } else { $"repos/{owner}/{repo}/actions/runs/($run)/artifacts?per_page=100" }
    gh-api $endpoint '[.artifacts[] | {artifact: .name, description: "\(.size_in_bytes) bytes"}]' --repo $repo
    | default [] | uniq-by artifact
}

# The GitHub Actions caches of the repository.
@refresh 30sec
def gh-caches [--repo: string]: nothing -> table<cache: string, description: string> {
    gh-json [cache list --limit 100 --json id,key,ref,sizeInBytes] --repo $repo
    | default []
    | each {|cache| {cache: ($cache.id | into string), description: $"($cache.key) \(($cache.ref), ($cache.sizeInBytes | into filesize)\)"} }
}

# --- The signed-in account ------------------------------------------------------------------------

# The hosts gh is signed in to.
@refresh once
def gh-hosts []: nothing -> table<hostname: string, description: string> {
    let hosts = gh-config-file hosts.yml
    $hosts | columns | append github.com | uniq
    | each {|host| {hostname: $host, description: ($hosts | get -o $host | get -o user | default 'not signed in')} }
}

# The accounts gh is signed in to; `hostname` narrows them to `--hostname`'s.
@refresh once
def gh-accounts []: nothing -> table<account: string, description: string, hostname: string> {
    gh-config-file hosts.yml | items {|host, conf|
        $conf.users? | default {} | columns | each {|user| {account: $user, description: $host, hostname: $host} }
    } | flatten
}

# The organizations of the signed-in account.
@refresh 1min
def gh-orgs []: nothing -> table<org: string, description: string> {
    gh-api 'user/orgs?per_page=100' '[.[] | {org: .login, description: (.description // "Organization")}]' | default []
}

# `@me` and the organizations of the signed-in account.
@refresh 1min
def gh-owners []: nothing -> table<owner: string, description: string> {
    [{owner: '@me', description: 'The authenticated user'}]
    | append (gh-orgs | each {|org| {owner: $org.org, description: $org.description} })
}

# `@me`, for the search filters that take a user.
const GH_ME = [[user description]; ['@me' 'The authenticated user']]

# The gists of the signed-in account.
@refresh 1min
def gh-gists []: nothing -> table<gist: string, description: string> {
    gh-api 'gists?per_page=100' '[.[] | {gist: .id, description: (if (.description // "") == "" then (.files | keys | join(", ")) else .description end)}]'
    | default []
}

# The files of the gist `gist` (an ID or URL).
@refresh 1min
def gh-gist-files [gist: string]: nothing -> table<file: string, description: string> {
    gh-api $"gists/($gist | split row / | last)" '[.files[] | {file: .filename, description: (.language // "File")}]'
    | default []
}

# The SSH keys of the signed-in account.
@refresh 1min
def gh-ssh-keys []: nothing -> table<ssh-key: string, description: string> {
    gh-api 'user/keys?per_page=100' '[.[] | {"ssh-key": (.id | tostring), description: .title}]' | default []
}

# The GPG keys of the signed-in account.
@refresh 1min
def gh-gpg-keys []: nothing -> table<gpg-key: string, description: string> {
    gh-api 'user/gpg_keys?per_page=100' '[.[] | {"gpg-key": .key_id, description: ([.emails[].email] | join(", "))}]' | default []
}

# The codespaces of the signed-in account.
@refresh 30sec
def gh-codespaces []: nothing -> table<codespace: string, description: string> {
    gh-json [codespace list --limit 100 --json name,displayName,repository,state]
    | default []
    | each {|cs| {codespace: $cs.name, description: $"($cs.displayName) ($cs.repository) \(($cs.state)\)"} }
}

# The installed agent skills.
@refresh 1min
def gh-skills []: nothing -> table<skill: string, description: string> {
    gh-json [skill list --json skillName,scope]
    | default []
    | each {|skill| {skill: $skill.skillName, description: $"Skill \(($skill.scope)\)"} } | uniq-by skill
}

# --- Static data ----------------------------------------------------------------------------------

# The gitignore templates that GitHub offers.
@refresh once
def gh-gitignores []: nothing -> table<gitignore: string> {
    gh-api gitignore/templates '[.[] | {gitignore: .}]' | default []
}

# The open source licenses that GitHub offers, by key.
@refresh once
def gh-licenses []: nothing -> table<license: string, description: string> {
    gh-api licenses '[.[] | {license: .key, description: .name}]' | default []
}

# The configuration keys that `gh config --help` lists, and the values each one accepts.
@refresh once
def gh-config-keys []: nothing -> table<key: string, description: string> {
    let result = try { with-env $GH_QUIET_ENV { '' | ^gh config --help | complete } } catch { return [] }
    $result.stdout | lines | parse -r '^- `(?<key>[^`]+)`: (?<description>.*)$'
}

# The values of each configuration key, as `gh config --help` lists them (`{https | ssh}`);
# `key` narrows them to the key on the line.
@refresh once
def gh-config-values []: nothing -> table<value: string, key: string> {
    gh-config-keys | each {|row|
        $row.description | parse -r '`\{(?<values>[^}]+)\}`' | get -o 0.values | default ''
        | split row '|' | str trim | where $it != '' | each {|value| {value: $value, key: $row.key} }
    } | flatten
}

# The fields a command's `--json` accepts: gh lists them on stderr when `--json` has no value,
# without a network request.
def gh-json-fields [...path: string]: nothing -> list<string> {
    try {
        let result = with-env $GH_QUIET_ENV { '' | ^gh ...$path --json | complete }
        $result.stderr | lines | skip 1 | str trim | where $it != ''
    } catch { [] }
}

@refresh once
def gh-json-agent-task-list []: nothing -> list<string> { gh-json-fields agent-task list }
@refresh once
def gh-json-agent-task-view []: nothing -> list<string> { gh-json-fields agent-task view }
@refresh once
def gh-json-auth-status []: nothing -> list<string> { gh-json-fields auth status }
@refresh once
def gh-json-cache-list []: nothing -> list<string> { gh-json-fields cache list }
@refresh once
def gh-json-codespace-list []: nothing -> list<string> { gh-json-fields codespace list }
@refresh once
def gh-json-codespace-ports []: nothing -> list<string> { gh-json-fields codespace ports }
@refresh once
def gh-json-codespace-view []: nothing -> list<string> { gh-json-fields codespace view }
@refresh once
def gh-json-discussion-list []: nothing -> list<string> { gh-json-fields discussion list }
@refresh once
def gh-json-discussion-view []: nothing -> list<string> { gh-json-fields discussion view }
@refresh once
def gh-json-extension-search []: nothing -> list<string> { gh-json-fields extension search }
@refresh once
def gh-json-issue-artifact-list []: nothing -> list<string> { gh-json-fields issue artifact list }
@refresh once
def gh-json-issue-artifact-view []: nothing -> list<string> { gh-json-fields issue artifact view }
@refresh once
def gh-json-issue-list []: nothing -> list<string> { gh-json-fields issue list }
@refresh once
def gh-json-issue-status []: nothing -> list<string> { gh-json-fields issue status }
@refresh once
def gh-json-issue-view []: nothing -> list<string> { gh-json-fields issue view }
@refresh once
def gh-json-label-list []: nothing -> list<string> { gh-json-fields label list }
@refresh once
def gh-json-pr-checks []: nothing -> list<string> { gh-json-fields pr checks }
@refresh once
def gh-json-pr-list []: nothing -> list<string> { gh-json-fields pr list }
@refresh once
def gh-json-pr-status []: nothing -> list<string> { gh-json-fields pr status }
@refresh once
def gh-json-pr-view []: nothing -> list<string> { gh-json-fields pr view }
@refresh once
def gh-json-release-list []: nothing -> list<string> { gh-json-fields release list }
@refresh once
def gh-json-release-view []: nothing -> list<string> { gh-json-fields release view }
@refresh once
def gh-json-repo-autolink-list []: nothing -> list<string> { gh-json-fields repo autolink list }
@refresh once
def gh-json-repo-autolink-view []: nothing -> list<string> { gh-json-fields repo autolink view }
@refresh once
def gh-json-repo-deploy-key-list []: nothing -> list<string> { gh-json-fields repo deploy-key list }
@refresh once
def gh-json-repo-list []: nothing -> list<string> { gh-json-fields repo list }
@refresh once
def gh-json-repo-read-dir []: nothing -> list<string> { gh-json-fields repo read-dir }
@refresh once
def gh-json-repo-read-file []: nothing -> list<string> { gh-json-fields repo read-file }
@refresh once
def gh-json-repo-view []: nothing -> list<string> { gh-json-fields repo view }
@refresh once
def gh-json-run-list []: nothing -> list<string> { gh-json-fields run list }
@refresh once
def gh-json-run-view []: nothing -> list<string> { gh-json-fields run view }
@refresh once
def gh-json-search-code []: nothing -> list<string> { gh-json-fields search code }
@refresh once
def gh-json-search-commits []: nothing -> list<string> { gh-json-fields search commits }
@refresh once
def gh-json-search-issues []: nothing -> list<string> { gh-json-fields search issues }
@refresh once
def gh-json-search-prs []: nothing -> list<string> { gh-json-fields search prs }
@refresh once
def gh-json-search-repos []: nothing -> list<string> { gh-json-fields search repos }
@refresh once
def gh-json-secret-list []: nothing -> list<string> { gh-json-fields secret list }
@refresh once
def gh-json-skill-list []: nothing -> list<string> { gh-json-fields skill list }
@refresh once
def gh-json-skill-search []: nothing -> list<string> { gh-json-fields skill search }
@refresh once
def gh-json-variable-get []: nothing -> list<string> { gh-json-fields variable get }
@refresh once
def gh-json-variable-list []: nothing -> list<string> { gh-json-fields variable list }
@refresh once
def gh-json-workflow-list []: nothing -> list<string> { gh-json-fields workflow list }

# --- Routes ---------------------------------------------------------------------------------------

# gh help: the commands and help topics, and each command''s subcommands (narrowed by `command`).
const GH_HELP_TOPICS = [[command description]; ["agent-task" "Work with agent tasks (preview)"] ["alias" "Create command shortcuts"] ["api" "Make an authenticated GitHub API request"] ["attestation" "Work with artifact attestations"] ["auth" "Authenticate gh and git with GitHub"] ["browse" "Open repositories, issues, pull requests, and more in the browser"] ["cache" "Manage GitHub Actions caches"] ["codespace" "Connect to and manage codespaces"] ["completion" "Generate shell completion scripts"] ["config" "Manage configuration for gh"] ["copilot" "Run the GitHub Copilot CLI (preview)"] ["discussion" "Work with GitHub Discussions (preview)"] ["extension" "Manage gh extensions"] ["gist" "Manage gists"] ["gpg-key" "Manage GPG keys"] ["issue" "Manage issues"] ["label" "Manage labels"] ["licenses" "View third-party license information"] ["org" "Manage organizations"] ["pr" "Manage pull requests"] ["preview" "Execute previews for gh features"] ["project" "Work with GitHub Projects."] ["release" "Manage releases"] ["repo" "Manage repositories"] ["ruleset" "View info about repo rulesets"] ["run" "View details about workflow runs"] ["search" "Search for repositories, issues, and pull requests"] ["secret" "Manage GitHub secrets"] ["skill" "Install and manage agent skills (preview)"] ["ssh-key" "Manage SSH keys"] ["status" "Print information about relevant issues, pull requests, and notifications across repositories"] ["variable" "Manage GitHub Actions variables"] ["workflow" "View details about GitHub Actions workflows"] ["accessibility" "Learn about GitHub CLI's accessibility experiences"] ["actions" "Learn about working with GitHub Actions"] ["environment" "Environment variables that can be used with gh"] ["exit-codes" "Exit codes used by gh"] ["formatting" "Formatting options for JSON data exported from gh"] ["mintty" "Information about using gh with MinTTY"] ["reference" "A comprehensive reference of all gh commands"] ["telemetry" "Information about telemetry in gh"]]
const GH_HELP_SUBCOMMANDS = [[command subcommand description]; ["agent-task" "create" "Create an agent task (preview)"] ["agent-task" "list" "List agent tasks (preview)"] ["agent-task" "view" "View an agent task session (preview)"] ["alias" "delete" "Delete set aliases"] ["alias" "import" "Import aliases from a YAML file"] ["alias" "list" "List your aliases"] ["alias" "set" "Create a shortcut for a gh command"] ["attestation" "download" "Download an artifact's attestations for offline use"] ["attestation" "trusted-root" "Output trusted_root.jsonl contents, likely for offline verification"] ["attestation" "verify" "Verify an artifact's integrity using attestations"] ["auth" "login" "Log in to a GitHub account"] ["auth" "logout" "Log out of a GitHub account"] ["auth" "refresh" "Refresh stored authentication credentials"] ["auth" "setup-git" "Setup git with GitHub CLI"] ["auth" "status" "Display active account and authentication state on each known GitHub host"] ["auth" "switch" "Switch active GitHub account"] ["auth" "token" "Print the authentication token gh uses for a hostname and account"] ["cache" "delete" "Delete GitHub Actions caches"] ["cache" "list" "List GitHub Actions caches"] ["codespace" "code" "Open a codespace in Visual Studio Code"] ["codespace" "cp" "Copy files between local and remote file systems"] ["codespace" "create" "Create a codespace"] ["codespace" "delete" "Delete codespaces"] ["codespace" "edit" "Edit a codespace"] ["codespace" "jupyter" "Open a codespace in JupyterLab"] ["codespace" "list" "List codespaces"] ["codespace" "logs" "Access codespace logs"] ["codespace" "ports" "List ports in a codespace"] ["codespace" "rebuild" "Rebuild a codespace"] ["codespace" "ssh" "SSH into a codespace"] ["codespace" "stop" "Stop a running codespace"] ["codespace" "view" "View details about a codespace"] ["config" "clear-cache" "Clear the cli cache"] ["config" "get" "Print the value of a given configuration key"] ["config" "list" "Print a list of configuration keys and values"] ["config" "set" "Update configuration with a value for the given key"] ["discussion" "comment" "Add, edit, or delete a comment or a reply on a discussion (preview)"] ["discussion" "create" "Create a new discussion (preview)"] ["discussion" "edit" "Edit a discussion (preview)"] ["discussion" "list" "List discussions in a repository (preview)"] ["discussion" "view" "View a discussion (preview)"] ["extension" "browse" "Enter a UI for browsing, adding, and removing extensions"] ["extension" "create" "Create a new extension"] ["extension" "exec" "Execute an installed extension"] ["extension" "install" "Install a gh extension from a repository"] ["extension" "list" "List installed extension commands"] ["extension" "remove" "Remove an installed extension"] ["extension" "search" "Search extensions to the GitHub CLI"] ["extension" "upgrade" "Upgrade installed extensions"] ["gist" "clone" "Clone a gist locally"] ["gist" "create" "Create a new gist"] ["gist" "delete" "Delete a gist"] ["gist" "edit" "Edit one of your gists"] ["gist" "list" "List your gists"] ["gist" "rename" "Rename a file in a gist"] ["gist" "view" "View a gist"] ["gpg-key" "add" "Add a GPG key to your GitHub account"] ["gpg-key" "delete" "Delete a GPG key from your GitHub account"] ["gpg-key" "list" "Lists GPG keys in your GitHub account"] ["issue" "artifact" "Work with issue artifacts (preview)"] ["issue" "close" "Close issue"] ["issue" "comment" "Add a comment to an issue"] ["issue" "create" "Create a new issue"] ["issue" "delete" "Delete issue"] ["issue" "develop" "Manage linked branches for an issue"] ["issue" "edit" "Edit issues"] ["issue" "list" "List issues in a repository"] ["issue" "lock" "Lock issue conversation"] ["issue" "pin" "Pin an issue"] ["issue" "reopen" "Reopen issue"] ["issue" "status" "Show status of relevant issues"] ["issue" "transfer" "Transfer issue to another repository"] ["issue" "unlock" "Unlock issue conversation"] ["issue" "unpin" "Unpin an issue"] ["issue" "view" "View an issue"] ["label" "clone" "Clones labels from one repository to another"] ["label" "create" "Create a new label"] ["label" "delete" "Delete a label from a repository"] ["label" "edit" "Edit a label"] ["label" "list" "List labels in a repository"] ["org" "list" "List organizations for the authenticated user."] ["pr" "checkout" "Check out a pull request in git"] ["pr" "checks" "Show CI status for a single pull request"] ["pr" "close" "Close a pull request"] ["pr" "comment" "Add a comment to a pull request"] ["pr" "create" "Create a pull request"] ["pr" "diff" "View changes in a pull request"] ["pr" "edit" "Edit a pull request"] ["pr" "list" "List pull requests in a repository"] ["pr" "lock" "Lock pull request conversation"] ["pr" "merge" "Merge a pull request"] ["pr" "ready" "Mark a pull request as ready for review"] ["pr" "reopen" "Reopen a pull request"] ["pr" "revert" "Revert a pull request"] ["pr" "review" "Add a review to a pull request"] ["pr" "status" "Show status of relevant pull requests"] ["pr" "unlock" "Unlock pull request conversation"] ["pr" "update-branch" "Update a pull request branch"] ["pr" "view" "View a pull request"] ["preview" "prompter" "Execute a test program to preview the prompter"] ["project" "close" "Close a project"] ["project" "copy" "Copy a project"] ["project" "create" "Create a project"] ["project" "delete" "Delete a project"] ["project" "edit" "Edit a project"] ["project" "field-create" "Create a field in a project"] ["project" "field-delete" "Delete a field in a project"] ["project" "field-list" "List the fields in a project"] ["project" "item-add" "Add a pull request or an issue to a project"] ["project" "item-archive" "Archive an item in a project"] ["project" "item-create" "Create a draft issue item in a project"] ["project" "item-delete" "Delete an item from a project by ID"] ["project" "item-edit" "Edit an item in a project"] ["project" "item-list" "List the items in a project"] ["project" "link" "Link a project to a repository or a team"] ["project" "list" "List the projects for an owner"] ["project" "mark-template" "Mark a project as a template"] ["project" "unlink" "Unlink a project from a repository or a team"] ["project" "view" "View a project"] ["release" "create" "Create a new release"] ["release" "delete" "Delete a release"] ["release" "delete-asset" "Delete an asset from a release"] ["release" "download" "Download release assets"] ["release" "edit" "Edit a release"] ["release" "list" "List releases in a repository"] ["release" "upload" "Upload assets to a release"] ["release" "verify" "Verify the attestation for a release"] ["release" "verify-asset" "Verify that a given asset originated from a release"] ["release" "view" "View information about a release"] ["repo" "archive" "Archive a repository"] ["repo" "autolink" "Manage autolink references"] ["repo" "clone" "Clone a repository locally"] ["repo" "create" "Create a new repository"] ["repo" "delete" "Delete a repository"] ["repo" "deploy-key" "Manage deploy keys in a repository"] ["repo" "edit" "Edit repository settings"] ["repo" "fork" "Create a fork of a repository"] ["repo" "gitignore" "List and view available repository gitignore templates"] ["repo" "license" "Explore repository licenses"] ["repo" "list" "List repositories owned by user or organization"] ["repo" "read-dir" "List a directory in a repository (preview)"] ["repo" "read-file" "Read a file from a repository (preview)"] ["repo" "rename" "Rename a repository"] ["repo" "set-default" "Configure default repository for this directory"] ["repo" "sync" "Sync a repository"] ["repo" "unarchive" "Unarchive a repository"] ["repo" "view" "View a repository"] ["ruleset" "check" "View rules that would apply to a given branch"] ["ruleset" "list" "List rulesets for a repository or organization"] ["ruleset" "view" "View information about a ruleset"] ["run" "cancel" "Cancel a workflow run"] ["run" "delete" "Delete a workflow run"] ["run" "download" "Download artifacts generated by a workflow run"] ["run" "list" "List recent workflow runs"] ["run" "rerun" "Rerun a run"] ["run" "view" "View a summary of a workflow run"] ["run" "watch" "Watch a run until it completes, showing its progress"] ["search" "code" "Search within code"] ["search" "commits" "Search for commits"] ["search" "issues" "Search for issues"] ["search" "prs" "Search for pull requests"] ["search" "repos" "Search for repositories"] ["secret" "delete" "Delete secrets"] ["secret" "list" "List secrets"] ["secret" "set" "Create or update secrets"] ["skill" "install" "Install agent skills from a GitHub repository (preview)"] ["skill" "list" "List installed skills (preview)"] ["skill" "preview" "Preview a skill from a GitHub repository (preview)"] ["skill" "publish" "Validate and publish skills to a GitHub repository (preview)"] ["skill" "search" "Search for skills across GitHub (preview)"] ["skill" "update" "Update installed skills to their latest versions (preview)"] ["ssh-key" "add" "Add an SSH key to your GitHub account"] ["ssh-key" "delete" "Delete an SSH key from your GitHub account"] ["ssh-key" "list" "Lists SSH keys in your GitHub account"] ["variable" "delete" "Delete variables"] ["variable" "get" "Get variables"] ["variable" "list" "List variables"] ["variable" "set" "Create or update variables"] ["workflow" "disable" "Disable a workflow"] ["workflow" "enable" "Enable a workflow"] ["workflow" "list" "List workflows"] ["workflow" "run" "Run a workflow by creating a workflow_dispatch event"] ["workflow" "view" "View the summary of a workflow"]]
# `gh api`: common endpoints; `{owner}` and `{repo}` stand for the current repository.
const GH_API_ENDPOINTS = [[endpoint description]; ["graphql" "GraphQL API"] ["user" "The authenticated user"] ["user/repos" "Repositories of the authenticated user"] ["user/orgs" "Organizations of the authenticated user"] ["notifications" "Notifications of the authenticated user"] ["rate_limit" "Rate limit status"] ["repos/{owner}/{repo}" "The current repository"] ["repos/{owner}/{repo}/branches" "Branches"] ["repos/{owner}/{repo}/commits" "Commits"] ["repos/{owner}/{repo}/contents" "Contents"] ["repos/{owner}/{repo}/contributors" "Contributors"] ["repos/{owner}/{repo}/issues" "Issues"] ["repos/{owner}/{repo}/issues/comments" "Issue comments"] ["repos/{owner}/{repo}/labels" "Labels"] ["repos/{owner}/{repo}/milestones" "Milestones"] ["repos/{owner}/{repo}/pulls" "Pull requests"] ["repos/{owner}/{repo}/pulls/comments" "Pull request review comments"] ["repos/{owner}/{repo}/releases" "Releases"] ["repos/{owner}/{repo}/releases/latest" "Latest release"] ["repos/{owner}/{repo}/tags" "Tags"] ["repos/{owner}/{repo}/actions/runs" "Workflow runs"] ["repos/{owner}/{repo}/actions/workflows" "Workflows"] ["repos/{owner}/{repo}/actions/artifacts" "Artifacts"] ["repos/{owner}/{repo}/actions/caches" "Actions caches"] ["repos/{owner}/{repo}/actions/secrets" "Actions secrets"] ["repos/{owner}/{repo}/actions/variables" "Actions variables"] ["repos/{owner}/{repo}/collaborators" "Collaborators"] ["repos/{owner}/{repo}/deployments" "Deployments"] ["repos/{owner}/{repo}/environments" "Environments"] ["repos/{owner}/{repo}/forks" "Forks"] ["repos/{owner}/{repo}/hooks" "Webhooks"] ["repos/{owner}/{repo}/rulesets" "Rulesets"] ["repos/{owner}/{repo}/stargazers" "Stargazers"] ["repos/{owner}/{repo}/topics" "Topics"] ["search/code" "Search code"] ["search/commits" "Search commits"] ["search/issues" "Search issues and pull requests"] ["search/repositories" "Search repositories"] ["search/users" "Search users"]]

# --help / --version instead of a command.
@expand gh-aliases
export extern gh [
    (
        --help  # Show help for command
        | --version  # Show gh version
    )
]

# The subcommands below are declared routes; the user's aliases and extensions are offered beside
# them, and an alias completes like the command it stands for (`gh co ⌶` like `gh pr checkout ⌶`).
@expand gh-aliases
export extern gh [
    command?: string@gh-commands.command  # Command, alias or extension
    ...extension_arguments: string@none  # Arguments of an extension
]

export extern "gh help" [
    command?: string@$GH_HELP_TOPICS.command  # Command or help topic
    subcommand?: string@$GH_HELP_SUBCOMMANDS.subcommand  # Subcommand of the command
    --help  # Show help for command
]

# --- gh pr ----------------------------------------------------------------------------------------

export extern "gh pr" [
    --repo(-R): string@gh-repos.full_name  # Select another repository using the [HOST/]OWNER/REPO format
    --help  # Show help for command
]

@at-most-one [--jq --template]
@at-most-one [--web --json]
@alias [ls]
export extern "gh pr list" [
    --app: string@none  # Filter by GitHub App author
    --assignee(-a): string@gh-users.login  # Filter by assignee
    --author(-A): string@gh-users.login  # Filter by author
    --base(-B): string@gh-branches.branch  # Filter by base branch
    --draft(-d)  # Filter by draft state
    --head(-H): string@gh-branches.branch  # Filter by head branch
    --jq(-q): string@none  # Filter JSON output using a jq expression
    --json: list<string@gh-json-pr-list>  # Output JSON with the specified fields
    --label(-l): list<string@gh-labels.label>  # Filter by label
    --limit(-L): string@none  # Maximum number of items to fetch (default 30)
    --search(-S): string@none  # Search pull requests with query
    --state(-s): string@[open closed merged all]  # Filter by state
    --template(-t): string@none  # Format JSON output using a Go template
    --web(-w)  # List pull requests in the web browser
    --repo(-R): string@gh-repos.full_name  # Select another repository using the [HOST/]OWNER/REPO format
    --help  # Show help for command
]

@at-most-one [--jq --template]
@at-most-one [--web --json]
export extern "gh pr view" [
    pr?: oneof<int, string>@gh-prs.pr  # Number, URL or branch of the pull request
    --comments(-c)  # View pull request comments
    --jq(-q): string@none  # Filter JSON output using a jq expression
    --json: list<string@gh-json-pr-view>  # Output JSON with the specified fields
    --template(-t): string@none  # Format JSON output using a Go template
    --web(-w)  # Open a pull request in the browser
    --repo(-R): string@gh-repos.full_name  # Select another repository using the [HOST/]OWNER/REPO format
    --help  # Show help for command
]

@at-most-one [--fill --fill-first --fill-verbose]
@at-most-one [--fill --title]
@at-most-one [--fill --body]
@at-most-one [--body --body-file]
@at-most-one [--draft --web]
@at-most-one [--editor --web]
@at-most-one [--dry-run --web]
@alias [new]
export extern "gh pr create" [
    --assignee(-a): list<string@gh-users.login>  # Assign people by their login; "@me" self-assigns
    --attach: path  # Attach an image or video file
    --base(-B): string@gh-branches.branch  # The branch into which you want your code merged
    --body(-b): string@none  # Body for the pull request
    --body-file(-F): path  # Read body text from file ("-" for stdin)
    --draft(-d)  # Mark pull request as a draft
    --dry-run  # Print details instead of creating the PR
    --editor(-e)  # Open the text editor to write the title and body
    --fill(-f)  # Use commit info for title and body
    --fill-first  # Use first commit info for title and body
    --fill-verbose  # Use commits msg+body for description
    --head(-H): string@gh-branches.branch  # The branch that contains commits for your pull request
    --label(-l): list<string@gh-labels.label>  # Add labels by name
    --milestone(-m): string@gh-milestones.milestone  # Add the pull request to a milestone by name
    --no-maintainer-edit  # Disable maintainer's ability to modify pull request
    --project(-p): list<string@gh-projects.project>  # Add the pull request to projects by title
    --recover: path  # Recover input from a failed run of create
    --reviewer(-r): list<string@gh-users.login>  # Request reviews from people or teams by their handle
    --template(-T): path  # Template file to use as starting body text
    --title(-t): string@none  # Title for the pull request
    --web(-w)  # Open the web browser to create a pull request
    --repo(-R): string@gh-repos.full_name  # Select another repository using the [HOST/]OWNER/REPO format
    --help  # Show help for command
]

@at-most-one [--branch --detach]
@alias [co]
export extern "gh pr checkout" [
    pr?: oneof<int, string>@gh-prs.pr(state: OPEN)  # Number, URL or branch of the pull request
    --branch(-b): string@none  # Local branch name to use
    --detach  # Checkout PR with a detached HEAD
    --force(-f)  # Reset the existing local branch to the latest state of the pull request
    --recurse-submodules  # Update all submodules after checkout
    --worktree: directory  # Check out the pull request into a worktree at the given path
    --repo(-R): string@gh-repos.full_name  # Select another repository using the [HOST/]OWNER/REPO format
    --help  # Show help for command
]

@at-most-one [--merge --squash --rebase]
@at-most-one [--auto --disable-auto]
@at-most-one [--admin --auto --disable-auto]
@at-most-one [--body --body-file]
export extern "gh pr merge" [
    pr?: oneof<int, string>@gh-prs.pr(state: OPEN)  # Number, URL or branch of the pull request
    --admin  # Use administrator privileges to merge a pull request that does not meet requirements
    --author-email(-A): string@none  # Email text for merge commit author
    --auto  # Automatically merge only after necessary requirements are met
    --body(-b): string@none  # Body text for the merge commit
    --body-file(-F): path  # Read body text from file ("-" for stdin)
    --delete-branch(-d)  # Delete the local and remote branch after merge
    --disable-auto  # Disable auto-merge for this pull request
    --match-head-commit: string@gh-commits.commit  # Commit SHA that the pull request head must match to allow merge
    --merge(-m)  # Merge the commits with the base branch
    --rebase(-r)  # Rebase the commits onto the base branch
    --squash(-s)  # Squash the commits into one commit and merge it into the base branch
    --subject(-t): string@none  # Subject text for the merge commit
    --repo(-R): string@gh-repos.full_name  # Select another repository using the [HOST/]OWNER/REPO format
    --help  # Show help for command
]

export extern "gh pr close" [
    pr: oneof<int, string>@gh-prs.pr(state: OPEN)  # Number, URL or branch of the pull request
    --comment(-c): string@none  # Leave a closing comment
    --delete-branch(-d)  # Delete the local and remote branch after close
    --repo(-R): string@gh-repos.full_name  # Select another repository using the [HOST/]OWNER/REPO format
    --help  # Show help for command
]

export extern "gh pr reopen" [
    pr: oneof<int, string>@gh-prs.pr(state: CLOSED)  # Number, URL or branch of the closed pull request
    --comment(-c): string@none  # Add a reopening comment
    --repo(-R): string@gh-repos.full_name  # Select another repository using the [HOST/]OWNER/REPO format
    --help  # Show help for command
]

@at-most-one [--name-only --patch --web]
export extern "gh pr diff" [
    pr?: oneof<int, string>@gh-prs.pr  # Number, URL or branch of the pull request
    --allow-escape-sequences  # Allow printing terminal escape sequences
    --color: string@[always never auto]  # Use color in diff output
    --exclude(-e): string@none  # Exclude files matching glob patterns from the diff
    --name-only  # Display only names of changed files
    --patch  # Display diff in patch format
    --web(-w)  # Open the pull request diff in the browser
    --repo(-R): string@gh-repos.full_name  # Select another repository using the [HOST/]OWNER/REPO format
    --help  # Show help for command
]

@at-most-one [--approve --request-changes --comment]
@at-most-one [--body --body-file]
export extern "gh pr review" [
    pr?: oneof<int, string>@gh-prs.pr(state: OPEN)  # Number, URL or branch of the pull request
    --approve(-a)  # Approve pull request
    --body(-b): string@none  # Specify the body of a review
    --body-file(-F): path  # Read body text from file ("-" for stdin)
    --comment(-c)  # Comment on a pull request
    --request-changes(-r)  # Request changes on a pull request
    --repo(-R): string@gh-repos.full_name  # Select another repository using the [HOST/]OWNER/REPO format
    --help  # Show help for command
]

@at-most-one [--body --body-file]
@at-most-one [--milestone --remove-milestone]
export extern "gh pr edit" [
    pr?: oneof<int, string>@gh-prs.pr(state: OPEN)  # Number, URL or branch of the pull request
    --add-assignee: list<string@gh-users.login>  # Add assigned users by their login
    --add-label: list<string@gh-labels.label>  # Add labels by name
    --add-project: list<string@gh-projects.project>  # Add the pull request to projects by title
    --add-reviewer: list<string@gh-users.login>  # Add or re-request reviewers by their login
    --attach: path  # Attach an image or video file
    --base(-B): string@gh-branches.branch  # Change the base branch for this pull request
    --body(-b): string@none  # Set the new body
    --body-file(-F): path  # Read body text from file ("-" for stdin)
    --milestone(-m): string@gh-milestones.milestone  # Edit the milestone the pull request belongs to by name
    --remove-assignee: list<string@gh-users.login>  # Remove assigned users by their login
    --remove-label: list<string@gh-labels.label>  # Remove labels by name
    --remove-milestone  # Remove the milestone association from the pull request
    --remove-project: list<string@gh-projects.project>  # Remove the pull request from projects by title
    --remove-reviewer: list<string@gh-users.login>  # Remove reviewers by their login
    --title(-t): string@none  # Set the new title
    --repo(-R): string@gh-repos.full_name  # Select another repository using the [HOST/]OWNER/REPO format
    --help  # Show help for command
]

@at-most-one [--body --body-file --editor --web]
@at-most-one [--edit-last --delete-last]
export extern "gh pr comment" [
    pr?: oneof<int, string>@gh-prs.pr  # Number, URL or branch of the pull request
    --attach: path  # Attach an image or video file
    --body(-b): string@none  # The comment body text
    --body-file(-F): path  # Read body text from file ("-" for stdin)
    --create-if-none  # Create a new comment if no comments are found
    --delete-last  # Delete the last comment of the current user
    --edit-last  # Edit the last comment of the current user
    --editor(-e)  # Open the text editor to write the body in
    --web(-w)  # Open the web browser to write the comment
    --yes  # Skip the delete confirmation prompt
    --repo(-R): string@gh-repos.full_name  # Select another repository using the [HOST/]OWNER/REPO format
    --help  # Show help for command
]

@at-most-one [--jq --template]
@at-most-one [--watch --web --json]
export extern "gh pr checks" [
    pr?: oneof<int, string>@gh-prs.pr  # Number, URL or branch of the pull request
    --fail-fast  # Exit watch mode on first check failure
    --interval(-i): string@none  # Refresh interval in seconds in watch mode (default 10)
    --jq(-q): string@none  # Filter JSON output using a jq expression
    --json: list<string@gh-json-pr-checks>  # Output JSON with the specified fields
    --required  # Only show checks that are required
    --template(-t): string@none  # Format JSON output using a Go template
    --watch  # Watch checks until they finish
    --web(-w)  # Open the web browser to show details about checks
    --repo(-R): string@gh-repos.full_name  # Select another repository using the [HOST/]OWNER/REPO format
    --help  # Show help for command
]

export extern "gh pr ready" [
    pr?: oneof<int, string>@gh-prs.pr(state: OPEN)  # Number, URL or branch of the pull request
    --undo  # Convert a pull request to "draft"
    --repo(-R): string@gh-repos.full_name  # Select another repository using the [HOST/]OWNER/REPO format
    --help  # Show help for command
]

@at-most-one [--jq --template]
export extern "gh pr status" [
    --conflict-status(-c)  # Display the merge conflict status of each pull request
    --jq(-q): string@none  # Filter JSON output using a jq expression
    --json: list<string@gh-json-pr-status>  # Output JSON with the specified fields
    --template(-t): string@none  # Format JSON output using a Go template
    --repo(-R): string@gh-repos.full_name  # Select another repository using the [HOST/]OWNER/REPO format
    --help  # Show help for command
]

# --- gh issue -------------------------------------------------------------------------------------

export extern "gh issue" [
    --repo(-R): string@gh-repos.full_name  # Select another repository using the [HOST/]OWNER/REPO format
    --help  # Show help for command
]

@at-most-one [--jq --template]
@at-most-one [--web --json]
@alias [ls]
export extern "gh issue list" [
    --app: string@none  # Filter by GitHub App author
    --assignee(-a): string@gh-users.login  # Filter by assignee
    --author(-A): string@gh-users.login  # Filter by author
    --jq(-q): string@none  # Filter JSON output using a jq expression
    --json: list<string@gh-json-issue-list>  # Output JSON with the specified fields
    --label(-l): list<string@gh-labels.label>  # Filter by label
    --limit(-L): string@none  # Maximum number of issues to fetch (default 30)
    --mention: string@gh-users.login  # Filter by mention
    --milestone(-m): string@gh-milestones.milestone  # Filter by milestone number or title
    --search(-S): string@none  # Search issues with query
    --state(-s): string@[open closed all]  # Filter by state
    --template(-t): string@none  # Format JSON output using a Go template
    --type: string@none  # Filter by issue type name
    --web(-w)  # List issues in the web browser
    --repo(-R): string@gh-repos.full_name  # Select another repository using the [HOST/]OWNER/REPO format
    --help  # Show help for command
]

@at-most-one [--jq --template]
@at-most-one [--web --json]
export extern "gh issue view" [
    issue: oneof<int, string>@gh-issues.issue  # Number or URL of the issue
    --comments(-c)  # View issue comments
    --jq(-q): string@none  # Filter JSON output using a jq expression
    --json: list<string@gh-json-issue-view>  # Output JSON with the specified fields
    --template(-t): string@none  # Format JSON output using a Go template
    --web(-w)  # Open an issue in the browser
    --repo(-R): string@gh-repos.full_name  # Select another repository using the [HOST/]OWNER/REPO format
    --help  # Show help for command
]

@at-most-one [--body --body-file]
@at-most-one [--editor --web]
@alias [new]
export extern "gh issue create" [
    --assignee(-a): list<string@gh-users.login>  # Assign people by their login; "@me" self-assigns
    --attach: path  # Attach an image or video file
    --blocked-by: list<string@gh-issues.issue>  # Mark the new issue as blocked by these issue numbers or URLs
    --blocking: list<string@gh-issues.issue>  # Mark the new issue as blocking these issue numbers or URLs
    --body(-b): string@none  # Supply a body
    --body-file(-F): path  # Read body text from file ("-" for stdin)
    --editor(-e)  # Open the text editor to write the title and body
    --label(-l): list<string@gh-labels.label>  # Add labels by name
    --milestone(-m): string@gh-milestones.milestone  # Add the issue to a milestone by name
    --parent: oneof<int, string>@gh-issues.issue  # Add the new issue as a sub-issue of this parent
    --project(-p): list<string@gh-projects.project>  # Add the issue to projects by title
    --recover: path  # Recover input from a failed run of create
    --template(-T): string@gh-issue-templates.template  # Template name to use as starting body text
    --title(-t): string@none  # Supply a title
    --type: string@none  # Set the issue type by name
    --web(-w)  # Open the browser to create an issue
    --repo(-R): string@gh-repos.full_name  # Select another repository using the [HOST/]OWNER/REPO format
    --help  # Show help for command
]

export extern "gh issue close" [
    issue: oneof<int, string>@gh-issues.issue(state: OPEN)  # Number or URL of the issue
    --comment(-c): string@none  # Leave a closing comment
    --duplicate-of: oneof<int, string>@gh-issues.issue  # Mark as duplicate of another issue by number or URL
    --reason(-r): string@[completed "not planned" duplicate]  # Reason for closing
    --repo(-R): string@gh-repos.full_name  # Select another repository using the [HOST/]OWNER/REPO format
    --help  # Show help for command
]

export extern "gh issue reopen" [
    issue: oneof<int, string>@gh-issues.issue(state: CLOSED)  # Number or URL of the closed issue
    --comment(-c): string@none  # Add a reopening comment
    --repo(-R): string@gh-repos.full_name  # Select another repository using the [HOST/]OWNER/REPO format
    --help  # Show help for command
]

@at-most-one [--body --body-file]
@at-most-one [--milestone --remove-milestone]
@at-most-one [--parent --remove-parent]
@at-most-one [--type --remove-type]
export extern "gh issue edit" [
    ...issues: oneof<int, string>@gh-issues.issue(state: OPEN)  # Numbers or URLs of the issues
    --add-assignee: list<string@gh-users.login>  # Add assigned users by their login
    --add-blocked-by: oneof<int, string>@gh-issues.issue  # Add 'blocked by' relationships
    --add-blocking: oneof<int, string>@gh-issues.issue  # Add 'blocking' relationships
    --add-label: list<string@gh-labels.label>  # Add labels by name
    --add-project: list<string@gh-projects.project>  # Add the issue to projects by title
    --add-sub-issue: oneof<int, string>@gh-issues.issue  # Add sub-issues by number or URL
    --attach: path  # Attach an image or video file
    --body(-b): string@none  # Set the new body
    --body-file(-F): path  # Read body text from file ("-" for stdin)
    --milestone(-m): string@gh-milestones.milestone  # Edit the milestone the issue belongs to by name
    --parent: oneof<int, string>@gh-issues.issue  # Set the parent issue by number or URL
    --remove-assignee: list<string@gh-users.login>  # Remove assigned users by their login
    --remove-blocked-by: oneof<int, string>@gh-issues.issue  # Remove 'blocked by' relationships
    --remove-blocking: oneof<int, string>@gh-issues.issue  # Remove 'blocking' relationships
    --remove-label: list<string@gh-labels.label>  # Remove labels by name
    --remove-milestone  # Remove the milestone association from the issue
    --remove-parent  # Remove the parent issue
    --remove-project: list<string@gh-projects.project>  # Remove the issue from projects by title
    --remove-sub-issue: oneof<int, string>@gh-issues.issue  # Remove sub-issues by number or URL
    --remove-type  # Remove the issue type from the issue
    --title(-t): string@none  # Set the new title
    --type: string@none  # Set the issue type by name
    --repo(-R): string@gh-repos.full_name  # Select another repository using the [HOST/]OWNER/REPO format
    --help  # Show help for command
]

@at-most-one [--body --body-file --editor --web]
@at-most-one [--edit-last --delete-last]
export extern "gh issue comment" [
    issue: oneof<int, string>@gh-issues.issue  # Number or URL of the issue
    --attach: path  # Attach an image or video file
    --body(-b): string@none  # The comment body text
    --body-file(-F): path  # Read body text from file ("-" for stdin)
    --create-if-none  # Create a new comment if no comments are found
    --delete-last  # Delete the last comment of the current user
    --edit-last  # Edit the last comment of the current user
    --editor(-e)  # Open the text editor to write the body in
    --web(-w)  # Open the web browser to write the comment
    --yes  # Skip the delete confirmation prompt
    --repo(-R): string@gh-repos.full_name  # Select another repository using the [HOST/]OWNER/REPO format
    --help  # Show help for command
]

@at-most-one [--jq --template]
export extern "gh issue status" [
    --jq(-q): string@none  # Filter JSON output using a jq expression
    --json: list<string@gh-json-issue-status>  # Output JSON with the specified fields
    --template(-t): string@none  # Format JSON output using a Go template
    --repo(-R): string@gh-repos.full_name  # Select another repository using the [HOST/]OWNER/REPO format
    --help  # Show help for command
]

# --- gh repo --------------------------------------------------------------------------------------

export extern "gh repo" [
    --help  # Show help for command
]

@at-most-one [--jq --template]
@at-most-one [--web --json]
export extern "gh repo view" [
    repo?: string@gh-repos.full_name  # OWNER/REPO or URL of the repository
    --branch(-b): string@none  # View a specific branch of the repository
    --jq(-q): string@none  # Filter JSON output using a jq expression
    --json: list<string@gh-json-repo-view>  # Output JSON with the specified fields
    --template(-t): string@none  # Format JSON output using a Go template
    --web(-w)  # Open a repository in the browser
    --help  # Show help for command
]

@at-most-one [--no-upstream --upstream-remote-name]
export extern "gh repo clone" [
    repo: string@gh-repos.full_name  # OWNER/REPO or URL of the repository
    directory?: directory  # The directory to clone into
    --no-upstream  # Do not add an upstream remote when cloning a fork
    --upstream-remote-name(-u): string@none  # Upstream remote name when cloning a fork (default "upstream")
    --help  # Show help for command
]

@at-most-one [--public --private --internal]
@at-most-one [--clone --source]
@at-most-one [--template --gitignore]
@at-most-one [--template --license]
@at-most-one [--template --add-readme]
@alias [new]
export extern "gh repo create" [
    name?: string@none  # Name of the new repository, optionally OWNER/REPO
    --add-readme  # Add a README file to the new repository
    --clone(-c)  # Clone the new repository to the current directory
    --description(-d): string@none  # Description of the repository
    --disable-issues  # Disable issues in the new repository
    --disable-wiki  # Disable wiki in the new repository
    --gitignore(-g): string@gh-gitignores.gitignore  # Specify a gitignore template for the repository
    --homepage(-h): string@none  # Repository home page URL
    --include-all-branches  # Include all branches from template repository
    --internal  # Make the new repository internal
    --license(-l): string@gh-licenses.license  # Specify an Open Source License for the repository
    --private  # Make the new repository private
    --public  # Make the new repository public
    --push  # Push local commits to the new repository
    --remote(-r): string@none  # Specify remote name for the new repository
    --source(-s): directory  # Specify path to local repository to use as source
    --team(-t): string@none  # The name of the organization team to be granted access
    --template(-p): string@gh-repos.full_name  # Make the new repository based on a template repository
    --help  # Show help for command
]

export extern "gh repo fork" [
    repo?: string@gh-repos.full_name  # OWNER/REPO or URL of the repository to fork
    --clone  # Clone the fork
    --default-branch-only  # Only include the default branch in the fork
    --fork-name: string@none  # Rename the forked repository
    --org: string@gh-orgs.org  # Create the fork in an organization
    --remote  # Add a git remote for the fork
    --remote-name: string@none  # Specify the name for the new remote (default "origin")
    --help  # Show help for command
]

@at-most-one [--archived --no-archived]
@at-most-one [--fork --source]
@at-most-one [--jq --template]
@alias [ls]
export extern "gh repo list" [
    owner?: string@gh-owners.owner  # List repositories of this owner
    --archived  # Show only archived repositories
    --fork  # Show only forks
    --jq(-q): string@none  # Filter JSON output using a jq expression
    --json: list<string@gh-json-repo-list>  # Output JSON with the specified fields
    --language(-l): string@none  # Filter by primary coding language
    --limit(-L): string@none  # Maximum number of repositories to list (default 30)
    --no-archived  # Omit archived repositories
    --source  # Show only non-forks
    --template(-t): string@none  # Format JSON output using a Go template
    --topic: list<string@none>  # Filter by topic
    --visibility: string@[public private internal]  # Filter by repository visibility
    --help  # Show help for command
]

export extern "gh repo sync" [
    repo?: string@gh-repos.full_name  # The destination repository, OWNER/REPO
    --branch(-b): string@gh-branches.branch  # Branch to sync (default [default branch])
    --force  # Hard reset the branch of the destination repository to match the source repository
    --source(-s): string@gh-repos.full_name  # Source repository
    --help  # Show help for command
]

export extern "gh repo delete" [
    repo?: string@gh-repos.full_name  # OWNER/REPO of the repository to delete
    --yes  # Confirm deletion without prompting
    --accept-cascading-deletion-of-private-forks  # Accept that deleting a private repository also deletes its forks
    --help  # Show help for command
]

export extern "gh repo edit" [
    repo?: string@gh-repos.full_name  # OWNER/REPO of the repository to edit
    --accept-visibility-change-consequences  # Accept the consequences of changing the repository visibility
    --add-topic: list<string@none>  # Add repository topic
    --allow-forking  # Allow forking of an organization repository
    --allow-update-branch  # Allow a pull request head branch that is behind its base branch to be updated
    --default-branch: string@gh-branches.branch  # Set the default branch name for the repository
    --delete-branch-on-merge  # Delete head branch when pull requests are merged
    --description(-d): string@none  # Description of the repository
    --enable-advanced-security  # Enable advanced security in the repository
    --enable-auto-merge  # Enable auto-merge functionality
    --enable-discussions  # Enable discussions in the repository
    --enable-issues  # Enable issues in the repository
    --enable-merge-commit  # Enable merging pull requests via merge commit
    --enable-projects  # Enable projects in the repository
    --enable-rebase-merge  # Enable merging pull requests via rebase
    --enable-secret-scanning  # Enable secret scanning in the repository
    --enable-secret-scanning-push-protection  # Enable secret scanning push protection in the repository
    --enable-squash-merge  # Enable merging pull requests via squashed commit
    --enable-wiki  # Enable wiki in the repository
    --homepage(-h): string@none  # Repository home page URL
    --remove-topic: list<string@gh-topics.topic>  # Remove repository topic
    --squash-merge-commit-message: string@[default pr-title pr-title-commits pr-title-description]  # The default value for a squash merge commit message
    --template  # Make the repository available as a template repository
    --visibility: string@[public private internal]  # Change the visibility of the repository
    --help  # Show help for command
]

# --- gh run ---------------------------------------------------------------------------------------

export extern "gh run" [
    --repo(-R): string@gh-repos.full_name  # Select another repository using the [HOST/]OWNER/REPO format
    --help  # Show help for command
]

@at-most-one [--jq --template]
@alias [ls]
export extern "gh run list" [
    --all(-a)  # Include disabled workflows
    --branch(-b): string@gh-branches.branch  # Filter runs by branch
    --commit(-c): string@gh-commits.commit  # Filter runs by the SHA of the commit
    --created: string@none  # Filter runs by the date it was created
    --event(-e): string@[push pull_request pull_request_target workflow_dispatch schedule release workflow_run merge_group issues issue_comment branch_protection_rule check_run check_suite create delete deployment deployment_status discussion discussion_comment fork gollum label milestone page_build public pull_request_review pull_request_review_comment registry_package repository_dispatch status watch workflow_call]  # Filter runs by which event triggered the run
    --jq(-q): string@none  # Filter JSON output using a jq expression
    --json: list<string@gh-json-run-list>  # Output JSON with the specified fields
    --limit(-L): string@none  # Maximum number of runs to fetch (default 20)
    --status(-s): string@[queued completed in_progress requested waiting pending action_required cancelled failure neutral skipped stale startup_failure success timed_out]  # Filter runs by status
    --template(-t): string@none  # Format JSON output using a Go template
    --user(-u): string@none  # Filter runs by user who triggered the run
    --workflow(-w): string@gh-workflows.workflow  # Filter runs by workflow
    --repo(-R): string@gh-repos.full_name  # Select another repository using the [HOST/]OWNER/REPO format
    --help  # Show help for command
]

@at-most-one [--log --log-failed --web --json]
@at-most-one [--jq --template]
export extern "gh run view" [
    run?: oneof<int, string>@gh-runs.run  # The run ID
    --attempt(-a): string@none  # The attempt number of the workflow run
    --exit-status  # Exit with non-zero status if run failed
    --job(-j): oneof<int, string>@gh-run-jobs.job  # View a specific job ID from a run
    --jq(-q): string@none  # Filter JSON output using a jq expression
    --json: list<string@gh-json-run-view>  # Output JSON with the specified fields
    --log  # View full log for either a run or specific job
    --log-failed  # View the log for any failed steps in a run or specific job
    --template(-t): string@none  # Format JSON output using a Go template
    --verbose(-v)  # Show job steps
    --web(-w)  # Open run in the browser
    --repo(-R): string@gh-repos.full_name  # Select another repository using the [HOST/]OWNER/REPO format
    --help  # Show help for command
]

export extern "gh run watch" [
    run?: oneof<int, string>@gh-runs.run  # The run ID
    --compact  # Show only relevant/failed steps
    --exit-status  # Exit with non-zero status if run fails
    --interval(-i): string@none  # Refresh interval in seconds (default 3)
    --repo(-R): string@gh-repos.full_name  # Select another repository using the [HOST/]OWNER/REPO format
    --help  # Show help for command
]

@at-most-one [--failed --job]
export extern "gh run rerun" [
    run?: oneof<int, string>@gh-runs.run  # The run ID
    --debug(-d)  # Rerun with debug logging
    --failed  # Rerun only failed jobs, including dependencies
    --job(-j): oneof<int, string>@gh-run-jobs.job  # Rerun a specific job ID from a run, including dependencies
    --repo(-R): string@gh-repos.full_name  # Select another repository using the [HOST/]OWNER/REPO format
    --help  # Show help for command
]

export extern "gh run cancel" [
    run?: oneof<int, string>@gh-runs.run  # The run ID
    --force  # Force cancel a workflow run
    --repo(-R): string@gh-repos.full_name  # Select another repository using the [HOST/]OWNER/REPO format
    --help  # Show help for command
]

export extern "gh run download" [
    run?: oneof<int, string>@gh-runs.run  # The run ID
    --dir(-D): directory  # The directory to download artifacts into (default ".")
    --name(-n): string@gh-artifacts.artifact  # Download artifacts that match any of the given names
    --pattern(-p): string@none  # Download artifacts that match a glob pattern
    --repo(-R): string@gh-repos.full_name  # Select another repository using the [HOST/]OWNER/REPO format
    --help  # Show help for command
]

# --- gh workflow ----------------------------------------------------------------------------------

export extern "gh workflow" [
    --repo(-R): string@gh-repos.full_name  # Select another repository using the [HOST/]OWNER/REPO format
    --help  # Show help for command
]

@at-most-one [--jq --template]
@alias [ls]
export extern "gh workflow list" [
    --all(-a)  # Include disabled workflows
    --jq(-q): string@none  # Filter JSON output using a jq expression
    --json: list<string@gh-json-workflow-list>  # Output JSON with the specified fields
    --limit(-L): string@none  # Maximum number of workflows to fetch (default 50)
    --template(-t): string@none  # Format JSON output using a Go template
    --repo(-R): string@gh-repos.full_name  # Select another repository using the [HOST/]OWNER/REPO format
    --help  # Show help for command
]

@at-most-one [--web --yaml]
export extern "gh workflow view" [
    workflow?: string@gh-workflows.workflow  # Workflow ID, name or file name
    --ref(-r): string@none  # The branch or tag name which contains the version of the workflow file
    --web(-w)  # Open workflow in the browser
    --yaml(-y)  # View the workflow yaml file
    --repo(-R): string@gh-repos.full_name  # Select another repository using the [HOST/]OWNER/REPO format
    --help  # Show help for command
]

@at-most-one [--json --field]
@at-most-one [--json --raw-field]
export extern "gh workflow run" [
    workflow?: string@gh-workflows.workflow  # Workflow ID, name or file name
    --field(-F): string@none  # Add a string parameter in key=value format, respecting @ syntax
    --json  # Read workflow inputs as JSON via STDIN
    --raw-field(-f): string@none  # Add a string parameter in key=value format
    --ref(-r): string@gh-branches.branch  # Branch or tag name which contains the version of the workflow file
    --repo(-R): string@gh-repos.full_name  # Select another repository using the [HOST/]OWNER/REPO format
    --help  # Show help for command
]

export extern "gh workflow enable" [
    workflow?: string@gh-workflows.workflow  # Workflow ID, name or file name
    --repo(-R): string@gh-repos.full_name  # Select another repository using the [HOST/]OWNER/REPO format
    --help  # Show help for command
]

export extern "gh workflow disable" [
    workflow?: string@gh-workflows.workflow  # Workflow ID, name or file name
    --repo(-R): string@gh-repos.full_name  # Select another repository using the [HOST/]OWNER/REPO format
    --help  # Show help for command
]

# --- gh release -----------------------------------------------------------------------------------

export extern "gh release" [
    --repo(-R): string@gh-repos.full_name  # Select another repository using the [HOST/]OWNER/REPO format
    --help  # Show help for command
]

@at-most-one [--jq --template]
@alias [ls]
export extern "gh release list" [
    --exclude-drafts  # Exclude draft releases
    --exclude-pre-releases  # Exclude pre-releases
    --jq(-q): string@none  # Filter JSON output using a jq expression
    --json: list<string@gh-json-release-list>  # Output JSON with the specified fields
    --limit(-L): string@none  # Maximum number of items to fetch (default 30)
    --order(-O): string@[asc desc]  # Order of releases returned
    --template(-t): string@none  # Format JSON output using a Go template
    --repo(-R): string@gh-repos.full_name  # Select another repository using the [HOST/]OWNER/REPO format
    --help  # Show help for command
]

@at-most-one [--jq --template]
@at-most-one [--web --json]
export extern "gh release view" [
    tag?: string@gh-releases.tag  # The release tag
    --jq(-q): string@none  # Filter JSON output using a jq expression
    --json: list<string@gh-json-release-view>  # Output JSON with the specified fields
    --template(-t): string@none  # Format JSON output using a Go template
    --web(-w)  # Open the release in the browser
    --repo(-R): string@gh-repos.full_name  # Select another repository using the [HOST/]OWNER/REPO format
    --help  # Show help for command
]

@at-most-one [--notes --notes-file --notes-from-tag]
@at-most-one [--notes-from-tag --generate-notes]
@alias [new]
export extern "gh release create" [
    tag?: string@none  # The tag to release
    ...files: path  # Asset files or patterns to upload
    --discussion-category: string@none  # Start a discussion in the specified category
    --draft(-d)  # Save the release as a draft instead of publishing it
    --fail-on-no-commits  # Fail if there are no commits since the last release
    --generate-notes  # Automatically generate title and notes for the release
    --latest[=]: string@["true" "false"]  # Mark this release as "Latest"
    --notes(-n): string@none  # Release notes
    --notes-file(-F): path  # Read release notes from file ("-" for stdin)
    --notes-from-tag  # Fetch notes from the tag annotation or message of commit associated with tag
    --notes-start-tag: string@gh-releases.tag  # Tag to use as the starting point for generating release notes
    --prerelease(-p)  # Mark the release as a prerelease
    --target: string@gh-branches.branch  # Target branch or full commit SHA (default [main branch])
    --title(-t): string@none  # Release title
    --verify-tag  # Abort in case the git tag doesn't already exist in the remote repository
    --repo(-R): string@gh-repos.full_name  # Select another repository using the [HOST/]OWNER/REPO format
    --help  # Show help for command
]

@at-most-one [--clobber --skip-existing]
@at-most-one [--dir --output]
export extern "gh release download" [
    tag?: string@gh-releases.tag  # The release tag (default: latest)
    --allow-escape-sequences  # Allow printing terminal escape sequences when writing an asset to stdout
    --archive(-A): string@[zip tar.gz]  # Download the source code archive in the specified format
    --clobber  # Overwrite existing files of the same name
    --dir(-D): directory  # The directory to download files into (default ".")
    --output(-O): path  # The file to write a single asset to ("-" for stdout)
    --pattern(-p): string@none  # Download only assets that match a glob pattern
    --skip-existing  # Skip downloading when files of the same name exist
    --repo(-R): string@gh-repos.full_name  # Select another repository using the [HOST/]OWNER/REPO format
    --help  # Show help for command
]

export extern "gh release delete" [
    tag: string@gh-releases.tag  # The release tag
    --cleanup-tag  # Delete the specified tag in addition to its release
    --yes(-y)  # Skip the confirmation prompt
    --repo(-R): string@gh-repos.full_name  # Select another repository using the [HOST/]OWNER/REPO format
    --help  # Show help for command
]

export extern "gh release upload" [
    tag: string@gh-releases.tag  # The release tag
    ...files: path  # The files to upload, optionally FILE#LABEL
    --clobber  # Delete and re-upload existing assets of the same name
    --repo(-R): string@gh-repos.full_name  # Select another repository using the [HOST/]OWNER/REPO format
    --help  # Show help for command
]

# --- gh auth --------------------------------------------------------------------------------------

export extern "gh auth" [
    --help  # Show help for command
]

@at-most-one [--web --with-token]
@at-most-one [--with-token --clipboard]
export extern "gh auth login" [
    --clipboard(-c)  # Copy one-time OAuth device code to clipboard
    --expiring  # Prefer expiring credentials that gh refreshes automatically
    --git-protocol(-p): string@[ssh https]  # The protocol to use for git operations on this host
    --hostname(-h): string@gh-hosts.hostname  # The hostname of the GitHub instance to authenticate with
    --insecure-storage  # Save authentication credentials in plain text instead of credential store
    --scopes(-s): list<string@[repo repo:status repo_deployment public_repo repo:invite security_events admin:repo_hook write:repo_hook read:repo_hook admin:org write:org read:org admin:public_key write:public_key read:public_key admin:org_hook gist notifications user read:user user:email user:follow project read:project delete_repo write:packages read:packages delete:packages admin:gpg_key write:gpg_key read:gpg_key codespace workflow admin:ssh_signing_key write:ssh_signing_key read:ssh_signing_key copilot audit_log read:audit_log admin:enterprise manage_runners:enterprise manage_billing:enterprise read:enterprise]>  # Additional authentication scopes to request
    --skip-ssh-key  # Skip generate/upload SSH key prompt
    --web(-w)  # Open a browser to authenticate
    --with-token  # Read token from standard input
    --help  # Show help for command
]

export extern "gh auth logout" [
    --hostname(-h): string@gh-hosts.hostname  # The hostname of the GitHub instance to log out of
    --user(-u): string@gh-accounts.account  # The account to log out of
    --help  # Show help for command
]

@at-most-one [--jq --template]
export extern "gh auth status" [
    --active(-a)  # Display the active account only
    --hostname(-h): string@gh-hosts.hostname  # Check only a specific hostname's auth status
    --jq: string@none  # Filter JSON output using a jq expression
    --json: list<string@gh-json-auth-status>  # Output JSON with the specified fields
    --no-refresh  # Do not automatically refresh expired tokens
    --show-token(-t)  # Display the auth token
    --template: string@none  # Format JSON output using a Go template
    --help  # Show help for command
]

@at-most-one [--reset-scopes --remove-scopes]
export extern "gh auth refresh" [
    --clipboard(-c)  # Copy one-time OAuth device code to clipboard
    --expiring  # Prefer expiring credentials that gh refreshes automatically
    --hostname(-h): string@gh-hosts.hostname  # The GitHub host to use for authentication
    --insecure-storage  # Save authentication credentials in plain text instead of credential store
    --remove-scopes(-r): list<string@[repo repo:status repo_deployment public_repo repo:invite security_events admin:repo_hook write:repo_hook read:repo_hook admin:org write:org read:org admin:public_key write:public_key read:public_key admin:org_hook gist notifications user read:user user:email user:follow project read:project delete_repo write:packages read:packages delete:packages admin:gpg_key write:gpg_key read:gpg_key codespace workflow admin:ssh_signing_key write:ssh_signing_key read:ssh_signing_key copilot audit_log read:audit_log admin:enterprise manage_runners:enterprise manage_billing:enterprise read:enterprise]>  # Authentication scopes to remove from gh
    --reset-scopes  # Reset authentication scopes to the default minimum set of scopes
    --scopes(-s): list<string@[repo repo:status repo_deployment public_repo repo:invite security_events admin:repo_hook write:repo_hook read:repo_hook admin:org write:org read:org admin:public_key write:public_key read:public_key admin:org_hook gist notifications user read:user user:email user:follow project read:project delete_repo write:packages read:packages delete:packages admin:gpg_key write:gpg_key read:gpg_key codespace workflow admin:ssh_signing_key write:ssh_signing_key read:ssh_signing_key copilot audit_log read:audit_log admin:enterprise manage_runners:enterprise manage_billing:enterprise read:enterprise]>  # Additional authentication scopes for gh to have
    --help  # Show help for command
]

export extern "gh auth token" [
    --hostname(-h): string@gh-hosts.hostname  # The hostname of the GitHub instance authenticated with
    --no-refresh  # Do not automatically refresh an expired token
    --user(-u): string@gh-accounts.account  # The account to output the token for
    --help  # Show help for command
]

export extern "gh auth switch" [
    --hostname(-h): string@gh-hosts.hostname  # The hostname of the GitHub instance to switch account for
    --user(-u): string@gh-accounts.account  # The account to switch to
    --help  # Show help for command
]

# --- gh gist --------------------------------------------------------------------------------------

export extern "gh gist" [
    --help  # Show help for command
]

@at-most-one [--public --secret]
@alias [ls]
export extern "gh gist list" [
    --filter: string@none  # Filter gists using a regular expression
    --include-content  # Include gists' file content when filtering
    --limit(-L): string@none  # Maximum number of gists to fetch (default 10)
    --public  # Show only public gists
    --secret  # Show only secret gists
    --help  # Show help for command
]

@at-most-one [--files --filename --web]
export extern "gh gist view" [
    gist?: string@gh-gists.gist  # Gist ID or URL
    --allow-escape-sequences  # Allow printing terminal escape sequences
    --filename(-f): string@gh-gist-files.file  # Display a single file from the gist
    --files  # List file names from the gist
    --raw(-r)  # Print raw instead of rendered gist contents
    --web(-w)  # Open gist in the browser
    --help  # Show help for command
]

@alias [new]
export extern "gh gist create" [
    ...files: path  # Files to add, or "-" for stdin
    --desc(-d): string@none  # A description for this gist
    --filename(-f): string@none  # Provide a filename to be used when reading from standard input
    --public(-p)  # List the gist publicly (default "secret")
    --web(-w)  # Open the web browser with created gist
    --help  # Show help for command
]

@at-most-one [--add --remove --filename]
export extern "gh gist edit" [
    gist: string@gh-gists.gist  # Gist ID or URL
    filename?: string@gh-gist-files.file  # The file in the gist to edit
    --add(-a): path  # Add a new file to the gist
    --desc(-d): string@none  # New description for the gist
    --filename(-f): string@gh-gist-files.file  # Select a file to edit
    --remove(-r): string@gh-gist-files.file  # Remove a file from the gist
    --help  # Show help for command
]

export extern "gh gist delete" [
    gist: string@gh-gists.gist  # Gist ID or URL
    --yes  # Confirm deletion without prompting
    --help  # Show help for command
]

export extern "gh gist clone" [
    gist: string@gh-gists.gist  # Gist ID or URL
    directory?: directory  # The directory to clone into
    --help  # Show help for command
]

export extern "gh gist rename" [
    gist: string@gh-gists.gist  # Gist ID or URL
    old_filename: string@gh-gist-files.file  # The current file name
    new_filename: string@none  # The new file name
    --help  # Show help for command
]

# --- gh api ---------------------------------------------------------------------------------------

@at-most-one [--slurp --jq]
@at-most-one [--slurp --template]
@at-most-one [--jq --template]
@at-most-one [--silent --verbose]
export extern "gh api" [
    endpoint: string@$GH_API_ENDPOINTS.endpoint  # A GitHub API v3 path, or "graphql"
    --allow-escape-sequences  # Allow printing terminal escape sequences
    --cache: string@none  # Cache the response, e.g. "3600s", "60m", "1h"
    --field(-F): string@none  # Add a typed parameter in key=value format
    --header(-H): string@["Accept: application/vnd.github+json" "Accept: application/vnd.github.raw+json" "Accept: application/vnd.github.diff" "X-GitHub-Api-Version: 2022-11-28"]  # Add a HTTP request header in key:value format
    --hostname: string@gh-hosts.hostname  # The GitHub hostname for the request (default "github.com")
    --include(-i)  # Include HTTP response status line and headers in the output
    --input: path  # The file to use as body for the HTTP request ("-" for stdin)
    --jq(-q): string@none  # Query to select values from the response using jq syntax
    --method(-X): string@[GET POST PUT PATCH DELETE HEAD]  # The HTTP method for the request (default "GET")
    --paginate  # Make additional HTTP requests to fetch all pages of results
    --preview(-p): list<string@none>  # Opt into GitHub API previews
    --raw-field(-f): string@none  # Add a string parameter in key=value format
    --silent  # Do not print the response body
    --slurp  # Use with "--paginate" to return an array of all pages
    --template(-t): string@none  # Format JSON output using a Go template
    --verbose  # Include full HTTP request and response in the output
    --help  # Show help for command
]

# --- gh search ------------------------------------------------------------------------------------

export extern "gh search" [
    --help  # Show help for command
]

@at-most-one [--jq --template]
@at-most-one [--web --json]
export extern "gh search repos" [
    ...query: string@none  # Search keywords
    --archived[=]: string@["true" "false"]  # Filter based on the repository archived state
    --created: string@none  # Filter based on created at date
    --followers: string@none  # Filter based on number of followers
    --forks: string@none  # Filter on number of forks
    --good-first-issues: string@none  # Filter on number of issues with the 'good first issue' label
    --help-wanted-issues: string@none  # Filter on number of issues with the 'help wanted' label
    --include-forks: string@["false" "true" only]  # Include forks in fetched repositories
    --jq(-q): string@none  # Filter JSON output using a jq expression
    --json: list<string@gh-json-search-repos>  # Output JSON with the specified fields
    --language: string@none  # Filter based on the coding language
    --license: list<string@gh-licenses.license>  # Filter based on license type
    --limit(-L): string@none  # Maximum number of repositories to fetch (default 30)
    --match: list<string@[name description readme]>  # Restrict search to specific field of repository
    --number-topics: string@none  # Filter on number of topics
    --order: string@[asc desc]  # Order of repositories returned
    --owner: list<string@gh-owners.owner>  # Filter on owner
    --size: string@none  # Filter on a size range, in kilobytes
    --sort: string@[forks help-wanted-issues stars updated]  # Sort fetched repositories
    --stars: string@none  # Filter on number of stars
    --template(-t): string@none  # Format JSON output using a Go template
    --topic: list<string@none>  # Filter on topic
    --updated: string@none  # Filter on last updated at date
    --visibility: list<string@[public private internal]>  # Filter based on visibility
    --web(-w)  # Open the search query in the web browser
    --help  # Show help for command
]

@at-most-one [--assignee --no-assignee]
@at-most-one [--label --no-label]
@at-most-one [--milestone --no-milestone]
@at-most-one [--project --no-project]
@at-most-one [--jq --template]
@at-most-one [--web --json]
export extern "gh search issues" [
    ...query: string@none  # Search keywords
    --app: string@none  # Filter by GitHub App author
    --archived[=]: string@["true" "false"]  # Filter based on the repository archived state
    --assignee: string@gh-users.login  # Filter by assignee
    --author: string@gh-users.login  # Filter by author
    --closed: string@none  # Filter on closed at date
    --commenter: string@$GH_ME.user  # Filter based on comments by user
    --comments: string@none  # Filter on number of comments
    --created: string@none  # Filter based on created at date
    --include-prs  # Include pull requests in results
    --interactions: string@none  # Filter on number of reactions and comments
    --involves: string@$GH_ME.user  # Filter based on involvement of user
    --jq(-q): string@none  # Filter JSON output using a jq expression
    --json: list<string@gh-json-search-issues>  # Output JSON with the specified fields
    --label: list<string@gh-labels.label>  # Filter on label
    --language: string@none  # Filter based on the coding language
    --limit(-L): string@none  # Maximum number of results to fetch (default 30)
    --locked  # Filter on locked conversation status
    --match: list<string@[title body comments]>  # Restrict search to specific field of issue
    --mentions: string@$GH_ME.user  # Filter based on user mentions
    --milestone: string@gh-milestones.milestone  # Filter by milestone title
    --no-assignee  # Filter on missing assignee
    --no-label  # Filter on missing label
    --no-milestone  # Filter on missing milestone
    --no-project  # Filter on missing project
    --order: string@[asc desc]  # Order of results returned
    --owner: list<string@gh-owners.owner>  # Filter on repository owner
    --project: string@none  # Filter on project board owner/number
    --reactions: string@none  # Filter on number of reactions
    --repo(-R): string@gh-repos.full_name  # Filter on repository, in OWNER/REPO format
    --search-type: string@[lexical semantic hybrid]  # Type of issue search to perform
    --sort: string@[comments created interactions reactions reactions-+1 reactions--1 reactions-heart reactions-smile reactions-tada reactions-thinking_face updated]  # Sort fetched results
    --state: string@[open closed]  # Filter based on state
    --team-mentions: string@none  # Filter based on team mentions
    --template(-t): string@none  # Format JSON output using a Go template
    --updated: string@none  # Filter on last updated at date
    --visibility: list<string@[public private internal]>  # Filter based on repository visibility
    --web(-w)  # Open the search query in the web browser
    --help  # Show help for command
]

@at-most-one [--assignee --no-assignee]
@at-most-one [--label --no-label]
@at-most-one [--milestone --no-milestone]
@at-most-one [--project --no-project]
@at-most-one [--jq --template]
@at-most-one [--web --json]
export extern "gh search prs" [
    ...query: string@none  # Search keywords
    --app: string@none  # Filter by GitHub App author
    --archived[=]: string@["true" "false"]  # Filter based on the repository archived state
    --assignee: string@gh-users.login  # Filter by assignee
    --author: string@gh-users.login  # Filter by author
    --base(-B): string@none  # Filter on base branch name
    --checks: string@[pending success failure]  # Filter based on status of the checks
    --closed: string@none  # Filter on closed at date
    --commenter: string@$GH_ME.user  # Filter based on comments by user
    --comments: string@none  # Filter on number of comments
    --created: string@none  # Filter based on created at date
    --draft  # Filter based on draft state
    --head(-H): string@none  # Filter on head branch name
    --interactions: string@none  # Filter on number of reactions and comments
    --involves: string@$GH_ME.user  # Filter based on involvement of user
    --jq(-q): string@none  # Filter JSON output using a jq expression
    --json: list<string@gh-json-search-prs>  # Output JSON with the specified fields
    --label: list<string@gh-labels.label>  # Filter on label
    --language: string@none  # Filter based on the coding language
    --limit(-L): string@none  # Maximum number of results to fetch (default 30)
    --locked  # Filter on locked conversation status
    --match: list<string@[title body comments]>  # Restrict search to specific field of issue
    --mentions: string@$GH_ME.user  # Filter based on user mentions
    --merged  # Filter based on merged state
    --merged-at: string@none  # Filter on merged at date
    --milestone: string@gh-milestones.milestone  # Filter by milestone title
    --no-assignee  # Filter on missing assignee
    --no-label  # Filter on missing label
    --no-milestone  # Filter on missing milestone
    --no-project  # Filter on missing project
    --order: string@[asc desc]  # Order of results returned
    --owner: list<string@gh-owners.owner>  # Filter on repository owner
    --project: string@none  # Filter on project board owner/number
    --reactions: string@none  # Filter on number of reactions
    --repo(-R): string@gh-repos.full_name  # Filter on repository, in OWNER/REPO format
    --review: string@[none required approved changes_requested]  # Filter based on review status
    --review-requested: string@$GH_ME.user  # Filter on user or team requested to review
    --reviewed-by: string@$GH_ME.user  # Filter on user who reviewed
    --sort: string@[comments reactions reactions-+1 reactions--1 reactions-smile reactions-thinking_face reactions-heart reactions-tada interactions created updated]  # Sort fetched results
    --state: string@[open closed]  # Filter based on state
    --team-mentions: string@none  # Filter based on team mentions
    --template(-t): string@none  # Format JSON output using a Go template
    --updated: string@none  # Filter on last updated at date
    --visibility: list<string@[public private internal]>  # Filter based on repository visibility
    --web(-w)  # Open the search query in the web browser
    --help  # Show help for command
]

@at-most-one [--jq --template]
@at-most-one [--web --json]
export extern "gh search code" [
    ...query: string@none  # Search keywords
    --extension: string@none  # Filter on file extension
    --filename: string@none  # Filter on filename
    --jq(-q): string@none  # Filter JSON output using a jq expression
    --json: list<string@gh-json-search-code>  # Output JSON with the specified fields
    --language: string@none  # Filter results by language
    --limit(-L): string@none  # Maximum number of code results to fetch (default 30)
    --match: list<string@[file path]>  # Restrict search to file contents or file path
    --owner: list<string@gh-owners.owner>  # Filter on owner
    --repo(-R): string@gh-repos.full_name  # Filter on repository, in OWNER/REPO format
    --size: string@none  # Filter on size range, in kilobytes
    --template(-t): string@none  # Format JSON output using a Go template
    --web(-w)  # Open the search query in the web browser
    --help  # Show help for command
]

@at-most-one [--jq --template]
@at-most-one [--web --json]
export extern "gh search commits" [
    ...query: string@none  # Search keywords
    --author: string@gh-users.login  # Filter by author
    --author-date: string@none  # Filter based on authored date
    --author-email: string@none  # Filter on author email
    --author-name: string@none  # Filter on author name
    --committer: string@none  # Filter by committer
    --committer-date: string@none  # Filter based on committed date
    --committer-email: string@none  # Filter on committer email
    --committer-name: string@none  # Filter on committer name
    --hash: string@none  # Filter by commit hash
    --jq(-q): string@none  # Filter JSON output using a jq expression
    --json: list<string@gh-json-search-commits>  # Output JSON with the specified fields
    --limit(-L): string@none  # Maximum number of commits to fetch (default 30)
    --merge  # Filter on merge commits
    --order: string@[asc desc]  # Order of commits returned
    --owner: list<string@gh-owners.owner>  # Filter on repository owner
    --parent: string@gh-commits.commit  # Filter by parent hash
    --repo(-R): string@gh-repos.full_name  # Filter on repository, in OWNER/REPO format
    --sort: string@[author-date committer-date]  # Sort fetched commits
    --template(-t): string@none  # Format JSON output using a Go template
    --tree: string@none  # Filter by tree hash
    --visibility: list<string@[public private internal]>  # Filter based on repository visibility
    --web(-w)  # Open the search query in the web browser
    --help  # Show help for command
]

# --- gh browse, gh status -------------------------------------------------------------------------

@at-most-one [--branch --commit]
@at-most-one [--actions --projects --releases --settings --wiki]
export extern "gh browse" [
    target?: path  # Issue or PR number, file path, or commit SHA
    --actions(-a)  # Open repository actions
    --blame  # Open blame view for a file
    --branch(-b): string@gh-branches.branch  # Select another branch by passing in the branch name
    --commit(-c)[=]: string@none  # Select another commit by passing in the commit SHA (default: last commit)
    --no-browser(-n)  # Print destination URL instead of opening the browser
    --projects(-p)  # Open repository projects
    --releases(-r)  # Open repository releases
    --settings(-s)  # Open repository settings
    --wiki(-w)  # Open repository wiki
    --repo(-R): string@gh-repos.full_name  # Select another repository using the [HOST/]OWNER/REPO format
    --help  # Show help for command
]

export extern "gh status" [
    --exclude(-e): list<string@gh-repos.full_name>  # Comma separated list of repos to exclude in owner/name format
    --org(-o): string@gh-orgs.org  # Report status within an organization
    --help  # Show help for command
]

# --- gh label -------------------------------------------------------------------------------------

export extern "gh label" [
    --repo(-R): string@gh-repos.full_name  # Select another repository using the [HOST/]OWNER/REPO format
    --help  # Show help for command
]

@at-most-one [--jq --template]
@at-most-one [--web --json]
@alias [ls]
export extern "gh label list" [
    --jq(-q): string@none  # Filter JSON output using a jq expression
    --json: list<string@gh-json-label-list>  # Output JSON with the specified fields
    --limit(-L): string@none  # Maximum number of labels to fetch (default 30)
    --order: string@[asc desc]  # Order of labels returned
    --search(-S): string@none  # Search label names and descriptions
    --sort: string@[created name]  # Sort fetched labels
    --template(-t): string@none  # Format JSON output using a Go template
    --web(-w)  # List labels in the web browser
    --repo(-R): string@gh-repos.full_name  # Select another repository using the [HOST/]OWNER/REPO format
    --help  # Show help for command
]

export extern "gh label create" [
    name: string@none  # Name of the new label
    --color(-c): string@none  # Color of the label
    --description(-d): string@none  # Description of the label
    --force(-f)  # Update the label color and description if label already exists
    --repo(-R): string@gh-repos.full_name  # Select another repository using the [HOST/]OWNER/REPO format
    --help  # Show help for command
]

# --- gh secret, gh variable -----------------------------------------------------------------------

export extern "gh secret" [
    --repo(-R): string@gh-repos.full_name  # Select another repository using the [HOST/]OWNER/REPO format
    --help  # Show help for command
]

@at-most-one [--org --env --user]
@at-most-one [--body --env-file]
@at-most-one [--repos --no-repos-selected]
export extern "gh secret set" [
    secret?: string@gh-secrets.secret  # Name of the secret
    --app(-a): string@[actions agents codespaces dependabot]  # Set the application for a secret
    --body(-b): string@none  # The value for the secret (reads from standard input if not specified)
    --env(-e): string@gh-environments.environment  # Set deployment environment secret
    --env-file(-f): path  # Load secret names and values from a dotenv-formatted file
    --no-repos-selected  # No repositories can access the organization secret
    --no-store  # Print the encrypted, base64-encoded value instead of storing it on GitHub
    --org(-o): string@gh-orgs.org  # Set organization secret
    --repos(-r): list<string@gh-repos.full_name>  # List of repositories that can access an organization or user secret
    --user(-u)  # Set a secret for your user
    --visibility(-v): string@[all private selected]  # Set visibility for an organization secret
    --repo(-R): string@gh-repos.full_name  # Select another repository using the [HOST/]OWNER/REPO format
    --help  # Show help for command
]

@at-most-one [--org --env --user]
@at-most-one [--jq --template]
@alias [ls]
export extern "gh secret list" [
    --app(-a): string@[actions agents codespaces dependabot]  # List secrets for a specific application
    --env(-e): string@gh-environments.environment  # List secrets for an environment
    --jq(-q): string@none  # Filter JSON output using a jq expression
    --json: list<string@gh-json-secret-list>  # Output JSON with the specified fields
    --org(-o): string@gh-orgs.org  # List secrets for an organization
    --template(-t): string@none  # Format JSON output using a Go template
    --user(-u)  # List a secret for your user
    --repo(-R): string@gh-repos.full_name  # Select another repository using the [HOST/]OWNER/REPO format
    --help  # Show help for command
]

export extern "gh variable" [
    --repo(-R): string@gh-repos.full_name  # Select another repository using the [HOST/]OWNER/REPO format
    --help  # Show help for command
]

@at-most-one [--org --env]
@at-most-one [--body --env-file]
export extern "gh variable set" [
    variable?: string@gh-variables.variable  # Name of the variable
    --body(-b): string@none  # The value for the variable (reads from standard input if not specified)
    --env(-e): string@gh-environments.environment  # Set deployment environment variable
    --env-file(-f): path  # Load variable names and values from a dotenv-formatted file
    --org(-o): string@gh-orgs.org  # Set organization variable
    --repos(-r): list<string@gh-repos.full_name>  # List of repositories that can access an organization variable
    --visibility(-v): string@[all private selected]  # Set visibility for an organization variable
    --repo(-R): string@gh-repos.full_name  # Select another repository using the [HOST/]OWNER/REPO format
    --help  # Show help for command
]

@at-most-one [--org --env]
@at-most-one [--jq --template]
@alias [ls]
export extern "gh variable list" [
    --env(-e): string@gh-environments.environment  # List variables for an environment
    --jq(-q): string@none  # Filter JSON output using a jq expression
    --json: list<string@gh-json-variable-list>  # Output JSON with the specified fields
    --org(-o): string@gh-orgs.org  # List variables for an organization
    --template(-t): string@none  # Format JSON output using a Go template
    --repo(-R): string@gh-repos.full_name  # Select another repository using the [HOST/]OWNER/REPO format
    --help  # Show help for command
]

@at-most-one [--org --env]
@at-most-one [--jq --template]
export extern "gh variable get" [
    variable: string@gh-variables.variable  # Name of the variable
    --env(-e): string@gh-environments.environment  # Get a variable for an environment
    --jq(-q): string@none  # Filter JSON output using a jq expression
    --json: list<string@gh-json-variable-get>  # Output JSON with the specified fields
    --org(-o): string@gh-orgs.org  # Get a variable for an organization
    --template(-t): string@none  # Format JSON output using a Go template
    --repo(-R): string@gh-repos.full_name  # Select another repository using the [HOST/]OWNER/REPO format
    --help  # Show help for command
]

@at-most-one [--org --env]
@alias [remove]
export extern "gh variable delete" [
    variable: string@gh-variables.variable  # Name of the variable
    --env(-e): string@gh-environments.environment  # Delete a variable for an environment
    --org(-o): string@gh-orgs.org  # Delete a variable for an organization
    --repo(-R): string@gh-repos.full_name  # Select another repository using the [HOST/]OWNER/REPO format
    --help  # Show help for command
]

# --- gh cache -------------------------------------------------------------------------------------

export extern "gh cache" [
    --repo(-R): string@gh-repos.full_name  # Select another repository using the [HOST/]OWNER/REPO format
    --help  # Show help for command
]

@at-most-one [--jq --template]
@alias [ls]
export extern "gh cache list" [
    --jq(-q): string@none  # Filter JSON output using a jq expression
    --json: list<string@gh-json-cache-list>  # Output JSON with the specified fields
    --key(-k): string@none  # Filter by cache key prefix
    --limit(-L): string@none  # Maximum number of caches to fetch (default 30)
    --order(-O): string@[asc desc]  # Order of caches returned
    --ref(-r): string@gh-cache-refs.ref  # Filter by ref, as refs/heads/<branch> or refs/pull/<number>/merge
    --sort(-S): string@[created_at last_accessed_at size_in_bytes]  # Sort fetched caches
    --template(-t): string@none  # Format JSON output using a Go template
    --repo(-R): string@gh-repos.full_name  # Select another repository using the [HOST/]OWNER/REPO format
    --help  # Show help for command
]

export extern "gh cache delete" [
    cache?: oneof<int, string>@gh-caches.cache  # Cache ID or key
    --all(-a)  # Delete all caches
    --ref(-r): string@gh-cache-refs.ref  # Delete by cache key and ref
    --succeed-on-no-caches  # Return exit code 0 if no caches found; requires --all
    --repo(-R): string@gh-repos.full_name  # Select another repository using the [HOST/]OWNER/REPO format
    --help  # Show help for command
]

# --- Other command groups -------------------------------------------------------------------------

export extern "gh completion" [
    --shell(-s): string@[bash zsh fish powershell]  # Shell type
    --help  # Show help for command
]

export extern "gh codespace" [
    --help  # Show help for command
]

export extern "gh org" [
    --help  # Show help for command
]

export extern "gh project" [
    --help  # Show help for command
]

export extern "gh alias" [
    --help  # Show help for command
]

export extern "gh config" [
    --help  # Show help for command
]

export extern "gh extension" [
    --help  # Show help for command
]

export extern "gh gpg-key" [
    --help  # Show help for command
]

export extern "gh ssh-key" [
    --help  # Show help for command
]

export extern "gh ruleset" [
    --repo(-R): string@gh-repos.full_name  # Select another repository using the [HOST/]OWNER/REPO format
    --help  # Show help for command
]

# --- Further commands (from `gh help reference`) --------------------------------------------------

export extern "gh agent-task" [
    --help  # Show help for command
]

export extern "gh agent-task create" [
    --base(-b): string@gh-branches.branch  # Base branch for the pull request (use default branch if not provided)
    --custom-agent(-a): string@none  # Use a custom agent for the task. e.g., use 'my-agent' for the 'my-agent.md' agent
    --follow  # Follow agent session logs
    --from-file(-F): path  # Read task description from file (use "-" to read from standard input)
    --repo(-R): string@gh-repos.full_name  # Select another repository using the [HOST/]OWNER/REPO format
    --help  # Show help for command
]

export extern "gh agent-task list" [
    --jq(-q): string@none  # Filter JSON output using a jq expression
    --json: list<string@gh-json-agent-task-list>  # Output JSON with the specified fields
    --limit(-L): string@none  # Maximum number of agent tasks to fetch (default 30)
    --template(-t): string@none  # Format JSON output using a Go template; see "gh help formatting"
    --web(-w)  # Open agent tasks in the browser
    --help  # Show help for command
]

export extern "gh agent-task view" [
    pr?: oneof<int, string>@gh-prs.pr  # Number, URL or branch of the pull request
    --follow  # Follow agent session logs
    --jq(-q): string@none  # Filter JSON output using a jq expression
    --json: list<string@gh-json-agent-task-view>  # Output JSON with the specified fields
    --log  # Show agent session logs
    --repo(-R): string@gh-repos.full_name  # Select another repository using the [HOST/]OWNER/REPO format
    --template(-t): string@none  # Format JSON output using a Go template; see "gh help formatting"
    --web(-w)  # Open agent task in the browser
    --help  # Show help for command
]

export extern "gh alias delete" [
    alias?: string@gh-user-aliases.alias  # Alias name
    --all  # Delete all aliases
    --help  # Show help for command
]

export extern "gh alias import" [
    file?: path  # File
    --clobber  # Overwrite existing aliases of the same name
    --help  # Show help for command
]

@alias [ls]
export extern "gh alias list" [
    --help  # Show help for command
]

export extern "gh alias set" [
    --clobber  # Overwrite existing aliases of the same name
    --shell(-s)  # Declare an alias to be passed through a shell interpreter
    --help  # Show help for command
]

export extern "gh attestation" [
    --help  # Show help for command
]

export extern "gh attestation download" [
    file?: path  # File
    --digest-alg(-d): string@[sha256 sha512]  # The algorithm used to compute a digest of the artifact: {sha256|sha512} (default "sha256")
    --hostname: string@gh-hosts.hostname  # Configure host to use
    --limit(-L): string@none  # Maximum number of attestations to fetch (default 30)
    --owner(-o): string@gh-owners.owner  # GitHub organization to scope attestation lookup by
    --predicate-type: string@none  # Filter attestations by provided predicate type
    --repo(-R): string@gh-repos.full_name  # Repository name in the format <owner>/<repo>
    --help  # Show help for command
]

export extern "gh attestation trusted-root" [
    --hostname: string@gh-hosts.hostname  # Configure host to use
    --tuf-root: string@none  # Path to the TUF root.json file on disk
    --tuf-url: string@none  # URL to the TUF repository mirror
    --verify-only  # Don't output trusted_root.jsonl contents
    --help  # Show help for command
]

export extern "gh attestation verify" [
    file?: path  # File
    --bundle(-b): string@none  # Path to bundle on disk, either a single bundle in a JSON file or a JSON lines file with multiple bundles
    --bundle-from-oci  # When verifying an OCI image, fetch the attestation bundle from the OCI registry instead of from GitHub
    --cert-identity: string@none  # Enforce that the certificate's SubjectAlternativeName matches the provided value exactly
    --cert-identity-regex(-i): string@none  # Enforce that the certificate's SubjectAlternativeName matches the provided regex
    --cert-oidc-issuer: string@none  # Enforce that the issuer of the OIDC token matches the provided value (default "https://token.actions.githubusercontent.com")
    --custom-trusted-root: string@none  # Path to a trusted_root.jsonl file; likely for offline verification
    --deny-self-hosted-runners  # Fail verification for attestations generated on self-hosted runners
    --digest-alg(-d): string@[sha256 sha512]  # The algorithm used to compute a digest of the artifact: {sha256|sha512} (default "sha256")
    --format: string@[json]  # Output format: {json}
    --hostname: string@gh-hosts.hostname  # Configure host to use
    --jq(-q): string@none  # Filter JSON output using a jq expression
    --limit(-L): string@none  # Maximum number of attestations to fetch (default 30)
    --no-public-good  # Do not verify attestations signed with Sigstore public good instance
    --owner(-o): string@gh-owners.owner  # GitHub organization to scope attestation lookup by
    --predicate-type: string@none  # Enforce that verified attestations' predicate type matches the provided value (default "https://slsa.dev/provenance/v1")
    --repo(-R): string@gh-repos.full_name  # Repository name in the format <owner>/<repo>
    --signer-digest: string@none  # Enforce that the digest associated with the signer workflow matches the provided value
    --signer-repo: string@gh-repos.full_name  # Enforce that the workflow that signed the attestation's repository matches the provided value (<owner>/<repo>)
    --signer-workflow: string@none  # Enforce that the workflow that signed the attestation matches the provided value ([host/]<owner>/<repo>/<path>/<to>/<workflow>)
    --source-digest: string@none  # Enforce that the digest associated with the source repository matches the provided value
    --source-ref: string@none  # Enforce that the git ref associated with the source repository matches the provided value
    --template(-t): string@none  # Format JSON output using a Go template; see "gh help formatting"
    --help  # Show help for command
]

export extern "gh auth setup-git" [
    --force(-f)  # Force setup even if the host is not known. Must be used in conjunction with --hostname
    --hostname(-h): string@gh-hosts.hostname  # The hostname to configure git for
    --help  # Show help for command
]

export extern "gh codespace code" [
    --codespace(-c): string@gh-codespaces.codespace  # Name of the codespace
    --insiders  # Use the insiders version of Visual Studio Code
    --repo(-R): string@gh-repos.full_name  # Filter codespace selection by repository name (user/repo)
    --repo-owner: string@gh-owners.owner  # Filter codespace selection by repository owner (username or org)
    --web(-w)  # Use the web version of Visual Studio Code
    --help  # Show help for command
]

export extern "gh codespace cp" [
    ...file: path  # File
    --codespace(-c): string@gh-codespaces.codespace  # Name of the codespace
    --expand(-e)  # Expand remote file names on remote shell
    --profile(-p): string@none  # Name of the SSH profile to use
    --recursive(-r)  # Recursively copy directories
    --repo(-R): string@gh-repos.full_name  # Filter codespace selection by repository name (user/repo)
    --repo-owner: string@gh-owners.owner  # Filter codespace selection by repository owner (username or org)
    --help  # Show help for command
]

export extern "gh codespace create" [
    --branch(-b): string@gh-branches.branch  # Repository branch
    --default-permissions  # Do not prompt to accept additional permissions requested by the codespace
    --devcontainer-path: string@none  # Path to the devcontainer.json file to use when creating codespace
    --display-name(-d): string@none  # Display name for the codespace (48 characters or less)
    --idle-timeout: string@none  # Allowed inactivity before codespace is stopped, e.g. "10m", "1h"
    --location(-l): string@[EastUs SouthEastAsia WestEurope WestUs2]  # Location: {EastUs|SouthEastAsia|WestEurope|WestUs2} (determined automatically if not provided)
    --machine(-m): string@none  # Hardware specifications for the VM
    --repo(-R): string@gh-repos.full_name  # Repository name with owner: user/repo
    --retention-period: string@none  # Allowed time after shutting down before the codespace is automatically deleted (maximum 30 days), e.g. "1h", "72h"
    --status(-s)  # Show status of post-create command and dotfiles
    --web(-w)  # Create codespace from browser, cannot be used with --display-name, --idle-timeout, or --retention-period
    --help  # Show help for command
]

export extern "gh codespace delete" [
    --all  # Delete all codespaces
    --codespace(-c): string@gh-codespaces.codespace  # Name of the codespace
    --days: string@none  # Delete codespaces older than N days
    --force(-f)  # Skip confirmation for codespaces that contain unsaved changes
    --org(-o): string@gh-orgs.org  # The login handle of the organization (admin-only)
    --repo(-R): string@gh-repos.full_name  # Filter codespace selection by repository name (user/repo)
    --repo-owner: string@gh-owners.owner  # Filter codespace selection by repository owner (username or org)
    --user(-u): string@none  # The username to delete codespaces for (used with --org)
    --help  # Show help for command
]

export extern "gh codespace edit" [
    --codespace(-c): string@gh-codespaces.codespace  # Name of the codespace
    --display-name(-d): string@none  # Set the display name
    --machine(-m): string@none  # Set hardware specifications for the VM
    --repo(-R): string@gh-repos.full_name  # Filter codespace selection by repository name (user/repo)
    --repo-owner: string@gh-owners.owner  # Filter codespace selection by repository owner (username or org)
    --help  # Show help for command
]

export extern "gh codespace jupyter" [
    --codespace(-c): string@gh-codespaces.codespace  # Name of the codespace
    --repo(-R): string@gh-repos.full_name  # Filter codespace selection by repository name (user/repo)
    --repo-owner: string@gh-owners.owner  # Filter codespace selection by repository owner (username or org)
    --help  # Show help for command
]

@alias [ls]
export extern "gh codespace list" [
    --jq(-q): string@none  # Filter JSON output using a jq expression
    --json: list<string@gh-json-codespace-list>  # Output JSON with the specified fields
    --limit(-L): string@none  # Maximum number of codespaces to list (default 30)
    --org(-o): string@gh-orgs.org  # The login handle of the organization to list codespaces for (admin-only)
    --repo(-R): string@gh-repos.full_name  # Repository name with owner: user/repo
    --template(-t): string@none  # Format JSON output using a Go template; see "gh help formatting"
    --user(-u): string@none  # The username to list codespaces for (used with --org)
    --web(-w)  # List codespaces in the web browser, cannot be used with --user or --org
    --help  # Show help for command
]

export extern "gh codespace logs" [
    --codespace(-c): string@gh-codespaces.codespace  # Name of the codespace
    --follow(-f)  # Tail and follow the logs
    --repo(-R): string@gh-repos.full_name  # Filter codespace selection by repository name (user/repo)
    --repo-owner: string@gh-owners.owner  # Filter codespace selection by repository owner (username or org)
    --help  # Show help for command
]

export extern "gh codespace ports" [
    --codespace(-c): string@gh-codespaces.codespace  # Name of the codespace
    --jq(-q): string@none  # Filter JSON output using a jq expression
    --json: list<string@gh-json-codespace-ports>  # Output JSON with the specified fields
    --repo(-R): string@gh-repos.full_name  # Filter codespace selection by repository name (user/repo)
    --repo-owner: string@gh-owners.owner  # Filter codespace selection by repository owner (username or org)
    --template(-t): string@none  # Format JSON output using a Go template; see "gh help formatting"
    --help  # Show help for command
]

export extern "gh codespace ports forward" [
    --all-interfaces  # Listen on all network interfaces
    --codespace(-c): string@gh-codespaces.codespace  # Name of the codespace
    --repo(-R): string@gh-repos.full_name  # Filter codespace selection by repository name (user/repo)
    --repo-owner: string@gh-owners.owner  # Filter codespace selection by repository owner (username or org)
    --help  # Show help for command
]

export extern "gh codespace ports visibility" [
    --codespace(-c): string@gh-codespaces.codespace  # Name of the codespace
    --repo(-R): string@gh-repos.full_name  # Filter codespace selection by repository name (user/repo)
    --repo-owner: string@gh-owners.owner  # Filter codespace selection by repository owner (username or org)
    --help  # Show help for command
]

export extern "gh codespace rebuild" [
    --codespace(-c): string@gh-codespaces.codespace  # Name of the codespace
    --full  # Perform a full rebuild
    --repo(-R): string@gh-repos.full_name  # Filter codespace selection by repository name (user/repo)
    --repo-owner: string@gh-owners.owner  # Filter codespace selection by repository owner (username or org)
    --help  # Show help for command
]

export extern "gh codespace ssh" [
    --codespace(-c): string@gh-codespaces.codespace  # Name of the codespace
    --config  # Write OpenSSH configuration to stdout
    --debug(-d)  # Log debug data to a file
    --debug-file: string@none  # Path of the file log to
    --profile: string@none  # Name of the SSH profile to use
    --repo(-R): string@gh-repos.full_name  # Filter codespace selection by repository name (user/repo)
    --repo-owner: string@gh-owners.owner  # Filter codespace selection by repository owner (username or org)
    --server-port: string@none  # SSH server port number (0 => pick unused)
    --help  # Show help for command
]

export extern "gh codespace stop" [
    --codespace(-c): string@gh-codespaces.codespace  # Name of the codespace
    --org(-o): string@gh-orgs.org  # The login handle of the organization (admin-only)
    --repo(-R): string@gh-repos.full_name  # Filter codespace selection by repository name (user/repo)
    --repo-owner: string@gh-owners.owner  # Filter codespace selection by repository owner (username or org)
    --user(-u): string@none  # The username to stop codespace for (used with --org)
    --help  # Show help for command
]

export extern "gh codespace view" [
    --codespace(-c): string@gh-codespaces.codespace  # Name of the codespace
    --jq(-q): string@none  # Filter JSON output using a jq expression
    --json: list<string@gh-json-codespace-view>  # Output JSON with the specified fields
    --repo(-R): string@gh-repos.full_name  # Filter codespace selection by repository name (user/repo)
    --repo-owner: string@gh-owners.owner  # Filter codespace selection by repository owner (username or org)
    --template(-t): string@none  # Format JSON output using a Go template; see "gh help formatting"
    --help  # Show help for command
]

export extern "gh config clear-cache" [
    --help  # Show help for command
]

export extern "gh config get" [
    key?: string@gh-config-keys.key  # Configuration key
    --host(-h): string@gh-hosts.hostname  # Get per-host setting
    --help  # Show help for command
]

@alias [ls]
export extern "gh config list" [
    --host(-h): string@gh-hosts.hostname  # Get per-host configuration
    --help  # Show help for command
]

export extern "gh config set" [
    key?: string@gh-config-keys.key  # Configuration key
    value?: string@gh-config-values.value  # Configuration value
    --host(-h): string@gh-hosts.hostname  # Set per-host setting
    --help  # Show help for command
]

export extern "gh copilot" [
    --remove  # Remove the downloaded Copilot CLI
    --help  # Show help for command
]

export extern "gh discussion" [
    --repo(-R): string@gh-repos.full_name  # Select another repository using the [HOST/]OWNER/REPO format
    --help  # Show help for command
]

export extern "gh discussion comment" [
    discussion?: oneof<int, string>@gh-discussions.discussion  # Discussion number
    --body(-b): string@none  # Comment body text
    --body-file(-F): string@none  # Read body text from file (use "-" to read from standard input)
    --delete  # Delete the specified comment
    --edit  # Edit the specified comment
    --repo(-R): string@gh-repos.full_name  # Select another repository using the [HOST/]OWNER/REPO format
    --yes  # Skip the delete confirmation prompt
    --help  # Show help for command
]

export extern "gh discussion create" [
    --body(-b): string@none  # Body for the discussion
    --body-file(-F): string@none  # Read body text from file (use "-" to read from stdin)
    --category(-c): string@none  # Category name or slug for the discussion
    --label(-l): list<string@gh-labels.label>  # Labels to apply to the discussion
    --repo(-R): string@gh-repos.full_name  # Select another repository using the [HOST/]OWNER/REPO format
    --title(-t): string@none  # Title for the discussion
    --help  # Show help for command
]

export extern "gh discussion edit" [
    discussion?: oneof<int, string>@gh-discussions.discussion  # Discussion number
    --add-label: list<string@gh-labels.label>  # Add labels by name
    --body(-b): string@none  # New body for the discussion
    --body-file(-F): string@none  # Read body text from file (use "-" to read from standard input)
    --category(-c): string@none  # New category name or slug for the discussion
    --remove-label: list<string@gh-labels.label>  # Remove labels by name
    --repo(-R): string@gh-repos.full_name  # Select another repository using the [HOST/]OWNER/REPO format
    --title(-t): string@none  # New title for the discussion
    --help  # Show help for command
]

@alias [ls]
export extern "gh discussion list" [
    --after: string@none  # Cursor for the next page of results
    --answered  # Filter by answered state
    --author(-A): string@gh-users.login  # Filter by author
    --category(-c): string@none  # Filter by category name or slug
    --jq(-q): string@none  # Filter JSON output using a jq expression
    --json: list<string@gh-json-discussion-list>  # Output JSON with the specified fields
    --label(-l): list<string@gh-labels.label>  # Filter by label
    --limit(-L): string@none  # Maximum number of discussions to fetch (default 30)
    --order: string@[asc desc]  # Order of results: {asc|desc} (default "desc")
    --repo(-R): string@gh-repos.full_name  # Select another repository using the [HOST/]OWNER/REPO format
    --search(-S): string@none  # Search discussions with query
    --sort: string@[created updated]  # Sort by field: {created|updated} (default "updated")
    --state(-s): string@[open closed all]  # Filter by state: {open|closed|all} (default "open")
    --template(-t): string@none  # Format JSON output using a Go template; see "gh help formatting"
    --web(-w)  # List discussions in the web browser
    --help  # Show help for command
]

export extern "gh discussion view" [
    discussion?: oneof<int, string>@gh-discussions.discussion  # Discussion number
    --after: string@none  # Cursor for the next page
    --comments(-c)  # View discussion comments
    --jq(-q): string@none  # Filter JSON output using a jq expression
    --json: list<string@gh-json-discussion-view>  # Output JSON with the specified fields
    --limit(-L): string@none  # Maximum number of comments or replies to fetch (default 30)
    --order: string@[oldest newest]  # Order of comments or replies: {oldest|newest} (default "newest")
    --repo(-R): string@gh-repos.full_name  # Select another repository using the [HOST/]OWNER/REPO format
    --template(-t): string@none  # Format JSON output using a Go template; see "gh help formatting"
    --web(-w)  # Open a discussion in the browser
    --help  # Show help for command
]

export extern "gh extension browse" [
    --debug  # Log to /tmp/extBrowse-*
    --single-column(-s)  # Render TUI with only one column of text
    --help  # Show help for command
]

export extern "gh extension create" [
    --precompiled: string@[go other]  # Create a precompiled extension. Possible values: go, other
    --help  # Show help for command
]

export extern "gh extension exec" [
    extension?: string@gh-extensions.extension  # Extension name
    ...none: string@none  # Argument
    --help  # Show help for command
]

export extern "gh extension install" [
    --force  # Force upgrade extension, or ignore if latest already installed
    --pin: string@none  # Pin extension to a release tag or commit ref
    --help  # Show help for command
]

@alias [ls]
export extern "gh extension list" [
    --help  # Show help for command
]

@alias [uninstall]
export extern "gh extension remove" [
    extension?: string@gh-extensions.extension  # Extension name
    --help  # Show help for command
]

export extern "gh extension search" [
    --jq(-q): string@none  # Filter JSON output using a jq expression
    --json: list<string@gh-json-extension-search>  # Output JSON with the specified fields
    --license: list<string@gh-licenses.license>  # Filter based on license type
    --limit(-L): string@none  # Maximum number of extensions to fetch (default 30)
    --order: string@[asc desc]  # Order of repositories returned, ignored unless '--sort' flag is specified: {asc|desc} (default "desc")
    --owner: list<string@gh-owners.owner>  # Filter on owner
    --sort: string@[forks help-wanted-issues stars updated]  # Sort fetched repositories: {forks|help-wanted-issues|stars|updated} (default "best-match")
    --template(-t): string@none  # Format JSON output using a Go template; see "gh help formatting"
    --web(-w)  # Open the search query in the web browser
    --help  # Show help for command
]

export extern "gh extension upgrade" [
    extension?: string@gh-extensions.extension  # Extension name
    --all  # Upgrade all extensions
    --dry-run  # Only display upgrades
    --force  # Force upgrade extension
    --help  # Show help for command
]

export extern "gh gpg-key add" [
    file?: path  # File
    --title(-t): string@none  # Title for the new key
    --help  # Show help for command
]

export extern "gh gpg-key delete" [
    gpg-key?: string@gh-gpg-keys.gpg-key  # GPG key ID
    --yes(-y)  # Skip the confirmation prompt
    --help  # Show help for command
]

@alias [ls]
export extern "gh gpg-key list" [
    --help  # Show help for command
]

export extern "gh issue artifact" [
    --repo(-R): string@gh-repos.full_name  # Select another repository using the [HOST/]OWNER/REPO format
    --help  # Show help for command
]

@alias [new]
export extern "gh issue artifact create" [
    issue?: oneof<int, string>@gh-issues.issue  # Number or URL of the issue
    ...file: path  # File
    --attach: path  # Attach an image or video file, in '<file>#<image alt text>' format
    --body(-b): string@none  # Content for a single document
    --body-file(-F): path  # Read content for a single artifact from file (use "-" to read from standard input)
    --name: string@none  # Name for a single artifact
    --repo(-R): string@gh-repos.full_name  # Select another repository using the [HOST/]OWNER/REPO format
    --type: string@[generic plan embedded_html]  # Type for documents: {generic|plan|embedded_html}
    --help  # Show help for command
]

export extern "gh issue artifact delete" [
    issue?: oneof<int, string>@gh-issues.issue  # Number or URL of the issue
    --repo(-R): string@gh-repos.full_name  # Select another repository using the [HOST/]OWNER/REPO format
    --yes  # Confirm deletion without prompting
    --help  # Show help for command
]

export extern "gh issue artifact download" [
    issue?: oneof<int, string>@gh-issues.issue  # Number or URL of the issue
    --clobber  # Overwrite existing files of the same name
    --dir(-D): path  # The directory to download files into (default ".")
    --output(-O): path  # The file to write a single artifact to (use "-" to write to standard output)
    --repo(-R): string@gh-repos.full_name  # Select another repository using the [HOST/]OWNER/REPO format
    --skip-existing  # Skip downloading when files of the same name exist
    --version: string@none  # Download the version with this number from the edit history
    --help  # Show help for command
]

export extern "gh issue artifact edit" [
    issue?: oneof<int, string>@gh-issues.issue  # Number or URL of the issue
    --attach: path  # Attach an image or video file, in '<file>#<image alt text>' format
    --body(-b): string@none  # New content; for a link, a URL
    --body-file(-F): path  # Read new content from file (use "-" to read from standard input)
    --name: string@none  # New name
    --repo(-R): string@gh-repos.full_name  # Select another repository using the [HOST/]OWNER/REPO format
    --restore-version: string@none  # Restore the version with this number from the edit history
    --help  # Show help for command
]

@alias [ls]
export extern "gh issue artifact list" [
    issue?: oneof<int, string>@gh-issues.issue  # Number or URL of the issue
    --jq(-q): string@none  # Filter JSON output using a jq expression
    --json: list<string@gh-json-issue-artifact-list>  # Output JSON with the specified fields
    --limit(-L): string@none  # Maximum number of artifacts to fetch
    --repo(-R): string@gh-repos.full_name  # Select another repository using the [HOST/]OWNER/REPO format
    --template(-t): string@none  # Format JSON output using a Go template; see "gh help formatting"
    --type: string@[generic plan link embedded_html]  # Filter by type: {generic|plan|link|embedded_html}
    --help  # Show help for command
]

export extern "gh issue artifact view" [
    issue?: oneof<int, string>@gh-issues.issue  # Number or URL of the issue
    --jq(-q): string@none  # Filter JSON output using a jq expression
    --json: list<string@gh-json-issue-artifact-view>  # Output JSON with the specified fields
    --repo(-R): string@gh-repos.full_name  # Select another repository using the [HOST/]OWNER/REPO format
    --template(-t): string@none  # Format JSON output using a Go template; see "gh help formatting"
    --version: string@none  # Show the version with this number from the edit history
    --web(-w)  # Open a document's page on GitHub, or a link's URL
    --help  # Show help for command
]

export extern "gh issue delete" [
    issue?: oneof<int, string>@gh-issues.issue  # Number or URL of the issue
    --repo(-R): string@gh-repos.full_name  # Select another repository using the [HOST/]OWNER/REPO format
    --yes  # Confirm deletion without prompting
    --help  # Show help for command
]

export extern "gh issue develop" [
    issue?: oneof<int, string>@gh-issues.issue(state: OPEN)  # Number or URL of the issue
    --base(-b): string@gh-branches.branch  # Name of the remote branch you want to make your new branch from
    --branch-repo: string@gh-repos.full_name  # Name or URL of the repository where you want to create your new branch
    --checkout(-c)  # Checkout the branch after creating it
    --list(-l)  # List linked branches for the issue
    --name(-n): string@none  # Name of the branch to create
    --repo(-R): string@gh-repos.full_name  # Select another repository using the [HOST/]OWNER/REPO format
    --worktree: path  # Check out the branch into a worktree at the given path
    --help  # Show help for command
]

export extern "gh issue lock" [
    issue?: oneof<int, string>@gh-issues.issue  # Number or URL of the issue
    --reason(-r): string@[off_topic resolved spam too_heated]  # Optional reason for locking conversation (off_topic, resolved, spam, too_heated).
    --repo(-R): string@gh-repos.full_name  # Select another repository using the [HOST/]OWNER/REPO format
    --help  # Show help for command
]

export extern "gh issue pin" [
    issue?: oneof<int, string>@gh-issues.issue(state: OPEN)  # Number or URL of the issue
    --repo(-R): string@gh-repos.full_name  # Select another repository using the [HOST/]OWNER/REPO format
    --help  # Show help for command
]

export extern "gh issue transfer" [
    issue?: oneof<int, string>@gh-issues.issue(state: OPEN)  # Number or URL of the issue
    repo?: string@gh-repos.full_name  # Repository as [HOST/]OWNER/REPO
    --repo(-R): string@gh-repos.full_name  # Select another repository using the [HOST/]OWNER/REPO format
    --help  # Show help for command
]

export extern "gh issue unlock" [
    issue?: oneof<int, string>@gh-issues.issue  # Number or URL of the issue
    --repo(-R): string@gh-repos.full_name  # Select another repository using the [HOST/]OWNER/REPO format
    --help  # Show help for command
]

export extern "gh issue unpin" [
    issue?: oneof<int, string>@gh-issues.issue  # Number or URL of the issue
    --repo(-R): string@gh-repos.full_name  # Select another repository using the [HOST/]OWNER/REPO format
    --help  # Show help for command
]

export extern "gh label clone" [
    repo?: string@gh-repos.full_name  # Repository as [HOST/]OWNER/REPO
    --force(-f)  # Overwrite labels in the destination repository
    --repo(-R): string@gh-repos.full_name  # Select another repository using the [HOST/]OWNER/REPO format
    --help  # Show help for command
]

export extern "gh label delete" [
    label?: string@gh-labels.label  # Label name
    --repo(-R): string@gh-repos.full_name  # Select another repository using the [HOST/]OWNER/REPO format
    --yes  # Confirm deletion without prompting
    --help  # Show help for command
]

export extern "gh label edit" [
    label?: string@gh-labels.label  # Label name
    --color(-c): string@none  # Color of the label
    --description(-d): string@none  # Description of the label
    --name(-n): string@none  # New name of the label
    --repo(-R): string@gh-repos.full_name  # Select another repository using the [HOST/]OWNER/REPO format
    --help  # Show help for command
]

export extern "gh licenses" [
    --help  # Show help for command
]

@alias [ls]
export extern "gh org list" [
    --limit(-L): string@none  # Maximum number of organizations to list (default 30)
    --help  # Show help for command
]

export extern "gh pr lock" [
    pr?: oneof<int, string>@gh-prs.pr  # Number, URL or branch of the pull request
    --reason(-r): string@[off_topic resolved spam too_heated]  # Optional reason for locking conversation (off_topic, resolved, spam, too_heated).
    --repo(-R): string@gh-repos.full_name  # Select another repository using the [HOST/]OWNER/REPO format
    --help  # Show help for command
]

export extern "gh pr revert" [
    pr?: oneof<int, string>@gh-prs.pr(state: MERGED)  # Number or URL of the merged pull request
    --body(-b): string@none  # Body for the revert pull request
    --body-file(-F): path  # Read body text from file (use "-" to read from standard input)
    --draft(-d)  # Mark revert pull request as a draft
    --repo(-R): string@gh-repos.full_name  # Select another repository using the [HOST/]OWNER/REPO format
    --title(-t): string@none  # Title for the revert pull request
    --help  # Show help for command
]

export extern "gh pr unlock" [
    pr?: oneof<int, string>@gh-prs.pr  # Number, URL or branch of the pull request
    --repo(-R): string@gh-repos.full_name  # Select another repository using the [HOST/]OWNER/REPO format
    --help  # Show help for command
]

export extern "gh pr update-branch" [
    pr?: oneof<int, string>@gh-prs.pr(state: OPEN)  # Number, URL or branch of the pull request
    --rebase  # Update PR branch by rebasing on top of latest base branch
    --repo(-R): string@gh-repos.full_name  # Select another repository using the [HOST/]OWNER/REPO format
    --help  # Show help for command
]

export extern "gh preview" [
    --help  # Show help for command
]

export extern "gh preview prompter" [
    prompt-type?: string@[select multi-select multi-select-with-search input password confirm auth-token confirm-deletion input-hostname markdown-editor]  # Prompt type
    --help  # Show help for command
]

export extern "gh project close" [
    project?: oneof<int, string>@gh-owner-projects.number  # Project number
    --format: string@[json]  # Output format: {json}
    --jq(-q): string@none  # Filter JSON output using a jq expression
    --owner: string@gh-owners.owner  # Login of the owner. Use "@me" for the current user.
    --template(-t): string@none  # Format JSON output using a Go template; see "gh help formatting"
    --undo  # Reopen a closed project
    --help  # Show help for command
]

export extern "gh project copy" [
    project?: oneof<int, string>@gh-source-projects.number  # Project number
    --drafts  # Include draft issues when copying
    --format: string@[json]  # Output format: {json}
    --jq(-q): string@none  # Filter JSON output using a jq expression
    --source-owner: string@gh-owners.owner  # Login of the source owner. Use "@me" for the current user.
    --target-owner: string@gh-owners.owner  # Login of the target owner. Use "@me" for the current user.
    --template(-t): string@none  # Format JSON output using a Go template; see "gh help formatting"
    --title: string@none  # Title for the new project
    --help  # Show help for command
]

export extern "gh project create" [
    --format: string@[json]  # Output format: {json}
    --jq(-q): string@none  # Filter JSON output using a jq expression
    --owner: string@gh-owners.owner  # Login of the owner. Use "@me" for the current user.
    --template(-t): string@none  # Format JSON output using a Go template; see "gh help formatting"
    --title: string@none  # Title for the project
    --help  # Show help for command
]

export extern "gh project delete" [
    project?: oneof<int, string>@gh-owner-projects.number  # Project number
    --format: string@[json]  # Output format: {json}
    --jq(-q): string@none  # Filter JSON output using a jq expression
    --owner: string@gh-owners.owner  # Login of the owner. Use "@me" for the current user.
    --template(-t): string@none  # Format JSON output using a Go template; see "gh help formatting"
    --help  # Show help for command
]

export extern "gh project edit" [
    project?: oneof<int, string>@gh-owner-projects.number  # Project number
    --description(-d): string@none  # New description of the project
    --format: string@[json]  # Output format: {json}
    --jq(-q): string@none  # Filter JSON output using a jq expression
    --owner: string@gh-owners.owner  # Login of the owner. Use "@me" for the current user.
    --readme: string@none  # New readme for the project
    --template(-t): string@none  # Format JSON output using a Go template; see "gh help formatting"
    --title: string@none  # New title for the project
    --visibility: string@[PUBLIC PRIVATE]  # Change project visibility: {PUBLIC|PRIVATE}
    --help  # Show help for command
]

export extern "gh project field-create" [
    project?: oneof<int, string>@gh-owner-projects.number  # Project number
    --data-type: string@[TEXT SINGLE_SELECT DATE NUMBER]  # DataType of the new field.: {TEXT|SINGLE_SELECT|DATE|NUMBER}
    --format: string@[json]  # Output format: {json}
    --jq(-q): string@none  # Filter JSON output using a jq expression
    --name: string@none  # Name of the new field
    --owner: string@gh-owners.owner  # Login of the owner. Use "@me" for the current user.
    --single-select-options: list<string@none>  # Options for SINGLE_SELECT data type
    --template(-t): string@none  # Format JSON output using a Go template; see "gh help formatting"
    --help  # Show help for command
]

export extern "gh project field-delete" [
    --format: string@[json]  # Output format: {json}
    --id: string@none  # ID of the field to delete
    --jq(-q): string@none  # Filter JSON output using a jq expression
    --template(-t): string@none  # Format JSON output using a Go template; see "gh help formatting"
    --help  # Show help for command
]

export extern "gh project field-list" [
    project?: oneof<int, string>@gh-owner-projects.number  # Project number
    --format: string@[json]  # Output format: {json}
    --jq(-q): string@none  # Filter JSON output using a jq expression
    --limit(-L): string@none  # Maximum number of fields to fetch (default 30)
    --owner: string@gh-owners.owner  # Login of the owner. Use "@me" for the current user.
    --template(-t): string@none  # Format JSON output using a Go template; see "gh help formatting"
    --help  # Show help for command
]

export extern "gh project item-add" [
    project?: oneof<int, string>@gh-owner-projects.number  # Project number
    --format: string@[json]  # Output format: {json}
    --jq(-q): string@none  # Filter JSON output using a jq expression
    --owner: string@gh-owners.owner  # Login of the owner. Use "@me" for the current user.
    --template(-t): string@none  # Format JSON output using a Go template; see "gh help formatting"
    --url: string@none  # URL of the issue or pull request to add to the project
    --help  # Show help for command
]

export extern "gh project item-archive" [
    project?: oneof<int, string>@gh-owner-projects.number  # Project number
    --format: string@[json]  # Output format: {json}
    --id: string@none  # ID of the item to archive
    --jq(-q): string@none  # Filter JSON output using a jq expression
    --owner: string@gh-owners.owner  # Login of the owner. Use "@me" for the current user.
    --template(-t): string@none  # Format JSON output using a Go template; see "gh help formatting"
    --undo  # Unarchive an item
    --help  # Show help for command
]

export extern "gh project item-create" [
    project?: oneof<int, string>@gh-owner-projects.number  # Project number
    --body: string@none  # Body for the draft issue
    --format: string@[json]  # Output format: {json}
    --jq(-q): string@none  # Filter JSON output using a jq expression
    --owner: string@gh-owners.owner  # Login of the owner. Use "@me" for the current user.
    --template(-t): string@none  # Format JSON output using a Go template; see "gh help formatting"
    --title: string@none  # Title for the draft issue
    --help  # Show help for command
]

export extern "gh project item-delete" [
    project?: oneof<int, string>@gh-owner-projects.number  # Project number
    --format: string@[json]  # Output format: {json}
    --id: string@none  # ID of the item to delete
    --jq(-q): string@none  # Filter JSON output using a jq expression
    --owner: string@gh-owners.owner  # Login of the owner. Use "@me" for the current user.
    --template(-t): string@none  # Format JSON output using a Go template; see "gh help formatting"
    --help  # Show help for command
]

export extern "gh project item-edit" [
    project?: oneof<int, string>@gh-owner-projects.number  # Project number
    --body: string@none  # Body of the draft issue item
    --clear  # Remove field value
    --date: string@none  # Date value for the field (YYYY-MM-DD)
    --field: string@none  # Name of the field to update
    --field-id: string@none  # ID of the field to update
    --format: string@[json]  # Output format: {json}
    --id: string@none  # ID of the item to edit
    --iteration-id: string@none  # ID of the iteration value to set on the field
    --jq(-q): string@none  # Filter JSON output using a jq expression
    --number: string@none  # Number value for the field
    --owner: string@gh-owners.owner  # Login of the owner. Use "@me" for the current user.
    --project-id: string@none  # ID of the project to which the field belongs to
    --single-select-option-id: string@none  # ID of the single select option value to set on the field
    --template(-t): string@none  # Format JSON output using a Go template; see "gh help formatting"
    --text: string@none  # Text value for the field
    --title: string@none  # Title of the draft issue item
    --url: string@none  # URL of the issue or pull request whose project item to edit
    --value: string@none  # Value to set on the field named by --field
    --help  # Show help for command
]

export extern "gh project item-list" [
    project?: oneof<int, string>@gh-owner-projects.number  # Project number
    --field: string@none  # Name of a field to show as an extra column
    --field-id: string@none  # ID of a field to show as an extra column
    --format: string@[json]  # Output format: {json}
    --jq(-q): string@none  # Filter JSON output using a jq expression
    --limit(-L): string@none  # Maximum number of items to fetch (default 30)
    --owner: string@gh-owners.owner  # Login of the owner. Use "@me" for the current user
    --query: string@none  # Filter items using the Projects filter syntax, e.g. "assignee:octocat -status:Done"
    --template(-t): string@none  # Format JSON output using a Go template; see "gh help formatting"
    --help  # Show help for command
]

export extern "gh project link" [
    project?: oneof<int, string>@gh-owner-projects.number  # Project number
    --owner: string@gh-owners.owner  # Login of the owner. Use "@me" for the current user.
    --repo(-R): string@gh-repos.full_name  # The repository to be linked to this project
    --team(-T): string@none  # The team to be linked to this project
    --help  # Show help for command
]

@alias [ls]
export extern "gh project list" [
    --closed  # Include closed projects
    --format: string@[json]  # Output format: {json}
    --jq(-q): string@none  # Filter JSON output using a jq expression
    --limit(-L): string@none  # Maximum number of projects to fetch (default 30)
    --owner: string@gh-owners.owner  # Login of the owner
    --template(-t): string@none  # Format JSON output using a Go template; see "gh help formatting"
    --web(-w)  # Open projects list in the browser
    --help  # Show help for command
]

export extern "gh project mark-template" [
    project?: oneof<int, string>@gh-owner-projects.number  # Project number
    --format: string@[json]  # Output format: {json}
    --jq(-q): string@none  # Filter JSON output using a jq expression
    --owner: string@gh-owners.owner  # Login of the org owner.
    --template(-t): string@none  # Format JSON output using a Go template; see "gh help formatting"
    --undo  # Unmark the project as a template.
    --help  # Show help for command
]

export extern "gh project unlink" [
    project?: oneof<int, string>@gh-owner-projects.number  # Project number
    --owner: string@gh-owners.owner  # Login of the owner. Use "@me" for the current user.
    --repo(-R): string@gh-repos.full_name  # The repository to be unlinked from this project
    --team(-T): string@none  # The team to be unlinked from this project
    --help  # Show help for command
]

export extern "gh project view" [
    project?: oneof<int, string>@gh-owner-projects.number  # Project number
    --format: string@[json]  # Output format: {json}
    --jq(-q): string@none  # Filter JSON output using a jq expression
    --owner: string@gh-owners.owner  # Login of the owner. Use "@me" for the current user.
    --template(-t): string@none  # Format JSON output using a Go template; see "gh help formatting"
    --web(-w)  # Open a project in the browser
    --help  # Show help for command
]

export extern "gh release delete-asset" [
    tag?: string@gh-releases.tag  # Release tag
    asset?: string@gh-release-assets.asset  # Asset name
    --repo(-R): string@gh-repos.full_name  # Select another repository using the [HOST/]OWNER/REPO format
    --yes(-y)  # Skip the confirmation prompt
    --help  # Show help for command
]

export extern "gh release edit" [
    tag?: string@gh-releases.tag  # Release tag
    --discussion-category: string@none  # Start a discussion in the specified category when publishing a draft
    --draft[=]: bool  # Save the release as a draft (--draft=false publishes it)
    --latest[=]: bool  # Mark the release as "Latest" (--latest=false: not latest)
    --notes(-n): string@none  # Release notes
    --notes-file(-F): path  # Read release notes from file (use "-" to read from standard input)
    --prerelease[=]: bool  # Mark the release as a prerelease (--prerelease=false: a full release)
    --repo(-R): string@gh-repos.full_name  # Select another repository using the [HOST/]OWNER/REPO format
    --tag: string@none  # The name of the tag
    --target: string@gh-branches.branch  # Target branch or full commit SHA (default [main branch])
    --title(-t): string@none  # Release title
    --verify-tag  # Abort in case the git tag doesn't already exist in the remote repository
    --help  # Show help for command
]

export extern "gh release verify" [
    tag?: string@gh-releases.tag  # Release tag
    --format: string@[json]  # Output format: {json}
    --jq(-q): string@none  # Filter JSON output using a jq expression
    --repo(-R): string@gh-repos.full_name  # Select another repository using the [HOST/]OWNER/REPO format
    --template(-t): string@none  # Format JSON output using a Go template; see "gh help formatting"
    --help  # Show help for command
]

export extern "gh release verify-asset" [
    tag?: string@gh-releases.tag  # Release tag
    file?: path  # File
    --format: string@[json]  # Output format: {json}
    --jq(-q): string@none  # Filter JSON output using a jq expression
    --repo(-R): string@gh-repos.full_name  # Select another repository using the [HOST/]OWNER/REPO format
    --template(-t): string@none  # Format JSON output using a Go template; see "gh help formatting"
    --help  # Show help for command
]

export extern "gh repo archive" [
    repo?: string@gh-repos.full_name  # Repository as [HOST/]OWNER/REPO
    --yes(-y)  # Skip the confirmation prompt
    --help  # Show help for command
]

export extern "gh repo autolink" [
    --repo(-R): string@gh-repos.full_name  # Select another repository using the [HOST/]OWNER/REPO format
    --help  # Show help for command
]

@alias [new]
export extern "gh repo autolink create" [
    --numeric(-n)  # Mark autolink as numeric
    --repo(-R): string@gh-repos.full_name  # Select another repository using the [HOST/]OWNER/REPO format
    --help  # Show help for command
]

export extern "gh repo autolink delete" [
    autolink?: oneof<int, string>@gh-autolinks.autolink  # Autolink ID
    --repo(-R): string@gh-repos.full_name  # Select another repository using the [HOST/]OWNER/REPO format
    --yes  # Confirm deletion without prompting
    --help  # Show help for command
]

@alias [ls]
export extern "gh repo autolink list" [
    --jq(-q): string@none  # Filter JSON output using a jq expression
    --json: list<string@gh-json-repo-autolink-list>  # Output JSON with the specified fields
    --repo(-R): string@gh-repos.full_name  # Select another repository using the [HOST/]OWNER/REPO format
    --template(-t): string@none  # Format JSON output using a Go template; see "gh help formatting"
    --web(-w)  # List autolink references in the web browser
    --help  # Show help for command
]

export extern "gh repo autolink view" [
    autolink?: oneof<int, string>@gh-autolinks.autolink  # Autolink ID
    --jq(-q): string@none  # Filter JSON output using a jq expression
    --json: list<string@gh-json-repo-autolink-view>  # Output JSON with the specified fields
    --repo(-R): string@gh-repos.full_name  # Select another repository using the [HOST/]OWNER/REPO format
    --template(-t): string@none  # Format JSON output using a Go template; see "gh help formatting"
    --help  # Show help for command
]

export extern "gh repo deploy-key" [
    --repo(-R): string@gh-repos.full_name  # Select another repository using the [HOST/]OWNER/REPO format
    --help  # Show help for command
]

export extern "gh repo deploy-key add" [
    file?: path  # File
    --allow-write(-w)  # Allow write access for the key
    --repo(-R): string@gh-repos.full_name  # Select another repository using the [HOST/]OWNER/REPO format
    --title(-t): string@none  # Title of the new key
    --help  # Show help for command
]

export extern "gh repo deploy-key delete" [
    deploy-key?: oneof<int, string>@gh-deploy-keys.deploy-key  # Deploy key ID
    --repo(-R): string@gh-repos.full_name  # Select another repository using the [HOST/]OWNER/REPO format
    --help  # Show help for command
]

@alias [ls]
export extern "gh repo deploy-key list" [
    --jq(-q): string@none  # Filter JSON output using a jq expression
    --json: list<string@gh-json-repo-deploy-key-list>  # Output JSON with the specified fields
    --repo(-R): string@gh-repos.full_name  # Select another repository using the [HOST/]OWNER/REPO format
    --template(-t): string@none  # Format JSON output using a Go template; see "gh help formatting"
    --help  # Show help for command
]

export extern "gh repo gitignore" [
    --help  # Show help for command
]

@alias [ls]
export extern "gh repo gitignore list" [
    --help  # Show help for command
]

export extern "gh repo gitignore view" [
    gitignore?: string@gh-gitignores.gitignore  # Gitignore template
    --help  # Show help for command
]

export extern "gh repo license" [
    --help  # Show help for command
]

@alias [ls]
export extern "gh repo license list" [
    --help  # Show help for command
]

export extern "gh repo license view" [
    license?: string@gh-licenses.license  # License key
    --web(-w)  # Open https://choosealicense.com/ in the browser
    --help  # Show help for command
]

export extern "gh repo read-dir" [
    --jq(-q): string@none  # Filter JSON output using a jq expression
    --json: list<string@gh-json-repo-read-dir>  # Output JSON with the specified fields
    --ref: string@gh-branches.branch  # The branch, tag, or commit to list from
    --repo(-R): string@gh-repos.full_name  # Select another repository using the [HOST/]OWNER/REPO format
    --template(-t): string@none  # Format JSON output using a Go template; see "gh help formatting"
    --help  # Show help for command
]

export extern "gh repo read-file" [
    --allow-escape-sequences  # Allow printing terminal escape sequences
    --clobber  # Overwrite the output path if it already exists
    --jq(-q): string@none  # Filter JSON output using a jq expression
    --json: list<string@gh-json-repo-read-file>  # Output JSON with the specified fields
    --output(-o): path  # Write the file to a path instead of stdout
    --ref: string@gh-branches.branch  # The branch, tag, or commit to read from
    --repo(-R): string@gh-repos.full_name  # Select another repository using the [HOST/]OWNER/REPO format
    --template(-t): string@none  # Format JSON output using a Go template; see "gh help formatting"
    --help  # Show help for command
]

export extern "gh repo rename" [
    --repo(-R): string@gh-repos.full_name  # Select another repository using the [HOST/]OWNER/REPO format
    --yes(-y)  # Skip the confirmation prompt
    --help  # Show help for command
]

export extern "gh repo set-default" [
    repo?: string@gh-repos.full_name  # Repository as [HOST/]OWNER/REPO
    --unset(-u)  # Unset the current default repository
    --view(-v)  # View the current default repository
    --help  # Show help for command
]

export extern "gh repo unarchive" [
    repo?: string@gh-repos.full_name  # Repository as [HOST/]OWNER/REPO
    --yes(-y)  # Skip the confirmation prompt
    --help  # Show help for command
]

export extern "gh ruleset check" [
    branch?: string@gh-branches.branch  # Branch
    --default  # Check rules on default branch
    --repo(-R): string@gh-repos.full_name  # Select another repository using the [HOST/]OWNER/REPO format
    --web(-w)  # Open the branch rules page in a web browser
    --help  # Show help for command
]

@alias [ls]
export extern "gh ruleset list" [
    --limit(-L): string@none  # Maximum number of rulesets to list (default 30)
    --org(-o): string@gh-orgs.org  # List organization-wide rulesets for the provided organization
    --parents(-p)  # Whether to include rulesets configured at higher levels that also apply (default true)
    --repo(-R): string@gh-repos.full_name  # Select another repository using the [HOST/]OWNER/REPO format
    --web(-w)  # Open the list of rulesets in the web browser
    --help  # Show help for command
]

export extern "gh ruleset view" [
    ruleset?: oneof<int, string>@gh-rulesets.ruleset  # Ruleset ID
    --org(-o): string@gh-orgs.org  # Organization name if the provided ID is an organization-level ruleset
    --parents(-p)  # Whether to include rulesets configured at higher levels that also apply (default true)
    --repo(-R): string@gh-repos.full_name  # Select another repository using the [HOST/]OWNER/REPO format
    --web(-w)  # Open the ruleset in the browser
    --help  # Show help for command
]

export extern "gh run delete" [
    run?: oneof<int, string>@gh-runs.run  # Workflow run ID
    --repo(-R): string@gh-repos.full_name  # Select another repository using the [HOST/]OWNER/REPO format
    --help  # Show help for command
]

@alias [remove]
export extern "gh secret delete" [
    secret?: string@gh-secrets.secret  # Secret name
    --app(-a): string@[actions agents codespaces dependabot]  # Delete a secret for a specific application: {actions|agents|codespaces|dependabot}
    --env(-e): string@gh-environments.environment  # Delete a secret for an environment
    --org(-o): string@gh-orgs.org  # Delete a secret for an organization
    --repo(-R): string@gh-repos.full_name  # Select another repository using the [HOST/]OWNER/REPO format
    --user(-u)  # Delete a secret for your user
    --help  # Show help for command
]

export extern "gh skill" [
    --help  # Show help for command
]

@alias [add]
export extern "gh skill install" [
    --agent: string@none  # Target agent (see supported values above)
    --all  # Install all skills without prompting for skill selection
    --allow-hidden-dirs  # Include skills in hidden directories (e.g. .claude/skills/, .agents/skills/)
    --dir: string@none  # Install to a custom directory (overrides --agent and --scope)
    --force(-f)  # Overwrite existing skills without prompting
    --from-local  # Treat the argument as a local directory path instead of a repository
    --pin: string@none  # Pin to a specific git tag or commit SHA
    --scope: string@[project user]  # Installation scope: {project|user} (default "project")
    --upstream  # Install from the upstream source when a re-published skill is detected
    --help  # Show help for command
]

@alias [ls]
export extern "gh skill list" [
    --agent: string@[github-copilot claude-code cursor codex gemini-cli antigravity antigravity-cli antigravity2.0 adal amp augment bob cline codebuddy command-code continue cortex crush deepagents devin droid firebender goose grok iflow-cli junie kilo kimi-cli kiro-cli kode mcpjam mistral-vibe mux neovate openclaw opencode openhands pi pochi qoder qwen-code replit roo trae trae-cn universal warp zencoder]  # Filter by target agent: {github-copilot|claude-code|cursor|codex|gemini-cli|antigravity|antigravity-cli|antigravity2.0|adal|amp|augment|bob|cline|codebuddy|command-code|continue|cortex|crush|deepagents|devin|droid|firebender|goose|grok|iflow-cli|junie|kilo|kimi-cli|kiro-cli|kode|mcpjam|mistral-vibe|mux|neovate|openclaw|opencode|openhands|pi|pochi|qoder|qwen-code|replit|roo|trae|trae-cn|universal|warp|zencoder}
    --dir: string@none  # Scan a custom directory for installed skills
    --jq(-q): string@none  # Filter JSON output using a jq expression
    --json: list<string@gh-json-skill-list>  # Output JSON with the specified fields
    --scope: string@[project user]  # Filter by installation scope: {project|user}
    --template(-t): string@none  # Format JSON output using a Go template; see "gh help formatting"
    --help  # Show help for command
]

@alias [show]
export extern "gh skill preview" [
    --allow-hidden-dirs  # Include skills in hidden directories (e.g. .claude/skills/, .agents/skills/)
    --help  # Show help for command
]

export extern "gh skill publish" [
    file?: path  # File
    --dry-run  # Validate without publishing
    --fix  # Auto-fix issues where possible without publishing (e.g. strip install metadata)
    --tag: string@none  # Version tag for the release (e.g. v1.0.0)
    --help  # Show help for command
]

export extern "gh skill search" [
    --jq(-q): string@none  # Filter JSON output using a jq expression
    --json: list<string@gh-json-skill-search>  # Output JSON with the specified fields
    --limit(-L): string@none  # Maximum number of results per page (default 15)
    --owner: string@gh-owners.owner  # Filter results to a specific GitHub user or organization
    --page: string@none  # Page number of results to fetch (default 1)
    --template(-t): string@none  # Format JSON output using a Go template; see "gh help formatting"
    --help  # Show help for command
]

export extern "gh skill update" [
    ...skill: string@gh-skills.skill  # Skill name
    --all  # Update all skills without prompting
    --dir: string@none  # Scan a custom directory for installed skills
    --dry-run  # Report available updates without modifying files
    --force  # Re-download even if already up to date
    --unpin  # Clear pinned version and include pinned skills in update
    --help  # Show help for command
]

export extern "gh ssh-key add" [
    file?: path  # File
    --title(-t): string@none  # Title for the new key
    --type: string@[authentication signing]  # Type of the ssh key: {authentication|signing} (default "authentication")
    --help  # Show help for command
]

export extern "gh ssh-key delete" [
    ssh-key?: oneof<int, string>@gh-ssh-keys.ssh-key  # SSH key ID
    --yes(-y)  # Skip the confirmation prompt
    --help  # Show help for command
]

@alias [ls]
export extern "gh ssh-key list" [
    --help  # Show help for command
]


@example "Show those of another pull request" { gh pr view inlined-comments 1105 nushell/nu_scripts }
export def "gh pr view inlined-comments" [
    pr?: int
    repo?: string  # e.g. nushell/nu_scripts
] {
    let pr = if ($pr == null) { ^gh pr view --json number | from json | get number } else { $pr }
    let repo = if ($repo == null) {
        ^gh repo view --json name,owner | from json | select owner.login name | rename owner name
    } else {
        $repo | parse '{owner}/{name}' | get 0
    }

    ( (gh api
                -H "Accept: application/vnd.github+json"
                -H "X-GitHub-Api-Version: 2022-11-28"
                $"/repos/($repo.owner)/($repo.name)/pulls/($pr)/comments")
        | from json
        | select user.login body diff_hunk
        | rename user comment diff )
}

def "gh get stars" [
    end_cursor: string = ""  # endCursor from a previous query
    --first: int = 100  # returns the first n elements from the list
] {
    # https://docs.github.com/en/graphql/reference/objects#user
    ^gh api graphql -F $'first=($first)' -F $'endCursor=($end_cursor)' -f query='
        query($first: Int, $endCursor: String!){
            viewer {
                starredRepositories(first: $first, after: $endCursor, orderBy: {field: STARRED_AT, direction: DESC}) {
                    edges { node { url description } starredAt }
                    pageInfo { hasNextPage endCursor }
                }
            }
        }
    '
    | from json | select data.viewer.starredRepositories.edges data.viewer.starredRepositories.pageInfo
    | rename stars pageInfo
}

# Your starred repositories, oldest star first.
@example "List your starred repositories, most recent last" { gh my stars }
export def "gh my stars" [] {
    mut stars = []
    mut end_cursor = ""
    loop {
        let part = gh get stars $end_cursor
        $stars = $stars | append $part.stars
        if $part.pageInfo?.hasNextPage? == true {
            $end_cursor = $part.pageInfo.endCursor
        } else {
            break
        }
    }
    $stars | flatten | update cells { $in | into datetime } starredAt | sort-by starredAt
}
