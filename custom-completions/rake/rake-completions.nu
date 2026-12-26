# Completions for `rake` (Ruby Make), derived from `ruby/rake` `lib/rake/application.rb`.
#
# Covers every option in `Rake::Application#standard_rake_options` and `handle_options`,
# relocates completion working directory on `--directory(-C)` via `@cwd`, and parses
# `Rakefile` (`rakefile`, `Rakefile.rb`, `rakefile.rb`), `rakelib/*.rake`, and
# `lib/tasks/**/*.rake` in pure Nushell (tracking nested `namespace` blocks and `desc`
# annotations) to complete `task[args]` and `VAR=VAL` targets.

const rake_trace_outputs = [
    [value description];
    [stderr "Write trace/backtrace output to standard error (default)"]
    [stdout "Write trace/backtrace output to standard output"]
]

const rake_job_stats_levels = [
    [value description];
    [history "Display complete job execution history"]
]

const rake_stdlib = [
    [value description];
    ["bundler/setup" "Configure $LOAD_PATH from Gemfile.lock"]
    ["rake/clean" "Define `clean` and `clobber` file cleanup tasks"]
    ["rake/testtask" "Rake::TestTask unit test runner"]
    ["rake/packagetask" "Rake::PackageTask archive builder"]
    ["rubygems/package_task" "Gem::PackageTask gem builder"]
    ["rdoc/task" "RDoc::Task documentation builder"]
    ["rspec/core/rake_task" "RSpec::Core::RakeTask runner"]
]

# Locate the project's Rakefile, walking parent directories unless `no_search` is set.
def rake-find-rakefile [start: path, no_search: bool]: nothing -> any {
    let names = ["Rakefile" "rakefile" "Rakefile.rb" "rakefile.rb"]
    mut dir = ($start | path expand)
    loop {
        for n in $names {
            let candidate = ($dir | path join $n)
            if ($candidate | path exists) {
                return $candidate
            }
        }
        if $no_search {
            return null
        }
        let parent = ($dir | path dirname)
        if $parent == $dir {
            return null
        }
        $dir = $parent
    }
}

# Extract `table<name: string, description: string>` from a single Rakefile / `.rake` file.
def rake-parse-file [file_path: path]: nothing -> table<name: string, description: string> {
    let lines = (try { open --raw $file_path | lines } catch { [] })
    mut rows = []
    mut ns_stack = []
    mut block_stack = []
    mut pending_desc = ""

    for line in $lines {
        let trimmed = ($line | str trim)
        if $trimmed == "" or ($trimmed =~ '^#') {
            continue
        }

        if ($trimmed =~ '^desc\s+') {
            let d = ($trimmed | parse --regex '^desc\s+[''"](?<text>[^''"]*)[''"]')
            if ($d | is-not-empty) {
                $pending_desc = ($d | first | get text)
            }
            continue
        }

        if ($trimmed =~ '^namespace\s+') {
            let ns_match = ($trimmed | parse --regex '^namespace\s+(?::(?<sym>[A-Za-z0-9_]+)|[''"](?<str>[A-Za-z0-9_:]+)[''"])')
            if ($ns_match | is-not-empty) {
                let m = ($ns_match | first)
                let ns_name = if ($m.sym? | default "") != "" { $m.sym } else { $m.str }
                $ns_stack = ($ns_stack | append $ns_name)
                $block_stack = ($block_stack | append "ns")
            }
            $pending_desc = ""
            continue
        }

        if ($trimmed =~ '^(?:task|multitask)\s+') {
            let t_match = (
                $trimmed
                | parse --regex '^(?:task|multitask)\s+(?::(?<sym>[A-Za-z0-9_]+)|[''"](?<str>[A-Za-z0-9_:/.-]+)[''"]|(?<kw>[A-Za-z0-9_]+)\s*:)'
            )
            if ($t_match | is-not-empty) {
                let m = ($t_match | first)
                let raw_name = if ($m.sym? | default "") != "" {
                    $m.sym
                } else if ($m.str? | default "") != "" {
                    $m.str
                } else {
                    $m.kw
                }
                let full_name = if ($ns_stack | is-empty) {
                    $raw_name
                } else {
                    $"($ns_stack | str join ':'):($raw_name)"
                }
                let desc = if $pending_desc != "" { $pending_desc } else { "Rake task" }
                $rows = ($rows | append {name: $full_name, description: $desc})
            }
            $pending_desc = ""
            if ($trimmed =~ '\bdo\b(\s*\|[^|]*\|)?\s*(#.*)?$') {
                $block_stack = ($block_stack | append "other")
            }
            continue
        }

        if ($trimmed =~ '^file\s+[''"]') {
            let f_match = ($trimmed | parse --regex '^file\s+[''"](?<target>[^''"]+)[''"]')
            if ($f_match | is-not-empty) {
                let target = ($f_match | first | get target)
                let desc = if $pending_desc != "" { $pending_desc } else { "Rake file task" }
                $rows = ($rows | append {name: $target, description: $desc})
            }
            $pending_desc = ""
            if ($trimmed =~ '\bdo\b(\s*\|[^|]*\|)?\s*(#.*)?$') {
                $block_stack = ($block_stack | append "other")
            }
            continue
        }

        if ($trimmed =~ '^(?:def|class|module|case|begin|if|unless|while|until)\b') or ($trimmed =~ '\bdo\b(\s*\|[^|]*\|)?\s*(#.*)?$') {
            if not ($trimmed =~ '\bend\s*(#.*)?$') {
                $block_stack = ($block_stack | append "other")
            }
        } else if ($trimmed == "end") or ($trimmed =~ '^end\b') {
            if ($block_stack | is-not-empty) {
                let top = ($block_stack | last)
                $block_stack = ($block_stack | drop 1)
                if $top == "ns" and ($ns_stack | is-not-empty) {
                    $ns_stack = ($ns_stack | drop 1)
                }
            }
        }
    }

    $rows
}

