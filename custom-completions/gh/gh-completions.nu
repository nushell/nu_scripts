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
    %ls $dir | where type in [dir symlink] | get name | path basename | where $it starts-with 'gh-' | str replace 'gh-' ''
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
    %ls $dir | where type == 'file' | get name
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
const GH_ME = {
    "@me": "The authenticated user"
}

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

# The configuration keys that `gh config --help` lists, and what each one is.
def gh-config-rows []: nothing -> table<key: string, description: string> {
    let result = try { with-env $GH_QUIET_ENV { '' | ^gh config --help | complete } } catch { return [] }
    $result.stdout | lines | parse -r '^- `(?<key>[^`]+)`: (?<description>.*)$'
}

# The configuration keys, in the order `gh config --help` lists them.
@refresh once
def gh-config-keys []: nothing -> record<options: record, completions: table<key: string, description: string>> {
    {options: {sort: false}, completions: (gh-config-rows)}
}

# The values of each configuration key, in the order `gh config --help` lists them (`{https | ssh}`);
# `key` narrows them to the key on the line.
@refresh once
def gh-config-values []: nothing -> record<options: record, completions: table<value: string, key: string>> {
    let rows = gh-config-rows | each {|row|
        $row.description | parse -r '`\{(?<values>[^}]+)\}`' | get -o 0.values | default ''
        | split row '|' | str trim | where $it != '' | each {|value| {value: $value, key: $row.key} }
    } | flatten
    {options: {sort: false}, completions: $rows}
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

@refresh once
def gh-json-event-subscription []: nothing -> list<string> { gh-json-fields event subscription list }

# Event subscriptions of the signed-in account.
@refresh 30sec
def gh-event-subscriptions []: nothing -> table<subscription: string, description: string> {
    gh-json [event subscription list --limit 50 --json id,resourceUrl,eventTypes]
    | default []
    | each {|sub|
            let events = $sub.eventTypes? | default [] | str join ', '
            {subscription: ($sub.id | into string), description: $"($sub.resourceUrl? | default '') [($events)]"}
        }
}

# OAuth token scopes supported by `gh auth login` and `gh auth refresh`.
const GH_AUTH_SCOPES = [
    repo repo:status repo_deployment public_repo repo:invite security_events
    admin:repo_hook write:repo_hook read:repo_hook admin:org write:org read:org
    admin:public_key write:public_key read:public_key admin:org_hook gist notifications
    user read:user user:email user:follow project read:project delete_repo
    write:packages read:packages delete:packages admin:gpg_key write:gpg_key read:gpg_key
    codespace workflow admin:ssh_signing_key write:ssh_signing_key read:ssh_signing_key
    copilot audit_log read:audit_log admin:enterprise manage_runners:enterprise
    manage_billing:enterprise read:enterprise
]

# Target coding agents supported by `gh skill install` and `gh skill list`.
const GH_SKILL_AGENTS = [
    github-copilot claude-code cursor codex gemini-cli antigravity antigravity-cli
    antigravity2.0 adal amp augment bob cline codebuddy command-code continue cortex
    crush deepagents devin droid firebender goose grok iflow-cli junie kilo kimi-cli
    kiro-cli kode mcpjam mistral-vibe mux neovate openclaw opencode openhands pi pochi
    qoder qwen-code replit roo trae trae-cn universal warp zencoder
]

# Event types supported by `gh event listen` and `gh event subscription create`.
const GH_EVENT_TYPES = {
    "com.github.pull_request.review.submitted.v1": "Pull request review submitted"
    "com.github.pull_request.state.changed.v1": "Pull request state changed"
    "com.github.pull_request.head.changed.v1": "Pull request head branch changed"
    "com.github.pull_request.merge_conflict.v1": "Pull request has a merge conflict"
    "com.github.pull_request.check_suite.status.changed.v1": "Check suite on head commit completed"
}

# Common HTTP request headers for `gh api -H`.
const GH_HTTP_HEADERS = {
    Accept: "Response media type"
    Authorization: "Authentication credentials"
    Cache-Control: "Caching directives"
    Content-Type: "Request body media type"
    If-Modified-Since: "Conditional GET timestamp"
    If-None-Match: "Conditional GET ETag"
    User-Agent: "Client user agent string"
    X-GitHub-Api-Version: "GitHub REST API version"
}

# Well-known header values for `gh api -H`, narrowed by header `name`.
const GH_HTTP_HEADER_VALUES = [
    [name value description];
    [Accept "application/vnd.github+json" "Default GitHub JSON media type"]
    [Accept "application/vnd.github.raw+json" "Raw file content or body"]
    [Accept "application/vnd.github.diff" "Diff format"]
    [Accept "application/vnd.github.patch" "Patch format"]
    [Accept "application/vnd.github.html+json" "Rendered HTML body"]
    [Cache-Control "no-cache" "Revalidate cached response"]
    [Cache-Control "max-age=0" "Require fresh response"]
    [Content-Type "application/json" "JSON request body"]
    [Content-Type "application/x-www-form-urlencoded" "Form-encoded body"]
    [X-GitHub-Api-Version "2022-11-28" "GitHub REST API 2022-11-28"]
]

# --- Routes ---------------------------------------------------------------------------------------

# gh help: the commands and help topics, and each command''s subcommands (narrowed by `command`).
const GH_HELP_TOPICS = {
    agent-task: "Work with agent tasks (preview)"
    alias: "Create command shortcuts"
    api: "Make an authenticated GitHub API request"
    attestation: "Work with artifact attestations"
    auth: "Authenticate gh and git with GitHub"
    browse: "Open repositories, issues, pull requests, and more in the browser"
    cache: "Manage GitHub Actions caches"
    codespace: "Connect to and manage codespaces"
    completion: "Generate shell completion scripts"
    config: "Manage configuration for gh"
    copilot: "Run the GitHub Copilot CLI (preview)"
    discussion: "Work with GitHub Discussions (preview)"
    event: "Listen to GitHub events (preview)"
    extension: "Manage gh extensions"
    gist: "Manage gists"
    gpg-key: "Manage GPG keys"
    issue: "Manage issues"
    label: "Manage labels"
    licenses: "View third-party license information"
    org: "Manage organizations"
    pr: "Manage pull requests"
    preview: "Execute previews for gh features"
    project: "Work with GitHub Projects."
    release: "Manage releases"
    repo: "Manage repositories"
    ruleset: "View info about repo rulesets"
    run: "View details about workflow runs"
    search: "Search for repositories, issues, and pull requests"
    secret: "Manage GitHub secrets"
    skill: "Install and manage agent skills (preview)"
    ssh-key: "Manage SSH keys"
    status: "Print information about relevant issues, pull requests, and notifications across repositories"
    variable: "Manage GitHub Actions variables"
    workflow: "View details about GitHub Actions workflows"
    accessibility: "Learn about GitHub CLI's accessibility experiences"
    actions: "Learn about working with GitHub Actions"
    environment: "Environment variables that can be used with gh"
    exit-codes: "Exit codes used by gh"
    formatting: "Formatting options for JSON data exported from gh"
    mintty: "Information about using gh with MinTTY"
    reference: "A comprehensive reference of all gh commands"
    telemetry: "Information about telemetry in gh"
}
const GH_HELP_SUBCOMMANDS = [[command subcommand description]; ["agent-task" "create" "Create an agent task (preview)"] ["agent-task" "list" "List agent tasks (preview)"] ["agent-task" "view" "View an agent task session (preview)"] ["alias" "delete" "Delete set aliases"] ["alias" "import" "Import aliases from a YAML file"] ["alias" "list" "List your aliases"] ["alias" "set" "Create a shortcut for a gh command"] ["attestation" "download" "Download an artifact's attestations for offline use"] ["attestation" "trusted-root" "Output trusted_root.jsonl contents, likely for offline verification"] ["attestation" "verify" "Verify an artifact's integrity using attestations"] ["auth" "login" "Log in to a GitHub account"] ["auth" "logout" "Log out of a GitHub account"] ["auth" "refresh" "Refresh stored authentication credentials"] ["auth" "setup-git" "Setup git with GitHub CLI"] ["auth" "status" "Display active account and authentication state on each known GitHub host"] ["auth" "switch" "Switch active GitHub account"] ["auth" "token" "Print the authentication token gh uses for a hostname and account"] ["cache" "delete" "Delete GitHub Actions caches"] ["cache" "list" "List GitHub Actions caches"] ["codespace" "code" "Open a codespace in Visual Studio Code"] ["codespace" "cp" "Copy files between local and remote file systems"] ["codespace" "create" "Create a codespace"] ["codespace" "delete" "Delete codespaces"] ["codespace" "edit" "Edit a codespace"] ["codespace" "jupyter" "Open a codespace in JupyterLab"] ["codespace" "list" "List codespaces"] ["codespace" "logs" "Access codespace logs"] ["codespace" "ports" "List ports in a codespace"] ["codespace" "rebuild" "Rebuild a codespace"] ["codespace" "ssh" "SSH into a codespace"] ["codespace" "stop" "Stop a running codespace"] ["codespace" "view" "View details about a codespace"] ["config" "clear-cache" "Clear the cli cache"] ["config" "get" "Print the value of a given configuration key"] ["config" "list" "Print a list of configuration keys and values"] ["config" "set" "Update configuration with a value for the given key"] ["discussion" "comment" "Add, edit, or delete a comment or a reply on a discussion (preview)"] ["discussion" "create" "Create a new discussion (preview)"] ["discussion" "edit" "Edit a discussion (preview)"] ["discussion" "list" "List discussions in a repository (preview)"] ["discussion" "view" "View a discussion (preview)"] ["event" "listen" "Wait for events on a specific resource"] ["event" "subscription" "Manage event subscriptions (preview)"] ["extension" "browse" "Enter a UI for browsing, adding, and removing extensions"] ["extension" "create" "Create a new extension"] ["extension" "exec" "Execute an installed extension"] ["extension" "install" "Install a gh extension from a repository"] ["extension" "list" "List installed extension commands"] ["extension" "remove" "Remove an installed extension"] ["extension" "search" "Search extensions to the GitHub CLI"] ["extension" "upgrade" "Upgrade installed extensions"] ["gist" "clone" "Clone a gist locally"] ["gist" "create" "Create a new gist"] ["gist" "delete" "Delete a gist"] ["gist" "edit" "Edit one of your gists"] ["gist" "list" "List your gists"] ["gist" "rename" "Rename a file in a gist"] ["gist" "view" "View a gist"] ["gpg-key" "add" "Add a GPG key to your GitHub account"] ["gpg-key" "delete" "Delete a GPG key from your GitHub account"] ["gpg-key" "list" "Lists GPG keys in your GitHub account"] ["issue" "artifact" "Work with issue artifacts (preview)"] ["issue" "close" "Close issue"] ["issue" "comment" "Add a comment to an issue"] ["issue" "create" "Create a new issue"] ["issue" "delete" "Delete issue"] ["issue" "develop" "Manage linked branches for an issue"] ["issue" "edit" "Edit issues"] ["issue" "list" "List issues in a repository"] ["issue" "lock" "Lock issue conversation"] ["issue" "pin" "Pin an issue"] ["issue" "reopen" "Reopen issue"] ["issue" "status" "Show status of relevant issues"] ["issue" "transfer" "Transfer issue to another repository"] ["issue" "unlock" "Unlock issue conversation"] ["issue" "unpin" "Unpin an issue"] ["issue" "view" "View an issue"] ["label" "clone" "Clones labels from one repository to another"] ["label" "create" "Create a new label"] ["label" "delete" "Delete a label from a repository"] ["label" "edit" "Edit a label"] ["label" "list" "List labels in a repository"] ["org" "list" "List organizations for the authenticated user."] ["pr" "checkout" "Check out a pull request in git"] ["pr" "checks" "Show CI status for a single pull request"] ["pr" "close" "Close a pull request"] ["pr" "comment" "Add a comment to a pull request"] ["pr" "create" "Create a pull request"] ["pr" "diff" "View changes in a pull request"] ["pr" "edit" "Edit a pull request"] ["pr" "list" "List pull requests in a repository"] ["pr" "lock" "Lock pull request conversation"] ["pr" "merge" "Merge a pull request"] ["pr" "ready" "Mark a pull request as ready for review"] ["pr" "reopen" "Reopen a pull request"] ["pr" "revert" "Revert a pull request"] ["pr" "review" "Add a review to a pull request"] ["pr" "status" "Show status of relevant pull requests"] ["pr" "unlock" "Unlock pull request conversation"] ["pr" "update-branch" "Update a pull request branch"] ["pr" "view" "View a pull request"] ["preview" "prompter" "Execute a test program to preview the prompter"] ["project" "close" "Close a project"] ["project" "copy" "Copy a project"] ["project" "create" "Create a project"] ["project" "delete" "Delete a project"] ["project" "edit" "Edit a project"] ["project" "field-create" "Create a field in a project"] ["project" "field-delete" "Delete a field in a project"] ["project" "field-list" "List the fields in a project"] ["project" "item-add" "Add a pull request or an issue to a project"] ["project" "item-archive" "Archive an item in a project"] ["project" "item-create" "Create a draft issue item in a project"] ["project" "item-delete" "Delete an item from a project by ID"] ["project" "item-edit" "Edit an item in a project"] ["project" "item-list" "List the items in a project"] ["project" "link" "Link a project to a repository or a team"] ["project" "list" "List the projects for an owner"] ["project" "mark-template" "Mark a project as a template"] ["project" "unlink" "Unlink a project from a repository or a team"] ["project" "view" "View a project"] ["release" "create" "Create a new release"] ["release" "delete" "Delete a release"] ["release" "delete-asset" "Delete an asset from a release"] ["release" "download" "Download release assets"] ["release" "edit" "Edit a release"] ["release" "list" "List releases in a repository"] ["release" "upload" "Upload assets to a release"] ["release" "verify" "Verify the attestation for a release"] ["release" "verify-asset" "Verify that a given asset originated from a release"] ["release" "view" "View information about a release"] ["repo" "archive" "Archive a repository"] ["repo" "autolink" "Manage autolink references"] ["repo" "clone" "Clone a repository locally"] ["repo" "create" "Create a new repository"] ["repo" "delete" "Delete a repository"] ["repo" "deploy-key" "Manage deploy keys in a repository"] ["repo" "edit" "Edit repository settings"] ["repo" "fork" "Create a fork of a repository"] ["repo" "gitignore" "List and view available repository gitignore templates"] ["repo" "license" "Explore repository licenses"] ["repo" "list" "List repositories owned by user or organization"] ["repo" "read-dir" "List a directory in a repository (preview)"] ["repo" "read-file" "Read a file from a repository (preview)"] ["repo" "rename" "Rename a repository"] ["repo" "set-default" "Configure default repository for this directory"] ["repo" "sync" "Sync a repository"] ["repo" "unarchive" "Unarchive a repository"] ["repo" "view" "View a repository"] ["ruleset" "check" "View rules that would apply to a given branch"] ["ruleset" "list" "List rulesets for a repository or organization"] ["ruleset" "view" "View information about a ruleset"] ["run" "cancel" "Cancel a workflow run"] ["run" "delete" "Delete a workflow run"] ["run" "download" "Download artifacts generated by a workflow run"] ["run" "list" "List recent workflow runs"] ["run" "rerun" "Rerun a run"] ["run" "view" "View a summary of a workflow run"] ["run" "watch" "Watch a run until it completes, showing its progress"] ["search" "code" "Search within code"] ["search" "commits" "Search for commits"] ["search" "issues" "Search for issues"] ["search" "prs" "Search for pull requests"] ["search" "repos" "Search for repositories"] ["secret" "delete" "Delete secrets"] ["secret" "list" "List secrets"] ["secret" "set" "Create or update secrets"] ["skill" "install" "Install agent skills from a GitHub repository (preview)"] ["skill" "list" "List installed skills (preview)"] ["skill" "preview" "Preview a skill from a GitHub repository (preview)"] ["skill" "publish" "Validate and publish skills to a GitHub repository (preview)"] ["skill" "search" "Search for skills across GitHub (preview)"] ["skill" "update" "Update installed skills to their latest versions (preview)"] ["ssh-key" "add" "Add an SSH key to your GitHub account"] ["ssh-key" "delete" "Delete an SSH key from your GitHub account"] ["ssh-key" "list" "Lists SSH keys in your GitHub account"] ["variable" "delete" "Delete variables"] ["variable" "get" "Get variables"] ["variable" "list" "List variables"] ["variable" "set" "Create or update variables"] ["workflow" "disable" "Disable a workflow"] ["workflow" "enable" "Enable a workflow"] ["workflow" "list" "List workflows"] ["workflow" "run" "Run a workflow by creating a workflow_dispatch event"] ["workflow" "view" "View the summary of a workflow"]]
# `gh api`: common endpoints; `{owner}` and `{repo}` stand for the current repository.
const GH_API_ENDPOINTS = {
    graphql: "GraphQL API"
    user: "The authenticated user"
    "user/repos": "Repositories of the authenticated user"
    "user/orgs": "Organizations of the authenticated user"
    notifications: "Notifications of the authenticated user"
    rate_limit: "Rate limit status"
    "repos/{owner}/{repo}": "The current repository"
    "repos/{owner}/{repo}/branches": "Branches"
    "repos/{owner}/{repo}/commits": "Commits"
    "repos/{owner}/{repo}/contents": "Contents"
    "repos/{owner}/{repo}/contributors": "Contributors"
    "repos/{owner}/{repo}/issues": "Issues"
    "repos/{owner}/{repo}/issues/comments": "Issue comments"
    "repos/{owner}/{repo}/labels": "Labels"
    "repos/{owner}/{repo}/milestones": "Milestones"
    "repos/{owner}/{repo}/pulls": "Pull requests"
    "repos/{owner}/{repo}/pulls/comments": "Pull request review comments"
    "repos/{owner}/{repo}/releases": "Releases"
    "repos/{owner}/{repo}/releases/latest": "Latest release"
    "repos/{owner}/{repo}/tags": "Tags"
    "repos/{owner}/{repo}/actions/runs": "Workflow runs"
    "repos/{owner}/{repo}/actions/workflows": "Workflows"
    "repos/{owner}/{repo}/actions/artifacts": "Artifacts"
    "repos/{owner}/{repo}/actions/caches": "Actions caches"
    "repos/{owner}/{repo}/actions/secrets": "Actions secrets"
    "repos/{owner}/{repo}/actions/variables": "Actions variables"
    "repos/{owner}/{repo}/collaborators": "Collaborators"
    "repos/{owner}/{repo}/deployments": "Deployments"
    "repos/{owner}/{repo}/environments": "Environments"
    "repos/{owner}/{repo}/forks": "Forks"
    "repos/{owner}/{repo}/hooks": "Webhooks"
    "repos/{owner}/{repo}/rulesets": "Rulesets"
    "repos/{owner}/{repo}/stargazers": "Stargazers"
    "repos/{owner}/{repo}/topics": "Topics"
    "search/code": "Search code"
    "search/commits": "Search commits"
    "search/issues": "Search issues and pull requests"
    "search/repositories": "Search repositories"
    "search/users": "Search users"
}

# API raw string parameter (`key=value`)
type gh-api-raw-field = [key: string "=" value: text]

# API typed parameter (`key=value` or `key=@file`)
type gh-api-magic-field = [key: string "=" ("@" file: path | value: text)]

# HTTP request header (`Name: value`)
type gh-http-header = [name: string@$GH_HTTP_HEADERS ":" (" ")* value: string@$GH_HTTP_HEADER_VALUES.value]

# Codespace port visibility (`port:public|private|org`)
type gh-port-visibility = [port: int ":" visibility: string@[public private org]]

# Codespace port forwarding pair (`remote:local`)
type gh-port-pair = [remote: int ":" local: int]

# Media attachment (`file` or `file#alt`)
type gh-attachment = [file: path ("#" alt: text)?]

# Release asset upload (`file` or `file#label`)
type gh-release-asset-upload = [file: path ("#" label: text)?]

# Target repository selection options
type gh-repo-opts = (
    --repo(-R): string@gh-repos.full_name  # Target repository ([HOST/]OWNER/REPO)
    --help  # Show help for command
)

# JSON format, jq filter, and Go template output options
type gh-format-json-opts = (
    --format: string@[json]  # Output format
    --jq(-q): string  # Filter JSON output with a jq expression
    --template(-t): string  # Format JSON output with a Go template
    --help  # Show help for command
)

# Codespace target selection options
type gh-codespace-select-opts = (
    --codespace(-c): string@gh-codespaces.codespace  # Name of the codespace
    --repo(-R): string@gh-repos.full_name  # Filter codespaces by repository (OWNER/REPO)
    --repo-owner: string@gh-owners.owner  # Filter codespaces by repository owner
    --help  # Show help for command
)

# Shared issue and pull request search filter options
type gh-search-issue-pr-opts = (
    --app: string  # Filter by GitHub App author
    --archived[=]: string@["true" "false"]  # Filter by repository archived state
    --assignee: string@gh-users.login  # Filter by assignee
    --author: string@gh-users.login  # Filter by author
    --closed: string  # Filter on closed at date
    --commenter: string@$GH_ME  # Filter based on comments by user
    --comments: string  # Filter on number of comments
    --created: string  # Filter based on created at date
    --interactions: string  # Filter on reactions and comments count
    --involves: string@$GH_ME  # Filter based on involvement of user
    --jq(-q): string  # Filter JSON output with a jq expression
    --label*: list<string@gh-labels.label>  # Filter on label
    --language: string  # Filter based on the coding language
    --limit(-L): int  # Maximum number of results to fetch (default 30)
    --locked  # Filter on locked conversation status
    --match*: list<string@[title body comments]>  # Restrict search to specific issue fields
    --mentions: string@$GH_ME  # Filter based on user mentions
    --milestone: string@gh-milestones.milestone  # Filter by milestone title
    --no-assignee  # Filter on missing assignee
    --no-label  # Filter on missing label
    --no-milestone  # Filter on missing milestone
    --no-project  # Filter on missing project
    --order: string@[asc desc]  # Order of results returned
    --owner*: list<string@gh-owners.owner>  # Filter on repository owner
    --project: string  # Filter on project board owner/number
    --reactions: string  # Filter on number of reactions
    --repo(-R)*: list<string@gh-repos.full_name>  # Filter on repository (OWNER/REPO)
    --state: string@[open closed]  # Filter based on state
    --team-mentions: string  # Filter based on team mentions
    --template(-t): string  # Format JSON output with a Go template
    --updated: string  # Filter on last updated at date
    --visibility*: list<string@[public private internal]>  # Filter by repository visibility
    --web(-w)  # Open the search query in the web browser
    --help  # Show help for command
)

# JSON jq filter and Go template formatting options
type gh-jq-template-opts = (
    --jq(-q): string  # Filter JSON output with a jq expression
    --template(-t): string  # Format JSON output with a Go template
)

# --help / --version instead of a command.
@expand gh-aliases
@example "Open the GitHub Accessibility site in your browser" "gh a11y -w"
@example "List the most recent agent tasks" "gh agent list"
@example "Create a new agent task for the current repository" 'gh agent create "<Improve_the_performance_of_the_data_processing_pipeline>"'
@example "Create a new agent task from a file" "gh agent create -F <path_to_file>"
@example "View details about a specific agent task" "gh agent view <session_id_pr_number_url_branch>"
@example "Show the log of a specific agent task" "gh agent view --log <session_id_pr_number_url_branch>"
@example "Download attestations for a local file associated with a specific repository" "gh at download <path_to_artifact_bin> -R <owner>/<repository>"
@example "Download attestations for an OCI container image associated with an organization" "gh at download oci://<image_uri> -o <organization_name>"
@example "Verify a local artifact online against attestations from a specific repository" "gh at verify <path_to_artifact_bin> -R <owner>/<repository>"
@example "Verify an artifact, requiring it was signed by a specific reusable workflow for enhanced security" "gh at verify <path_to_artifact_bin> -o <organization_name> --signer-workflow <owner>/<repository>/<path_to_workflow_yml>"
@example "Verify an artifact and output the detailed verification results as JSON for use in policy engines" "gh at verify <path_to_artifact_bin> -o <organization_name> --format json"
@example "Perform a fully offline verification using a downloaded bundle and a custom trusted root file" "gh at verify <path_to_artifact_bin> -b <path_to_bundle_jsonl> --custom-trusted-root <path_to_trusted_root_jsonl>"
@example "Save the trusted root of signing certificates to a file for offline verification" "gh at trusted-root o> <path_to_trusted_root_jsonl>"
@example "Create a codespace in GitHub interactively" "gh cs create"
@example "List all available codespaces" "gh cs ls"
@example "Connect to a codespace via SSH interactively" "gh cs ssh"
@example "Transfer a specific file to a codespace interactively" "gh cs cp <path_to_source_file> remote:<path_to_remote_file>"
@example "List the ports of a codespace interactively" "gh cs ports"
@example "Display the logs from a codespace interactively" "gh cs logs"
@example "Delete a codespace interactively" "gh cs delete"
@example "Display help for a subcommand" "gh cs <code_cp_create_delete_edit> -h"
@example "Display help about environment variables that can be used with `gh`" "gh environment"
@example "Initialize a new GitHub CLI extension project in a directory of the same name" "gh ext create <extension_name>"
@example "Install an extension from a GitHub repository" "gh ext install <owner>/<repository>"
@example "List installed extensions" "gh ext ls"
@example "Upgrade a specific extension" "gh ext upgrade <extension_name>"
@example "Upgrade all extensions" "gh ext upgrade --all"
@example "Remove an extension" "gh ext remove <extension_name>"
@example "Display help about a subcommand" "gh ext <subcommand> -h"
@example "Display help about formatting JSON output from `gh` using `jq`" "gh formatting"
@example "Display help about using `gh` with MinTTY" "gh mintty"
@example "Check out a specific pull request locally" "gh co <pr_number_url_branch>"
@example "Display a markdown reference of all `gh` commands" "gh reference"
@example "List all rulesets for the current repository" "gh rs ls"
@example "List all rulesets for a specific organization" "gh rs ls -o <organization_name>"
@example "Check the rules that apply to the current branch" "gh rs check"
@example "Check the rules that apply to a specific branch in another repository" "gh rs check <branch_name> -R <owner>/<repository>"
@example "Interactively select and view a ruleset for the current repository" "gh rs view"
@example "View a specific ruleset by its ID" "gh rs view <ruleset_id>"
@example "View an organization-level ruleset by its ID" "gh rs view <ruleset_id> -o <organization_name>"
@example "Open the list of rulesets for a specific repository in the browser" "gh rs ls -R <owner>/<repository> -w"
@example "Run a random screensaver" "gh screensaver"
@example "Run a specific screensaver" "gh screensaver -s <fireworks_life_marquee_pipes_pollock_starfield>"
@example 'Run the "marquee" screensaver with a specific text and font' 'gh screensaver -s marquee -- --message="<message>" --font=<font_name>'
@example 'Run the "starfield" screensaver with a specific density and speed' "gh screensaver -s starfield -- --density <500> --speed <10>"
@example "List available screensavers" "gh screensaver -l"
@example "Search issues without a certain label (PowerShell)" 'gh --% search issues -- "<search_query> -label:<label_name>"'
@example "Set a secret from a file for the current repository" "open --raw <path_to_file> | gh secret set <name>"
@example "Generate a skyline STL file for the current year and authenticated user" "gh skyline"
@example "Generate a skyline for a specific user and year" "gh skyline -u <username> -y <year>"
@example "Generate a skyline for a range of years" "gh skyline -u <username> -y <first_year>-<last_year>"
@example "Generate a full skyline (from the user's join year to the current year)" "gh skyline -u <username> -f"
@example "Enable debug logging" "gh skyline -d"
@example "Generate a skyline and specify the output file path" "gh skyline -o <path_to_output_file_stl>"
@example "Open the GitHub profile for a specific user" "gh skyline -u <username> -w"
@example "Display help" "gh skyline -h"
@example "Start a new stack interactively (creates and checks out the first branch)" "gh stack init"
@example "Start a new stack specifying branches upfront" "gh stack init <branch_name1> <branch_name2>"
@example "Add a branch on top of the stack" "gh stack add <branch_name>"
@example "Push all branches to the default remote" "gh stack push"
@example "Push all branches to a specified remote" "gh stack push --remote <remote_name>"
@example "View the stack" "gh stack view"
@example "Open a stack of PRs" "gh stack submit"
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
    ...extension_arguments: string  # Arguments of an extension
    --repo(-R): string@gh-repos.full_name  # Target repository ([HOST/]OWNER/REPO)
]

