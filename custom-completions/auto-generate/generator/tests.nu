# The tests of `generate completions`: `nu custom-completions/auto-generate/generator/tests.nu`, or
# with the name of tests to run only those whose name contains it.

use std/assert
use completers.nu *
use spec.nu *
use help.nu *
use fish.nu *
use zsh.nu *
use carapace.nu *
use mod.nu *

def flag [long: any, short: any, arg: any]: nothing -> record {
    new-flag | merge {long: $long, short: $short, arg: $arg, description: desc}
}

def names []: list -> list<string> {
    each { $in.path | str join " " }
}

def flag-tuples []: record -> list {
    $in.flags | each {|flag| [$flag.long $flag.short $flag.arg $flag.description] }
}

def contains [text: string]: string -> nothing {
    let found = $in
    assert ($found | str contains $text) $"expected to find:\n($text)\nin:\n($found)"
}

# A directory with executable scripts, for the tests that run programs.
def scripts [scripts: record]: nothing -> string {
    let dir = mktemp --directory
    for script in ($scripts | transpose name text) {
        let file = $dir | path join $script.name
        $script.text | save --force $file
        ^chmod +x $file
    }
    $dir
}

# `generate completions` with the programs of `dir` first on the PATH, in `dir`.
def generate-in [dir: string, command: string, --source: string, --tool-help]: nothing -> string {
    cd $dir
    with-env {PATH: ($env.PATH | prepend $dir)} {
        if $source == null {
            generate completions $command
        } else {
            generate completions $command --source $source --tool-help=$tool_help
        }
    }
}

const HELP = "Usage: tool [OPTIONS]

Options:
  -o, --output <FILE>   Write output to FILE
      --color[=WHEN]    Color the output
      --format <FMT>    Output format [possible values: json, true, 2]
  -h, --help            Print help
"

# clap lists a command's subcommands in its help.
const CLAP_HELP = "Usage: tool pip <COMMAND>

Commands:
  install  Install packages [aliases: i]
  list     List installed packages

Options:
  -h, --help  Print help
"

const FISH = "complete -c tool -n __fish_use_subcommand -a build -d 'Compile the package'
complete -c tool -n '__fish_seen_subcommand_from build' -l release -d 'Build in release mode'
complete -c tool -n '__fish_seen_subcommand_from build' -l profile -x -a 'dev release' -d 'Profile'
"

const ZSH = "#compdef tool
_tool-build () {
  _arguments '(-r --release)'{-r,--release}'[Build in release mode]' \\
    '--color=[when to color]:when:(always never)'
}
"

const CARAPACE = '{
    "Name": "tool",
    "Commands": [{
        "Name": "build",
        "Short": "Compile the package",
        "LocalFlags": [{"Longhand": "release", "Shorthand": "r", "Usage": "Build in release mode", "Type": "bool"}]
    }]
}'

# A tool whose `--help` lists `pip`, with its alias `p` and its subcommand `install`, `same`, which
# prints the help of `tool`, and `help`, and gives `--verbose` a value, which `man tool` doesn't.
# It writes `ran` when it runs with arguments it doesn't read as help.
const TOOL_SCRIPT = r#'#!/bin/sh
case "$*" in
    --help|"same --help") printf 'Usage: tool <COMMAND>\n\nCommands:\n  pip   Manage packages [aliases: p]\n  same  Print the help of tool\n  help  Print help\n\nOptions:\n  -v, --verbose <LEVEL>  Say more\n  -h, --help             Print help\n' ;;
    "pip --help") printf 'Usage: tool pip <COMMAND>\n\nCommands:\n  install  Install packages\n\nOptions:\n      --user  Install for the user\n  -h, --help  Print help\n' ;;
    "pip install --help") printf 'Options:\n  -U, --upgrade  Upgrade packages\n' ;;
    "status --help") printf 'Options:\n  -s, --short  Show status concisely\n' ;;
    *) : > ran ;;
esac
'#

# A man with pages for `tool` and `tool status`.
const MAN_SCRIPT = r#'#!/bin/sh
case "$1" in
    tool) printf 'TOOL(1)    Tool Manual    TOOL(1)\n\nOPTIONS\n       -v, --verbose\n              Say more\n' ;;
    tool-status) printf 'TOOL-STATUS(1)    Tool Manual    TOOL-STATUS(1)\n\nOPTIONS\n       --porcelain\n              Print for scripts\n' ;;
    *) echo "No manual entry for $1" >&2; exit 1 ;;
esac
'#

# A tool whose help lists `reboot` but no --help option, as launchctl's does: `launchctl --help`
# says --help is an unrecognized subcommand. It writes `ran` when it runs with arguments other than
# --help.
const LAUNCHER_SCRIPT = r#'#!/bin/sh
case "$*" in
    --help) printf 'Unrecognized subcommand: --help\nUsage: tool <subcommand>\n\nSubcommands:\n  reboot  Reboot the system\n' ;;
    *) : > ran ;;
esac
'#

# A tool that prints more than any help text, as macOS's `yes --help` does.
const FLOOD_SCRIPT = "#!/bin/sh\nPATH=/usr/bin:/bin exec yes '  --flood  Flood'\n"

# An echo that prints its help for --help or -h, as nushell's test binary `cococo` does.
const COCOCO_SCRIPT = r#'#!/bin/sh
case "$1" in
    --help|-h) printf 'Usage: cococo [ARGS...]\n\nOptions:\n  -h, --help  Print help\n' ;;
    *) echo "$@" ;;
esac
'#

const GIT_CARAPACE = '{
    "Name": "git",
    "Short": "the stupid content tracker",
    "PersistentFlags": [
        {"Longhand": "exec-path", "Usage": "path to wherever your core git programs are installed", "Type": "string", "NoOptDefVal": " "},
        {"Longhand": "no-pager", "Shorthand": "P", "Usage": "do not pipe git output into a pager", "Type": "bool"}
    ],
    "Commands": [
        {
            "Name": "add",
            "Short": "Add file contents to the index",
            "Aliases": ["stage"],
            "LocalFlags": [
                {"Longhand": "all", "Shorthand": "A", "Usage": "add all", "Type": "bool"},
                {"Longhand": "chmod", "Usage": "override the executable bit", "Type": "string"},
                {"Longhand": "depth", "Usage": "depth", "Type": "int"}
            ]
        },
        {"Name": "__complete", "Hidden": true}
    ]
}'

const GIT_FISH = "
# fish completion for git
function __fish_git_using_command
    complete -C \"git $argv\"
