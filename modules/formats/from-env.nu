# Works with version 0.109.1
# Converts a .env file into a record
# may be used like this: open .env | load-env
# works with quoted and unquoted .env files
def "from env" []: string -> record {
  lines
    # A hash inside a quoted value is data. Only discard a comment outside it.
    | parse -r r#'^\s*(?<key>[^#=\s][^=#]*?)\s*=\s*(?<value>"(?:\\.|[^"\\])*"|'(?:\\.|[^'\\])*'|[^#]*?)\s*(?:#.*)?$'#
    | update value {
        # Single-quoted values are literal, including backslashes.
        if ($in | str starts-with "'") and ($in | str ends-with "'") {
            return ($in | str substring 1..<-1)
        }
        # Consume escaped backslashes in double quotes before interpreting
        # n, r or t. Leave literal backslash pairs in bare paths alone.
        let double_quoted = ($in | str starts-with '"') and ($in | str ends-with '"')
        let escapes = if $double_quoted { '\\[\\nrt"]' } else { '\\[nrt]' }
        $in | str replace -r r#'^"(.*)"$|^'(.*)'$'# '$1$2'
          | str replace -ar $escapes {
                match $in {
                    '\n' => "\n"
                    '\r' => "\r"
                    '\t' => "\t"
                    _ => ($in | str substring 1..)
                }
            }
    }
    | transpose -r -d
}
