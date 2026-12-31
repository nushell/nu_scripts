# `generate completions` builds `extern` definitions, with completions, for an external command from
# what other tools already know about it: a carapace spec, a fish or zsh completion script, a man
# page or the command's own `--help` text.
#
#   use custom-completions/auto-generate/generator *
#   generate completions git | save git-completions.nu

use completers.nu *
use spec.nu *
use help.nu *
use fish.nu *
use zsh.nu *
use carapace.nu *

# The sources, in the order they are tried.
const SOURCES = [carapace fish zsh man help]

# The most text read from a stream of a program that prints source text. The longest text a source
# gives here is `man ffmpeg-all`, at 2.2 MB. A program that prints more isn't printing help:
# macOS's `yes --help` prints `--help` forever.
const MAX_TEXT = 16777216

# Prints the completion script fish would load for the command `$argv[1]`: the first one on
# `$fish_complete_path`, or the one compiled into fish.
const FISH_SCRIPT = "for dir in $fish_complete_path
    if test -f $dir/$argv[1].fish
        cat $dir/$argv[1].fish
        exit
    end
end
status get-file completions/$argv[1].fish 2>/dev/null"

# Prints the path of each completion file zsh has for the command `$1`, in `$fpath` order. zsh
# loads the first one, but that may only be a wrapper, such as git's own `_git`, which loads its
# bash completion.
const ZSH_SCRIPT = "for dir in $fpath; do [[ -f $dir/_$1 ]] && print -r -- $dir/_$1; done"

# Generate `extern` definitions, with completions, for an external command from its carapace spec,
# fish or zsh completions, man page or --help text.
#
# Without --source, the sources are tried in the order carapace, fish, zsh, man, help, and the first
# one that knows any flags or subcommands is used. A man page lists no subcommands, and a source may
# list a subcommand without any of its flags, as fish's own completions for ouch do. So when man is
# used, or a source that lists a subcommand it knows nothing else about, and the command's --help
# lists subcommands, what help finds is merged in as with --source all. With --source all, every
# source that knows any is used and their commands and flags are merged, the earlier source winning
# when they disagree. A flag they disagree on taking a value is declared as a switch, and the
# comment above its extern names the sources on each side. carapace, fish and zsh know the whole
# tree of subcommands, and man gives the flags of the named command only. The help source runs the
# command with --help, then each subcommand that help lists, and theirs in turn, to read the whole
# tree. It runs a subcommand that way only when another source knows it, the --help of the command
# above it lists it along with a --help option, or it has a man page, as git's subcommands do, since
# a command that doesn't read --help first would run instead. launchctl's help lists reboot, but no
# --help option, so `launchctl reboot --help` isn't run.
#
# The result is the text of a module of `export extern` definitions. Externs exist only once
# nushell has parsed them, so save the text to a file and load it with `use` or `source`, save it
# in one of $nu.user-autoload-dirs to load it at startup, or save it in a directory of
# `$env.config.completions.modules` to have it loaded the first time a line names the command. For
# `use`, name the file something other than the command, such as git-completions.nu: `use` names
# the module after the file, and a module can't export an extern with its own name.
#
# Flag values and arguments the source lists, such as --color's always, never and auto, become
# completions. Values that fish or zsh compute become completer commands in the module when they
# translate to nushell: a command such as `git for-each-ref ... refs/heads/`, or a shared helper for
# users, groups, hosts, processes, commands, network interfaces or make targets. A tool built with
# cobra, such as gh, docker or kubectl, completes its own arguments through its `__complete`
# command. Any other extern gets `@complete external`, so an argument none of these covers is
# completed by the external completer set in $env.config.completions.external, when there is one.
#
# The externs are written in the completion language: a flag with an optional value is declared
# `--color[=]: string`, taking it only `=`-attached, and a single-dash long option as `-name`. A
# flag whose name is no word can't be declared; it is listed in the extern's description and still
# reaches the command.
#
# An extern that declares --help shows nushell's help for it, so by default `git status --help`
# lists the flags of the extern. With --tool-help, --help is left undeclared and reaches the
# command, which prints its own help. A short name the source pairs with --help, such as -h, stays
# declared as a switch, so it still completes. --help itself is then completed only by the external
# completer or, for a cobra tool, by the tool.
@search-terms extern externs signature carapace fish zsh man help
@example "Generate completions for git, to be loaded the first time a line names it" {
    generate completions git | save --force ($nu.data-dir | path join completions git-completions.nu)
}
@example "Generate completions for one subcommand from the command's own --help text" {
    generate completions 'cargo build' --source help
}
@example "Merge what every source knows about git into one module" {
    generate completions git --source all
}
@example "Read help text that is piped in" {
    '  -s, --short   show status concisely' | generate completions 'git status' --source help
} --result "# Generated by `generate completions` from help text piped in.
# Flags that are not declared here still reach `git`. Arguments without a completer
# here are completed by the external completer in $env.config.completions.external.

