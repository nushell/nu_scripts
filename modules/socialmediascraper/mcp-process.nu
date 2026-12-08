# MIT: native Nu child-process status relay, never a second MCP implementation.
def main [server: string, status_file: string] {
    $nu.pid | into string | save --force ($status_file | path dirname | path join "runner.pid")
    let status = try {
        ^$server o> /dev/stdout e> /dev/null
        {code: 0, source: "completed"}
    } catch {|error|
        {code: ($error.exit_code? | default 1), source: "error", message: $error.msg}
    }
    $status | to json --raw | save --force $status_file
    exit $status.code
}
