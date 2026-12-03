use std/assert
use ../mod.nu *

let server = $env.SMS_TEST_SERVER
let catalog = (socialmediascraper search --limit 3 --server-command $server)
assert equal $catalog.total 197
assert equal $catalog.request_sent false
assert equal ($catalog.operations | length) 3

let schema = (socialmediascraper inspect "tiktok_profile" --server-command $server)
assert equal $schema.request_sent false
assert equal $schema.input_schema.properties.handle.type "string"

let plan = (socialmediascraper preview "tiktok_profile" {handle: "synthetic_nu_雪"} --idempotency-key "nu-synthetic-roundtrip" --request-count 2 --server-command $server)
assert equal $plan.request_sent false
assert equal $plan.idempotency_key "nu-synthetic-roundtrip"
assert equal $plan.request_count 2
assert equal $plan.budget_is_enforced false
assert ($plan.url | str contains "synthetic_nu_%E9%9B%AA")
assert ($plan.warning | str contains "not a live quote")

let unknown_rejected = (try { socialmediascraper inspect "synthetic_unknown" --server-command $server | ignore; false } catch { true })
assert $unknown_rejected
let extra_rejected = (try { socialmediascraper preview "tiktok_profile" {handle: "synthetic_nu", unknown_field: true} --server-command $server | ignore; false } catch { true })
assert $extra_rejected
let bad_limit = (try { socialmediascraper search --limit -1 --server-command $server | ignore; false } catch { true })
assert $bad_limit
let missing_server = (try { socialmediascraper search --server-command "/does-not-exist-socialmediascraper" | ignore; false } catch { true })
assert $missing_server

# Direct bridge entry still cannot call the paid tool, even with affirmative data.
const BRIDGE = (path self | path dirname | path join ".." "mcp-call.cjs")
let blocked = (^node $BRIDGE $server "execute_request" '{"confirm_paid_request":true}' | complete)
assert equal $blocked.exit_code 1
assert ($blocked.stderr | str contains "Only search_operations")
let bad_json = (^node $BRIDGE $server "search_operations" "[" | complete)
assert equal $bad_json.exit_code 1
assert ($bad_json.stderr | str contains "valid JSON")

print "NUSHELL_SOCIALMEDIASCRAPER_NATIVE_INTEGRATION_OK providerKeys=0 paidCalls=0"