@complete external
export extern \"git status\" [
    --short(-s)                    # show status concisely
]
"
export def "generate completions" [
    command: string # The external command, or one of its subcommands such as "git status".
    --source (-s): string@[carapace fish zsh man help all] # Where to read the flags from: carapace, fish, zsh, man, help, or all of them merged. Required when the source text is piped in.
    --tool-help # Leave --help undeclared, so `<command> --help` shows the command's own help instead of nushell's.
]: [nothing -> string, string -> string] {
    let piped = $in
    let span = (metadata $command).span
    let words = $command | split row --regex '\s+' | where $it != ""
    if ($words | is-empty) {
        error make {msg: "expected the name of an external command", label: {text: "no command here", span: $span}}
    }
    let tool = $words | first
    let path = $words | skip 1
    let invalid = $words | where {|word| not ($word | is-command-word) } | get 0?
    if $invalid != null {
        error make {msg: $"`($invalid)` can't be part of an extern's name", label: {text: "this name", span: $span}}
    }
    # An extern named like a built-in or plugin command replaces it, and a keyword's name can't be
    # an extern's.
    let known = scope commands | where name == $tool | get 0?.type
    if $known == "keyword" {
        error make {msg: $"`($tool)` is a nushell keyword, so an extern can't have its name", label: {text: "this name", span: $span}}
    }
    if $known in ["built-in" "plugin"] {
        error make {
            msg: $"`($tool)` is a nushell ($known) command, and an extern with its name would replace it"
            label: {text: "this name", span: $span}
        }
    }
    if $source != null and $source not-in ($SOURCES | append all) {
        error make {
            msg: $"expected one of ($SOURCES | append all | str join ', ')"
            label: {text: "this source", span: (metadata $source).span}
        }
    }
    let merge_all = $source == "all"
    # Piped text is read as the given source; otherwise each source runs its program.
    if $piped != null and ($source == null or $merge_all) {
        error make {
            msg: "the source of the piped text is unknown"
            label: {text: "generate completions needs --source with one source to read piped text", span: $span}
            help: "for example: ^git status -h | generate completions 'git status' --source help"
        }
    }
    let runs = $piped == null
    let sources = if $source == null or $merge_all { $SOURCES } else { [$source] }

    mut learned = []
    # Why the help source didn't run the subcommand, for the error.
    mut unlisted: any = null
    for source in $sources {
        # In the default order, the loop only goes on past a source that knew anything to the help
        # source, when help may know subcommands that source doesn't (see
        # `leaves-subcommands-to-help`). Help then adds the subcommands its --help lists, or nothing.
        let after_first = not $merge_all and ($learned | is-not-empty)
        if $after_first and $source != help {
            continue
        }
        # `<tool> <words> --help` runs the subcommand when the tool doesn't read --help first:
        # `rm notes.txt --help` removes notes.txt. So each word must be a subcommand that another
        # source knows, that the help above it lists along with a --help option, or that has a man
        # page, as git's subcommands do.
        let known_path = $learned | any {|found| $found.specs | any {|spec| $spec.path == $path } }
        if $runs and $source == help and not $known_path {
            let blocked = $words | blocked-at
            if $blocked != null {
                let word = $words | get ($blocked.end - 1)
                let says = if $blocked.listing != null {
                    $"lists `($word)` but no --help option,"
                } else {
                    $"doesn't list `($word)` as a subcommand"
                }
                let above = $words | first ($blocked.end - 1) | str join " "
                let page = $words | first $blocked.end | str join "-"
                $unlisted = $"`($above) --help` ($says) and there's no `man ($page)`, so `($words | str join ' ') --help` wasn't run. Pipe its help text in with --source help"
                continue
            }
        }
        let texts = if $runs { fetch $source $words } else { [$piped] }
        let origin = if $runs { origin $source $words } else { $"($source) text piped in" }

        for text in $texts {
            let specs = try {
                $text | read-source $source $tool $path
            } catch {|err|
                if not $runs {
                    error make {msg: "piped text is not a carapace export", label: {text: $err.msg, span: $span}}
                }
                # Whatever the program printed instead of an export.
                null
            }
            # The first spec is the command's own, and any others are its subcommands.
            if $specs == null or ($after_first and ($specs | length) < 2) {
                continue
            }
            let specs = if $runs and $source == help { walk-help $words [$text] $specs } else { $specs }
            if ($specs | knows-anything) {
                $learned = ($learned | append {specs: $specs, origin: $origin})
                break
            }
        }
        if not $merge_all and ($learned | is-not-empty) and not (leaves-subcommands-to-help $source ($learned | last | get specs) $path) {
            break
        }
    }

    if ($learned | is-empty) {
        let tried = if $source == null or $merge_all {
            $SOURCES | str join ", "
        } else if $runs {
            $source
        } else {
            $"the piped ($source) text"
        }
        error make {
            msg: $"couldn't generate completions for `($command)`"
            label: {text: $"no flags or subcommands found in ($tried)", span: $span}
            help: ($unlisted | default "install carapace or fish, or pipe the help text in with --source help")
        }
    }
    let specs = merge-sources ($learned | get specs)
    let cobra = $runs and (completes-itself $words $specs)
    render $tool ($learned | get origin) $specs $cobra $tool_help
}

