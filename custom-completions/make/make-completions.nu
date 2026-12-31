# Completions for GNU make, written in the completion language.
#
# Targets and variables come from make's own database (`make -npq`), so included makefiles,
# pattern-expanded and generated rules are all there; each target says what it does: its `##
# comment`, else its first recipe line, else what it depends on, and where its rule is. `NAME=value`
# words set variables, whose names come from the same database. `-C` changes the directory
# everything (makefiles, targets, paths) is read in; `-f` and `-I` reach the database too.
#
#   use make-completions.nu *

# The kinds of debugging information --debug prints.
const make_debug = {
    a: "All debugging"
    b: "Basic: which targets are out of date"
    v: "Verbose basic debugging"
    i: "Implicit rule searches"
    j: "Running commands (jobs)"
    m: "Remaking makefiles"
    p: "Each recipe line as it runs"
    w: "Why each target is remade"
    n: "None: turn debugging off"
}

# How --output-sync groups the output of parallel jobs.
const make_sync = {
    none: "Don't synchronize output"
    line: "Each recipe line's output together"
    target: "Each target's output together"
    recurse: "Each recursive make's output together"
}

# Variables commonly set on make's command line, when the makefile does not define them.
const make_conventional = [
    [value description];
    [CC "C compiler"]
    [CXX "C++ compiler"]
    [CPP "C preprocessor"]
    [CFLAGS "Flags for the C compiler"]
    [CXXFLAGS "Flags for the C++ compiler"]
    [CPPFLAGS "Flags for the C preprocessor"]
    [LDFLAGS "Flags for the linker"]
    [LDLIBS "Libraries to link"]
    [AR "Archive-maintaining program"]
    [ARFLAGS "Flags for the archiver"]
    [DESTDIR "Staging directory prepended to install paths"]
    [prefix "Installation prefix"]
    [V "Verbose build (V=1)"]
]

# make's database for the makefiles of this directory (or those named by `file`), as `make
# -npq .DEFAULT` prints it without running a recipe: its stdout, or nothing.
def make-database [file: list<string>, include: list<string>]: nothing -> string {
    let args = ($file | each {|f| [-f $f] } | flatten) ++ ($include | each {|d| [-I $d] } | flatten)
    try { ^make -npq ...$args .DEFAULT | complete | get stdout } catch { '' }
}

# The `## comment` of each target in the makefile `path`, from its rule line (`all: deps ## Build
# it`) or a `##` line just above it, and the line the rule is on.
def make-docs [path: string]: nothing -> list<record<target: string, doc: string, line: int>> {
    let lines = try { open --raw $path | decode utf-8 | lines } catch { return [] }
    $lines | enumerate | each {|it|
        let rule = $it.item | parse --regex '^(?<targets>[^#=:\t ][^#=:]*?)\s*::?(?!=)(?<rest>.*)$' | get 0?
        if $rule == null { return [] }
        let inline = $rule.rest | parse --regex '##\s*(?<doc>.*)$' | get 0?.doc?
        let above = if $it.index > 0 {
            $lines | get ($it.index - 1) | parse --regex '^##\s*(?<doc>.*)$' | get 0?.doc?
        }
        let doc = $inline | default $above | default ''
        $rule.targets | split row --regex '\s+' | where $it != '' | each {|target|
            {target: $target, doc: ($doc | str trim), line: ($it.index + 1)}
        }
    } | flatten
}

# A long value cut to fit a menu.
def make-clip [width: int]: string -> string {
    if ($in | str length) > $width { $"($in | str substring 0..($width - 2))…" } else { $in }
}