@example "Display help for the `gh help` subcommand" "gh help -h"
@example "Display help about environment variables that can be used with `gh`" "gh help environment"
@example "Display help about formatting JSON output from `gh` using `jq`" "gh help formatting"
@example "Display help about using `gh` with MinTTY" "gh help mintty"
@example "Display help for a subcommand" "gh help <subcommand>"
@example "Display help for a subcommand action" "gh help <pr> <create>"
export extern "gh help" [
    command?: string@$GH_HELP_TOPICS  # Command or help topic
    subcommand?: string@$GH_HELP_SUBCOMMANDS.subcommand  # Subcommand of the command
    --help  # Show help for command
]

# --- gh pr ----------------------------------------------------------------------------------------

export extern "gh pr" [
    ...gh-repo-opts
]

@at-most-one [--jq --template]
@at-most-one [--web --json]
export extern "gh pr list(ls)" [
    --app: string  # Filter by GitHub App author
    --assignee(-a): string@gh-users.login  # Filter by assignee
    --author(-A): string@gh-users.login  # Filter by author
    --base(-B): string@gh-branches.branch  # Filter by base branch
    --draft(-d)  # Filter by draft state
    --head(-H): string@gh-branches.branch  # Filter by head branch
    ...gh-jq-template-opts
    --json: list<string@gh-json-pr-list>  # Output JSON with the specified fields
    --label(-l)*: list<string@gh-labels.label>  # Filter by label
    --limit(-L): int  # Maximum number of items to fetch (default 30)
    --search(-S): string  # Search pull requests with query
    --state(-s): string@[open closed merged all]  # Filter by state
    --web(-w)  # List pull requests in the web browser
    ...gh-repo-opts
]

@at-most-one [--jq --template]
@at-most-one [--web --json]
@at-most-one [--comments --json]
@example "View a specific pull request" "gh pr view <123>"
@example "Open the pull request in the default web browser" "gh pr view -w"
@example "Show comments in the terminal" "gh pr view <123> -c"
@example "View a pull request in the default web browser" "gh pr view -w <pr_number_url_branch>"
export extern "gh pr view" [
    pr?: int@gh-prs.pr | string  # Number, URL or branch of the pull request
    --comments(-c)  # View pull request comments
    ...gh-jq-template-opts
    --json: list<string@gh-json-pr-view>  # Output JSON with the specified fields
    --web(-w)  # Open a pull request in the browser
    ...gh-repo-opts
]

@at-most-one [--fill --fill-first --fill-verbose]
@at-most-one [--fill --title]
@at-most-one [--fill --body]
@at-most-one [--body --body-file]
@at-most-one [--draft --web]
@at-most-one [--editor --web]
@at-most-one [--dry-run --web]
@at-most-one [--attach --web]
@at-most-one [--attach --dry-run]
@example "Interactively create a pull request" "gh pr new"
@example "Create a pull request, determining the title and description from the commit messages of the current branch" "gh pr new -f"
@example "Create a draft pull request" "gh pr new -d"
@example "Create a pull request specifying the base branch, title, and description" 'gh pr new -B <base_branch> -t "<title>" -b "<body>"'
@example "Start opening a pull request in the default web browser" "gh pr new -w"
export extern "gh pr create(new)" [
    --assignee(-a)*: list<string@gh-users.login>  # Assign people by their login; "@me" self-assigns
    --attach*: gh-attachment  # Attach an image or video file (FILE or FILE#ALT)
    --base(-B): string@gh-branches.branch  # The branch into which you want your code merged
    --body(-b): string  # Body for the pull request
    --body-file(-F): path  # Read body text from file ("-" for stdin)
    --draft(-d)  # Mark pull request as a draft
    --dry-run  # Print details instead of creating the PR
    --editor(-e)  # Open the text editor to write the title and body
    --fill(-f)  # Use commit info for title and body
    --fill-first  # Use first commit info for title and body
    --fill-verbose  # Use commits msg+body for description
    --head(-H): string@gh-branches.branch  # The branch that contains commits for your pull request
    --label(-l)*: list<string@gh-labels.label>  # Add labels by name
    --milestone(-m): string@gh-milestones.milestone  # Add the pull request to a milestone by name
    --no-maintainer-edit  # Disable maintainer's ability to modify pull request
    --project(-p)*: list<string@gh-projects.project>  # Add the pull request to projects by title
    --recover: path  # Recover input from a failed run of create
    --reviewer(-r)*: list<string@gh-users.login>  # Request reviews from people or teams by their handle
    --template(-T): path  # Template file to use as starting body text
    --title(-t): string  # Title for the pull request
    --web(-w)  # Open the web browser to create a pull request
    ...gh-repo-opts
]