# Tasks parsed from the project's `Rakefile`, `rakelib/*.rake`, and `lib/tasks/**/*.rake`.
def rake-tasks [
    --rakefile(-f): path
    --rakelibdir(-R): directory
    --no-search(-N)
]: nothing -> table<name: string, description: string> {
    let rf = if $rakefile != null and ($rakefile | path exists) {
        ($rakefile | path expand)
    } else {
        rake-find-rakefile $env.PWD ($no_search | default false)
    }
    if $rf == null {
        return []
    }

    let root = ($rf | path dirname)
    mut files = [$rf]

    let rlib = if $rakelibdir != null {
        ($root | path join $rakelibdir)
    } else {
        ($root | path join "rakelib")
    }
    if ($rlib | path exists) {
        let extra = (try { glob $"($rlib)/*.rake" --no-dir } catch { [] })
        $files = ($files | append $extra)
    }

    let rails_tasks = ($root | path join "lib" "tasks")
    if ($rails_tasks | path exists) {
        let extra = (try { glob $"($rails_tasks)/**/*.rake" --no-dir } catch { [] })
        $files = ($files | append $extra)
    }

    mut all_rows = []
    for f in ($files | uniq) {
        $all_rows = ($all_rows | append (rake-parse-file $f))
    }
    $all_rows | uniq-by name
}

# Run Ruby Make (`rake`) tasks and `VAR=VAL` variable overrides.
@example "Run a specific task" "rake <task>"
@example "Execute `n` jobs at a time in parallel (number of CPU cores + 4 by default)" "rake --jobs <n>"
@example "Use a specific Rakefile" "rake --rakefile <path_to_Rakefile>"
@example "Execute `rake` from another directory" "rake --directory <path_to_directory>"
export extern rake [
    --all(-A)  # Show all tasks, even uncommented ones (with -T or -D)
    --backtrace[=]: string@$rake_trace_outputs  # Enable full backtrace on stderr or stdout
    --build-all(-B)  # Build all prerequisites, including up-to-date ones
    --comments  # Show commented tasks only
    --directory(-C): directory@cwd  # Change to directory before reading Rakefile
    --describe(-D)[=]: string  # Describe tasks matching optional regexp pattern, then exit
    --dry-run(-n)  # Do a dry run without executing task actions
    --execute(-e): string  # Execute inline Ruby code and exit
    --execute-continue(-E): string  # Execute inline Ruby code, then continue running tasks
    --execute-print(-p): string  # Execute inline Ruby code, print the result, and exit
    --rakefile(-f): path  # Use specified filename as the Rakefile
    --no-system(-G --nosystem)  # Ignore system-wide `~/.rake/*.rake` rakefiles
    --system(-g)  # Use system-wide global `~/.rake/*.rake` rakefiles
    --libdir(-I)*: directory  # Include directory in `$LOAD_PATH` for required modules
    --jobs(-j)[=]: int  # Maximum number of tasks to execute in parallel
    --job-stats[=]: string@$rake_job_stats_levels  # Display parallel job statistics (`history` for full log)
    --multitask(-m)  # Treat all tasks as parallel `multitask`s
    --no-search(-N --nosearch)  # Do not search parent directories for a Rakefile
    --prereqs(-P)  # Display tasks and their prerequisites, then exit
    --quiet(-q)  # Do not log task execution messages to stdout
    --rakelibdir(-R --rakelib)*: directory  # Auto-import `.rake` files from directory (default `rakelib`)
    --require(-r)*: string@$rake_stdlib | string  # Require Ruby module or `.rake` file before Rakefile
    --rules  # Trace file creation rule resolution
    --silent(-s)  # Like `--quiet`, and also suppress `(in directory)` announcement
    --suppress-backtrace: string  # Suppress backtrace frames matching regexp pattern
    --tasks(-T)[=]: string  # List tasks with descriptions matching optional pattern, then exit
    --trace(-t)[=]: string@$rake_trace_outputs  # Enable invoke/execute tracing and full backtrace
    --verbose(-v)  # Log fileutils and task messages to standard output
    --version(-V)  # Display Rake version and exit
    --where(-W)[=]: string  # Display source file and line where matching tasks are defined
    --no-deprecation-warnings(-X)  # Disable Rake deprecation warnings
    --help(-h -H)  # Display help message and exit
    ...targets: [
        task: string@rake-tasks.name ("[" args: text "]")?
        | var: string@env "=" (val: text)?
    ]  # Tasks (`task` or `task[arg1,arg2]`) and `VAR=VAL` environment assignments
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