# Where the help source must not run `<words> --help`: the first `end`, counting the tool, whose
# word the help of the words before it doesn't list along with a --help option, and has no man
# page, as `{end, listing}`, with what that help gives the command above, or null where every word
# may be run.
def blocked-at []: list<string> -> any {
    let words = $in
    for end in 2..<(($words | length) + 1) {
        let listing = listing-command ($words | first $end)
        if not ($listing != null and ($listing | lists-help)) and not (has-man-page ($words | first $end)) {
            return {end: $end, listing: $listing}
        }
    }
    null
}

# The specs of a source's text for the command at `path` of `tool`.
def read-source [source: string, tool: string, path: list<string>]: string -> list {
    match $source {
        "carapace" => (parse-carapace $path)
        "fish" => (parse-fish $tool $path)
        "zsh" => (parse-zsh $tool $path)
        # A man page's command list is mostly the commands of an interactive prompt.
        "man" => (parse-help $path false)
        _ => (parse-help $path true)
    }
}

# Reads the `--help` of each subcommand that the help of the command `words` lists, and of theirs in
# turn, so the specs of the whole tree have their flags, as carapace, fish and zsh give them.
# `specs` is what that help gave: the command's own spec, then one without flags for each
# subcommand it lists. `helps` holds that help text and those of the commands above.
#
# Each subcommand that runs this way is one that the help above it lists along with a --help
# option, as the help source requires before running a subcommand: launchctl's help lists `reboot`
# but says --help is an unrecognized subcommand, so `launchctl reboot` may read --help as an
# argument. clap's `help` reads the word after it as a command to describe, so it isn't run. An
# alias gets the flags of its command, without subcommands, as carapace gives it. A subcommand that
# prints the help of a command above it didn't read its name, so the subcommands that help lists
# aren't its own and aren't walked.
def walk-help [words: list<string>, helps: list<string>, specs: list]: nothing -> list {
    mut tree = $specs | first 1
    let lists_help = $tree | any { lists-help }
    for listed in ($specs | skip 1) {
        if ($listed.path | is-empty) {
            continue
        }
        let name = $listed.path | last
        if $listed.alias_of != null {
            let command_path = $words | skip 1 | append $listed.alias_of
            let walked = $tree | where {|spec| $spec.path == $command_path } | get 0?
            $tree = ($tree | append [(if $walked == null {
                $listed
            } else {
                $walked | merge {path: $listed.path, description: $listed.description, alias_of: $listed.alias_of}
            })])
            continue
        }
        let sub_words = $words | append $name
        let text = if $name != "help" and $lists_help { fetch help $sub_words | get 0? } else { null }
        if $text == null or $text in $helps {
            $tree = ($tree | append [$listed])
            continue
        }
        let sub_specs = $text | parse-help $listed.path true
        let sub_specs = $sub_specs | update 0 {|own| $own | update description $listed.description }
        $tree = ($tree ++ (walk-help $sub_words ($helps | append $text) $sub_specs))
    }
    $tree
}

# Whether the specs declare anything beyond an empty signature for the command.
def knows-anything []: list -> bool {
    ($in | length) > 1 or ($in | any { declares-anything })
}

# Whether the help source may know subcommands of the command at `path` that the specs from
# `source` don't: a man page lists none, and a source may list a subcommand without any of its
# flags, as fish's own ouch.fish lists ouch's, with every flag on ouch itself. A `help` subcommand
# and those under it don't count, since the help source doesn't run them either.
def leaves-subcommands-to-help [source: string, specs: list, path: list<string>]: nothing -> bool {
    let length = $path | length
    $source == man or ($specs | any {|spec|
        ($spec.path | length) > $length and ($spec.path | skip $length | all {|word| $word != "help" }) and not ($spec | declares-anything)
    })
}