@at-most-one [--branch --detach]
export extern "gh pr checkout(co)" [
    pr?: int@gh-prs.pr(state: OPEN) | string  # Number, URL or branch of the pull request
    --branch(-b): string  # Local branch name to use
    --detach  # Checkout PR with a detached HEAD
    --force(-f)  # Reset existing local branch to latest PR state
    --recurse-submodules  # Update all submodules after checkout
    --worktree: directory  # Check out the pull request into a worktree at the given path
    ...gh-repo-opts
]

@at-most-one [--merge --squash --rebase]
@at-most-one [--auto --disable-auto]
@at-most-one [--admin --auto --disable-auto]
@at-most-one [--body --body-file]
@example "Merge the current branch into the specified pull request" "gh pr merge <pr_number> -m"
@example "Squash and merge a pull request, then delete the branch" "gh pr merge <pr_number> -sd"
@example "Rebase and merge" "gh pr merge <pr_number> -r"
@example "Enable auto-merge (squash)" "gh pr merge <pr_number> --auto -s"
@example "Merge with admin privileges (if allowed)" "gh pr merge <pr_number> --admin"
export extern "gh pr merge" [
    pr?: int@gh-prs.pr(state: OPEN) | string  # Number, URL or branch of the pull request
    --admin  # Use admin privileges to merge bypassing requirements
    --author-email(-A): string  # Email text for merge commit author
    --auto  # Automatically merge only after necessary requirements are met
    --body(-b): string  # Body text for the merge commit
    --body-file(-F): path  # Read body text from file ("-" for stdin)
    --delete-branch(-d)  # Delete the local and remote branch after merge
    --disable-auto  # Disable auto-merge for this pull request
    --match-head-commit: string@gh-commits.commit  # Commit SHA that the pull request head must match to allow merge
    --merge(-m)  # Merge the commits with the base branch
    --rebase(-r)  # Rebase the commits onto the base branch
    --squash(-s)  # Squash commits into one and merge into base branch
    --subject(-t): string  # Subject text for the merge commit
    ...gh-repo-opts
]

export extern "gh pr close" [
    pr: int@gh-prs.pr(state: OPEN) | string  # Number, URL or branch of the pull request
    --comment(-c): string  # Leave a closing comment
    --delete-branch(-d)  # Delete the local and remote branch after close
    ...gh-repo-opts
]

export extern "gh pr reopen" [
    pr: int@gh-prs.pr(state: CLOSED) | string  # Number, URL or branch of the closed pull request
    --comment(-c): string  # Add a reopening comment
    ...gh-repo-opts
]

@at-most-one [--name-only --patch --web]
export extern "gh pr diff" [
    pr?: int@gh-prs.pr | string  # Number, URL or branch of the pull request
    --allow-escape-sequences  # Allow printing terminal escape sequences
    --color: string@[always never auto]  # Use color in diff output
    --exclude(-e)*: string  # Exclude files matching glob patterns from the diff
    --name-only  # Display only names of changed files
    --patch  # Display diff in patch format
    --web(-w)  # Open the pull request diff in the browser
    ...gh-repo-opts
]

@at-most-one [--approve --request-changes --comment]
@at-most-one [--body --body-file]
@example "Approve the pull request for the current branch" "gh pr review -a"
export extern "gh pr review" [
    pr?: int@gh-prs.pr(state: OPEN) | string  # Number, URL or branch of the pull request
    --approve(-a)  # Approve pull request
    --body(-b): string  # Specify the body of a review
    --body-file(-F): path  # Read body text from file ("-" for stdin)
    --comment(-c)  # Comment on a pull request
    --request-changes(-r)  # Request changes on a pull request
    ...gh-repo-opts
]

@at-most-one [--body --body-file]
@at-most-one [--milestone --remove-milestone]
@example "Edit the base branch of a pull request" "gh pr edit -B <branch_name>"
export extern "gh pr edit" [
    pr?: int@gh-prs.pr(state: OPEN) | string  # Number, URL or branch of the pull request
    --add-assignee*: list<string@gh-users.login>  # Add assigned users by their login
    --add-label*: list<string@gh-labels.label>  # Add labels by name
    --add-project*: list<string@gh-projects.project>  # Add the pull request to projects by title
    --add-reviewer*: list<string@gh-users.login>  # Add or re-request reviewers by their login
    --attach*: gh-attachment  # Attach an image or video file (FILE or FILE#ALT)
    --base(-B): string@gh-branches.branch  # Change the base branch for this pull request
    --body(-b): string  # Set the new body
    --body-file(-F): path  # Read body text from file ("-" for stdin)
    --milestone(-m): string@gh-milestones.milestone  # Edit the milestone the pull request belongs to by name
    --remove-assignee*: list<string@gh-users.login>  # Remove assigned users by their login
    --remove-label*: list<string@gh-labels.label>  # Remove labels by name
    --remove-milestone  # Remove the milestone association from the pull request
    --remove-project*: list<string@gh-projects.project>  # Remove the pull request from projects by title
    --remove-reviewer*: list<string@gh-users.login>  # Remove reviewers by their login
    --title(-t): string  # Set the new title
    ...gh-repo-opts
]

@at-most-one [--body --body-file --editor --web]
@at-most-one [--edit-last --delete-last]
@at-most-one [--attach --web]
@at-most-one [--attach --delete-last]
@requires [--create-if-none] [--edit-last]
@example "Comment on the pull request of the current branch" 'gh pr comment -b "<LGTM>"'
@example "Comment on a specific pull request" 'gh pr comment <123> -b "<Thanks>"'
@example "Comment from a file" "gh pr comment <123> -F <path_to_file_txt>"
@example "Open the editor to write a multi-line comment" "gh pr comment <123>"
export extern "gh pr comment" [
    pr?: int@gh-prs.pr | string  # Number, URL or branch of the pull request
    --attach*: gh-attachment  # Attach an image or video file (FILE or FILE#ALT)
    --body(-b): string  # The comment body text
    --body-file(-F): path  # Read body text from file ("-" for stdin)
    --create-if-none  # Create a new comment if no comments are found
    --delete-last  # Delete the last comment of the current user
    --edit-last  # Edit the last comment of the current user
    --editor(-e)  # Open the text editor to write the body in
    --web(-w)  # Open the web browser to write the comment
    --yes  # Skip the delete confirmation prompt
    ...gh-repo-opts
]

@at-most-one [--jq --template]
@at-most-one [--watch --web --json]
@example "Show checks for a specific pull request" "gh pr checks <pr_number>"
@example "Watch checks and update in real time until completion" "gh pr checks <pr_number> --watch"
@example "Show only required checks" "gh pr checks <pr_number> --required"
export extern "gh pr checks" [
    pr?: int@gh-prs.pr | string  # Number, URL or branch of the pull request
    --fail-fast  # Exit watch mode on first check failure
    --interval(-i): int  # Refresh interval in seconds in watch mode (default 10)
    ...gh-jq-template-opts
    --json: list<string@gh-json-pr-checks>  # Output JSON with the specified fields
    --required  # Only show checks that are required
    --watch  # Watch checks until they finish
    --web(-w)  # Open the web browser to show details about checks
    ...gh-repo-opts
]

export extern "gh pr ready" [
    pr?: int@gh-prs.pr(state: OPEN) | string  # Number, URL or branch of the pull request
    --undo  # Convert a pull request to "draft"
    ...gh-repo-opts
]

@at-most-one [--jq --template]
export extern "gh pr status" [
    --conflict-status(-c)  # Display the merge conflict status of each pull request
    ...gh-jq-template-opts
    --json: list<string@gh-json-pr-status>  # Output JSON with the specified fields
    ...gh-repo-opts
]

# --- gh issue -------------------------------------------------------------------------------------

export extern "gh issue" [
    ...gh-repo-opts
]

@at-most-one [--jq --template]
@at-most-one [--web --json]
@example "List the last 10 issues with the `bug` label" 'gh issue ls -L 10 -l "bug"'
@example "List closed issues made by a specific user" "gh issue ls -s closed -A <username>"
@example "View and filter the open issues of the current repository" "gh issue ls"
export extern "gh issue list(ls)" [
    --app: string  # Filter by GitHub App author
    --assignee(-a): string@gh-users.login  # Filter by assignee
    --author(-A): string@gh-users.login  # Filter by author
    ...gh-jq-template-opts
    --json: list<string@gh-json-issue-list>  # Output JSON with the specified fields
    --label(-l)*: list<string@gh-labels.label>  # Filter by label
    --limit(-L): int  # Maximum number of issues to fetch (default 30)
    --mention: string@gh-users.login  # Filter by mention
    --milestone(-m): string@gh-milestones.milestone  # Filter by milestone number or title
    --search(-S): string  # Search issues with query
    --state(-s): string@[open closed all]  # Filter by state
    --type: string  # Filter by issue type name
    --web(-w)  # List issues in the web browser
    ...gh-repo-opts
]

@at-most-one [--jq --template]
@at-most-one [--web --json]
@at-most-one [--comments --json]
@example "Display a specific issue" "gh issue view <issue_number>"
@example "Display a specific issue in the default web browser" "gh issue view <issue_number> -w"
@example "View an issue in the default web browser" "gh issue view -w <issue_number_url>"
@example "View specific issue (e.g., the first being #1)" "gh issue view 1"
export extern "gh issue view" [
    issue: int@gh-issues.issue | string  # Number or URL of the issue
    --comments(-c)  # View issue comments
    ...gh-jq-template-opts
    --json: list<string@gh-json-issue-view>  # Output JSON with the specified fields
    --web(-w)  # Open an issue in the browser
    ...gh-repo-opts
]

@at-most-one [--body --body-file]
@at-most-one [--editor --web]
@at-most-one [--attach --web]
@example "Create a new issue against the current repository interactively" "gh issue new"
@example "Create a new issue with the `bug` label interactively" 'gh issue new -l "bug"'
@example "Create a new issue interactively and assign it to the specified users" "gh issue new -a <user1_user2>"
@example "Create a new issue with a title and body, and assign it to the current user" 'gh issue new -t "<title>" -b "<body>" -a "@me"'
@example "Create a new issue interactively, reading the body text from a file" "gh issue new -F <path_to_file>"
@example "Create a new issue in the default web browser" "gh issue new -w"
@example "Display help" "gh issue new -h"
export extern "gh issue create(new)" [
    --assignee(-a)*: list<string@gh-users.login>  # Assign people by their login; "@me" self-assigns
    --attach*: gh-attachment  # Attach an image or video file (FILE or FILE#ALT)
    --blocked-by*: list<string@gh-issues.issue>  # Mark new issue as blocked by these issues
    --blocking*: list<string@gh-issues.issue>  # Mark new issue as blocking these issues
    --body(-b): string  # Supply a body
    --body-file(-F): path  # Read body text from file ("-" for stdin)
    --editor(-e)  # Open the text editor to write the title and body
    --label(-l)*: list<string@gh-labels.label>  # Add labels by name
    --milestone(-m): string@gh-milestones.milestone  # Add the issue to a milestone by name
    --parent: int@gh-issues.issue | string  # Add the new issue as a sub-issue of this parent
    --project(-p)*: list<string@gh-projects.project>  # Add the issue to projects by title
    --recover: path  # Recover input from a failed run of create
    --template(-T): string@gh-issue-templates.template  # Template name to use as starting body text
    --title(-t): string  # Supply a title
    --type: string  # Set the issue type by name
    --web(-w)  # Open the browser to create an issue
    ...gh-repo-opts
]

export extern "gh issue close" [
    issue: int@gh-issues.issue(state: OPEN) | string  # Number or URL of the issue
    --comment(-c): string  # Leave a closing comment
    --duplicate-of: int@gh-issues.issue | string  # Mark as duplicate of another issue by number or URL
    --reason(-r): string@[completed "not planned" duplicate]  # Reason for closing
    ...gh-repo-opts
]

@example "Reopen a specific issue" "gh issue reopen <issue_number>"
export extern "gh issue reopen" [
    issue: int@gh-issues.issue(state: CLOSED) | string  # Number or URL of the closed issue
    --comment(-c): string  # Add a reopening comment
    ...gh-repo-opts
]

@at-most-one [--body --body-file]
@at-most-one [--milestone --remove-milestone]
@at-most-one [--parent --remove-parent]
@at-most-one [--type --remove-type]
export extern "gh issue edit" [
    ...issues: int@gh-issues.issue(state: OPEN) | string  # Numbers or URLs of the issues
    --add-assignee*: list<string@gh-users.login>  # Add assigned users by their login
    --add-blocked-by*: list<string@gh-issues.issue>  # Add 'blocked by' relationships
    --add-blocking*: list<string@gh-issues.issue>  # Add 'blocking' relationships
    --add-label*: list<string@gh-labels.label>  # Add labels by name
    --add-project*: list<string@gh-projects.project>  # Add the issue to projects by title
    --add-sub-issue*: list<string@gh-issues.issue>  # Add sub-issues by number or URL
    --attach*: gh-attachment  # Attach an image or video file (FILE or FILE#ALT)
    --body(-b): string  # Set the new body
    --body-file(-F): path  # Read body text from file ("-" for stdin)
    --milestone(-m): string@gh-milestones.milestone  # Edit the milestone the issue belongs to by name
    --parent: int@gh-issues.issue | string  # Set the parent issue by number or URL
    --remove-assignee*: list<string@gh-users.login>  # Remove assigned users by their login
    --remove-blocked-by*: list<string@gh-issues.issue>  # Remove 'blocked by' relationships
    --remove-blocking*: list<string@gh-issues.issue>  # Remove 'blocking' relationships
    --remove-label*: list<string@gh-labels.label>  # Remove labels by name
    --remove-milestone  # Remove the milestone association from the issue
    --remove-parent  # Remove the parent issue
    --remove-project*: list<string@gh-projects.project>  # Remove the issue from projects by title
    --remove-sub-issue*: list<string@gh-issues.issue>  # Remove sub-issues by number or URL
    --remove-type  # Remove the issue type from the issue
    --title(-t): string  # Set the new title
    --type: string  # Set the issue type by name
    ...gh-repo-opts
]

@at-most-one [--body --body-file --editor --web]
@at-most-one [--edit-last --delete-last]
@at-most-one [--attach --web]
@at-most-one [--attach --delete-last]
@requires [--create-if-none] [--edit-last]
export extern "gh issue comment" [
    issue: int@gh-issues.issue | string  # Number or URL of the issue
    --attach*: gh-attachment  # Attach an image or video file (FILE or FILE#ALT)
    --body(-b): string  # The comment body text
    --body-file(-F): path  # Read body text from file ("-" for stdin)
    --create-if-none  # Create a new comment if no comments are found
    --delete-last  # Delete the last comment of the current user
    --edit-last  # Edit the last comment of the current user
    --editor(-e)  # Open the text editor to write the body in
    --web(-w)  # Open the web browser to write the comment
    --yes  # Skip the delete confirmation prompt
    ...gh-repo-opts
]

@at-most-one [--jq --template]
@example "Display the status of issues relevant to the user, in a specific repository" "gh issue status -R <owner>/<repository>"
export extern "gh issue status" [
    ...gh-jq-template-opts
    --json: list<string@gh-json-issue-status>  # Output JSON with the specified fields
    ...gh-repo-opts
]

# --- gh repo --------------------------------------------------------------------------------------

export extern "gh repo" [
    --help  # Show help for command
]

@at-most-one [--jq --template]
@at-most-one [--web --json]
@example "View a repository in the default web browser" "gh repo view <repository> -w"
export extern "gh repo view" [
    repo?: string@gh-repos.full_name  # OWNER/REPO or URL of the repository
    --branch(-b): string  # View a specific branch of the repository
    ...gh-jq-template-opts
    --json: list<string@gh-json-repo-view>  # Output JSON with the specified fields
    --web(-w)  # Open a repository in the browser
    --help  # Show help for command
]

@at-most-one [--no-upstream --upstream-remote-name]
@example "Clone a repository" "gh repo clone <owner>/<repository>"
export extern "gh repo clone" [
    repo: string@gh-repos.full_name  # OWNER/REPO or URL of the repository
    directory?: directory  # The directory to clone into
    --no-upstream  # Do not add an upstream remote when cloning a fork
    --upstream-remote-name(-u): string  # Upstream remote name when cloning a fork (default "upstream")
    --help  # Show help for command
]

