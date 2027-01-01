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

# A literal backslash can precede n, r or t in a path or a pattern.
let escaped = [
    'PATH_HINT="C:\\new\\reports\\today"'
    'PATTERN="\\n\\r\\t" # keep these literal'
    'MIXED="left\\\nright"'
    'NOTE="say \"hi\"\t#1" # trailing comment'
    'UNC=\\server\share'
] | str join (char nl)

assert equal ($escaped | from env) {
    PATH_HINT: 'C:\new\reports\today'
    PATTERN: '\n\r\t'
    MIXED: "left\\\nright"
    NOTE: "say \"hi\"\t#1"
    UNC: '\\server\share'
}

# Single quotes protect Windows paths and regular expressions from escape expansion.
let literals = [
    r#'DIR='C:\new\reports\today' # path'#
    r#'PATTERN='\r\n#\t''#
    r#'EMPTY='''#
] | str join (char nl)
assert equal ($literals | from env) {DIR: 'C:\new\reports\today', PATTERN: '\r\n#\t', EMPTY: ''}