# Whether the tool is built with cobra, which completes its own command lines through a hidden
# `__complete` command, as gh, docker and kubectl are.
#
# Running a tool with an argument it doesn't know can do something, so the tool is only asked when
# it has a `completion` subcommand, as every cobra tool does. It answers with candidates and a last
# line such as `:4` that tells the shell how to use them.
#
# The specs of a subcommand such as `gh pr` don't include the tool's own `completion`, so then the
# tool's help is read.
def completes-itself [words: list<string>, specs: list]: nothing -> bool {
    let tool = $words | first
    let has_completion = if ($words | length) == 1 {
        $specs | any {|spec| $spec.path == [completion] }
    } else {
        (listing-command [$tool completion]) != null
    }
    if not $has_completion {
        return false
    }
    let answer = run-text $tool [__complete ""]
    let last = if $answer == null { null } else { $answer | lines | where {|line| ($line | str trim) != "" } | last 1 | get 0? }
    $last != null and ($last =~ '^:\d*$')
}

# The spec that the help of the command `words` without its last word gives that command, when it
# lists that word as a subcommand, as `cargo --help` lists `build`.
def listing-command [words: list<string>]: nothing -> any {
    if ($words | length) < 2 {
        return null
    }
    let parent = $words | drop
    let listed = $words | skip 1
    for text in (fetch help $parent) {
        let specs = $text | parse-help ($parent | skip 1) true
        if ($specs | any {|spec| $spec.path == $listed }) {
            return ($specs | first)
        }
    }
    null
}

# Whether man has a page for the command `words`, such as `man git-status` for `git status`: its
# header names the page, and man prints an error instead when it has none.
def has-man-page [words: list<string>]: nothing -> bool {
    let page = $words | str join "-" | str lowercase
    fetch man $words | any {|text| ($text | man-page-name | default "" | str lowercase) == $page }
}

# Runs the program that prints this source's text for the command `words`. Gives no text when the
# program isn't installed or prints nothing, and for zsh, every completion file for the command on
# `$fpath`, in order.
def fetch [source: string, words: list<string>]: nothing -> list<string> {
    let tool = $words | first
    let text = match $source {
        "carapace" => (run-text carapace [$tool export])
        "fish" => (run-text fish [--no-config -c $FISH_SCRIPT $tool])
        "zsh" => {
            let files = run-text zsh [-c $ZSH_SCRIPT "generate completions" $tool]
            return (if $files == null {
                []
            } else {
                $files | lines | each {|file| try { open --raw $file | decode utf-8 } catch { null } }
            })
        }
        "man" => (run-text man [($words | str join "-")] {MANPAGER: cat, PAGER: cat})
        _ => (run-text $tool ($words | skip 1 | append "--help"))
    }
    if $text == null { [] } else { [$text] }
}

# What the generated module says it was learned from.
def origin [source: string, words: list<string>]: nothing -> string {
    match $source {
        "carapace" => $"`carapace ($words | first) export`"
        "fish" => $"the fish completions of `($words | first)`"
        "zsh" => $"the zsh completions of `($words | first)`"
        "man" => $"`man ($words | str join '-')`"
        _ => $"`($words | str join ' ') --help`"
    }
}

# Runs `program` without input and gives its stdout, or its stderr when stdout is empty, since some
# commands print their help there, or null when the program isn't installed or prints nothing. The
# exit status is ignored: many commands exit with an error after printing their help.
#
# A stream longer than `MAX_TEXT` isn't help, and gives no text. Once it is read that far, it is
# closed, so the program gets SIGPIPE when it writes more.
def run-text [program: string, args: list<string>, variables: record = {}]: nothing -> any {
    if (which --all $program | where type == external | is-empty) {
        return null
    }
    let stderr_file = mktemp --tmpdir
    let stdout = try {
        with-env $variables { "" | ^$program ...$args e> $stderr_file | take ($MAX_TEXT + 1) | into binary }
    } catch {
        null
    }
    let stderr = try { open --raw $stderr_file | into binary } catch { null }
    rm --force $stderr_file
    if $stdout == null or ($stdout | bytes length) > $MAX_TEXT {
        return null
    }
    let text = if ($stdout | bytes length) > 0 { $stdout } else { $stderr }
    if $text == null or ($text | bytes length) > $MAX_TEXT {
        return null
    }
    let text = $text | decode utf-8
    if ($text | str trim) == "" { null } else { $text }
}