@at-most-one [--public --private --internal]
@at-most-one [--clone --source]
@at-most-one [--template --gitignore]
@at-most-one [--template --license]
@at-most-one [--template --add-readme]
@example "Create a new repository interactively" "gh repo new"
@example "Create a private repository from the current directory" "gh repo new -s . --private"
@example "Create a public repository from the current directory" "gh repo new -s . --public"
@example "Create a public repository with a specified name and description" 'gh repo new <repo_name> -d "<repo_description>" --public'
@example "Clone the new repository locally after creation" "gh repo new <repo_name> -c <--public_--private_--internal>"
export extern "gh repo create(new)" [
    name?: string  # Name of the new repository, optionally OWNER/REPO
    --add-readme  # Add a README file to the new repository
    --clone(-c)  # Clone the new repository to the current directory
    --description(-d): string  # Description of the repository
    --disable-issues  # Disable issues in the new repository
    --disable-wiki  # Disable wiki in the new repository
    --gitignore(-g): string@gh-gitignores.gitignore  # Specify a gitignore template for the repository
    --homepage(-h): string  # Repository home page URL
    --include-all-branches  # Include all branches from template repository
    --internal  # Make the new repository internal
    --license(-l): string@gh-licenses.license  # Specify an Open Source License for the repository
    --private  # Make the new repository private
    --public  # Make the new repository public
    --push  # Push local commits to the new repository
    --remote(-r): string  # Specify remote name for the new repository
    --source(-s): directory  # Specify path to local repository to use as source
    --team(-t): string  # The name of the organization team to be granted access
    --template(-p): string@gh-repos.full_name  # Make the new repository based on a template repository
    --help  # Show help for command
]

@example "Fork and clone a repository" "gh repo fork <owner>/<repository> --clone"
export extern "gh repo fork" [
    repo?: string@gh-repos.full_name  # OWNER/REPO or URL of the repository to fork
    --clone  # Clone the fork
    --default-branch-only  # Only include the default branch in the fork
    --fork-name: string  # Rename the forked repository
    --org: string@gh-orgs.org  # Create the fork in an organization
    --remote  # Add a git remote for the fork
    --remote-name: string  # Specify the name for the new remote (default "origin")
    --help  # Show help for command
]

@at-most-one [--archived --no-archived]
@at-most-one [--fork --source]
@at-most-one [--jq --template]
@example "List repositories owned by a specific user or organization (if the owner is not set, the default owner will be the currently logged in user)" "gh repo ls <owner>"
@example "List only non-forks repositories and limit the number of repositories to list (default: 30)" "gh repo ls <owner> --source -L <limit>"
@example "List repositories with a specific primary coding language" "gh repo ls <owner> -l <language_name>"
export extern "gh repo list(ls)" [
    owner?: string@gh-owners.owner  # List repositories of this owner
    --archived  # Show only archived repositories
    --fork  # Show only forks
    ...gh-jq-template-opts
    --json: list<string@gh-json-repo-list>  # Output JSON with the specified fields
    --language(-l): string  # Filter by primary coding language
    --limit(-L): int  # Maximum number of repositories to list (default 30)
    --no-archived  # Omit archived repositories
    --source  # Show only non-forks
    --topic*: list<string>  # Filter by topic
    --visibility: string@[public private internal]  # Filter by repository visibility
    --help  # Show help for command
]

export extern "gh repo sync" [
    repo?: string@gh-repos.full_name  # The destination repository, OWNER/REPO
    --branch(-b): string@gh-branches.branch  # Branch to sync (default [default branch])
    --force  # Hard reset destination branch to match source repo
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
    --accept-visibility-change-consequences  # Accept consequences of changing repo visibility
    --add-topic*: list<string>  # Add repository topic
    --allow-forking[=]: bool  # Allow forking of an organization repository
    --allow-update-branch[=]: bool  # Allow updating PR head branches behind base branch
    --default-branch: string@gh-branches.branch  # Set the default branch name for the repository
    --delete-branch-on-merge[=]: bool  # Delete head branch when pull requests are merged
    --description(-d): string  # Description of the repository
    --enable-advanced-security[=]: bool  # Enable advanced security in the repository
    --enable-auto-merge[=]: bool  # Enable auto-merge functionality
    --enable-discussions[=]: bool  # Enable discussions in the repository
    --enable-issues[=]: bool  # Enable issues in the repository
    --enable-merge-commit[=]: bool  # Enable merging pull requests via merge commit
    --enable-projects[=]: bool  # Enable projects in the repository
    --enable-rebase-merge[=]: bool  # Enable merging pull requests via rebase
    --enable-secret-scanning[=]: bool  # Enable secret scanning in the repository
    --enable-secret-scanning-push-protection[=]: bool  # Enable secret scanning push protection
    --enable-squash-merge[=]: bool  # Enable merging pull requests via squashed commit
    --enable-wiki[=]: bool  # Enable wiki in the repository
    --homepage(-h): string  # Repository home page URL
    --remove-topic*: list<string@gh-topics.topic>  # Remove repository topic
    --squash-merge-commit-message: string@[default pr-title pr-title-commits pr-title-description]  # Default value for squash merge commit message
    --template[=]: bool  # Make repository available as a template repo
    --visibility: string@[public private internal]  # Change the visibility of the repository
    --help  # Show help for command
]

# --- gh run ---------------------------------------------------------------------------------------

export extern "gh run" [
    ...gh-repo-opts
]

@at-most-one [--jq --template]
export extern "gh run list(ls)" [
    --all(-a)  # Include disabled workflows
    --branch(-b): string@gh-branches.branch  # Filter runs by branch
    --commit(-c): string@gh-commits.commit  # Filter runs by the SHA of the commit
    --created: string  # Filter runs by the date it was created
    --event(-e): string@[push pull_request pull_request_target workflow_dispatch schedule release workflow_run merge_group issues issue_comment branch_protection_rule check_run check_suite create delete deployment deployment_status discussion discussion_comment fork gollum label milestone page_build public pull_request_review pull_request_review_comment registry_package repository_dispatch status watch workflow_call]  # Filter runs by which event triggered the run
    ...gh-jq-template-opts
    --json: list<string@gh-json-run-list>  # Output JSON with the specified fields
    --limit(-L): int  # Maximum number of runs to fetch (default 20)
    --status(-s): string@[queued completed in_progress requested waiting pending action_required cancelled failure neutral skipped stale startup_failure success timed_out]  # Filter runs by status
    --user(-u): string  # Filter runs by user who triggered the run
    --workflow(-w): string@gh-workflows.workflow  # Filter runs by workflow
    ...gh-repo-opts
]

@at-most-one [--log --log-failed --web --json]
@at-most-one [--jq --template]
@example "Display information about a specific run" "gh run view <workflow_run_number>"
@example "Display information about the steps of a job" "gh run view -j <job_number>"
@example "Display the log of a job" "gh run view -j <job_number> --log"
export extern "gh run view" [
    run?: int@gh-runs.run | string  # The run ID
    --attempt(-a): int  # The attempt number of the workflow run
    --exit-status  # Exit with non-zero status if run failed
    --job(-j): int@gh-run-jobs.job | string  # View a specific job ID from a run
    ...gh-jq-template-opts
    --json: list<string@gh-json-run-view>  # Output JSON with the specified fields
    --log  # View full log for either a run or specific job
    --log-failed  # View the log for any failed steps in a run or specific job
    --verbose(-v)  # Show job steps
    --web(-w)  # Open run in the browser
    ...gh-repo-opts
]

@example "Display the jobs for a run and wait until it's done" "gh run watch <workflow_run_number>"
export extern "gh run watch" [
    run?: int@gh-runs.run | string  # The run ID
    --compact  # Show only relevant/failed steps
    --exit-status  # Exit with non-zero status if run fails
    --interval(-i): int  # Refresh interval in seconds (default 3)
    ...gh-repo-opts
]

@at-most-one [--failed --job]
@example "Re-run a specific workflow" "gh run rerun <workflow_run_number>"
export extern "gh run rerun" [
    run?: int@gh-runs.run | string  # The run ID
    --debug(-d)  # Rerun with debug logging
    --failed  # Rerun only failed jobs, including dependencies
    --job(-j): int@gh-run-jobs.job | string  # Rerun a specific job ID from a run, including dependencies
    ...gh-repo-opts
]

export extern "gh run cancel" [
    run?: int@gh-runs.run | string  # The run ID
    --force  # Force cancel a workflow run
    ...gh-repo-opts
]

export extern "gh run download" [
    run?: int@gh-runs.run | string  # The run ID
    --dir(-D): directory  # The directory to download artifacts into (default ".")
    --name(-n)*: string@gh-artifacts.artifact  # Download artifacts matching given names
    --pattern(-p)*: string  # Download artifacts that match a glob pattern
    ...gh-repo-opts
]

# --- gh workflow ----------------------------------------------------------------------------------

@example "Enable or disable a specific workflow" "gh workflow <enable_disable> <id_workflow_name_filename_yml>"
export extern "gh workflow" [
    ...gh-repo-opts
]

@at-most-one [--jq --template]
@example "List workflow files (use `--all` to include disabled workflows)" "gh workflow ls"
export extern "gh workflow list(ls)" [
    --all(-a)  # Include disabled workflows
    ...gh-jq-template-opts
    --json: list<string@gh-json-workflow-list>  # Output JSON with the specified fields
    --limit(-L): int  # Maximum number of workflows to fetch (default 50)
    ...gh-repo-opts
]

@at-most-one [--web --yaml]
@example "View a specific workflow in the default browser" "gh workflow view <id_workflow_name_filename_yml> -w"
@example "Display the YAML definition of a specific workflow" "gh workflow view <id_workflow_name_filename_yml> -y"
@example "Display the YAML definition for a specific Git branch or tag" "gh workflow view <id_workflow_name_filename_yml> -r <branch_tag_name> -y"
export extern "gh workflow view" [
    workflow?: string@gh-workflows.workflow  # Workflow ID, name or file name
    --ref(-r): string  # Branch or tag containing the workflow file version
    --web(-w)  # Open workflow in the browser
    --yaml(-y)  # View the workflow yaml file
    ...gh-repo-opts
]

@at-most-one [--json --field]
@at-most-one [--json --raw-field]
@example "Run a manual workflow with parameters" "gh workflow run <id_workflow_name_filename_yml> <--raw-field> <param1_value1> <--raw-field> <param2_value2>"
export extern "gh workflow run" [
    workflow?: string@gh-workflows.workflow  # Workflow ID, name or file name
    --field(-F)*: gh-api-magic-field  # Add a parameter in key=value or key=@file format
    --json  # Read workflow inputs as JSON via STDIN
    --raw-field(-f)*: gh-api-raw-field  # Add a string parameter in key=value format
    --ref(-r): string@gh-branches.branch  # Branch or tag containing the workflow file version
    ...gh-repo-opts
]

export extern "gh workflow enable" [
    workflow?: string@gh-workflows.workflow  # Workflow ID, name or file name
    ...gh-repo-opts
]

export extern "gh workflow disable" [
    workflow?: string@gh-workflows.workflow  # Workflow ID, name or file name
    ...gh-repo-opts
]

# --- gh release -----------------------------------------------------------------------------------

export extern "gh release" [
    ...gh-repo-opts
]

@at-most-one [--jq --template]
@example "List releases in a GitHub repository, limited to 30 items" "gh release ls"
export extern "gh release list(ls)" [
    --exclude-drafts  # Exclude draft releases
    --exclude-pre-releases  # Exclude pre-releases
    ...gh-jq-template-opts
    --json: list<string@gh-json-release-list>  # Output JSON with the specified fields
    --limit(-L): int  # Maximum number of items to fetch (default 30)
    --order(-O): string@[asc desc]  # Order of releases returned
    ...gh-repo-opts
]

@at-most-one [--jq --template]
@at-most-one [--web --json]
@example "Display information about a specific release" "gh release view <tag>"
export extern "gh release view" [
    tag?: string@gh-releases.tag  # The release tag
    ...gh-jq-template-opts
    --json: list<string@gh-json-release-view>  # Output JSON with the specified fields
    --web(-w)  # Open the release in the browser
    ...gh-repo-opts
]

@at-most-one [--notes --notes-file --notes-from-tag]
@at-most-one [--notes-from-tag --generate-notes]
@example "Create a new release" "gh release new <tag>"
export extern "gh release create(new)" [
    tag?: string  # The tag to release
    ...files: gh-release-asset-upload  # Asset files to upload (FILE or FILE#LABEL)
    --discussion-category: string  # Start a discussion in the specified category
    --draft(-d)  # Save the release as a draft instead of publishing it
    --fail-on-no-commits  # Fail if there are no commits since the last release
    --generate-notes  # Automatically generate title and notes for the release
    --latest[=]: bool  # Mark this release as "Latest"
    --notes(-n): string  # Release notes
    --notes-file(-F): path  # Read release notes from file ("-" for stdin)
    --notes-from-tag  # Fetch notes from tag annotation or commit message
    --notes-start-tag: string@gh-releases.tag  # Tag to use as the starting point for generating release notes
    --prerelease(-p)  # Mark the release as a prerelease
    --target: string@gh-branches.branch  # Target branch or full commit SHA (default [main branch])
    --title(-t): string  # Release title
    --verify-tag  # Abort if git tag does not exist in remote repository
    ...gh-repo-opts
]

@at-most-one [--clobber --skip-existing]
@at-most-one [--dir --output]
@at-most-one [--pattern --archive]
@example "Download assets from a specific release" "gh release download <tag>"
export extern "gh release download" [
    tag?: string@gh-releases.tag  # The release tag (default: latest)
    --allow-escape-sequences  # Allow terminal escape sequences when writing to stdout
    --archive(-A): string@[zip tar.gz]  # Download the source code archive in the specified format
    --clobber  # Overwrite existing files of the same name
    --dir(-D): directory  # The directory to download files into (default ".")
    --output(-O): path  # The file to write a single asset to ("-" for stdout)
    --pattern(-p)*: string  # Download only assets that match a glob pattern
    --skip-existing  # Skip downloading when files of the same name exist
    ...gh-repo-opts
]

@example "Delete a specific release" "gh release delete <tag>"
export extern "gh release delete" [
    tag: string@gh-releases.tag  # The release tag
    --cleanup-tag  # Delete the specified tag in addition to its release
    --yes(-y)  # Skip the confirmation prompt
    ...gh-repo-opts
]

@example "Upload assets to a specific release" "gh release upload <tag> <path_to_file1> <path_to_file2>"
export extern "gh release upload" [
    tag: string@gh-releases.tag  # The release tag
    ...files: gh-release-asset-upload  # Asset files to upload (FILE or FILE#LABEL)
    --clobber  # Delete and re-upload existing assets of the same name
    ...gh-repo-opts
]

# --- gh auth --------------------------------------------------------------------------------------

export extern "gh auth" [
    --help  # Show help for command
]

@at-most-one [--web --with-token]
@at-most-one [--with-token --clipboard]
@example "Log in with a specific GitHub Enterprise Server" "gh auth login -h <github_example_com>"
export extern "gh auth login" [
    --clipboard(-c)  # Copy one-time OAuth device code to clipboard
    --expiring  # Prefer expiring credentials that gh refreshes automatically
    --git-protocol(-p): string@[ssh https]  # The protocol to use for git operations on this host
    --hostname(-h): string@gh-hosts.hostname  # The hostname of the GitHub instance to authenticate with
    --insecure-storage  # Save credentials in plain text instead of keyring
    --scopes(-s)*: list<string@$GH_AUTH_SCOPES>  # Additional authentication scopes to request
    --skip-ssh-key  # Skip generate/upload SSH key prompt
    --web(-w)  # Open a browser to authenticate
    --with-token  # Read token from standard input
    --help  # Show help for command
]

export extern "gh auth logout" [
    --hostname(-h): string@gh-hosts.hostname  # Hostname of the GitHub instance to log out of
    --no-revoke  # Remove local credentials without revoking token
    --user(-u): string@gh-accounts.account  # The account to log out of
    --help  # Show help for command
]

@at-most-one [--jq --template]
export extern "gh auth status" [
    --active(-a)  # Display the active account only
    --hostname(-h): string@gh-hosts.hostname  # Check only a specific hostname's auth status
    --jq: string  # Filter JSON output using a jq expression
    --json: list<string@gh-json-auth-status>  # Output JSON with the specified fields
    --no-refresh  # Do not automatically refresh expired tokens
    --show-token(-t)  # Display the auth token
    --template: string  # Format JSON output using a Go template
    --help  # Show help for command
]

