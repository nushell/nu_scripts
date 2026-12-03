# Offline Nushell access to the existing SocialMediaScraper Node stdio MCP client.
# Node >=20 and an already installed trusted client executable are required.
# No provider key, paid execution command, implicit pagination or automatic retry.
const TRANSPORT = (path self | path dirname | path join "mcp-call.cjs")

def offline-tool [tool: string, arguments: record, server: string]: nothing -> record {
    let response = (^node $TRANSPORT $server $tool ($arguments | to json --raw) | complete)
    if $response.exit_code != 0 {
        error make --unspanned {msg: ($response.stderr | str trim)}
    }
    $response.stdout | from json
}

# Search the dated catalog. Returned records are metadata, not live data.
export def "socialmediascraper search" [
    query: string = ""
    --platform: string = ""
    --limit: int = 20
    --offset: int = 0
    --server-command: string = "socialmediascraper-mcp"
]: nothing -> record {
    offline-tool "search_operations" {query: $query, platform: $platform, limit: $limit, offset: $offset} $server_command
}

# Inspect an operation's schema and dated pricing without sending a data request.
export def "socialmediascraper inspect" [
    operation_id: string
    --server-command: string = "socialmediascraper-mcp"
]: nothing -> record {
    offline-tool "inspect_operation" {operation_id: $operation_id} $server_command
}

# Validate parameters and return a synthetic request plan. No execution is exposed.
export def "socialmediascraper preview" [
    operation_id: string
    parameters: record = {}
    --idempotency-key: string = "nu-local-preview-0001"
    --request-count: int = 1
    --max-total-usd: string
    --server-command: string = "socialmediascraper-mcp"
]: nothing -> record {
    let arguments = {operation_id: $operation_id, parameters: $parameters, idempotency_key: $idempotency_key, request_count: $request_count}
    let arguments = if $max_total_usd == null { $arguments } else { $arguments | insert max_total_usd $max_total_usd }
    offline-tool "preview_request" $arguments $server_command
}
