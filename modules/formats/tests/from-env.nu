use std/assert
source ../from-env.nu

let env_text = [
    '# ignored=comment'
    'COLOR="#fafafa" # trailing comment'
    "TITLE='a # b'"
    'URL="/view?a=b#anchor"'
    'PLAIN=value # trailing comment'
    'EMPTY= # trailing comment'
    'LINES="first\nsecond"'
] | str join (char nl)

assert equal ($env_text | from env) {
    COLOR: "#fafafa"
    TITLE: "a # b"
    URL: "/view?a=b#anchor"
    PLAIN: "value"
    EMPTY: ""
    LINES: "first\nsecond"
}