@at-most-one [--reset-scopes --remove-scopes]
@example "Expand the permission scopes" "gh auth refresh -s <repo_admin_repo_hook_admin_org_admin_public_key_admin_org_hook>"
export extern "gh auth refresh" [
    --clipboard(-c)  # Copy one-time OAuth device code to clipboard
    --expiring  # Prefer expiring credentials that gh refreshes automatically
    --hostname(-h): string@gh-hosts.hostname  # The GitHub host to use for authentication
    --insecure-storage  # Save credentials in plain text instead of keyring
    --remove-scopes(-r)*: list<string@$GH_AUTH_SCOPES>  # Authentication scopes to remove from gh
    --reset-scopes  # Reset authentication scopes to default minimum
    --scopes(-s)*: list<string@$GH_AUTH_SCOPES>  # Additional authentication scopes for gh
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
@example "List up to 42 Gists owned by the currently logged in user" "gh gist ls -L 42"
export extern "gh gist list(ls)" [
    --filter: string  # Filter gists using a regular expression
    --include-content  # Include gists' file content when filtering
    --limit(-L): int  # Maximum number of gists to fetch (default 10)
    --public  # Show only public gists
    --secret  # Show only secret gists
    --help  # Show help for command
]

@at-most-one [--files --filename --web]
@example "View a Gist in the default browser without rendering Markdown" "gh gist view <id_url> -w -r"
export extern "gh gist view" [
    gist?: string@gh-gists.gist  # Gist ID or URL
    --allow-escape-sequences  # Allow printing terminal escape sequences
    --filename(-f): string@gh-gist-files.file  # Display a single file from the gist
    --files  # List file names from the gist
    --raw(-r)  # Print raw instead of rendered gist contents
    --web(-w)  # Open gist in the browser
    --help  # Show help for command
]

@example "Create a new Gist from one or more files" "gh gist new <path_to_file1> <path_to_file2>"
@example "Create a new Gist with a specific [desc]ription" 'gh gist new <path_to_file1> <path_to_file2> -d "<description>"'
@example "Create a public gist and open web browser to it" 'gh gist create hello.py -d "my Hello-World program in Python" -w -p'
export extern "gh gist create(new)" [
    ...files: path  # Files to add, or "-" for stdin
    --desc(-d): string  # A description for this gist
    --filename(-f): string  # Provide a filename to be used when reading from standard input
    --public(-p)  # List the gist publicly (default "secret")
    --web(-w)  # Open the web browser with created gist
    --help  # Show help for command
]

@at-most-one [--add --remove]
@at-most-one [--remove --filename]
@example "Edit a Gist" "gh gist edit <id_url>"
export extern "gh gist edit" [
    gist: string@gh-gists.gist  # Gist ID or URL
    filename?: string@gh-gist-files.file  # The file in the gist to edit
    --add(-a): path  # Add a new file to the gist
    --desc(-d): string  # New description for the gist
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
    new_filename: string  # The new file name
    --help  # Show help for command
]

# --- gh api ---------------------------------------------------------------------------------------

@at-most-one [--paginate --input]
@at-most-one [--slurp --jq]
@at-most-one [--slurp --template]
@at-most-one [--template --jq --silent --verbose]
@example "Display the releases for the current repository in JSON format" "gh api repos/:owner/:repo/releases"
@example "Create a reaction for a specific issue" "gh api -H <Accept_application_vnd_github_squirrel-girl-preview_json> -f '<content_1>' <repos_owner_repo_issues_123_reactions>"
@example "Display the result of a GraphQL query in JSON format" "gh api graphql -F <name_repo> -f '<query>'"
@example "Send a request using a custom HTTP method" "gh api -X <POST> <endpoint>"
@example "Include the HTTP response headers in the output" "gh api -i <endpoint>"
@example "Do not print the response body" "gh api --silent <endpoint>"
@example "Send a request to a specific GitHub Enterprise Server" "gh api --hostname <github_example_com> <endpoint>"
@example "Display the subcommand help" "gh api --help"
export extern "gh api" [
    endpoint: string@$GH_API_ENDPOINTS  # GitHub API v3 path, or "graphql"
    --allow-escape-sequences  # Allow printing terminal escape sequences
    --cache: string  # Cache the response (e.g. "3600s", "60m", "1h")
    --field(-F)*: gh-api-magic-field  # Add a typed parameter (key=value or key=@file)
    --header(-H)*: gh-http-header  # Add an HTTP request header (Name: value)
    --hostname: string@gh-hosts.hostname  # GitHub hostname for request (default "github.com")
    --include(-i)  # Include HTTP response status line and headers
    --input: path  # File to use as HTTP request body ("-" for stdin)
    --jq(-q): string  # Select values from response using jq syntax
    --method(-X): string@[GET POST PUT PATCH DELETE HEAD]  # HTTP method for the request (default "GET")
    --paginate  # Request all pages of results
    --preview(-p)*: list<string>  # Opt into GitHub API previews
    --raw-field(-f)*: gh-api-raw-field  # Add a string parameter (key=value)
    --silent  # Do not print the response body
    --slurp  # Return an array of all pages with --paginate
    --template(-t): string  # Format JSON output with a Go template
    --verbose  # Include full HTTP request and response
    --help  # Show help for command
]

# --- gh search ------------------------------------------------------------------------------------

@example "Open the search query in the web browser" "gh search <subcommand> -w <query>"
export extern "gh search" [
    --help  # Show help for command
]

@at-most-one [--jq --template]
@at-most-one [--web --json]
@example "Search repositories in an organization by topic" "gh search repos --owner <org_name> --topic <topic_name>"
export extern "gh search repos" [
    ...query: string  # Search keywords
    --archived[=]: string@["true" "false"]  # Filter based on the repository archived state
    --created: string  # Filter based on created at date
    --followers: string  # Filter based on number of followers
    --forks: string  # Filter on number of forks
    --good-first-issues: string  # Filter on number of issues with the 'good first issue' label
    --help-wanted-issues: string  # Filter on number of issues with the 'help wanted' label
    --include-forks: string@["false" "true" only]  # Include forks in fetched repositories
    ...gh-jq-template-opts
    --json: list<string@gh-json-search-repos>  # Output JSON with the specified fields
    --language: string  # Filter based on the coding language
    --license*: list<string@gh-licenses.license>  # Filter based on license type
    --limit(-L): int  # Maximum number of repositories to fetch (default 30)
    --match*: list<string@[name description readme]>  # Restrict search to repository fields
    --number-topics: string  # Filter on number of topics
    --order: string@[asc desc]  # Order of repositories returned
    --owner*: list<string@gh-owners.owner>  # Filter on owner
    --size: string  # Filter on a size range, in kilobytes
    --sort: string@[forks help-wanted-issues stars updated]  # Sort fetched repositories
    --stars: string  # Filter on number of stars
    --topic*: list<string>  # Filter on topic
    --updated: string  # Filter on last updated at date
    --visibility*: list<string@[public private internal]>  # Filter based on visibility
    --web(-w)  # Open the search query in the web browser
    --help  # Show help for command
]

@at-most-one [--assignee --no-assignee]
@at-most-one [--label --no-label]
@at-most-one [--milestone --no-milestone]
@at-most-one [--project --no-project]
@at-most-one [--jq --template]
@at-most-one [--web --json]
@example "Search for issues with a specific phrase" 'gh search issues "<search_phrase>"'
@example "Search issues without a certain label (Unix-like systems)" 'gh search issues -- "<search_query> -label:<label_name>"'
export extern "gh search issues" [
    ...query: string  # Search keywords
    ...gh-search-issue-pr-opts
    --include-prs  # Include pull requests in results
    --json: list<string@gh-json-search-issues>  # Output JSON with the specified fields
    --search-type: string@[lexical semantic hybrid]  # Type of issue search to perform
    --sort: string@[comments created interactions reactions reactions-+1 reactions--1 reactions-heart reactions-smile reactions-tada reactions-thinking_face updated]  # Sort fetched results
]

@at-most-one [--assignee --no-assignee]
@at-most-one [--label --no-label]
@at-most-one [--milestone --no-milestone]
@at-most-one [--project --no-project]
@at-most-one [--jq --template]
@at-most-one [--web --json]
@example "Search pull requests assigned to yourself that are still open" "gh search prs --assignee @me --state open"
export extern "gh search prs" [
    ...query: string  # Search keywords
    ...gh-search-issue-pr-opts
    --base(-B): string  # Filter on base branch name
    --checks: string@[pending success failure]  # Filter based on status of the checks
    --draft  # Filter based on draft state
    --head(-H): string  # Filter on head branch name
    --json: list<string@gh-json-search-prs>  # Output JSON with the specified fields
    --merged  # Filter based on merged state
    --merged-at: string  # Filter on merged at date
    --review: string@[none required approved changes_requested]  # Filter based on review status
    --review-requested: string@$GH_ME  # Filter on user or team requested to review
    --reviewed-by: string@$GH_ME  # Filter on user who reviewed
    --sort: string@[comments reactions reactions-+1 reactions--1 reactions-smile reactions-thinking_face reactions-heart reactions-tada interactions created updated]  # Sort fetched results
]

@at-most-one [--jq --template]
@at-most-one [--web --json]
@example "Search for code containing specific keywords" "gh search code <keyword1> <keyword2>"
export extern "gh search code" [
    ...query: string  # Search keywords
    --extension: string  # Filter on file extension
    --filename: string  # Filter on filename
    ...gh-jq-template-opts
    --json: list<string@gh-json-search-code>  # Output JSON with the specified fields
    --language: string  # Filter results by language
    --limit(-L): int  # Maximum number of code results to fetch (default 30)
    --match*: list<string@[file path]>  # Restrict search to file contents or file path
    --owner*: list<string@gh-owners.owner>  # Filter on owner
    --repo(-R)*: list<string@gh-repos.full_name>  # Filter on repository (OWNER/REPO)
    --size: string  # Filter on size range, in kilobytes
    --web(-w)  # Open the search query in the web browser
    --help  # Show help for command
]

@at-most-one [--jq --template]
@at-most-one [--web --json]
@example "Search commits by a specific author" "gh search commits --author <username>"
export extern "gh search commits" [
    ...query: string  # Search keywords
    --author: string@gh-users.login  # Filter by author
    --author-date: string  # Filter based on authored date
    --author-email: string  # Filter on author email
    --author-name: string  # Filter on author name
    --committer: string  # Filter by committer
    --committer-date: string  # Filter based on committed date
    --committer-email: string  # Filter on committer email
    --committer-name: string  # Filter on committer name
    --hash: string  # Filter by commit hash
    ...gh-jq-template-opts
    --json: list<string@gh-json-search-commits>  # Output JSON with the specified fields
    --limit(-L): int  # Maximum number of commits to fetch (default 30)
    --merge  # Filter on merge commits
    --order: string@[asc desc]  # Order of commits returned
    --owner*: list<string@gh-owners.owner>  # Filter on repository owner
    --parent: string@gh-commits.commit  # Filter by parent hash
    --repo(-R)*: list<string@gh-repos.full_name>  # Filter on repository (OWNER/REPO)
    --sort: string@[author-date committer-date]  # Sort fetched commits
    --tree: string  # Filter by tree hash
    --visibility*: list<string@[public private internal]>  # Filter by repository visibility
    --web(-w)  # Open the search query in the web browser
    --help  # Show help for command
]

# --- gh browse, gh status -------------------------------------------------------------------------

@at-most-one [--branch --commit --actions --projects --releases --settings --wiki]
@example "Open the homepage of a specific repository in the default web browser" "gh browse <owner>/<repository>"
@example "Open the settings page of the current repository in the default web browser" "gh browse -s"
@example "Open the wiki of the current repository in the default web browser" "gh browse -w"
@example "Open a specific issue or pull request in the web browser" "gh browse <issue_number_pull_request_number>"
@example "Open a specific branch in the web browser" "gh browse -b <branch_name>"
@example "Open a specific file or directory of the current repository in the web browser" "gh browse <path_to_file_or_directory>"
@example "Print the destination URL without open the web browser" "gh browse -n"
export extern "gh browse" [
    target?: path  # Issue or PR number, file path, or commit SHA
    --actions(-a)  # Open repository actions
    --blame  # Open blame view for a file
    --branch(-b): string@gh-branches.branch  # Select another branch by passing in the branch name
    --commit(-c)[=]: string  # Open a specific commit SHA (default: last commit)
    --no-browser(-n)  # Print destination URL instead of opening the browser
    --projects(-p)  # Open repository projects
    --releases(-r)  # Open repository releases
    --settings(-s)  # Open repository settings
    --wiki(-w)  # Open repository wiki
    ...gh-repo-opts
]

@example "Exclude certain repositories" "gh status -e <repositories>"
@example "Print status of repositories belonging to an organization" "gh status -o <organization>"
export extern "gh status" [
    --exclude(-e)*: list<string@gh-repos.full_name>  # Repositories to exclude (OWNER/REPO)
    --org(-o): string@gh-orgs.org  # Report status within an organization
    --help  # Show help for command
]

# --- gh label -------------------------------------------------------------------------------------

@example "Display help for a subcommand" "gh label <subcommand> -h"
export extern "gh label" [
    ...gh-repo-opts
]

@at-most-one [--jq --template]
@at-most-one [--web --json]
@example "List labels for the repository in the current directory" "gh label ls"
@example "View labels for the repository in the current directory in the default web browser" "gh label ls -w"
export extern "gh label list(ls)" [
    ...gh-jq-template-opts
    --json: list<string@gh-json-label-list>  # Output JSON with the specified fields
    --limit(-L): int  # Maximum number of labels to fetch (default 30)
    --order: string@[asc desc]  # Order of labels returned
    --search(-S): string  # Search label names and descriptions
    --sort: string@[created name]  # Sort fetched labels
    --web(-w)  # List labels in the web browser
    ...gh-repo-opts
]

@example "Create a label with a specific name, description, and color in hexadecimal format for the repository in the current directory" 'gh label create <name> -d "<description>" -c <color_hex>'
@example "Create a custom label for issues and prs" "gh label create do-not-merge"
export extern "gh label create" [
    name: string  # Name of the new label
    --color(-c): string  # Color of the label
    --description(-d): string  # Description of the label
    --force(-f)  # Update the label color and description if label already exists
    ...gh-repo-opts
]

# --- gh secret, gh variable -----------------------------------------------------------------------

export extern "gh secret" [
    ...gh-repo-opts
]

@at-most-one [--org --env --user]
@at-most-one [--body --env-file]
@at-most-one [--env-file --no-store]
@at-most-one [--repos --no-repos-selected]
@at-most-one [--no-repos-selected --user]
@example "Set a secret for the current repository (user will be prompted for the value)" "gh secret set <name>"
@example "Set a secret for a specific repository" "gh secret set <name> -b <value> -R <owner>/<repository>"
@example "Set an organization secret for specific repositories" 'gh secret set <name> -o <organization> -r "<repository1_repository2>"'
@example "Set an organization secret with a specific visibility" "gh secret set <name> -o <organization> -v <all_private_selected>"
@example "Set an organization secret for specific repositories" "gh secret set <name> -o <organization> -r <repository1_repository2>"
export extern "gh secret set" [
    secret?: string@gh-secrets.secret  # Name of the secret
    --app(-a): string@[actions agents codespaces dependabot]  # Set the application for a secret
    --body(-b): string  # Secret value (reads from stdin if omitted)
    --env(-e): string@gh-environments.environment  # Set deployment environment secret
    --env-file(-f): path  # Load secret names and values from a dotenv-formatted file
    --no-repos-selected  # No repositories can access the organization secret
    --no-store  # Print encrypted base64 value instead of storing it
    --org(-o): string@gh-orgs.org  # Set organization secret
    --repos(-r)*: list<string@gh-repos.full_name>  # Repositories allowed to access org or user secret
    --user(-u)  # Set a secret for your user
    --visibility(-v): string@[all private selected]  # Set visibility for an organization secret
    ...gh-repo-opts
]

@at-most-one [--org --env --user]
@at-most-one [--jq --template]
@example "List secret keys for the current repository" "gh secret ls"
@example "List secret keys for a specific organization" "gh secret ls -o <organization>"
@example "List secret keys for a specific repository" "gh secret ls -R <owner>/<repository>"
export extern "gh secret list(ls)" [
    --app(-a): string@[actions agents codespaces dependabot]  # List secrets for a specific application
    --env(-e): string@gh-environments.environment  # List secrets for an environment
    ...gh-jq-template-opts
    --json: list<string@gh-json-secret-list>  # Output JSON with the specified fields
    --org(-o): string@gh-orgs.org  # List secrets for an organization
    --user(-u)  # List a secret for your user
    ...gh-repo-opts
]

export extern "gh variable" [
    ...gh-repo-opts
]

@at-most-one [--org --env]
@at-most-one [--body --env-file]
@example "Set a variable for the current repository (user will be prompted for the value)" "gh variable set <name>"
@example "Set a variable for a deployment environment in the current repository" "gh variable set <name> -e <environment_name>"
@example "Set an organization variable visible to all repositories" "gh variable set <name> -o <organization> -v all"
@example "Set multiple variables from a dotenv file" "gh variable set -f <path_to_file_env>"
export extern "gh variable set" [
    variable?: string@gh-variables.variable  # Name of the variable
    --body(-b): string  # Variable value (reads from stdin if omitted)
    --env(-e): string@gh-environments.environment  # Set deployment environment variable
    --env-file(-f): path  # Load variable names and values from a dotenv-formatted file
    --org(-o): string@gh-orgs.org  # Set organization variable
    --repos(-r)*: list<string@gh-repos.full_name>  # Repositories allowed to access org variable
    --visibility(-v): string@[all private selected]  # Set visibility for an organization variable
    ...gh-repo-opts
]

@at-most-one [--org --env]
@at-most-one [--jq --template]
@example "List variables for the current repository" "gh variable ls"
@example "List variables for a specific organization" "gh variable ls -o <organization>"
export extern "gh variable list(ls)" [
    --env(-e): string@gh-environments.environment  # List variables for an environment
    ...gh-jq-template-opts
    --json: list<string@gh-json-variable-list>  # Output JSON with the specified fields
    --org(-o): string@gh-orgs.org  # List variables for an organization
    ...gh-repo-opts
]

@at-most-one [--org --env]
@at-most-one [--jq --template]
@example "Get a variable for the current repository" "gh variable get <name>"
export extern "gh variable get" [
    variable: string@gh-variables.variable  # Name of the variable
    --env(-e): string@gh-environments.environment  # Get a variable for an environment
    ...gh-jq-template-opts
    --json: list<string@gh-json-variable-get>  # Output JSON with the specified fields
    --org(-o): string@gh-orgs.org  # Get a variable for an organization
    ...gh-repo-opts
]

@at-most-one [--org --env]
@example "Delete a variable for the current repository" "gh variable delete <name>"
export extern "gh variable delete(remove)" [
    variable: string@gh-variables.variable  # Name of the variable
    --env(-e): string@gh-environments.environment  # Delete a variable for an environment
    --org(-o): string@gh-orgs.org  # Delete a variable for an organization
    ...gh-repo-opts
]

# --- gh cache -------------------------------------------------------------------------------------

export extern "gh cache" [
    ...gh-repo-opts
]

@at-most-one [--jq --template]
@example "List caches for the current repository" "gh cache ls"
@example "List caches for a specific repository" "gh cache ls -R <owner>/<repository>"
@example "List caches with a specific cache key prefix" "gh cache ls -k <key_prefix>"
@example "List caches for a specific branch" "gh cache ls -r refs/heads/<branch_name>"
@example "List caches sorted by least recently accessed" "gh cache ls -S last_accessed_at -O asc"
export extern "gh cache list(ls)" [
    ...gh-jq-template-opts
    --json: list<string@gh-json-cache-list>  # Output JSON with the specified fields
    --key(-k): string  # Filter by cache key prefix
    --limit(-L): int  # Maximum number of caches to fetch (default 30)
    --order(-O): string@[asc desc]  # Order of caches returned
    --ref(-r): string@gh-cache-refs.ref  # Filter by ref, as refs/heads/<branch> or refs/pull/<number>/merge
    --sort(-S): string@[created_at last_accessed_at size_in_bytes]  # Sort fetched caches
    ...gh-repo-opts
]

@requires [--succeed-on-no-caches] [--all]
@example "Delete a cache by id" "gh cache delete <cache_id>"
@example "Delete a cache by key" "gh cache delete <cache_key>"
@example "Delete all caches" "gh cache delete -a"
export extern "gh cache delete" [
    cache?: int@gh-caches.cache | string  # Cache ID or key
    --all(-a)  # Delete all caches
    --ref(-r): string@gh-cache-refs.ref  # Delete by cache key and ref
    --succeed-on-no-caches  # Return exit code 0 if no caches found; requires --all
    ...gh-repo-opts
]

# --- Other command groups -------------------------------------------------------------------------

@example "Print a completion script" "gh completion -s <bash_zsh_fish_powershell>"
@example "Append the `gh` completion script to `~/.bashrc`" "gh completion -s bash o>> ~/.bashrc"
@example "Append the `gh` completion script to `~/.zshrc`" "gh completion -s zsh o>> ~/.zshrc"
export extern "gh completion" [
    --shell(-s): string@[bash zsh fish powershell]  # Shell type
    --help  # Show help for command
]

export extern "gh codespace" [
    --help  # Show help for command
]

@example "Display help" "gh org --help"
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
    ...gh-repo-opts
]

