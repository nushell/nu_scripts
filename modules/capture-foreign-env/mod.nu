# Returns a record of changed env variables after running a non-nushell script's contents (passed via stdin), e.g. a bash script you want to "source"
export def main [
  --shell (-s): string = /bin/sh
  # The shell to run the script in
  # (has to support '-c' argument and 'env -0', 'printf' and 'eval')
  --arguments (-a): list<string> = []
  # Additional command line arguments to pass to the foreign shell
] {
  let script_contents = $in;
  let env_out = with-env { SCRIPT_TO_SOURCE: $script_contents } {
    ^$shell ...$arguments -c `
    env -0
    printf '\000'
    eval "$SCRIPT_TO_SOURCE" >/dev/null
    env -0 -u _ -u _AST_FEATURES -u SHLVL`
  }
  # env -0 terminates each entry. A second NUL cannot occur inside a value.
  | split row $"(char nul)(char nul)"
  | {
    before: ($in | first | str trim --char (char nul) | split row (char nul))
    after: ($in | last | str trim --char (char nul) | split row (char nul))
  }

  $env_out.after
  | where { |line| $line not-in $env_out.before }
  | parse "{key}={value}"
  | transpose --header-row --as-record
}