end
set -l remotecommands add rm
complete -f -c git -n __fish_git_needs_command -l version -s v -d 'display git version'
complete git -x -n __fish_git_needs_command -s C -a '(__fish_complete_directories)' -d 'run as if started in dir'
complete -c git -n __fish_git_needs_command -a add -d 'Add file contents to the staging area'
complete -c git -n __fish_git_needs_command -a 'status' -d 'Show the working tree status'
complete -x -c git -n '__fish_git_using_command status' -s u -l untracked-files -a 'no\\t\"Show none\" normal all' -d 'The untracked files mode'
complete -x -c git -n '__fish_git_using_command status' -l ignore-submodules -a '(__fish_git config -l | string replace = \\t)' -d 'Ignore submodules'
complete -f -c git -n '__fish_git_using_command diff show' -l name-status -d 'Show only names'
complete -f -c git -n '__fish_git_using_command add' -s A -l all -d 'Add all \\'tracked\\' files'
complete -f -c git -n '__fish_git_using_command add' -o weird -d 'old style'
complete -f -c git -n \"__fish_git_using_command remote\" -n \"not __fish_seen_subcommand_from $remotecommands\" -a add -d 'Adds a new remote'
complete -f -c git -n '__fish_git_using_command remote' -n '__fish_seen_subcommand_from add' \\
    -s t -r -d 'Track branch'
complete -f -c git -n __fish_git_stash_is_push -l keep-index -d 'only reachable from stash push'
complete -c gitk -l all -d 'another tool'
"

const TOOL_FISH = "
function __fish_tool
    command tool $argv
end
function __fish_tool_local_branches
    __fish_tool for-each-ref --format='%(refname:strip=2)%09Local Branch' refs/heads/ 2>/dev/null
end
function __fish_tool_branches
    __fish_tool_local_branches
    __fish_tool_remote_branches
end
function __fish_tool_remote_branches
    __fish_tool for-each-ref --format='%(refname:strip=2)' refs/remotes/
end
function __fish_tool_remotes
    __fish_tool config --get-regexp '^remote\\.\\S+\\.url$' | string replace -rf '^remote\\.(\\S+)\\.url (.*)' '$1\\t$2'
end
function __fish_tool_stashes
    set -l line (commandline -opc)
    tool stash list $line
end
complete -c tool -n __fish_use_subcommand -a checkout -d 'Switch branches'
complete -c tool -n '__fish_seen_subcommand_from checkout' -ka '(__fish_tool_branches)'
complete -c tool -n '__fish_seen_subcommand_from checkout' -a 'HEAD'
complete -x -c tool -n '__fish_seen_subcommand_from checkout' -l remote -a '(__fish_tool_remotes)'
complete -c tool -n '__fish_seen_subcommand_from checkout' -a '(__fish_tool_stashes)'
complete -x -c tool -n '__fish_seen_subcommand_from checkout' -l host -a '(__fish_print_hostnames)'
complete -x -c tool -l kind -a '(tool kinds | string match -v \"*internal*\")'
"

const GIT_ZSH = "#compdef git
_git-status () {
  local -a branch_opts
  branch_opts=('(-b --branch)'{-b,--branch}'[show branch and tracking info]')
  _arguments -S -s $endopt \\
    '(-s --short --column)'{-s,--short}'[output in short format]' \\
    '(-s --short)--porcelain=-[produce machine-readable output]:version:(v1)' \\
    '(-u --untracked-files)'{-u-,--untracked-files=-}'[show untracked files]::mode:((no\\:\"none\"
        normal\\:\"some\"))' \\
    '--ignore-submodules=[ignore changes to submodules]:when:(all dirty)' \\
    '--mode=[pick a mode]:mode:((fast\\:\"skip the checks\" safe\\:\"run every check\"))' \\
    '*: :__git_ignore_line_inside_arguments _files'
}

_git-parseRefs () {
  _arguments '--refs[not a subcommand]'
}

__git_setup_log_options () {
  log_options=('--decorate[print out ref names]')
}

_git_commands () {
  local -a main_porcelain_cmds
  main_porcelain_cmds=(
    status:'show the working-tree status'
    add:'add file contents to index')
}

_git () {
  _arguments '(- :)--version[display version information]'
}
"

const CLAP_ZSH = "#compdef tool
_tool() {
    _arguments \"${_arguments_options[@]}\" : \\
'*-e+[A pattern to search for.]:PATTERN:_default' \\
'*--regexp=[A pattern to search for.]:PATTERN:_default' \\
'-h[Print help (see more with '\\''--help'\\'')]' \\
'--help[Print help (see more with '\\''--help'\\'')]' \\
\":: :_tool_commands\" \\
\"*::: :->tool\" \\
&& ret=0
    case $state in
    (tool)
        case $line[1] in
            (build|b)
_arguments \"${_arguments_options[@]}\" : \\
'--release[Build in release mode]' \\
&& ret=0
;;
            (*)
_arguments '--weird[unknown arm]'
;;
        esac
    ;;
esac
}
_tool_commands() {
    local commands; commands=(
'build:Compile the package' \\
'clean:Remove artifacts' \\
    )
}
"