# --- Further commands (from `gh help reference`) --------------------------------------------------

export extern "gh agent-task" [
    --help  # Show help for command
]

export extern "gh agent-task create" [
    description?: string  # Task description
    --base(-b): string@gh-branches.branch  # Base branch for the PR (default: default branch)
    --custom-agent(-a): string  # Custom agent name for the task (e.g. 'my-agent')
    --follow  # Follow agent session logs
    --from-file(-F): path  # Read task description from file ("-" for stdin)
    ...gh-repo-opts
]

@at-most-one [--jq --template]
@at-most-one [--web --json]
export extern "gh agent-task list(ls)" [
    ...gh-jq-template-opts
    --json: list<string@gh-json-agent-task-list>  # Output JSON with the specified fields
    --limit(-L): int  # Maximum number of agent tasks to fetch (default 30)
    --web(-w)  # Open agent tasks in the browser
    --help  # Show help for command
]

@at-most-one [--jq --template]
@at-most-one [--web --json]
export extern "gh agent-task view" [
    pr?: int@gh-prs.pr | string  # Number, URL or branch of the pull request
    --follow  # Follow agent session logs
    ...gh-jq-template-opts
    --json: list<string@gh-json-agent-task-view>  # Output JSON with the specified fields
    --log  # Show agent session logs
    ...gh-repo-opts
    --web(-w)  # Open agent task in the browser
]

@example "Delete a command shortcut" "gh alias delete <alias_name>"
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

@example "List all the aliases `gh` is configured to use" "gh alias ls"
export extern "gh alias list(ls)" [
    --help  # Show help for command
]

@example "Create a `gh` subcommand alias" "gh alias set <pv> '<pr_view>'"
@example "Set a shell command as a `gh` subcommand" "gh alias set -s <alias_name> <command>"
export extern "gh alias set" [
    alias: string  # Alias name
    expansion: string  # Command expansion
    --clobber  # Overwrite existing aliases of the same name
    --shell(-s)  # Declare an alias to be passed through a shell interpreter
    --help  # Show help for command
]

export extern "gh attestation" [
    --help  # Show help for command
]

@at-most-one [--owner --repo]
export extern "gh attestation download" [
    file: path  # Artifact file or OCI image URI
    --digest-alg(-d): string@[sha256 sha512]  # Digest algorithm for the artifact (default "sha256")
    --hostname: string@gh-hosts.hostname  # Configure host to use
    --limit(-L): int  # Maximum number of attestations to fetch (default 30)
    --owner(-o): string@gh-owners.owner  # GitHub organization to scope attestation lookup by
    --predicate-type: string  # Filter attestations by provided predicate type
    --repo(-R): string@gh-repos.full_name  # Repository name in the format <owner>/<repo>
    --help  # Show help for command
]

@requires [--tuf-url] [--tuf-root]
@requires [--tuf-root] [--tuf-url]
export extern "gh attestation trusted-root" [
    --hostname: string@gh-hosts.hostname  # Configure host to use
    --tuf-root: path  # Path to the TUF root.json file on disk
    --tuf-url: string  # URL to the TUF repository mirror
    --verify-only  # Don't output trusted_root.jsonl contents
    --help  # Show help for command
]

@at-most-one [--owner --repo]
@at-most-one [--cert-identity --cert-identity-regex --signer-repo --signer-workflow]
@at-most-one [--jq --template]
export extern "gh attestation verify" [
    file: path  # Artifact file or OCI image URI
    --bundle(-b): path  # Path to bundle JSON or JSONL file on disk
    --bundle-from-oci  # Fetch OCI image attestation bundle from OCI registry
    --cert-identity: string  # Require exact certificate SubjectAlternativeName match
    --cert-identity-regex(-i): string  # Require certificate SAN match against regex
    --cert-oidc-issuer: string  # Require OIDC token issuer to match value
    --custom-trusted-root: path  # Path to trusted_root.jsonl for offline verification
    --deny-self-hosted-runners  # Reject attestations generated on self-hosted runners
    --digest-alg(-d): string@[sha256 sha512]  # Digest algorithm for the artifact (default "sha256")
    ...gh-format-json-opts
    --hostname: string@gh-hosts.hostname  # Configure host to use
    --limit(-L): int  # Maximum number of attestations to fetch (default 30)
    --no-public-good  # Skip attestations signed by Sigstore public good
    --owner(-o): string@gh-owners.owner  # GitHub organization to scope attestation lookup by
    --predicate-type: string  # Require attestation predicate type to match value
    --repo(-R): string@gh-repos.full_name  # Repository name in the format <owner>/<repo>
    --signer-digest: string  # Require signer workflow digest to match value
    --signer-repo: string@gh-repos.full_name  # Require signer workflow repository (OWNER/REPO)
    --signer-workflow: string  # Require signer workflow path ([HOST/]OWNER/REPO/PATH)
    --source-digest: string  # Require source repository digest to match value
    --source-ref: string  # Require source repository git ref to match value
]

@requires [--force] [--hostname]
export extern "gh auth setup-git" [
    --force(-f)  # Force setup for unknown host (requires --hostname)
    --hostname(-h): string@gh-hosts.hostname  # The hostname to configure git for
    --help  # Show help for command
]

@at-most-one [--codespace --repo]
@at-most-one [--codespace --repo-owner]
export extern "gh codespace code" [
    ...gh-codespace-select-opts
    --insiders  # Use the insiders version of Visual Studio Code
    --web(-w)  # Use the web version of Visual Studio Code
]

@at-most-one [--codespace --repo]
@at-most-one [--codespace --repo-owner]
export extern "gh codespace cp" [
    ...file: path  # File
    ...gh-codespace-select-opts
    --expand(-e)  # Expand remote file names on remote shell
    --profile(-p): string  # Name of the SSH profile to use
    --recursive(-r)  # Recursively copy directories
]

@at-most-one [--web --display-name]
@at-most-one [--web --idle-timeout]
@at-most-one [--web --retention-period]
export extern "gh codespace create" [
    --branch(-b): string@gh-branches.branch  # Repository branch
    --default-permissions  # Accept extra permissions requested by codespace
    --devcontainer-path: string  # Path to the devcontainer.json file to use when creating codespace
    --display-name(-d): string  # Display name for the codespace (48 characters or less)
    --idle-timeout: string  # Allowed inactivity before codespace is stopped, e.g. "10m", "1h"
    --location(-l): string@[EastUs SouthEastAsia WestEurope WestUs2]  # Geographic region for the codespace
    --machine(-m): string  # Hardware specifications for the VM
    --repo(-R): string@gh-repos.full_name  # Repository name with owner: user/repo
    --retention-period: string  # Retention period after shutdown (max 30d, e.g. "72h")
    --status(-s)  # Show status of post-create command and dotfiles
    --web(-w)  # Create codespace in the web browser
    --help  # Show help for command
]

@at-most-one [--codespace --repo]
@at-most-one [--codespace --repo-owner]
export extern "gh codespace delete" [
    --all  # Delete all codespaces
    ...gh-codespace-select-opts
    --days: int  # Delete codespaces older than N days
    --force(-f)  # Skip confirmation for codespaces that contain unsaved changes
    --org(-o): string@gh-orgs.org  # The login handle of the organization (admin-only)
    --user(-u): string  # The username to delete codespaces for (used with --org)
]

@at-most-one [--codespace --repo]
@at-most-one [--codespace --repo-owner]
export extern "gh codespace edit" [
    ...gh-codespace-select-opts
    --display-name(-d): string  # Set the display name
    --machine(-m): string  # Set hardware specifications for the VM
]

@at-most-one [--codespace --repo]
@at-most-one [--codespace --repo-owner]
export extern "gh codespace jupyter" [
    ...gh-codespace-select-opts
]

@at-most-one [--jq --template]
@at-most-one [--repo --org]
@at-most-one [--repo --user]
@at-most-one [--web --org]
@at-most-one [--web --user]
export extern "gh codespace list(ls)" [
    ...gh-jq-template-opts
    --json: list<string@gh-json-codespace-list>  # Output JSON with the specified fields
    --limit(-L): int  # Maximum number of codespaces to list (default 30)
    --org(-o): string@gh-orgs.org  # Organization login to list codespaces for (admin-only)
    --repo(-R): string@gh-repos.full_name  # Repository name with owner: user/repo
    --user(-u): string  # The username to list codespaces for (used with --org)
    --web(-w)  # List codespaces in the web browser
    --help  # Show help for command
]

@at-most-one [--codespace --repo]
@at-most-one [--codespace --repo-owner]
export extern "gh codespace logs" [
    ...gh-codespace-select-opts
    --follow(-f)  # Tail and follow the logs
]

@at-most-one [--codespace --repo]
@at-most-one [--codespace --repo-owner]
@at-most-one [--jq --template]
export extern "gh codespace ports" [
    ...gh-codespace-select-opts
    ...gh-jq-template-opts
    --json: list<string@gh-json-codespace-ports>  # Output JSON with the specified fields
]

@at-most-one [--codespace --repo]
@at-most-one [--codespace --repo-owner]
export extern "gh codespace ports forward" [
    ...ports: gh-port-pair  # Remote and local port pairs (REMOTE:LOCAL)
    --all-interfaces  # Listen on all network interfaces
    ...gh-codespace-select-opts
]

@at-most-one [--codespace --repo]
@at-most-one [--codespace --repo-owner]
export extern "gh codespace ports visibility" [
    ...ports: gh-port-visibility  # Port visibility settings (PORT:public|private|org)
    ...gh-codespace-select-opts
]

@at-most-one [--codespace --repo]
@at-most-one [--codespace --repo-owner]
export extern "gh codespace rebuild" [
    ...gh-codespace-select-opts
    --full  # Perform a full rebuild
]

@at-most-one [--codespace --repo]
@at-most-one [--codespace --repo-owner]
export extern "gh codespace ssh" [
    ...gh-codespace-select-opts
    --config  # Write OpenSSH configuration to stdout
    --debug(-d)  # Log debug data to a file
    --debug-file: path  # File path to write debug logs to
    --profile: string  # Name of the SSH profile to use
    --server-port: int  # SSH server port number (0 picks unused)
    --
    ...ssh_args: string  # SSH flags and remote command
]

@at-most-one [--codespace --repo]
@at-most-one [--codespace --repo-owner]
export extern "gh codespace stop" [
    ...gh-codespace-select-opts
    --org(-o): string@gh-orgs.org  # The login handle of the organization (admin-only)
    --user(-u): string  # The username to stop codespace for (used with --org)
]

@at-most-one [--codespace --repo]
@at-most-one [--codespace --repo-owner]
@at-most-one [--jq --template]
export extern "gh codespace view" [
    ...gh-codespace-select-opts
    ...gh-jq-template-opts
    --json: list<string@gh-json-codespace-view>  # Output JSON with the specified fields
]

export extern "gh config clear-cache" [
    --help  # Show help for command
]

@example "Display what Git protocol is being used" "gh config get git_protocol"
export extern "gh config get" [
    key?: string@gh-config-keys.key  # Configuration key
    --host(-h): string@gh-hosts.hostname  # Get per-host setting
    --help  # Show help for command
]

export extern "gh config list(ls)" [
    --host(-h): string@gh-hosts.hostname  # Get per-host configuration
    --help  # Show help for command
]

