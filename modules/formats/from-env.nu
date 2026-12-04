# Works with version 0.109.1
# Converts a .env file into a record
# may be used like this: open .env | load-env
# works with quoted and unquoted .env files
def "from env" []: string -> record {
  lines
    # A hash inside a quoted value is data. Only discard a comment outside it.
    | parse -r r#'^\s*(?<key>[^#=\s][^=#]*?)\s*=\s*(?<value>"(?:\\.|[^"\\])*"|'(?:\\.|[^'\\])*'|[^#]*?)\s*(?:#.*)?$'#
    | update value {
        str replace -r r#'^"(.*)"$|^'(.*)'$'# '$1$2'
          | str replace -a "\\n" "\n"   # replace `\n` with newline char
          | str replace -a "\\r" "\r"   # replace `\r` with carriage return
          | str replace -a "\\t" "\t"   # replace `\t` with tab
    }
    | transpose -r -d
}
