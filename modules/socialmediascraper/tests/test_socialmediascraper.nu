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

# Native transport entry rejects paid tools and malformed JSON before spawning.
use ../mcp-call.nu call-offline
let blocked = (try { call-offline $server "execute_request" '{"confirm_paid_request":true}' | ignore; false } catch {|e| $e.msg | str contains "Only search_operations" })
assert $blocked
let bad_json = (try { call-offline $server "search_operations" "[" | ignore; false } catch {|e| $e.msg | str contains "valid JSON" })
assert $bad_json
let bad_object = (try { call-offline $server "search_operations" "[]" | ignore; false } catch {|e| $e.msg | str contains "JSON object" })
assert $bad_object
print "NUSHELL_NATIVE_NU_TRANSPORT_REAL_CLIENT_OK providerKeys=0 paidCalls=0"