def tests []: nothing -> list {
    [
    {
        name: "spec: add-flag skips names an extern cannot declare"
        run: {||
            let spec = new-spec [] | add-flag (flag "a.b" null null) | add-flag (flag null "@" null) | add-flag (flag dry-run n null)
            assert equal $spec.skipped ["--a.b" "-@"]
            assert equal $spec.flags [(flag dry-run n null)]
        }
    }
    {
        name: "spec: add-flag keeps only new names"
        run: {||
            let spec = new-spec [] | add-flag (flag verbose v null) | add-flag (flag version v null) | add-flag (flag verbose null null)
            assert equal $spec.flags [(flag verbose v null) (flag version null null)]
        }
    }
    {
        name: "spec: render writes one extern per command"
        run: {||
            let root = new-spec [] | update description "the tool" | add-flag (
                flag color c string | update completions.values [always "10"]
            )
            let sub = new-spec [add] | skip-name "--color[=<when>]" | update args.dynamic [(library hosts)]
            let module = render tool ["tool --help"] [$root $sub] false false
            assert equal ($module | lines | first 4) [
                "# Generated by `generate completions` from tool --help."
                "# Flags that are not declared here still reach `tool`. Arguments without a completer"
                "# here are completed by the external completer in $env.config.completions.external."
                ""
            ]
            $module | contains "\ndef \"nu-complete tool hosts\" [] {\n"
            assert ($module | str ends-with "
# the tool
@complete external
export extern \"tool\" [
    --color(-c): string@[always '10'] # desc
]

# Not declared \(unsupported name): --color[=<when>]
@complete external
export extern \"tool add\" [
    ...args: external_arg@\"nu-complete tool hosts\"
]
") $module
        }
    }
    {
        name: "spec: render spells single-dash names and optional values"
        run: {||
            let root = new-spec [] | add-names [] [name] (flag null null string) | add-optional [color] [c] (flag null null null)
            let module = render tool ["tool --help"] [$root] false false
            $module | contains "    -name: string"
            $module | contains "    --color(-c)[=]: string"
        }
    }
    {
        name: "spec: an entry's further long names are its aliases"
        run: {||
            let text = "Options:
  -o, --output, --out <file>  Write to this file
  -q, --quiet, --silent       Say less
  --color[=<when>], --colour[=<when>]  When to color
  --[no-]porcelain[=<version>]  Machine-readable output
"
            let spec = $text | parse-help [] true | first
            assert equal ($spec.flags | each { [$in.long $in.short $in.aliases] }) [
                [output o [out]]
                [quiet q [silent]]
                [color null [colour]]
                [porcelain null []]
                [no-porcelain null []]
            ]
            let module = render tool ["tool --help"] [$spec] false false
            assert ($module | str contains "    --output(-o --out): string     # Write to this file\n")
            assert ($module | str contains "    --color(--colour)[=]: string   # When to color\n")
            # An alias another flag already has is dropped, and one that can't be declared skipped.
            let root = new-spec [] | add-names [verbose] [v] (flag null null null) | add-names [loud verbose "x.y"] [] (flag null null null)
            assert equal ($root.flags | each { [$in.long $in.aliases] }) [[verbose []] [loud []]]
            assert equal $root.skipped ["--x.y"]
            # Sources merge a flag by any of its names, and the aliases of both.
            let first = new-spec [] | add-names [quiet silent] [q] (flag null null null)
            let second = new-spec [] | add-names [silent] [] (flag null null null) | add-names [quiet hush] [] (flag null null null)
            assert equal (merge-sources [[$first] [$second]] | first | get flags | each { [$in.long $in.short $in.aliases] }) [
                [quiet q [silent hush]]
            ]
        }
    }
    {
        name: "spec: render lets a cobra tool complete itself"
        run: {||
            let root = new-spec [] | update args.dynamic [(library hosts)]
            let module = render gh ["gh --help"] [$root] true false
            $module | contains "def \"nu-complete gh\" [place: record] {"
            $module | contains "^gh __complete ...$args"
            assert ($module | str ends-with "@complete \"nu-complete gh\"\nexport extern \"gh\" []\n")
            assert not ($module | str contains "nu-complete gh hosts")
        }
    }
    {
        name: "spec: render leaves --help to the tool with --tool-help"
        run: {||
            let root = new-spec [] | add-flag (flag help h null) | add-flag (flag helper null null)
            # curl's `-h, --help <category>`.
            let sub = new-spec [sub] | add-flag (flag help h string)
            let long_only = new-spec [long] | add-flag (flag help null null)
            let specs = [$root $sub $long_only]
            let line = {|param| $"    ($param | fill --width 30) # desc\n" }

            let module = render tool ["tool --help"] $specs false true
            $module | contains "\n# `--help` isn't declared, so it reaches `tool`, which prints its own help.\n"
            let ending = [
                "\n@complete external\nexport extern \"tool\" [\n" (do $line "-h") (do $line "--helper") "]\n"
                "\n@complete external\nexport extern \"tool sub\" [\n" (do $line "-h") "]\n"
                "\n@complete external\nexport extern \"tool long\" []\n"
            ] | str join
            assert ($module | str ends-with $ending) $module

            # Without --tool-help, the externs declare `--help` as the source lists it.
            let module = render tool ["tool --help"] $specs false false
            $module | contains (do $line "--help(-h)")
            $module | contains (do $line "--help(-h): string")
            $module | contains (do $line "--help")
            assert not ($module | str contains "isn't declared")

            # A command that lists no `--help` gets no note about it.
            assert not (render tool ["tool --help"] [(new-spec [])] false true | str contains "isn't declared")
        }
    }
    {
        name: "spec: render with --tool-help drops the --help dispute"
        run: {||
            # curl's help text lists `-h, --help <category>`, its fish completions a plain `--help`.
            let merged = merge-sources [[(new-spec [] | add-flag (flag help h string))] [(new-spec [] | add-flag (flag help h null))]]
            let origins = ["`tool --help`" "the fish completions of `tool`"]
            for cobra in [false true] {
                let module = render tool $origins $merged $cobra true
                assert not ($module | str contains "Sources disagree") $module
                $module | contains "\n# `--help` isn't declared, so it reaches `tool`, which prints its own help.\n"
                assert ($module | str ends-with $"export extern \"tool\" [\n    ('-h' | fill --width 30) # desc\n]\n")
            }
            # Without --tool-help, the extern declares `--help` and notes the disagreement.
            render tool $origins $merged false false | contains "\n# Sources disagree on whether --help takes a value"
        }
    }
    {
        name: "spec: merge keeps the first source and fills gaps"
        run: {||
            let first = new-spec [] | update description "from the first source"
                | add-flag (flag verbose null null | update description "")
                | add-flag (flag color null string | update completions.values [always])
                | add-flag (flag message m string)
            let second = new-spec [] | update description "from the second source"
                | add-flag (flag verbose v null)
                | add-flag (flag color null string | update completions.values [always never])
                # The sources disagree about `--message` taking a value.
                | add-flag (flag message null null)
                | skip-name "--porcelain"
                | add-flag (flag null x null)
                # Another flag with the letter of `--message(-m)`.
                | add-flag (flag mode m null)
            let third = new-spec [] | add-flag (flag porcelain null null)
            let merged = merge-sources [[$first] [$second (new-spec [add])] [$third]]
            assert equal ($merged | length) 2
            let root = $merged | first
            assert equal $root.description "from the first source"
            assert equal $root.flags [
                (flag verbose v null)
                (flag color null string | update completions.values [always never])
                (flag message m null)
                (flag null x null)
                (flag mode null null)
            ]
            assert equal $root.skipped ["--porcelain"]
            assert equal $root.disputes [{flag: "--message", with_value: [0], without_value: [1]}]
            assert equal ($merged | get 1 | get path) [add]
        }
    }
    {
        name: "spec: render names the sources that disagree"
        run: {||
            let source = {|arg| [(new-spec [] | add-flag (flag verbose v $arg))] }
            let merged = merge-sources [(do $source null) (do $source string) (do $source int)]
            let origins = ["`man tool`" "`tool --help`" "the fish completions of `tool`"]
            let module = render tool $origins $merged false false
            assert ($module | str ends-with "
# Sources disagree on whether --verbose takes a value, so it's a switch: yes in `tool --help` and the fish completions of `tool`, no in `man tool`
@complete external
export extern \"tool\" [
    --verbose(-v)                  # desc
]
") $module
        }
    }
    {
        name: "completers: quotes words nushell reads as other types"
        run: {||
            assert equal (["always" "refs/heads/" "1kb" "0x10" "5sec" "2024-01-01" "a,b" "true" "it's" "it'#s"] | each { nu-word }) [
                "always" "refs/heads/" "'1kb'" "'0x10'" "'5sec'" "'2024-01-01'" "'a,b'" "'true'" "r#'it's'#" "r##'it'#s'##"
            ]
        }
    }
    {
        name: "carapace: reads the command tree"
        run: {||
            let specs = $GIT_CARAPACE | parse-carapace []
            assert equal ($specs | names) ["" add stage]
            let add = $specs | get 1
            assert equal $add.description "Add file contents to the index"
            assert equal ($add.flags | each {|flag| [$flag.long $flag.short $flag.arg] }) [
                [all A null] [chmod null string] [depth null int] [exec-path null string] [no-pager P null]
            ]
            # `--exec-path` takes an optional value, `=`-attached.
            assert equal $add.skipped []
            assert ($add.flags | get 3 | get optional_value)
        }
    }
    {
        name: "carapace: starts at a subcommand"
        run: {||
            assert equal ($GIT_CARAPACE | parse-carapace [stage] | names) [stage]
            assert equal ($GIT_CARAPACE | parse-carapace [nope]) []
        }
    }
    {
        name: "fish: reads flags and subcommands"
        run: {||
            let specs = $GIT_FISH | parse-fish git []
            assert equal ($specs | names) ["" add status diff show remote "remote add"]
            let status = $specs | get 2
            assert equal ($status.flags | get 0 | get completions.values) [no normal all]
            assert equal ($status.flags | get 1 | get completions.values) []
            let root = $specs | first
            assert equal ($root.flags | length) 2
            assert equal ($root.flags | get 0 | select long short) {long: version, short: v}
            assert equal ($root.flags | get 1 | get short) C
            # `(__fish_complete_directories)`
            assert equal ($root.flags | get 1 | get arg) directory
            let add = $specs | get 1
            assert equal $add.description "Add file contents to the staging area"
            assert equal ($add.flags | first | get description) "Add all 'tracked' files"
            assert equal $add.skipped []
            assert equal ($add.flags | where single_dash == weird | get description) ["old style"]
            assert equal ($specs | get 3 | get flags.0.long) name-status
            let remote_add = $specs | get 6
            assert equal $remote_add.description "Adds a new remote"
            assert equal ($remote_add.flags | first | get short) t
        }
    }
    {
        name: "fish: starts at a subcommand"
        run: {||
            assert equal ($GIT_FISH | parse-fish git [remote] | names) [remote "remote add"]
        }
    }
    {
        name: "fish: translates computed values"
        run: {||
            let specs = $TOOL_FISH | parse-fish tool []
            let checkout = $specs | get 1
            assert equal $checkout.path [checkout]
            assert equal $checkout.args.values [HEAD]
            # `__fish_tool_stashes` reads fish's command line, so it isn't translated.
            assert equal ($checkout.args.dynamic | length) 1
            let branches = $checkout.args.dynamic | first
            assert equal $branches.name branches
            assert equal $branches.body ([
                "[\n        "
                "(try { ^tool for-each-ref '--format=%(refname:strip=2)%09Local Branch' refs/heads/ | complete | get stdout | lines | nu-complete tool records } catch { [] })\n        "
                "(try { ^tool for-each-ref '--format=%(refname:strip=2)' refs/remotes/ | complete | get stdout | lines | nu-complete tool records } catch { [] })\n    "
                "] | flatten | uniq-by value"
            ] | str join)
            let remote = $checkout.flags | first | get completions.dynamic
            assert equal ($remote | length) 1
            assert equal ($remote | first | get name) remotes
            assert equal ($remote | first | get body) ([
                "try { ^tool config --get-regexp '^remote\\.\\S+\\.url$' | complete | get stdout | lines "
                "| where $it =~ '^remote\\.(\\S+)\\.url (.*)' | str replace -r '^remote\\.(\\S+)\\.url (.*)' \"$1\\t$2\" "
                "| nu-complete tool records } catch { [] }"
            ] | str join)
            assert equal ($checkout.flags | get 1 | get completions.dynamic) [(library hosts)]
            assert equal ($specs | first | get flags.0.completions.dynamic.0.body) "try { ^tool kinds | complete | get stdout | lines | where $it !~ '^.*internal.*$' | nu-complete tool records } catch { [] }"
        }
    }
    {
        name: "fish: reads one-line blocks, variables and negated helpers"
        run: {||
            let script = "
function __fish_tool_x; command tool list; end
if true; set -l unused a; end
function __fish_tool_targets
    if test -f Makefile
        tool targets
    else
        tool defaults
    end
end
set -l formats (tool --list-formats) json
complete -c tool -l alpha -x -a \"$formats\"
complete -c tool -n '__fish_tool_not_using_command build' -l nobuild
complete -c tool -n '__fish_tool_using_command build' -l release; complete -c tool -l beta # ; complete -c tool -l gamma
complete -c tool -l kind -x -a '(__fish_tool_x)'
complete -c tool -l target -x -a '(__fish_tool_targets)'
complete -c tool -l tag -x -a '(tool tags | string match -n \"v*\")'
"
            let specs = $script | parse-fish tool []
            assert equal ($specs | names) ["" build]
            let root = $specs | first
            assert equal ($root.flags | get long | compact) [alpha nobuild beta kind target tag]
            # `set` recorded the command substitution, which fish ran when it loaded the script.
            assert equal ($root.flags | get 0 | get completions.values) [json]
            assert ($root.flags | get 3 | get completions.dynamic.0.body | str starts-with "try { ^tool list | complete")
            # A helper with `if`, and `string match -n`, which prints positions, don't translate.
            assert equal ($root.flags | get 4 | get completions.dynamic) []
            assert equal ($root.flags | get 5 | get completions.dynamic) []
            assert equal ($specs | get 1 | get flags.0.long) release
        }
    }
    {
        name: "fish: splits words like fish"
        run: {||
            assert equal (r#'complete -c x -a "(foo | bar baz)" -d 'it\'s' \$y # comment'# | fish-words) [
                complete "-c" x "-a" "(foo | bar baz)" "-d" "it's" "$y"
            ]
        }
    }
    {
        name: "zsh: reads zsh-style functions"
        run: {||
            let specs = $GIT_ZSH | parse-zsh git []
            assert equal ($specs | names) ["" status add]
            assert equal ($specs | first | flag-tuples) [[version null null "display version information"]]
            let status = $specs | get 1
            assert equal $status.description "show the working-tree status"
            assert equal ($status | flag-tuples) [
                [branch b null "show branch and tracking info"]
                [short s null "output in short format"]
                [porcelain null string "produce machine-readable output"]
                [untracked-files u string "show untracked files"]
                [ignore-submodules null string "ignore changes to submodules"]
                [mode null string "pick a mode"]
            ]
            assert equal ($status.flags | get 4 | get completions.values) [all dirty]
            assert equal ($status.flags | get 5 | get completions.values) [fast safe]
            # Optional values are declared `=`-attached.
            assert equal $status.skipped []
            assert (($status.flags | get 2 | get optional_value) and ($status.flags | get 3 | get optional_value))
        }
    }
    {
        name: "zsh: reads clap-style functions"
        run: {||
            let specs = $CLAP_ZSH | parse-zsh tool []
            assert equal ($specs | names) ["" build b clean]
            assert equal ($specs | first | flag-tuples) [
                [regexp e string "A pattern to search for."]
                [help h null "Print help (see more with '--help')"]
            ]
            assert equal ($specs | get 1 | flag-tuples) [[release null null "Build in release mode"]]
            assert equal ($specs | get 3 | get description) "Remove artifacts"
            assert equal ($CLAP_ZSH | parse-zsh tool [build] | names) [build]
        }
    }
    {
        name: "zsh: reads positional and shared actions"
        run: {||
            let script = "#compdef tool
_tool-connect () {
  _arguments \\
    '--jump=[jump host]:host:_hosts' \\
    '-C+[run in directory]:directory:_directories' \\
    '1:mode:(fast safe)' \\
    '*:host:_hosts' \\
    '*:: :->rest'
}
"
            let connect = $script | parse-zsh tool [] | get 1
            assert equal $connect.args.values [fast safe]
            assert equal $connect.args.dynamic [(library hosts)]
            assert equal ($connect.flags | get 0 | get completions.dynamic) [(library hosts)]
            assert equal ($connect.flags | get 1 | get arg) directory
        }
    }
    {
        name: "zsh: reads case patterns and described commands"
        run: {||
            let script = "#compdef tool
_tool() {
    local cmds=\"(-x --exclusive)\"
    case $words[1] in
        add|rm) _arguments '--force[force it]' ;;
    esac
    _arguments '-C+[run in]:dir:_files -/' '-c+[color]:when:(always never)' '--color=[color]:when:(auto)'
}
_tool_commands() {
    local commands; commands=('build:Compile the package (debug)' 'clean:Remove artifacts' 'help:Print help of the given subcommand(s)')
}
"
            let specs = $script | parse-zsh tool []
            assert equal ($specs | names) ["" add rm build clean help]
            assert equal ($specs | get 1 | get flags.0.long) force
            assert equal ($specs | get 3 | get description) "Compile the package (debug)"
            assert equal ($specs | get 5 | get description) "Print help of the given subcommand(s)"
            let root = $specs | first
            assert equal ($root.flags | get 0 | get arg) directory
            assert equal ($root.flags | get 1 | select long short) {long: color, short: c}
            assert equal ($root.flags | get 1 | get completions.values) [always never auto]
        }
    }
    {
        name: "zsh: splits words like zsh"
        run: {||
            let word = {|expansions, closes| {kind: word, expansions: $expansions, opens_array: false, closes: $closes} }
            assert equal ("a '(x y)'{-s,--short}'[it'\\''s]' \"${opts[@]}\" # comment\n(b|c) ;; d|e) 'f)' g=(h" | zsh-tokens) [
                (do $word [a] false)
                (do $word ["(x y)-s[it's]" "(x y)--short[it's]"] false)
                (do $word ["${opts[@]}"] false)
                {kind: separator}
                (do $word ["(b|c)"] true)
                {kind: arm_end}
                (do $word [d] false)
                {kind: pipe}
                (do $word ["e)"] true)
                (do $word ["f)"] false)
                {kind: word, expansions: ["g=(h"], opens_array: true, closes: false}
            ]
        }
    }
    {
        name: "help: reads GNU and clap help"
        run: {||
            let text = "Usage: tool [OPTIONS] <FILE>

Options:
  -a, --all                  do not ignore entries starting with .
      --block-size=SIZE      scale sizes by SIZE
      --color[=WHEN]         color the output WHEN
  -o, --output <FILE>        Write output to FILE
  -v, --verbose...           More output per occurrence
  -h, --help                 Print help
"
            let spec = $text | parse-help [] true | first
            assert equal ($spec | flag-tuples) [
                [all a null "do not ignore entries starting with ."]
                [block-size null string "scale sizes by SIZE"]
                [color null string "color the output WHEN"]
                [output o string "Write output to FILE"]
                [verbose v null "More output per occurrence"]
                [help h null "Print help"]
            ]
            assert equal $spec.skipped []
        }
    }
    {
        name: "help: reads clap's possible values"
        run: {||
            let text = "Options:
      --color <WHEN>  Coloring [default: auto] [possible values: auto, always, never]
  -m, --mode <MODE>
          How to run.

          Possible values:
          - fast: Skip the checks
          - safe: Run every check

  -q, --quiet         Print less
"
            let spec = $text | parse-help [] true | first
            assert equal ($spec.flags | get 0 | get completions.values) [auto always never]
            assert equal ($spec.flags | get 1 | get completions.values) [fast safe]
            assert equal ($spec.flags | get 1 | get description) "How to run."
            assert equal ($spec.flags | get 2 | get completions.values) []
        }
    }
    {
        name: "help: reads git's and Go's help"
        run: {||
            let text = "    -v, --[no-]verbose    be verbose
    --[no-]porcelain[=<version>]
                          machine-readable output
    -C <path>             run as if git was started in <path>
    --work-tree <dir>     set the path to the working tree
  -n, --namespace string   If present, the namespace scope
      --chunk-size int     Return large lists in chunks
"
            let spec = $text | parse-help [] true | first
            assert equal ($spec | flag-tuples) [
                [verbose v null "be verbose"]
                [no-verbose null null "Opposite of --verbose."]
                [porcelain null string "machine-readable output"]
                [no-porcelain null string "machine-readable output"]
                [null C string "run as if git was started in <path>"]
                [work-tree null directory "set the path to the working tree"]
                [namespace n string "If present, the namespace scope"]
                [chunk-size null int "Return large lists in chunks"]
            ]
            assert equal $spec.skipped []
        }
    }
    {
        name: "help: leaves out a question mark name"
        run: {||
            let text = "Options:
  -?, -h, --help  Show command line help.
  -?              Show help.
"
            let spec = $text | parse-help [] true | first
            assert equal ($spec | flag-tuples) [[help h null "Show command line help."]]
            assert equal $spec.skipped []
        }
    }
    {
        name: "help: reads man pages"
        run: {||
            # BSD `man ls` as `man` prints it to a pipe, with overstrike for bold and underline.
            let text = "     -\b-A\bA      Include directory entries whose names begin with a dot.  Set for
             the super-user unless
             -I is specified.

     -\b-D\bD _\bf_\bo_\br_\bm_\ba_\bt
             When printing in the long format, use format.

     -s, --short
\t Give the output in the short-format.

     -u[<mode>], --untracked-files[=<mode>]
\t Show untracked files.

     -name pattern
             True if the last component of the pathname matches pattern.
"
            let spec = $text | parse-help [] true | first
            assert equal ($spec | flag-tuples) [
                [null A null "Include directory entries whose names begin with a dot."]
                [null D string "When printing in the long format, use format."]
                [short s null "Give the output in the short-format."]
                [untracked-files u string "Show untracked files."]
                [null null string "True if the last component of the pathname matches pattern."]
            ]
            assert equal $spec.skipped []
            assert equal ($spec.flags | get 4 | get single_dash) name
        }
    }
    {
        name: "help: reads only the option sections of a man page"
        run: {||
            let text = "NAME
     git-status - Show the working tree status

OPTIONS
     -s, --short
         Give the output in the short-format.

BACKGROUND REFRESH
     To avoid this, pass the
     --no-optional-locks option to git.
"
            assert equal ($text | parse-help [] true | first | flag-tuples) [[short s null "Give the output in the short-format."]]
        }
    }
    {
        name: "help: ignores lines that are not options"
        run: {||
            let text = "usage: git status [<options>] [--] [<pathspec>...]
  - a bulleted item
  --------------------
  --  end of options
"
            assert equal ($text | parse-help [] true) [(new-spec [])]
        }
    }
    {
        name: "help: reads clap's and cargo's subcommands"
        run: {||
            # clap, with aliases in the description, and cargo, with aliases after commas.
            let text = "Usage: tool pip [OPTIONS] <COMMAND>

Commands:
  install  Install packages [aliases: i, add] (needs network)
  list     List installed packages
           and their versions
  help     Print this message or the help of the given subcommand(s)

Options:
  -q, --quiet  Print less

Commands:
    build, b    Compile the current package
    ...         See all commands with --list

Environment variables:
  TOOL_DIR  Where the tool keeps its data
"
            assert equal ($text | subcommands-of) [
                ["pip install" "Install packages (needs network)"]
                ["pip i" "Install packages (needs network)"]
                ["pip add" "Install packages (needs network)"]
                ["pip list" "List installed packages and their versions"]
                ["pip help" "Print this message or the help of the given subcommand(s)"]
                ["pip build" "Compile the current package"]
                ["pip b" "Compile the current package"]
            ]
            assert equal ($text | parse-help [] true | first | get flags | length) 1
            assert equal ($text | parse-help [] true | where alias_of != null | each { [($in.path | str join " ") $in.alias_of] }) [
                [i install] [add install] [b build]
            ]
        }
    }
    {
        name: "help: reads cobra's and gh's subcommands"
        run: {||
            let text = "CORE COMMANDS
  auth:          Authenticate gh and git with GitHub
  browse:        Open repositories in the browser

Basic Commands (Beginner):
  create
      Create a resource from a file

Available Commands:
  completion  Generate the autocompletion script for the specified shell

Common commands:

  Update the toolchains
    $ tool update
"
            assert equal ($text | subcommands-of) [
                ["pip auth" "Authenticate gh and git with GitHub"]
                ["pip browse" "Open repositories in the browser"]
                ["pip create" "Create a resource from a file"]
                ["pip completion" "Generate the autocompletion script for the specified shell"]
            ]
        }
    }
    {
        name: "help: ignores the commands of a man page"
        run: {||
            # What `git stash --help` prints.
            let text = "GIT-STASH(1)                      Git Manual                      GIT-STASH(1)

NAME
       git-stash - Stash the changes in a dirty working directory away

COMMANDS
       clear
           Remove all the stash entries. Note that those entries will then be
           subject to pruning.
"
            assert equal ($text | man-page-name) GIT-STASH
            assert equal ("No manual entry for git-notes.txt" | man-page-name) null
            assert equal ($text | parse-help [stash] true | length) 1
            # Without the header, the same list is read.
            let list = $text | split row "\n\n" | skip 1 | str join "\n\n"
            assert equal ($list | subcommands-of) [["pip clear" "Remove all the stash entries."]]
        }
    }
    {
        name: "help: reads subcommands with argument placeholders"
        run: {||
            let playerctl = "Available Commands:
  play                    Command the player to play
  pause                   Command the player to pause
  play-pause              Command the player to toggle between play/pause
  stop                    Command the player to stop
  next                    Command the player to skip to the next track
  previous                Command the player to skip to the previous track
  position [OFFSET][+/-]  Command the player to go to the position or seek forward/backward OFFSET in seconds
  volume [LEVEL][+/-]     Print or set the volume to LEVEL from 0.0 to 1.0
  status                  Get the play status of the player
  metadata [KEY...]       Print metadata information for the current track. If KEY is passed,
                          print only those values. KEY may be artist,title, album, or any key found in the metadata.
  open [URI]              Command for the player to open given URI.
                          URI can be either file path or remote URL.
  loop [STATUS]           Print or set the loop status.
                          Can be \"None\", \"Track\", or \"Playlist\".
  shuffle [STATUS]        Print or set the shuffle status.
                          Can be \"On\", \"Off\", or \"Toggle\".
"
            assert equal ($playerctl | subcommands-of) [
                ["pip play" "Command the player to play"]
                ["pip pause" "Command the player to pause"]
                ["pip play-pause" "Command the player to toggle between play/pause"]
                ["pip stop" "Command the player to stop"]
                ["pip next" "Command the player to skip to the next track"]
                ["pip previous" "Command the player to skip to the previous track"]
                ["pip position" "Command the player to go to the position or seek forward/backward OFFSET in seconds"]
                ["pip volume" "Print or set the volume to LEVEL from 0.0 to 1.0"]
                ["pip status" "Get the play status of the player"]
                ["pip metadata" "Print metadata information for the current track."]
                ["pip open" "Command for the player to open given URI."]
                ["pip loop" "Print or set the loop status."]
                ["pip shuffle" "Print or set the shuffle status."]
            ]
            let other = "Commands:
  install, i <PKG>...  Install packages
  copy <src> <dst>     Copy files
  set <key>=<value>    Set a config key
  mode {on,off}        Set mode
  show [KEY, ...]      Show keys
  seek [OFFSET[+|-]]   Seek to offset
  set-time TIME        Set system time
  enable UNIT|PATH...  Enable unit files
  start UNIT…          Start units
"
            assert equal ($other | subcommands-of) [
                ["pip install" "Install packages"]
                ["pip i" "Install packages"]
                ["pip copy" "Copy files"]
                ["pip set" "Set a config key"]
                ["pip mode" "Set mode"]
                ["pip show" "Show keys"]
                ["pip seek" "Seek to offset"]
                ["pip set-time" "Set system time"]
                ["pip enable" "Enable unit files"]
                ["pip start" "Start units"]
            ]
            assert equal ($other | parse-help [] true | where alias_of != null | each { [($in.path | str join " ") $in.alias_of] }) [[i install]]
            let usage = "COMMANDS
  mytool <command> [<args>]

    build    Build things
    test     Run tests
"
            assert equal ($usage | subcommands-of) [["pip build" "Build things"] ["pip test" "Run tests"]]
            let prose = "Commands:
  Configure AWS
  See <https://example.com/docs>
  Check [OPTIONS] before running
  Use \"tool [command] --help\" for more information.
  broken [unclosed  Description
  empty []  Description
"
            assert equal ($prose | subcommands-of) []
        }
    }
    {
        name: "reads piped help text"
        run: {||
            assert equal ($HELP | generate completions tool --source help) "# Generated by `generate completions` from help text piped in.
# Flags that are not declared here still reach `tool`. Arguments without a completer
# here are completed by the external completer in $env.config.completions.external.

@complete external
export extern \"tool\" [
    --output(-o): string           # Write output to FILE
    --color[=]: string             # Color the output
    --format: string@[json 'true' '2'] # Output format [possible values: json, true, 2]
    --help(-h)                     # Print help
]
"
        }
    }
    {
        name: "generated modules parse"
        run: {||
            for case in [
                [help $HELP tool]
                [man $HELP tool]
                [help $CLAP_HELP "tool install"]
                [help "Commands:\n  open [URI]  Open a URI\n" "tool open"]
                [fish $FISH "tool build"]
                [zsh $ZSH "tool build"]
                [carapace $CARAPACE "tool build"]
            ] {
                let module = $case.1 | generate completions tool --source $case.0
                assert ($module | nu-check --as-module) $"($case.0): ($module)"
                $module | contains $"export extern \"($case.2)\" ["
            }
        }
    }
    {
        name: "loads with use from a completions file"
        run: {||
            let dir = mktemp --directory
            $FISH | generate completions tool --source fish | save ($dir | path join tool-completions.nu)
            let externs = ^$nu.current-exe -n -c $"use '($dir | path join tool-completions.nu)' *; scope externs | get name | where $it starts-with tool | sort | to nuon" | from nuon
            rm --recursive $dir
            assert equal $externs [tool "tool build"]
        }
    }
    {
        name: "reads the subcommands the help lists, but not those of a man page"
        run: {||
            let externs = {|source| $CLAP_HELP | generate completions "tool pip" --source $source | lines | parse --regex '^export extern "(?<name>[^"]+)"' | get name }
            assert equal (do $externs help) ["tool pip" "tool pip install" "tool pip i" "tool pip list"]
            assert equal (do $externs man) ["tool pip"]
        }
    }
    {
        name: "generates a subcommand only"
        run: {||
            assert equal ($FISH | generate completions "tool build" --source fish | lines | where $it starts-with "export extern") ["export extern \"tool build\" ["]
        }
    }
    {
        name: "with --tool-help, --help reaches the command"
        run: {||
            let dir = scripts {cococo: $COCOCO_SCRIPT}
            let module = generate-in $dir cococo --source help --tool-help
            $module | save ($dir | path join cococo-completions.nu)
            let helps = ^$nu.current-exe -n -c $"$env.PATH = \($env.PATH | prepend '($dir)'); use '($dir | path join cococo-completions.nu)' *; [\(cococo --help | complete) \(cococo -h | complete)] | each { $in.stdout | str contains 'Usage: cococo [ARGS...]' } | to nuon" | from nuon
            rm --recursive $dir
            assert equal $helps [true true]
        }
    }
    {
        name: "runs the command for its help"
        run: {||
            let dir = scripts {cococo: $COCOCO_SCRIPT}
            let module = generate-in $dir cococo --source help
            rm --recursive $dir
            $module | contains "export extern \"cococo\" ["
            $module | contains "--help(-h)"
        }
    }
    {
        name: "runs only listed subcommands for their help"
        run: {||
            let dir = scripts {cococo: $COCOCO_SCRIPT}
            let failed = try { generate-in $dir "cococo notes.txt" --source help; null } catch {|err| ($err.rendered | ansi strip | str replace --all --regex '\s+' ' ') }
            rm --recursive $dir
            $failed | contains "`cococo --help` doesn't list `notes.txt` as a subcommand"
        }
    }
    {
        name: "runs subcommands that the help lists or man knows"
        run: {||
            for case in [
                ["tool pip" "--user" null]
                ["tool status" "--short(-s)" null]
                ["tool notes.txt" null "`tool --help` doesn't list `notes.txt` as a subcommand and there's no `man tool-notes.txt`"]
            ] {
                let dir = scripts {tool: $TOOL_SCRIPT, man: $MAN_SCRIPT}
                let result = try { {module: (generate-in $dir $case.0 --source help)} } catch {|err| {error: ($err.rendered | ansi strip | str replace --all --regex '\s+' ' ')} }
                let ran = $dir | path join ran | path exists
                rm --recursive $dir
                if $case.1 != null {
                    assert ($result.error? == null) $"($case.0): ($result.error?)"
                    $result.module | contains $case.1
                } else {
                    $result.error | contains $case.2
                }
                assert not $ran "the tool ran"
            }
        }
    }
    {
        name: "walks the subcommands that the help lists"
        run: {||
            let dir = scripts {tool: $TOOL_SCRIPT}
            let module = generate-in $dir tool --source help
            let ran = $dir | path join ran | path exists
            rm --recursive $dir
            assert equal ($module | lines | parse --regex '^export extern "(?<name>[^"]+)"' | get name) [
                tool "tool pip" "tool pip install" "tool p" "tool same" "tool help"
            ]
            $module | contains "export extern \"tool pip\" [\n    --user"
            $module | contains "export extern \"tool pip install\" [\n    --upgrade(-U)"
            $module | contains "export extern \"tool p\" [\n    --user"
            $module | contains "export extern \"tool same\" []"
            assert not $ran "the tool ran"
        }
    }
    {
        name: "man takes the subcommands that the help lists"
        run: {||
            for case in [
                [tool "from:\n# - `man tool`\n# - `tool --help`\n" [
                    "\n# Sources disagree on whether --verbose takes a value, so it's a switch: yes in `tool --help`, no in `man tool`\n@complete external\nexport extern \"tool\" [\n    --verbose(-v)                  # Say more\n    --help(-h)"
                    "export extern \"tool pip install\" [\n    --upgrade(-U)"
                ]]
                ["tool status" "from `man tool-status`.\n" ["--porcelain"]]
            ] {
                let dir = scripts {tool: $TOOL_SCRIPT, man: $MAN_SCRIPT}
                let module = generate-in $dir $case.0
                let ran = $dir | path join ran | path exists
                rm --recursive $dir
                $module | contains $case.1
                for text in $case.2 {
                    $module | contains $text
                }
                assert not $ran "the tool ran"
            }
        }
    }
    {
        name: "help adds the subcommands fish knows nothing about"
        run: {||
            for case in [
                [
                    "complete -c tool -n __fish_use_subcommand -a pip -d 'Manage packages'"
                    "from:\n# - the fish completions of `tool`\n# - `tool --help`\n"
                    ["export extern \"tool pip\" [\n    --user" "export extern \"tool pip install\" [\n    --upgrade(-U)"]
                ]
                [
                    "complete -c tool -n __fish_use_subcommand -a 'pip help'\ncomplete -c tool -n '__fish_seen_subcommand_from pip' -l user"
                    "from the fish completions of `tool`.\n"
                    ["export extern \"tool pip\" [\n    --user" "export extern \"tool help\" []"]
                ]
            ] {
                let fish = $"#!/bin/sh\n/bin/cat <<'EOF'\n($case.0)\nEOF\n"
                let dir = scripts {tool: $TOOL_SCRIPT, fish: $fish}
                $ZSH | save ($dir | path join _tool)
                $"#!/bin/sh\necho '($dir | path join _tool)'\n" | save ($dir | path join zsh)
                ^chmod +x ($dir | path join zsh)
                let module = generate-in $dir tool
                let ran = $dir | path join ran | path exists
                rm --recursive $dir
                $module | contains $case.1
                for text in $case.2 {
                    $module | contains $text
                }
                assert not ($module | str contains "tool build") "zsh's completions were merged"
                assert not $ran "the tool ran"
            }
        }
    }
    {
        name: "runs no subcommand when the help lists no --help option"
        run: {||
            for case in [
                [tool "export extern \"tool reboot\" []" null]
                ["tool reboot" null "`tool --help` lists `reboot` but no --help option, and there's no `man tool-reboot`"]
            ] {
                let dir = scripts {tool: $LAUNCHER_SCRIPT}
                let result = try { {module: (generate-in $dir $case.0 --source help)} } catch {|err| {error: ($err.rendered | ansi strip | str replace --all --regex '\s+' ' ')} }
                let ran = $dir | path join ran | path exists
                rm --recursive $dir
                if $case.1 != null {
                    assert ($result.error? == null) $"($case.0): ($result.error?)"
                    $result.module | contains $case.1
                } else {
                    $result.error | contains $case.2
                }
                assert not $ran "the tool ran"
            }
        }
    }
    {
        name: "stops a tool that prints too much"
        run: {||
            let dir = scripts {tool: $FLOOD_SCRIPT, man: $MAN_SCRIPT}
            let failed = try { generate-in $dir tool --source help; null } catch {|err| $err.msg }
            let module = generate-in $dir tool
            rm --recursive $dir
            $failed | contains "couldn't generate completions for `tool`"
            # Without --source, the man page is then used alone.
            $module | contains "# Generated by `generate completions` from `man tool`.\n"
            assert not ($module | str contains "--flood") "the flood was read"
        }
    }
    {
        name: "translates fish commands into completers"
        run: {||
            let fish = "function __fish_tool_colors
    cococo red green | string split ' '
end
complete -c tool -x -l color -a '(__fish_tool_colors)' -d 'Color'
complete -c tool -a '(cococo alpha)'
"
            let module = $fish | generate completions tool --source fish
            $module | contains "--color: string@\"nu-complete tool colors\""
            $module | contains "...args: external_arg@\"nu-complete tool cococo\""
            # The module is a script whose completers can be called by name.
            let dir = scripts {cococo: $COCOCO_SCRIPT}
            $module | save ($dir | path join module.nu)
            let values = ^$nu.current-exe -n -c $"$env.PATH = \($env.PATH | prepend '($dir)'); source '($dir | path join module.nu)'; {colors: \(nu-complete tool colors | get value), args: \(nu-complete tool cococo | get value)} | to nuon" | from nuon
            rm --recursive $dir
            assert equal $values {colors: [red green], args: [alpha]}
        }
    }
    {
        name: "merges every source"
        run: {||
            let dir = scripts {cococo: $COCOCO_SCRIPT}
            let module = generate-in $dir cococo --source all
            rm --recursive $dir
            $module | contains "# Generated by `generate completions` from `cococo --help`."
            $module | contains "@complete external\nexport extern \"cococo\" ["
        }
    }
    {
        name: "piped text needs one source"
        run: {||
            for source in [all null] {
                let failed = try {
                    if $source == null { $HELP | generate completions tool } else { $HELP | generate completions tool --source $source }
                    null
                } catch {|err| $err.msg }
                $failed | contains "the source of the piped text is unknown"
            }
        }
    }
    {
        name: "rejects keywords, built-in commands and unknown sources"
        run: {||
            let failure = {|run| try { do $run; null } catch {|err| $err.msg } }
            do $failure { $HELP | generate completions if --source help } | contains "`if` is a nushell keyword"
            do $failure { $HELP | generate completions ls --source help } | contains "`ls` is a nushell built-in command"
            do $failure { generate completions tool --source bash } | contains "expected one of carapace, fish, zsh, man, help, all"
        }
    }
    {
        name: "reports when nothing is found"
        run: {||
            let failed = try { "no options here" | generate completions tool --source help; null } catch {|err| $err.msg }
            $failed | contains "couldn't generate completions for `tool`"
        }
    }
]
}

# The paths and descriptions of the subcommands that the text lists for `tool pip`.
def subcommands-of []: string -> list {
    parse-help [pip] true | skip 1 | each {|spec| [($spec.path | str join " ") $spec.description] }
}

def main [...filters: string] {
    let tests = tests | where {|test| ($filters | is-empty) or ($filters | any {|filter| $test.name | str contains $filter }) }
    let failures = $tests | each {|test|
        let failure = try { do $test.run; null } catch {|err| $err.msg + "\n" + ($err.debug? | default "") }
        print $"(if $failure == null { 'ok  ' } else { 'FAIL' }) ($test.name)"
        if $failure != null { {name: $test.name, failure: $failure} }
    }
    for failure in $failures {
        print $"\n--- ($failure.name)\n($failure.failure)"
    }
    print $"\n($tests | length) tests, ($failures | length) failed"
    if ($failures | is-not-empty) {
        exit 1
    }
}
