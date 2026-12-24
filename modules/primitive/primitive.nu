const base = 'https://primitivesystems.dev/v1'
const job_name = '^[A-Za-z0-9_-]{1,128}$'
const version_id = '^ver_[0-9a-f]{32}$'
const request_key = '^[A-Za-z0-9_.:/-]{1,128}$'
const project_id = '^prj_[0-9a-f]{32}$'
const run_id = '^run_[0-9a-f]{32}$'
const pending = [queued starting running retry_wait cancel_requested]
const terminal = [succeeded failed cancelled timed_out]
const uncertain = 'Check Runs before retrying the same input and key.'

# Match saved Primitive run responses to receipts without contacting the service.
export def reconcile [
    runs: list<record> # One saved GET response per run, in any order
    --include-output # Include inline results only for matching successful runs
]: table -> table {
    let receipts = $in | checked-receipts
    $receipts | each {|receipt|
        let matches = $runs | where {|run| $run.id? == $receipt.id}
        let run = $matches | get -o 0
        let status = if ($matches | length) == 1 and (matches-job $run $receipt) {
            $run.status
        }
        let next = if ($matches | is-empty) {
            'missing'
        } else if $status == null {
            'conflict'
        } else if $status in $pending {
            'wait'
        } else if $status != 'succeeded' {
            'inspect'
        } else if $run.output? == null {
            'no-inline-output'
        } else {
            'ready'
        }
        let row = $receipt | merge {status: $status, next: $next}
        if $include_output {
            $row | insert output (if $next == 'ready' { $run.output })
        } else {
            $row
        }
    }
}

# Check each distinct receipt once. Never submit, cancel or replay a run.
export def refresh [
    --include-output # Return successful inline output as an additional column
]: table -> table {
    let receipts = $in
    let distinct = $receipts | checked-receipts
    let project = check-project
    if ($distinct | any {|r| $r.projectId != $project}) {
        error make {msg: 'Check the project on every receipt'}
    }
    let runs = $distinct | each {|r|
        let run = request $'/runs/($r.id)'
        if $run.id? != $r.id { error make {msg: 'Unexpected run ID'} }
        $run
    }
    $receipts | reconcile $runs --include-output=$include_output
}

# Send one approved JSON object to an existing development job. This can use credit.
export def submit [
    job: string # Deployed job name
    version: string # Reviewed active version ID
    key: string # Stable idempotency key saved with this input before submitting
    --send # Authorize one POST after the project and version checks
]: record -> record {
    let input = $in
    if not $send { error make {msg: 'Review the input and credit budget before adding --send'} }
    if $job !~ $job_name or $version !~ $version_id or $key !~ $request_key {
        error make {msg: 'Check the job name, version ID and saved key'}
    }
    let body = {input: $input} | to json --raw
    if ($body | encode utf-8 | bytes length) > 262144 {
        error make {msg: 'Keep the entire JSON request within 256 KiB'}
    }
    let project = check-project --submit
    let jobs = request '/jobs'
    let active = $jobs.items | where name == $job | get activeVersionId
    if $active != [$version] { error make {msg: 'Check the active job version'} }
    let receipt = {projectId: $project, key: $key, job: $job, versionId: $version}
    let run = request $'/jobs/($job)/runs' --body $body --key $key
    if not (matches-job $run $receipt) or ($run.id? | describe) != 'string' or $run.id !~ $run_id {
        error make {msg: $'Unexpected receipt. ($uncertain)'}
    }
    $receipt | insert id $run.id
}

def matches-job [run: record, receipt: record] {
    $run.job? == $receipt.job and $run.versionId? == $receipt.versionId and (
        $run.status? in $pending or $run.status? in $terminal
    )
}

# Count redeliveries once. Never silently pick between inconsistent identifiers.
def checked-receipts []: table -> table {
    let rows = $in
    if ($rows | length) not-in 1..25 { error make {msg: 'Provide 1 to 25 receipts'} }
    let distinct = $rows | select projectId key job versionId id | uniq
    for row in $distinct {
        if ($row | values | any {|field| ($field | describe) != 'string'}) or (
            $row.id !~ $run_id or $row.projectId !~ $project_id or
            $row.job !~ $job_name or $row.versionId !~ $version_id or
            $row.key !~ $request_key
        ) { error make {msg: 'Invalid receipt'} }
    }
    if ($distinct | get projectId | uniq | length) != 1 or (
        ($distinct | get key | uniq | length) != ($distinct | length) or
        ($distinct | get id | uniq | length) != ($distinct | length)
    ) { error make {msg: 'Use one project and one run per distinct request key'} }
    $distinct | each {|row| $row | insert copies ($rows | where id == $row.id | length) }
}

def check-project [--submit] {
    let project = $env.PRIMITIVE_PROJECT_ID? | default ''
    if $project !~ $project_id { error make {msg: 'Set PRIMITIVE_PROJECT_ID'} }
    let me = request '/me'
    if not ($me.scopes? | describe | str starts-with 'list') {
        error make {msg: 'Missing project key scopes'}
    }
    if $me.projectId? != $project or $me.environment? != 'development' or (
        'read' not-in $me.scopes or ($submit and 'run' not-in $me.scopes)
    ) { error make {msg: 'Check the development project and key scopes'} }
    $project
}

def request [path: string, --body: string, --key: string] {
    let token = $env.PRIMITIVE_API_KEY? | default ''
    if $token !~ '^[A-Za-z0-9_.-]{16,256}$' { error make {msg: 'Set PRIMITIVE_API_KEY'} }
    let headers = {Authorization: $'Bearer ($token)', Accept: 'application/json'}
    let url = $base + $path
    let response = try {
        if $body == null {
            http get --full --raw --allow-errors --redirect-mode manual --max-time 8sec --headers $headers $url
        } else {
            let headers = $headers | insert Idempotency-Key $key
            http post --full --raw --allow-errors --redirect-mode manual --max-time 8sec --headers $headers --content-type application/json $url $body
        }
    } catch { null }
    let expected = if $body == null { 200 } else { 202 }
    let hint = if $body == null { 'Check the original run.' } else { $uncertain }
    if $response.status? != $expected {
        let code = $response.status? | default 'unavailable'
        error make {msg: $'Primitive HTTP ($code). ($hint)'}
    }
    let result = try { $response.body | from json --strict } catch { null }
    if not ($result | describe | str starts-with 'record') {
        error make {msg: $'Unexpected response. ($hint)'}
    }
    $result
}
