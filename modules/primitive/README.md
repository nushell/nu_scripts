# Reconcile background job receipts in Nushell

Three receipts for two jobs can hide a missing result. Match each distinct
run ID to a saved response and check the job and version before counting a
successful result.

## Try it offline

Use [Nushell](https://www.nushell.sh/book/installation.html) from the root
of this repository. The module uses built-in commands. This example needs
no key and makes no requests.

```nu
use modules/primitive/primitive.nu

let first = {
    projectId: 'prj_11111111111111111111111111111111'
    job: inventory
    versionId: 'ver_22222222222222222222222222222222'
    key: 'stock/week-10'
    id: 'run_33333333333333333333333333333333'
}
let next = $first | merge {key: 'stock/week-11', id: 'run_44444444444444444444444444444444'}
let result = $first | select id job versionId | merge {status: succeeded, output: {units: 12}}
let receipts = [$first $next $first]
$receipts | primitive reconcile [$result] | select key copies next
```

The first row is `ready` with two copies. The second is `missing`.
To check your own files, pipe a JSON array of 1–25 receipts from one
project into `primitive reconcile (open runs.json)`. Each receipt needs
`projectId`, `key`, `job`, `versionId` and `id`. A local worker's status
and output digest alone can't identify the project or version.

Supply one saved run response per ID, in any order. An unrelated response
cannot satisfy a missing receipt.

## Check existing Primitive jobs

Set `PRIMITIVE_PROJECT_ID` and inject a development project's read key as
`PRIMITIVE_API_KEY` in your local environment. Keep credentials out of shell
history and files. Load the module as above, then run the following with
your own trusted receipts. They link each local request key to a run ID.
A run response alone cannot establish who owns that request.

```nu
open receipts.json | primitive refresh | where next != ready
```

For 1–25 receipts, `refresh` checks the project and performs one GET per
distinct run. Both commands reject a reused key pointing to multiple runs
or one run under different keys. Neither command submits or waits for a job.

| `next` | What to do |
| --- | --- |
| `missing` | Read this receipt again. There was no matching saved response. |
| `conflict` | Check duplicate snapshots, unexpected statuses or a job or version mismatch. |
| `wait` | The run is pending. Read it later. |
| `inspect` | Check the failed, timed out or cancelled run before deciding what to do. |
| `no-inline-output` | The run succeeded but returned no inline value. Check retention or file results. |
| `ready` | Inspect the returned value before using it. |

Add `--include-output` to either command to include inline results on ready
rows. Other rows get null. Treat output as untrusted data. The module
doesn't validate business results, verify files or fetch artifact URLs.

## Submit one calculation

This optional step spends project credit. Start with a reviewed
[development job](https://github.com/primitivesystemsdev/examples/tree/main/python#connect-a-development-project)
and check its budget. For the `inventory` example, set `PRIMITIVE_VERSION_ID`
to your active version and use a development key with read and run scopes.
Save a stable, non-secret request key with each approved input revision
before sending it. Use only non-sensitive JSON. The request including its wrapper must fit
within 256 KiB.

```nu
let receipt = {seed: 41, stock: 300, trials: 100000} | primitive submit inventory $env.PRIMITIVE_VERSION_ID 'stock/week-10' --send
[$receipt] | save receipts.json
```

Choose an unused filename for the receipt. Submission checks the active version
before sending one POST. A concurrent deployment can still spend credit on
another version. If the response is lost or unexpected, check the original
run before authorizing a retry with the same key and unchanged input. The
module never retries automatically or follows redirects.

Run the offline checks with `nu --no-config-file modules/primitive/tests/receipts.nu`.