@example "Set protocol to SSH" "gh config set git_protocol ssh"
@example "Use `delta` in side-by-side mode as the default pager for all `gh` commands" "gh config set pager 'delta --side-by-side'"
@example "Set text editor to Vim" "gh config set editor <vim>"
@example "Reset to default text editor" 'gh config set editor ""'
@example "Disable interactive prompts" "gh config set prompt <disabled>"
@example "Set a specific configuration value" "gh config set <key> <value>"
export extern "gh config set" [
    key?: string@gh-config-keys.key  # Configuration key
    value?: string@gh-config-values.value  # Configuration value
    --host(-h): string@gh-hosts.hostname  # Set per-host setting
    --help  # Show help for command
]

@example "Suggest a command, given a description" 'gh copilot suggest "<Install_git>"'
@example "Suggest a Git command" 'gh copilot suggest -t git "<Undo_the_most_recent_local_commits>"'
@example "Explain a command" 'gh copilot explain "<traceroute_example_com>"'
@example "Configure options" "gh copilot config"
export extern "gh copilot" [
    --remove  # Remove the downloaded Copilot CLI
    --help  # Show help for command
]

export extern "gh discussion" [
    ...gh-repo-opts
]

@at-most-one [--edit --delete]
@at-most-one [--body --body-file]
export extern "gh discussion comment" [
    discussion?: int@gh-discussions.discussion | string  # Discussion number
    --body(-b): string  # Comment body text
    --body-file(-F): path  # Read body text from file ("-" for stdin)
    --delete  # Delete the specified comment
    --edit  # Edit the specified comment
    ...gh-repo-opts
    --yes  # Skip the delete confirmation prompt
]

@at-most-one [--body --body-file]
export extern "gh discussion create" [
    --body(-b): string  # Body for the discussion
    --body-file(-F): path  # Read body text from file ("-" for stdin)
    --category(-c): string  # Category name or slug for the discussion
    --label(-l)*: list<string@gh-labels.label>  # Labels to apply to the discussion
    ...gh-repo-opts
    --title(-t): string  # Title for the discussion
]

@at-most-one [--body --body-file]
export extern "gh discussion edit" [
    discussion?: int@gh-discussions.discussion | string  # Discussion number
    --add-label*: list<string@gh-labels.label>  # Add labels by name
    --body(-b): string  # New body for the discussion
    --body-file(-F): path  # Read body text from file ("-" for stdin)
    --category(-c): string  # New category name or slug for the discussion
    --remove-label*: list<string@gh-labels.label>  # Remove labels by name
    ...gh-repo-opts
    --title(-t): string  # New title for the discussion
]

@at-most-one [--jq --template]
@at-most-one [--web --json]
export extern "gh discussion list(ls)" [
    --after: string  # Cursor for the next page of results
    --answered  # Filter by answered state
    --author(-A): string@gh-users.login  # Filter by author
    --category(-c): string  # Filter by category name or slug
    ...gh-jq-template-opts
    --json: list<string@gh-json-discussion-list>  # Output JSON with the specified fields
    --label(-l)*: list<string@gh-labels.label>  # Filter by label
    --limit(-L): int  # Maximum number of discussions to fetch (default 30)
    --order: string@[asc desc]  # Order of results (default "desc")
    ...gh-repo-opts
    --search(-S): string  # Search discussions with query
    --sort: string@[created updated]  # Sort by field (default "updated")
    --state(-s): string@[open closed all]  # Filter by state (default "open")
    --web(-w)  # List discussions in the web browser
]

@at-most-one [--jq --template]
@at-most-one [--comments --json]
@at-most-one [--comments --web]
@at-most-one [--web --json]
export extern "gh discussion view" [
    discussion?: int@gh-discussions.discussion | string  # Discussion number
    --after: string  # Cursor for the next page
    --comments(-c)  # View discussion comments
    ...gh-jq-template-opts
    --json: list<string@gh-json-discussion-view>  # Output JSON with the specified fields
    --limit(-L): int  # Maximum number of comments or replies to fetch (default 30)
    --order: string@[oldest newest]  # Order of comments or replies (default "newest")
    ...gh-repo-opts
    --web(-w)  # Open a discussion in the browser
]

# --- gh event -------------------------------------------------------------------------------------

export extern "gh event" [
    --help  # Show help for command
]

@at-most-one [--resource --subscription]
@at-most-one [--jq --template]
@at-most-one [--count --follow]
export extern "gh event listen" [
    --count: int  # Exit after this many events (default 1)
    --event*: list<string@$GH_EVENT_TYPES>  # Event types to listen to
    --follow  # Keep listening for events until stopped
    ...gh-jq-template-opts
    --resource: string  # URL of the pull request to listen to
    --subscription: string@gh-event-subscriptions.subscription  # Existing subscription ID
    --timeout: string  # Stop listening after duration (e.g. "30m", "1h")
    --help  # Show help for command
]

export extern "gh event subscription" [
    --help  # Show help for command
]

@at-most-one [--jq --template]
export extern "gh event subscription create" [
    --event*: list<string@$GH_EVENT_TYPES>  # Event types to subscribe to
    ...gh-jq-template-opts
    --json: list<string@gh-json-event-subscription>  # Output JSON with the specified fields
    --resource: string  # URL of the resource to subscribe to
    --help  # Show help for command
]

export extern "gh event subscription delete" [
    subscription: string@gh-event-subscriptions.subscription  # Subscription ID
    --help  # Show help for command
]

@at-most-one [--jq --template]
export extern "gh event subscription list(ls)" [
    ...gh-jq-template-opts
    --json: list<string@gh-json-event-subscription>  # Output JSON with the specified fields
    --limit(-L): int  # Maximum subscriptions to list (default 30)
    --help  # Show help for command
]

@at-most-one [--jq --template]
export extern "gh event subscription view" [
    subscription: string@gh-event-subscriptions.subscription  # Subscription ID
    ...gh-jq-template-opts
    --json: list<string@gh-json-event-subscription>  # Output JSON with the specified fields
    --help  # Show help for command
]

export extern "gh extension browse" [
    --debug  # Log debug output to a temporary file
    --single-column(-s)  # Render TUI with only one column of text
    --help  # Show help for command
]

export extern "gh extension create" [
    name?: string  # Name of the new extension
    --precompiled: string@[go other]  # Create a precompiled extension (go or other)
    --help  # Show help for command
]

export extern "gh extension exec" [
    extension: string@gh-extensions.extension  # Installed extension name
    ...args: string  # Arguments passed to the extension
    --help  # Show help for command
]

export extern "gh extension install" [
    repo: string@gh-repos.full_name  # Extension repository ([HOST/]OWNER/REPO or "." )
    --force  # Force upgrade extension if already installed
    --pin: string  # Pin extension to a release tag or commit ref
    --help  # Show help for command
]

export extern "gh extension list(ls)" [
    --help  # Show help for command
]

export extern "gh extension remove(uninstall)" [
    extension?: string@gh-extensions.extension  # Extension name
    --help  # Show help for command
]

