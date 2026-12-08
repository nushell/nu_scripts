# Original MIT native Nu stdio transport; the installed Node server is unchanged.
# Foreground Nu calls only. Experimental Nu job APIs require the tested Nu version.
const PROCESS = (path self | path dirname | path join "mcp-process.nu")

def receive [tag: int, id: int] {
    let deadline = (date now) + 15sec
    loop {
        let remaining = $deadline - (date now)
        if $remaining <= 0sec { error make --unspanned {msg: "Local MCP reply timed out after 15 seconds"} }
        let event = job recv --tag $tag --timeout $remaining
        if $event.kind == "failure" { error make --unspanned {msg: $event.message} }
        if $event.kind == "done" { error make --unspanned {msg: "MCP process closed before its reply"} }
        let message = $event.message
        if ($message.id? == $id) {
            if $message.error? != null { error make --unspanned {msg: "MCP rejected the protocol request"} }
            if not ($message.result? | describe | str starts-with "record") { error make --unspanned {msg: "MCP response result must be a record"} }
            return $message.result
        }
    }
}

# Stop only children of our exact private relay process, then let it reap them.
def stop-transport [worker: int, tag: int, temporary: string] {
    try { null | job send $worker --tag $tag }
    let pid_file = $temporary | path join "runner.pid"
    let status_file = $temporary | path join "status"
    sleep 50ms
    if ($pid_file | path exists) and not ($status_file | path exists) {
        let relay = open --raw $pid_file | into int
        let matches = ps --long | where pid == $relay and ppid == $nu.pid
        let command_file = $"/proc/($relay)/cmdline"
        if ($matches | length) == 1 and ($command_file | path exists) {
            let command = open --raw $command_file
            if ($command | str contains $status_file) and ($command | str contains "mcp-process.nu") {
                for child in (ps --long | where ppid == $relay) { try { kill $child.pid } }
                let deadline = (date now) + 2sec
                while not ($status_file | path exists) and (date now) < $deadline { sleep 20ms }
                if not ($status_file | path exists) {
                    for child in (ps --long | where ppid == $relay) { try { kill --force $child.pid } }
                    let final_deadline = (date now) + 2sec
                    while not ($status_file | path exists) and (date now) < $final_deadline { sleep 20ms }
                }
            }
        }
    }
    try { job kill $worker }
}

export def call-offline [server: string, tool: string, json: string]: nothing -> record {
    if $tool not-in [search_operations inspect_operation preview_request] {
        error make --unspanned {msg: "Only search_operations, inspect_operation and preview_request are allowed"}
    }
    if $nu.os-info.name != "linux" { error make --unspanned {msg: "This integration version supports Linux only"} }
    if ($server | str length) == 0 or ($server | str length) > 4096 { error make --unspanned {msg: "Pass a trusted installed server executable"} }
    let arguments = try { $json | from json } catch { error make --unspanned {msg: "Arguments must be valid JSON"} }
    if not ($arguments | describe | str starts-with "record") { error make --unspanned {msg: "Arguments must be a JSON object"} }
    let path = $env.PATH | str join ":"
    let input_tag = random int 10000..1000000000
    let output_tag = $input_tag + 1
    let temporary = (^/usr/bin/mktemp -d /tmp/socialmediascraper-nu.XXXXXXXX | str trim)
    let status_file = $temporary | path join "status"
    let runner = $nu.current-exe
    let worker = job spawn {
        try {
            mut total = 0
            for line in (generate {|state|
                let message = job recv --tag $input_tag --timeout 20sec
                if $message == null { return {} }
                {out: ($message | to json --raw), next: 0}
            } 0 | to text | ^env -i $"PATH=($path)" LANG=C.UTF-8 SOCIALMEDIASCRAPER_ENABLE_PAID_REQUESTS=false SOCIALMEDIASCRAPER_PROCESS_BUDGET_USD=0 $runner --no-config-file $PROCESS $server $status_file e> /dev/null | bytes at 0..4194304 | lines) {
                $total = $total + ($line | encode utf-8 | bytes length) + 1
                if $total > 4194304 { error make --unspanned {msg: "MCP output exceeded 4MiB"} }
                if ($line | str trim | is-empty) { continue }
                let message = $line | from json
                if $message.jsonrpc? != "2.0" { error make --unspanned {msg: "MCP stdout was not JSON-RPC"} }
                {kind: "response", message: $message} | job send 0 --tag $output_tag
            }
            {kind: "done", exit_code: (open --raw $status_file | from json | get code), status: (open --raw $status_file | from json)} | job send 0 --tag $output_tag
        } catch {|error|
            {kind: "failure", message: $error.msg} | job send 0 --tag $output_tag
            sleep 5sec
        }
    }
    try {
        {jsonrpc: "2.0", id: 1, method: "initialize", params: {protocolVersion: "2025-11-25", capabilities: {}, clientInfo: {name: "socialmediascraper-nushell-bridge", version: "0.2.0"}}} | job send $worker --tag $input_tag
        let hello = receive $output_tag 1
        if $hello.serverInfo?.name? != "socialmediascraper-mcp" or $hello.serverInfo?.version? != "0.1.0" { error make --unspanned {msg: "Expected fixed SocialMediaScraper client serverInfo 0.1.0"} }
        {jsonrpc: "2.0", method: "notifications/initialized"} | job send $worker --tag $input_tag
        {jsonrpc: "2.0", id: 2, method: "tools/call", params: {name: $tool, arguments: $arguments}} | job send $worker --tag $input_tag
        let result = receive $output_tag 2
        let output = $result.content | where type == "text" | first | get text | from json
        if $result.isError? == true or $output.ok? != true { error make --unspanned {msg: "Offline MCP tool rejected the input"} }
        if $output.request_sent? != false { error make --unspanned {msg: "Expected offline request_sent=false"} }
        null | job send $worker --tag $input_tag
        let closed = job recv --tag $output_tag --timeout 2sec
        if $closed.kind != "done" or $closed.exit_code != 0 { error make --unspanned {msg: $"Installed MCP process did not exit cleanly: ($closed | to json --raw)"} }
        rm -r $temporary
        $output
    } catch {|error|
        stop-transport $worker $input_tag $temporary
        rm -r $temporary
        error make --unspanned {msg: $error.msg}
    }
}
