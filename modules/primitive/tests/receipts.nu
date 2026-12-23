use std/assert
use ../primitive.nu

let first = {
    projectId: 'prj_11111111111111111111111111111111'
    key: 'inventory/week-10'
    job: inventory
    versionId: 'ver_22222222222222222222222222222222'
    id: 'run_33333333333333333333333333333333'
}
let second = $first | merge {key: 'inventory/week-11', id: 'run_44444444444444444444444444444444'}
let a = $first | select id job versionId | merge {status: succeeded, output: {units: 12}}
let b = $second | select id job versionId | merge {status: retry_wait, output: 'partial'}

let rows = [$first $second $first] | primitive reconcile [$b $a]
assert equal $rows.copies [2 1]
assert equal $rows.next [ready wait]
assert ('output' not-in ($rows | columns))
let with_output = [$first $second] | primitive reconcile [$a $b] --include-output
assert equal $with_output.output [{units: 12} null]
assert equal ([$first $second] | primitive reconcile [$b] | get next) [missing wait]
assert equal ([$first] | primitive reconcile [] | get next) [missing]
assert equal ([$first] | primitive reconcile [$a $a] | get next) [conflict]

for changed in [{job: other} {versionId: other} {status: unknown}] {
    let run = $a | merge $changed
    let row = [$first] | primitive reconcile [$run] --include-output | first
    assert equal $row.next conflict
    assert equal $row.output null
}
for status in [queued running starting retry_wait cancel_requested failed timed_out cancelled] {
    let run = $a | update status $status
    let row = [$first] | primitive reconcile [$run] --include-output | first
    assert equal $row.next (if $status in [failed timed_out cancelled] { 'inspect' } else { 'wait' })
    assert equal $row.output null
}
assert equal ([$first] | primitive reconcile [($a | reject output)] | get next) [no-inline-output]
assert equal ([$first] | primitive reconcile [($a | update output false)] --include-output | get output) [false]

assert error { [$first ($first | update key other)] | primitive reconcile [] }
assert error { [$first ($second | update key $first.key)] | primitive reconcile [] }
assert error { [$first ($second | update projectId 'prj_aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa')] | primitive reconcile [] }
assert error { 1..26 | each { $first } | primitive reconcile [] }
assert error { [($first | update id '../bad')] | primitive reconcile [] }

# Never consult a developer's actual project or key, including on a failed check.
def failure [code: closure] {
    try { do $code | ignore; null } catch {|err| $err.msg }
}

with-env {PRIMITIVE_PROJECT_ID: $first.projectId, PRIMITIVE_API_KEY: ''} {
    let no_key = 'Set PRIMITIVE_API_KEY'
    assert equal (failure { [$first] | primitive refresh }) $no_key
    assert equal (failure { {} | primitive submit inventory $first.versionId $first.key --send }) $no_key
    let refused = failure { {} | primitive submit inventory $first.versionId $first.key }
    assert ($refused | str contains '--send')
    let invalid = failure { {} | primitive submit '../other' $first.versionId $first.key --send }
    assert ($invalid | str contains 'job name')
    let large = 1..90000 | each { 'あ' } | str join
    let oversize = failure { {text: $large} | primitive submit inventory $first.versionId $first.key --send }
    assert ($oversize | str contains '256 KiB')
}
print 'Offline receipt checks passed'