@at-most-one [--jq --template]
@at-most-one [--web --json]
export extern "gh extension search" [
    ...query: string  # Search keywords
    ...gh-jq-template-opts
    --json: list<string@gh-json-extension-search>  # Output JSON with the specified fields
    --license*: list<string@gh-licenses.license>  # Filter based on license type
    --limit(-L): int  # Maximum number of extensions to fetch (default 30)
    --order: string@[asc desc]  # Result sort order when --sort is set (default "desc")
    --owner*: list<string@gh-owners.owner>  # Filter on owner
    --sort: string@[forks help-wanted-issues stars updated]  # Sort fetched extension repositories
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

@example "Add a GPG key to the authorized GitHub account by specifying the key file" "gh gpg-key add <path_to_key_file>"
export extern "gh gpg-key add" [
    file?: path  # File
    --title(-t): string  # Title for the new key
    --help  # Show help for command
]

@example "Delete a GPG key from the authorized GitHub account" "gh gpg-key delete <key_id>"
export extern "gh gpg-key delete" [
    gpg-key?: string@gh-gpg-keys.gpg-key  # GPG key ID
    --yes(-y)  # Skip the confirmation prompt
    --help  # Show help for command
]

@example "List GPG keys in the authorized GitHub account" "gh gpg-key ls"
export extern "gh gpg-key list(ls)" [
    --help  # Show help for command
]

export extern "gh issue artifact" [
    ...gh-repo-opts
]

@at-most-one [--body --body-file]
export extern "gh issue artifact create(new)" [
    issue?: int@gh-issues.issue | string  # Number or URL of the issue
    ...file: path  # File
    --attach*: gh-attachment  # Attach an image or video file (FILE or FILE#ALT)
    --body(-b): string  # Content for a single document
    --body-file(-F): path  # Read single artifact content from file ("-" for stdin)
    --name: string  # Name for a single artifact
    ...gh-repo-opts
    --type: string@[generic plan embedded_html]  # Type for documents
]

export extern "gh issue artifact delete" [
    issue?: int@gh-issues.issue | string  # Number or URL of the issue
    ...gh-repo-opts
    --yes  # Confirm deletion without prompting
]

@at-most-one [--clobber --skip-existing]
@at-most-one [--dir --output]
export extern "gh issue artifact download" [
    issue?: int@gh-issues.issue | string  # Number or URL of the issue
    --clobber  # Overwrite existing files of the same name
    --dir(-D): directory  # Directory to download files into (default ".")
    --output(-O): path  # Output path for single artifact ("-" for stdout)
    ...gh-repo-opts
    --skip-existing  # Skip downloading when files of the same name exist
    --version: int  # Download the version with this number from the edit history
]

@at-most-one [--body --body-file]
export extern "gh issue artifact edit" [
    issue?: int@gh-issues.issue | string  # Number or URL of the issue
    --attach*: gh-attachment  # Attach an image or video file (FILE or FILE#ALT)
    --body(-b): string  # New content; for a link, a URL
    --body-file(-F): path  # Read new content from file (use "-" to read from standard input)
    --name: string  # New name
    ...gh-repo-opts
    --restore-version: int  # Restore the version with this number from the edit history
]

@at-most-one [--jq --template]
export extern "gh issue artifact list(ls)" [
    issue?: int@gh-issues.issue | string  # Number or URL of the issue
    ...gh-jq-template-opts
    --json: list<string@gh-json-issue-artifact-list>  # Output JSON with the specified fields
    --limit(-L): int  # Maximum number of artifacts to fetch
    ...gh-repo-opts
    --type: string@[generic plan link embedded_html]  # Filter by type
]

@at-most-one [--jq --template]
@at-most-one [--version --json]
@at-most-one [--version --web]
@at-most-one [--web --json]
export extern "gh issue artifact view" [
    issue?: int@gh-issues.issue | string  # Number or URL of the issue
    ...gh-jq-template-opts
    --json: list<string@gh-json-issue-artifact-view>  # Output JSON with the specified fields
    ...gh-repo-opts
    --version: int  # Show the version with this number from the edit history
    --web(-w)  # Open a document's page on GitHub, or a link's URL
]

export extern "gh issue delete" [
    issue?: int@gh-issues.issue | string  # Number or URL of the issue
    ...gh-repo-opts
    --yes  # Confirm deletion without prompting
]

@at-most-one [--list --branch-repo]
@at-most-one [--list --base]
@at-most-one [--list --checkout]
@at-most-one [--list --name]
@at-most-one [--list --worktree]
export extern "gh issue develop" [
    issue?: int@gh-issues.issue(state: OPEN) | string  # Number or URL of the issue
    --base(-b): string@gh-branches.branch  # Name of the remote branch you want to make your new branch from
    --branch-repo: string@gh-repos.full_name  # Repository in which to create the new branch
    --checkout(-c)  # Checkout the branch after creating it
    --list(-l)  # List linked branches for the issue
    --name(-n): string  # Name of the branch to create
    ...gh-repo-opts
    --worktree: path  # Check out the branch into a worktree at the given path
]

export extern "gh issue lock" [
    issue?: int@gh-issues.issue | string  # Number or URL of the issue
    --reason(-r): string@[off_topic resolved spam too_heated]  # Reason for locking the conversation
    ...gh-repo-opts
]

export extern "gh issue pin" [
    issue?: int@gh-issues.issue(state: OPEN) | string  # Number or URL of the issue
    ...gh-repo-opts
]

export extern "gh issue transfer" [
    issue?: int@gh-issues.issue(state: OPEN) | string  # Number or URL of the issue
    repo?: string@gh-repos.full_name  # Repository as [HOST/]OWNER/REPO
    ...gh-repo-opts
]

export extern "gh issue unlock" [
    issue?: int@gh-issues.issue | string  # Number or URL of the issue
    ...gh-repo-opts
]

export extern "gh issue unpin" [
    issue?: int@gh-issues.issue | string  # Number or URL of the issue
    ...gh-repo-opts
]

@example "Clone labels from a specific repository into the repository in the current directory" "gh label clone <owner>/<repository>"
export extern "gh label clone" [
    repo?: string@gh-repos.full_name  # Repository as [HOST/]OWNER/REPO
    --force(-f)  # Overwrite labels in the destination repository
    ...gh-repo-opts
]

@example "Delete a label for the repository in the current directory, prompting for confirmation" "gh label delete <name>"
export extern "gh label delete" [
    label?: string@gh-labels.label  # Label name
    ...gh-repo-opts
    --yes  # Confirm deletion without prompting
]

@example "Update the name and description for a specific label for the repository in the current directory" 'gh label edit <name> -n <new_name> -d "<description>"'
export extern "gh label edit" [
    label?: string@gh-labels.label  # Label name
    --color(-c): string  # Color of the label
    --description(-d): string  # Description of the label
    --name(-n): string  # New name of the label
    ...gh-repo-opts
]

export extern "gh licenses" [
    --help  # Show help for command
]

@example "List organizations for the authenticated user" "gh org ls"
@example "List a certain amount of organizations (defaults to 30)" "gh org ls -L <100>"
export extern "gh org list(ls)" [
    --limit(-L): int  # Maximum number of organizations to list (default 30)
    --help  # Show help for command
]

export extern "gh pr lock" [
    pr?: int@gh-prs.pr | string  # Number, URL or branch of the pull request
    --reason(-r): string@[off_topic resolved spam too_heated]  # Reason for locking the conversation
    ...gh-repo-opts
]

@at-most-one [--body --body-file]
export extern "gh pr revert" [
    pr?: int@gh-prs.pr(state: MERGED) | string  # Number or URL of the merged pull request
    --body(-b): string  # Body for the revert pull request
    --body-file(-F): path  # Read body text from file (use "-" to read from standard input)
    --draft(-d)  # Mark revert pull request as a draft
    ...gh-repo-opts
    --title(-t): string  # Title for the revert pull request
]

export extern "gh pr unlock" [
    pr?: int@gh-prs.pr | string  # Number, URL or branch of the pull request
    ...gh-repo-opts
]

export extern "gh pr update-branch" [
    pr?: int@gh-prs.pr(state: OPEN) | string  # Number, URL or branch of the pull request
    --rebase  # Update PR branch by rebasing on top of latest base branch
    ...gh-repo-opts
]

@example "Run a specific preview command" "gh preview <command>"
export extern "gh preview" [
    --help  # Show help for command
]

export extern "gh preview prompter" [
    prompt-type?: string@[select multi-select multi-select-with-search input password confirm auth-token confirm-deletion input-hostname markdown-editor]  # Prompt type
    --help  # Show help for command
]

@at-most-one [--jq --template]
@example "Close a project" "gh project close <number> --owner <owner>"
export extern "gh project close" [
    project?: int@gh-owner-projects.number | string  # Project number
    ...gh-format-json-opts
    --owner: string@gh-owners.owner  # Login of the owner. Use "@me" for the current user.
    --undo  # Reopen a closed project
]

@at-most-one [--jq --template]
export extern "gh project copy" [
    project?: int@gh-source-projects.number | string  # Project number
    --drafts  # Include draft issues when copying
    ...gh-format-json-opts
    --source-owner: string@gh-owners.owner  # Login of the source owner. Use "@me" for the current user.
    --target-owner: string@gh-owners.owner  # Login of the target owner. Use "@me" for the current user.
    --title: string  # Title for the new project
]

@at-most-one [--jq --template]
@example "Create a new project" "gh project create --owner <owner> --title <project_title>"
export extern "gh project create" [
    ...gh-format-json-opts
    --owner: string@gh-owners.owner  # Login of the owner. Use "@me" for the current user.
    --title: string  # Title for the project
]

@at-most-one [--jq --template]
export extern "gh project delete" [
    project?: int@gh-owner-projects.number | string  # Project number
    ...gh-format-json-opts
    --owner: string@gh-owners.owner  # Login of the owner. Use "@me" for the current user.
]

@at-most-one [--jq --template]
export extern "gh project edit" [
    project?: int@gh-owner-projects.number | string  # Project number
    --description(-d): string  # New description of the project
    ...gh-format-json-opts
    --owner: string@gh-owners.owner  # Login of the owner. Use "@me" for the current user.
    --readme: string  # New readme for the project
    --title: string  # New title for the project
    --visibility: string@[PUBLIC PRIVATE]  # Change project visibility
]

@at-most-one [--jq --template]
export extern "gh project field-create" [
    project?: int@gh-owner-projects.number | string  # Project number
    --data-type: string@[TEXT SINGLE_SELECT DATE NUMBER]  # Data type of the new field
    ...gh-format-json-opts
    --name: string  # Name of the new field
    --owner: string@gh-owners.owner  # Login of the owner. Use "@me" for the current user.
    --single-select-options*: list<string>  # Options for SINGLE_SELECT data type
]

@at-most-one [--jq --template]
export extern "gh project field-delete" [
    ...gh-format-json-opts
    --id: string  # ID of the field to delete
]

@at-most-one [--jq --template]
export extern "gh project field-list" [
    project?: int@gh-owner-projects.number | string  # Project number
    ...gh-format-json-opts
    --limit(-L): int  # Maximum number of fields to fetch (default 30)
    --owner: string@gh-owners.owner  # Login of the owner. Use "@me" for the current user.
]

@at-most-one [--jq --template]
@example "Add an item (issue or pull request) to a project" "gh project item-add <number> --owner <owner> --url <issue_or_pr_url>"
export extern "gh project item-add" [
    project?: int@gh-owner-projects.number | string  # Project number
    ...gh-format-json-opts
    --owner: string@gh-owners.owner  # Login of the owner. Use "@me" for the current user.
    --url: string  # URL of the issue or pull request to add to the project
]

@at-most-one [--jq --template]
export extern "gh project item-archive" [
    project?: int@gh-owner-projects.number | string  # Project number
    ...gh-format-json-opts
    --id: string  # ID of the item to archive
    --owner: string@gh-owners.owner  # Login of the owner. Use "@me" for the current user.
    --undo  # Unarchive an item
]

@at-most-one [--jq --template]
export extern "gh project item-create" [
    project?: int@gh-owner-projects.number | string  # Project number
    --body: string  # Body for the draft issue
    ...gh-format-json-opts
    --owner: string@gh-owners.owner  # Login of the owner. Use "@me" for the current user.
    --title: string  # Title for the draft issue
]

@at-most-one [--jq --template]
export extern "gh project item-delete" [
    project?: int@gh-owner-projects.number | string  # Project number
    ...gh-format-json-opts
    --id: string  # ID of the item to delete
    --owner: string@gh-owners.owner  # Login of the owner. Use "@me" for the current user.
]

@at-most-one [--jq --template]
@at-most-one [--field --field-id]
@at-most-one [--url --id]
@at-most-one [--text --number --date --single-select-option-id --iteration-id --value --clear]
export extern "gh project item-edit" [
    project?: int@gh-owner-projects.number | string  # Project number
    --body: string  # Body of the draft issue item
    --clear  # Remove field value
    --date: string  # Date value for the field (YYYY-MM-DD)
    --field: string  # Name of the field to update
    --field-id: string  # ID of the field to update
    ...gh-format-json-opts
    --id: string  # ID of the item to edit
    --iteration-id: string  # ID of the iteration value to set on the field
    --number: string  # Number value for the field
    --owner: string@gh-owners.owner  # Login of the owner. Use "@me" for the current user.
    --project-id: string  # ID of the project to which the field belongs to
    --single-select-option-id: string  # ID of the single select option value to set on the field
    --text: string  # Text value for the field
    --title: string  # Title of the draft issue item
    --url: string  # URL of the issue or pull request whose project item to edit
    --value: string  # Value to set on the field named by --field
]

@at-most-one [--jq --template]
@at-most-one [--field --field-id --format]
@example "List items in a project" "gh project item-list <number> --owner <owner>"
export extern "gh project item-list" [
    project?: int@gh-owner-projects.number | string  # Project number
    --field*: string  # Name of a field to show as an extra column
    --field-id*: string  # ID of a field to show as an extra column
    ...gh-format-json-opts
    --limit(-L): int  # Maximum number of items to fetch (default 30)
    --owner: string@gh-owners.owner  # Login of the owner. Use "@me" for the current user
    --query: string  # Filter items with Projects query syntax
]

@at-most-one [--repo --team]
export extern "gh project link" [
    project?: int@gh-owner-projects.number | string  # Project number
    --owner: string@gh-owners.owner  # Login of the owner. Use "@me" for the current user.
    --repo(-R): string@gh-repos.full_name  # The repository to be linked to this project
    --team(-T): string  # The team to be linked to this project
    --help  # Show help for command
]

@at-most-one [--jq --template]
@example "List projects owned by the currently authenticated user" "gh project ls"
@example "List projects owned by a specific user or organization" "gh project ls --owner <owner>"
export extern "gh project list(ls)" [
    --closed  # Include closed projects
    ...gh-format-json-opts
    --limit(-L): int  # Maximum number of projects to fetch (default 30)
    --owner: string@gh-owners.owner  # Login of the owner
    --web(-w)  # Open projects list in the browser
]

@at-most-one [--jq --template]
export extern "gh project mark-template" [
    project?: int@gh-owner-projects.number | string  # Project number
    ...gh-format-json-opts
    --owner: string@gh-owners.owner  # Login of the org owner.
    --undo  # Unmark the project as a template.
]

@at-most-one [--repo --team]
export extern "gh project unlink" [
    project?: int@gh-owner-projects.number | string  # Project number
    --owner: string@gh-owners.owner  # Login of the owner. Use "@me" for the current user.
    --repo(-R): string@gh-repos.full_name  # The repository to be unlinked from this project
    --team(-T): string  # The team to be unlinked from this project
    --help  # Show help for command
]

@at-most-one [--jq --template]
@example "View a project by number" "gh project view <number> --owner <owner>"
export extern "gh project view" [
    project?: int@gh-owner-projects.number | string  # Project number
    ...gh-format-json-opts
    --owner: string@gh-owners.owner  # Login of the owner. Use "@me" for the current user.
    --web(-w)  # Open a project in the browser
]

export extern "gh release delete-asset" [
    tag?: string@gh-releases.tag  # Release tag
    asset?: string@gh-release-assets.asset  # Asset name
    ...gh-repo-opts
    --yes(-y)  # Skip the confirmation prompt
]

export extern "gh release edit" [
    tag?: string@gh-releases.tag  # Release tag
    --discussion-category: string  # Start a discussion in category when publishing draft
    --draft[=]: bool  # Save the release as a draft (--draft=false publishes it)
    --latest[=]: bool  # Mark the release as "Latest" (--latest=false: not latest)
    --notes(-n): string  # Release notes
    --notes-file(-F): path  # Read release notes from file ("-" for stdin)
    --prerelease[=]: bool  # Mark release as a prerelease (--prerelease=false clears)
    ...gh-repo-opts
    --tag: string  # The name of the tag
    --target: string@gh-branches.branch  # Target branch or full commit SHA (default [main branch])
    --title(-t): string  # Release title
    --verify-tag  # Abort if git tag does not exist in remote repository
]

@at-most-one [--jq --template]
export extern "gh release verify" [
    tag?: string@gh-releases.tag  # Release tag
    --format: string@[json]  # Output format
    ...gh-jq-template-opts
    ...gh-repo-opts
]

@at-most-one [--jq --template]
export extern "gh release verify-asset" [
    tag?: string@gh-releases.tag  # Release tag
    file?: path  # File
    --format: string@[json]  # Output format
    ...gh-jq-template-opts
    ...gh-repo-opts
]

export extern "gh repo archive" [
    repo?: string@gh-repos.full_name  # Repository as [HOST/]OWNER/REPO
    --yes(-y)  # Skip the confirmation prompt
    --help  # Show help for command
]

export extern "gh repo autolink" [
    ...gh-repo-opts
]

export extern "gh repo autolink create(new)" [
    key_prefix: string  # Autolink key prefix
    url_template: string  # Target URL template with <num> placeholder
    --numeric(-n)  # Mark autolink as numeric
    ...gh-repo-opts
]

export extern "gh repo autolink delete" [
    autolink?: int@gh-autolinks.autolink | string  # Autolink ID
    ...gh-repo-opts
    --yes  # Confirm deletion without prompting
]

@at-most-one [--jq --template]
@at-most-one [--web --json]
export extern "gh repo autolink list(ls)" [
    ...gh-jq-template-opts
    --json: list<string@gh-json-repo-autolink-list>  # Output JSON with the specified fields
    ...gh-repo-opts
    --web(-w)  # List autolink references in the web browser
]

@at-most-one [--jq --template]
export extern "gh repo autolink view" [
    autolink?: int@gh-autolinks.autolink | string  # Autolink ID
    ...gh-jq-template-opts
    --json: list<string@gh-json-repo-autolink-view>  # Output JSON with the specified fields
    ...gh-repo-opts
]

export extern "gh repo deploy-key" [
    ...gh-repo-opts
]

export extern "gh repo deploy-key add" [
    file?: path  # File
    --allow-write(-w)  # Allow write access for the key
    ...gh-repo-opts
    --title(-t): string  # Title of the new key
]

export extern "gh repo deploy-key delete" [
    deploy-key?: int@gh-deploy-keys.deploy-key | string  # Deploy key ID
    ...gh-repo-opts
]

@at-most-one [--jq --template]
export extern "gh repo deploy-key list(ls)" [
    ...gh-jq-template-opts
    --json: list<string@gh-json-repo-deploy-key-list>  # Output JSON with the specified fields
    ...gh-repo-opts
]

export extern "gh repo gitignore" [
    --help  # Show help for command
]

export extern "gh repo gitignore list(ls)" [
    --help  # Show help for command
]

export extern "gh repo gitignore view" [
    gitignore?: string@gh-gitignores.gitignore  # Gitignore template
    --help  # Show help for command
]

export extern "gh repo license" [
    --help  # Show help for command
]

export extern "gh repo license list(ls)" [
    --help  # Show help for command
]

export extern "gh repo license view" [
    license?: string@gh-licenses.license  # License key
    --web(-w)  # Open https://choosealicense.com/ in the browser
    --help  # Show help for command
]

@at-most-one [--jq --template]
export extern "gh repo read-dir" [
    path?: string  # Directory path inside the repository
    ...gh-jq-template-opts
    --json: list<string@gh-json-repo-read-dir>  # Output JSON with the specified fields
    --ref: string@gh-branches.branch  # The branch, tag, or commit to list from
    ...gh-repo-opts
]

@at-most-one [--jq --template]
@at-most-one [--json --output]
export extern "gh repo read-file" [
    path: string  # File path inside the repository
    --allow-escape-sequences  # Allow printing terminal escape sequences
    --clobber  # Overwrite the output path if it already exists
    ...gh-jq-template-opts
    --json: list<string@gh-json-repo-read-file>  # Output JSON with the specified fields
    --output(-o): path  # Write the file to a path instead of stdout
    --ref: string@gh-branches.branch  # The branch, tag, or commit to read from
    ...gh-repo-opts
]

export extern "gh repo rename" [
    new_name?: string  # New name for the repository
    ...gh-repo-opts
    --yes(-y)  # Skip the confirmation prompt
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
    ...gh-repo-opts
    --web(-w)  # Open the branch rules page in a web browser
]

export extern "gh ruleset list(ls)" [
    --limit(-L): int  # Maximum number of rulesets to list (default 30)
    --org(-o): string@gh-orgs.org  # List organization-wide rulesets for the provided organization
    --parents(-p)  # Include higher-level inherited rulesets (default true)
    ...gh-repo-opts
    --web(-w)  # Open the list of rulesets in the web browser
]

export extern "gh ruleset view" [
    ruleset?: int@gh-rulesets.ruleset | string  # Ruleset ID
    --org(-o): string@gh-orgs.org  # Organization name for an org-level ruleset ID
    --parents(-p)  # Include higher-level inherited rulesets (default true)
    ...gh-repo-opts
    --web(-w)  # Open the ruleset in the browser
]

export extern "gh run delete" [
    run?: int@gh-runs.run | string  # Workflow run ID
    ...gh-repo-opts
]

@at-most-one [--org --env --user]
@example "Remove a secret for the current repository" "gh secret remove <name>"
@example "Remove a secret for a specific organization" "gh secret remove <name> -o <organization>"
export extern "gh secret delete(remove)" [
    secret?: string@gh-secrets.secret  # Secret name
    --app(-a): string@[actions agents codespaces dependabot]  # Application to delete the secret from
    --env(-e): string@gh-environments.environment  # Delete a secret for an environment
    --org(-o): string@gh-orgs.org  # Delete a secret for an organization
    ...gh-repo-opts
    --user(-u)  # Delete a secret for your user
]

export extern "gh skill" [
    --help  # Show help for command
]

@at-most-one [--from-local --pin]
@at-most-one [--from-local --upstream]
@at-most-one [--dir --agent]
@at-most-one [--dir --scope]
export extern "gh skill install(add)" [
    repo?: string@gh-repos.full_name  # Source repository or local path
    skill?: string  # Skill name, optionally SKILL@VERSION
    --agent: string@$GH_SKILL_AGENTS  # Target agent to install skills for
    --all  # Install all skills without prompting
    --allow-hidden-dirs  # Include skills located in hidden directories
    --dir: directory  # Install to a custom directory
    --force(-f)  # Overwrite existing skills without prompting
    --from-local  # Treat target as a local directory instead of a repo
    --pin: string  # Pin to a specific git tag or commit SHA
    --scope: string@[project user]  # Installation scope (default "project")
    --upstream  # Install from upstream source for republished skills
    --help  # Show help for command
]

@at-most-one [--jq --template]
@at-most-one [--dir --agent]
@at-most-one [--dir --scope]
export extern "gh skill list(ls)" [
    --agent: string@$GH_SKILL_AGENTS  # Filter by target agent
    --dir: directory  # Scan a custom directory for installed skills
    ...gh-jq-template-opts
    --json: list<string@gh-json-skill-list>  # Output JSON with the specified fields
    --scope: string@[project user]  # Filter by installation scope
    --help  # Show help for command
]

export extern "gh skill preview(show)" [
    repo: string@gh-repos.full_name  # Source repository ([HOST/]OWNER/REPO)
    skill?: string  # Skill name to preview
    --allow-hidden-dirs  # Include skills located in hidden directories
    --help  # Show help for command
]

@at-most-one [--fix --dry-run]
export extern "gh skill publish" [
    file?: path  # File
    --dry-run  # Validate without publishing
    --fix  # Auto-fix skill validation issues without publishing
    --tag: string  # Version tag for the release (e.g. v1.0.0)
    --help  # Show help for command
]

@at-most-one [--jq --template]
export extern "gh skill search" [
    ...query: string  # Search keywords
    ...gh-jq-template-opts
    --json: list<string@gh-json-skill-search>  # Output JSON with the specified fields
    --limit(-L): int  # Maximum number of results per page (default 15)
    --owner: string@gh-owners.owner  # Filter results to a specific GitHub user or organization
    --page: int  # Page number of results to fetch (default 1)
    --help  # Show help for command
]

export extern "gh skill update" [
    ...skill: string@gh-skills.skill  # Skill name
    --all  # Update all skills without prompting
    --dir: directory  # Scan a custom directory for installed skills
    --dry-run  # Report available updates without modifying files
    --force  # Re-download even if already up to date
    --unpin  # Clear pinned version and include pinned skills in update
    --help  # Show help for command
]

@example "Add an SSH key to the currently authenticated user's account" "gh ssh-key add <path_to_key_pub>"
@example "Add an SSH key to the currently authenticated user's account with a specific title" "gh ssh-key add -t <title> <path_to_key_pub>"
export extern "gh ssh-key add" [
    file?: path  # File
    --title(-t): string  # Title for the new key
    --type: string@[authentication signing]  # SSH key type (default "authentication")
    --help  # Show help for command
]

export extern "gh ssh-key delete" [
    ssh-key?: int@gh-ssh-keys.ssh-key | string  # SSH key ID
    --yes(-y)  # Skip the confirmation prompt
    --help  # Show help for command
]

@example "List SSH keys for the currently authenticated user" "gh ssh-key ls"
export extern "gh ssh-key list(ls)" [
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

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