# The targets and variables make knows here (in the -C directory, with the makefiles of -f/
# --makefile and the include directories of -I): one row each, `value` the name, `kind`
# `target` or `variable`, `description` what it does or holds, `source` where it is defined.
# Recipes never run (`-n -q`); kept until a makefile here changes (the makefiles it reads are
# opened, so included ones are watched too).
@refresh --watch [Makefile makefile GNUmakefile]
def make-db [
    --file(-f): list<string>         # Makefiles named with -f
    --makefile: list<string>         # Makefiles named with --makefile
    --include-dir(-I): list<string>  # Directories to search for included makefiles
]: nothing -> table<value: string, description: string, kind: string, source: string> {
    let db = make-database ($file | default [] | append ($makefile | default [])) ($include_dir | default [])
    if ($db | is-empty) { return [] }
    let sections = $db | split row "\n# Files\n"
    let variables = $sections | first | lines
    let files = $sections | get 1? | default '' | split row "# Finished Make data base" | first

    # The makefiles read, and the docs of their targets.
    let makefile_list = $variables
        | parse --regex '^MAKEFILE_LIST :?= +(?<list>.*)$' | get 0?.list? | default ''
        | split row --regex '\s+' | where $it != ''
    if ($makefile_list | is-empty) { return [] }
    let docs = $makefile_list | uniq | each {|path| make-docs $path | insert file $path } | flatten

    let targets = $files | split row "\n\n" | each {|block|
        let lines = $block | str trim --left --char "\n" | lines
        if ($lines | is-empty) or ($lines.0 starts-with '#') { return null }
        let rule = $lines.0 | parse --regex '^(?<name>[^#%\s.][^:]*?)::?(?:\s+(?<deps>.*))?$' | get 0?
        if $rule == null or ($rule.name | str contains '%') { return null }
        let deps = $rule.deps? | default '' | str replace --regex '\s*\|.*$' '' | str trim
        let phony = $lines | any {|l| $l starts-with '#  Phony target' }
        let from = $lines | each {|l| $l | parse --regex r#'^#  (?:commands|recipe) to execute \(from [`'](?<file>[^']+)', line (?<line>\d+)\):'# } | flatten | get 0?
        # The first command of the recipe, its continued lines joined.
        let recipe = $lines | where {|l| $l starts-with "\t" } | each { str trim } | where $it != ''
        let continued = $recipe | take while {|l| $l ends-with '\' } | length
        let command = $recipe | first ($continued + 1) | each { str trim --right --char '\' | str trim } | str join ' '
            | str trim --left --char '@' | str trim --left --char '-' | str trim --left --char '+' | str trim
        if not $phony and ($deps | is-empty) and ($command | is-empty) { return null }
        let doc = $docs | where target == $rule.name | get 0?
        let file = $doc.file? | default $from.file?
        let line = $doc.line? | default ($from.line? | default 0 | into int)
        let source = if $file == null { '' } else { $"($file):($line)" }
        let what = if ($doc.doc? | default '' | is-not-empty) {
            $doc.doc
        } else if ($command | is-not-empty) {
            $"$ ($command)"
        } else if ($deps | is-not-empty) {
            $"→ ($deps)"
        } else {
            'phony target'
        }
        let where = if ($source | is-empty) { '' } else { $" \(($source))" }
        {
            value: $rule.name, description: ($"($what | make-clip 64)($where)"), kind: target, source: $source
            rank: ($makefile_list | enumerate | where item == $file | get 0?.index? | default 999), line: $line
        }
    } | compact | uniq-by value | sort-by rank line | reject rank line

    # Variables the makefiles define (`# makefile (from 'Makefile', line 2)`), then the
    # conventional ones, with make's default value where it has one.
    let defined = $variables | window 2 | each {|pair|
        let origin = $pair.0 | parse --regex r#'^# (?:makefile|override) \(from [`'](?<file>[^']+)', line (?<line>\d+)\)'# | get 0?
        if $origin == null { return null }
        let assign = $pair.1 | parse --regex '^(?:override )?(?<name>[^\s:?+!=#]+) *(?<op>[:?+!]*=) ?(?<value>.*)$' | get 0?
        if $assign == null or $assign.name in [MAKEFILE_LIST] { return null }
        let source = $"($origin.file):($origin.line)"
        {value: $assign.name, description: $"($assign.op) ($assign.value | make-clip 48) \(($source))", kind: variable, source: $source}
    } | compact | uniq-by value
    let defaults = $variables | window 2 | each {|pair|
        if $pair.0 != '# default' { return null }
        $pair.1 | parse --regex '^(?<name>[A-Za-z_]+) :?= ?(?<value>.*)$' | get 0?
    } | compact
    let conventional = $make_conventional | where value not-in ($defined | get value) | each {|row|
        let default = $defaults | where name == $row.value | get 0?.value?
        let description = if $default == null { $row.description } else { $"($row.description), default: ($default | make-clip 32)" }
        {value: $row.value, description: $description, kind: variable, source: ''}
    }
    [...$targets ...$defined ...$conventional]
}

# Job counts up to the number of CPUs, in order, for -j and -l.
@refresh once
def make-jobs []: nothing -> record {
    let cpus = try { sys cpu | length } catch { 1 }
    let rows = seq 1 $cpus | each {|n|
        {value: ($n | into string), description: (if $n == $cpus { 'every CPU' } else { '' })}
    }
    {options: {sort: false}, completions: $rows}
}

# The targets of the makefile of this directory, one row each: its `name` and what it does.
# Runs no recipe.
export def make-targets []: nothing -> table<name: string, description: string> {
    try { make-db | where kind == target | select value description | rename name } catch { [] }
}

# `NAME=value` on make's command line: sets the variable, overriding the makefile's value.
type make-assignment = [name: string@make-db.value(kind: variable) "=" text]

# Maintain groups of programs: make the targets given, or the makefile's first.
@example "Call a specific target" "make <install_check_clean_uninstall>"
@example "Call a specific target, executing 4 jobs at a time in parallel" "make -j 4 <target>"
@example "Use a specific Makefile" "make -f <path_to_file>"
@example "Execute make from another directory" "make -C <path_to_directory>"
@example "Force making of a target, even if source files are unchanged" "make -B <target>"
@example "Override a variable defined in the Makefile" "make <target> <variable>=<new_value>"
@example "Override variables defined in the Makefile by the environment" "make -e <target>"
export extern make [
    ...targets: [(make-assignment | target: string@make-db.value(kind: target))]  # Targets to make, and NAME=value variables
    --directory(-C)*: directory@cwd             # Change to this directory before doing anything
    --file(-f --makefile)*: path                # Read this file as a makefile
    --include-dir(-I)*: directory               # Search this directory for included makefiles
    --eval(-E)*: string                         # Evaluate this as a makefile statement first
    --always-make(-B)                           # Unconditionally make all targets
    --environment-overrides(-e)                 # Environment variables override makefiles
    --ignore-errors(-i)                         # Ignore errors from recipes
    (
        --keep-going(-k)                        # Keep going when some targets can't be made
        | --stop(-S --no-keep-going)            # Stop at the first error (turns off -k)
    )*
    --jobs(-j)?: int@make-jobs                  # Run this many jobs at once (any number with no value)
    --jobserver-style: string@[fifo pipe sem]   # The kind of jobserver to use
    --load-average(-l --max-load)?: string@make-jobs  # Don't start jobs while the load average is above this
    --output-sync[=]: string@$make_sync         # Group the output of parallel jobs
    -O                                          # Group the output of each target
    -O<type>: string@$make_sync                 # Group the output of parallel jobs
    --shuffle[=]: string@[random reverse none]  # Make prerequisites in a shuffled order (or a seed)
    (
        --dry-run(-n --just-print --recon)      # Print the recipes without running them
        | --question(-q)                        # Run no recipe; the exit status says if all is up to date
        | --touch(-t)                           # Touch targets instead of remaking them
    )?
    --old-file(-o --assume-old)*: path          # Consider this file very old and don't remake it
    --what-if(-W --new-file --assume-new)*: path  # Consider this file infinitely new
    --check-symlink-times(-L)                   # Use the latest mtime of a symlink and its target
    --print-data-base(-p)                       # Print make's internal database
    --no-builtin-rules(-r)                      # Disable the built-in implicit rules
    --no-builtin-variables(-R)                  # Disable the built-in variable settings
    (
        --silent(-s --quiet)                    # Don't echo recipes
        | --no-silent                           # Echo recipes (turns off -s)
    )*
    -d                                          # Print lots of debugging information
    --debug[=]: list<string@$make_debug>        # Print debugging information of these kinds
    --trace                                     # Print tracing information
    (
        --print-directory(-w)                   # Print the current directory
        | --no-print-directory                  # Don't print the directory, even when -C or recursion would
    )*
    --warn-undefined-variables                  # Warn when an undefined variable is referenced
    -b                                          # Ignored, for compatibility
    -m                                          # Ignored, for compatibility
]

# Print help or the version.
export extern make [
    (
        --help(-h)       # Print the options
        | --version(-v)  # Print the version
    )
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
