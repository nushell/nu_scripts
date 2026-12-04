# Completions for pytest, written in the completion language.
#
# Arguments are test node ids, `path/test_file.py::TestClass::test_name`: files and directories come
# from the test files below the working directory, and the part after `::` from the tests written
# in that file (read with a regular expression, never imported or collected). `-m` reads a mark
# expression (`not slow and db`) over the registered markers, `-k` a keyword expression over the
# test names.

const pytest_log_levels = [DEBUG INFO WARNING ERROR CRITICAL]

# The markers pytest itself registers.
const pytest_builtin_markers = [
    [value description];
    [skip "Skip the test"]
    [skipif "Skip the test if a condition is true"]
    [xfail "Expect the test to fail"]
    [parametrize "Run the test with several sets of arguments"]
    [usefixtures "Use these fixtures"]
    [filterwarnings "Add a warning filter to the test"]
]

# The markers registered in pyproject.toml, pytest.ini, tox.ini or setup.cfg, then pytest's own.
@refresh --watch [pyproject.toml pytest.ini tox.ini setup.cfg]
export def pytest-markers []: nothing -> table<value: string, description: string> {
    let from_pyproject = try { open pyproject.toml | get --optional tool.pytest.ini_options.markers | default [] } catch { [] }
    let from_ini = [pytest.ini tox.ini setup.cfg]
    | where {|f| $f | path exists }
    | each {|f|
        try {
            open --raw $f | lines
            | skip until {|l| $l =~ '^\s*markers\s*=' } | skip 1
            | take while {|l| $l =~ '^\s+\S' } | str trim
        } catch { [] }
    }
    | flatten
    let registered = $from_pyproject ++ $from_ini
    | each {|m| $m | parse --regex '^(?<value>[\w.]+)(?:\([^)]*\))?\s*:?\s*(?<description>.*)$' }
    | flatten
    $registered ++ $pytest_builtin_markers | uniq-by value
}

# The test files below the working directory (`test_*.py`, `*_test.py`) and their directories.
@refresh 30sec
export def pytest-targets []: nothing -> table<file: string, description: string> {
    let files = try {
        glob --depth 4 '**/{test_*,*_test}.py' --exclude ['**/.*/**' '**/node_modules/**' '**/__pycache__/**']
        | each {|f| $f | path relative-to $env.PWD }
    } catch { [] }
    let dirs = $files | path dirname | where $it != '' | uniq
    ($dirs | each {|d| {file: $"($d)/", description: 'Test directory'} }) ++ ($files | each {|f| {file: $f, description: 'Test file'} })
}

# The tests written in the test files: `file`, the node id part after `::` as `test`, and the bare
# function or class `name` for -k.
@refresh 30sec
export def pytest-tests []: nothing -> table<file: string, test: string, name: string, description: string> {
    pytest-targets | where description == 'Test file' | get file | each {|file|
        let defs = try {
            open --raw $file | lines
            | parse --regex '^(?<indent>\s*)(?<kind>class|def|async def)\s+(?<name>(?:Test|test)\w*)'
        } catch { [] }
        mut class = ''
        mut rows = []
        for d in $defs {
            if $d.kind == 'class' {
                $class = if $d.indent == '' { $d.name } else { $class }
                $rows = $rows ++ [{file: $file, test: $d.name, name: $d.name, description: 'Test class'}]
            } else if $d.indent == '' {
                $class = ''
                $rows = $rows ++ [{file: $file, test: $d.name, name: $d.name, description: 'Test function'}]
            } else if $class != '' {
                $rows = $rows ++ [{file: $file, test: $"($class)::($d.name)", name: $d.name, description: $"Test method of ($class)"}]
            }
        }
        $rows
    } | flatten
}

# A test node id: a file or directory, then optionally `::Class::test`.
type pytest-node = [file: string@pytest-targets.file ("::" test: string@pytest-tests.test)?]

# A mark expression: markers joined with `and`/`or`, each optionally negated with `not`.
type pytest-mark-expr = [("not ")? string@pytest-markers ((" and " | " or ") ("not ")? string@pytest-markers)*]

# A keyword expression: test names joined with `and`/`or`, each optionally negated with `not`.
type pytest-keyword-expr = [("not ")? string@pytest-tests.name ((" and " | " or ") ("not ")? string@pytest-tests.name)*]

# Run Python tests.
export extern pytest [
    -k: pytest-keyword-expr                            # Run only the tests matching this keyword expression
    -m: pytest-mark-expr                               # Run only the tests matching this mark expression
    (
        --verbose(-v)*                                 # More verbose output (repeatable)
        | --quiet(-q)*                                 # Less verbose output (repeatable)
    )?
    --verbosity: int                                   # Set the verbosity level (default 0)
    --exitfirst(-x)                                    # Stop at the first error or failure
    --maxfail: int                                     # Stop after this many failures or errors
    (
        --last-failed                                  # Run only the tests that failed last time
        | --failed-first                               # Run the last failures first, then the rest
        | --new-first                                  # Run tests from new files first
    )?
    --last-failed-no-failures: string@[all none]       # What to run when nothing failed last time
    (
        --stepwise                                     # Stop at a failure and continue from it next time
        | --stepwise-skip                              # Like --stepwise, but skip the first failure
    )?
    --cache-clear                                      # Clear the cache before running
    --runxfail                                         # Report xfail tests as if they were not marked
    --pdb                                              # Start the Python debugger on errors
    --pdbcls: string@none                              # Debugger class for --pdb: module:class
    --trace                                            # Break into the debugger at the start of each test
    --capture: string@[fd sys no tee-sys]              # How to capture output
    -s                                                 # Don't capture output (--capture=no)
    --durations: int                                   # Show the N slowest durations (0: all)
    --durations-min: number                            # Least duration in seconds to show (default 0.005)
    --no-header                                        # Don't print the header
    --no-summary                                       # Don't print the summary
    --no-fold-skipped                                  # Don't fold skipped tests in the short summary
    -r: string@none                                    # Extra summary: (f)ailed (E)rror (s)kipped (x)failed (X)passed (p)assed (a)ll (N)one
    --disable-warnings                                 # Don't show the warnings summary
    --[no-]showlocals(-l)                              # Show local variables in tracebacks
    --tb: string@[auto long short line native no]      # Traceback style
    --xfail-tb                                         # Show tracebacks of xfail tests
    --show-capture: string@[no stdout stderr log all]  # Captured output to show on failure
    --full-trace                                       # Don't cut tracebacks
    --color: string@[yes no auto]                      # Colour the output
    --code-highlight: string@[yes no]                  # Highlight code (with --color)
    --pastebin: string@[failed all]                    # Send this output to the bpaste.net pastebin
    --junit-xml: path                                  # Write a JUnit XML report to this file
    --junit-prefix: string@none                        # Prefix for class names in the JUnit XML report
    --pythonwarnings(-W)*: string@none                 # Warning filter, as Python's -W takes it
    --strict-config                                    # Fail on warnings in the pytest configuration
    --strict-markers                                   # Fail on markers that are not registered
    --config-file(-c): path                            # Use this configuration file
    --rootdir: directory                               # Root directory of the tests
    --continue-on-collection-errors                    # Run tests even when collection fails
    --collect-only                                     # Collect the tests without running them
    --pyargs                                           # Read arguments as Python packages
    --ignore*: path                                    # Ignore this path while collecting
    --ignore-glob*: glob                               # Ignore paths matching this pattern while collecting
    --deselect*: pytest-node                           # Leave out this node id
    --confcutdir: directory                            # Only load conftest.py files below this directory
    --noconftest                                       # Don't load any conftest.py files
    --keep-duplicates                                  # Keep duplicate tests
    --collect-in-virtualenv                            # Collect tests in a local virtualenv too
    --import-mode: string@[prepend append importlib]   # How test modules are imported
    --doctest-modules                                  # Run the doctests of every module
    --doctest-report: string@[none cdiff ndiff udiff only_first_failure]  # Diff format of doctest failures
    --doctest-glob*: glob                              # Doctest files to run (default test*.txt)
    --doctest-ignore-import-errors                     # Ignore doctest import errors
    --doctest-continue-on-failure                      # Keep running a doctest after its first failure
    --basetemp: directory                              # Base temporary directory (emptied first)
    -p*: string@none                                   # Load this plugin early (no:NAME disables one)
    --trace-config                                     # Trace how conftest.py files are found
    --debug[=]: path                                   # Write internal debug information to this file
    --override-ini(-o)*: string@none                   # Override an ini option: name=value
    --assert: string@[plain rewrite]                   # How assertions are inspected
    --setup-only                                       # Only set up fixtures, run no tests
    --setup-show                                       # Show fixture setup while running tests
    --setup-plan                                       # Show the fixtures and tests that would run
    --log-level: string@$pytest_log_levels             # Level of log messages to capture
    --log-format: string@none                          # Format of log messages
    --log-date-format: string@none                     # Date format of log messages
    --log-cli-level: string@$pytest_log_levels         # Level of live log messages
    --log-cli-format: string@none                      # Format of live log messages
    --log-cli-date-format: string@none                 # Date format of live log messages
    --log-file: path                                   # Write log messages to this file
    --log-file-mode: string@[w a]                      # Open the log file to write (w) or append (a)
    --log-file-level: string@$pytest_log_levels        # Level of messages in the log file
    --log-file-format: string@none                     # Format of messages in the log file
    --log-file-date-format: string@none                # Date format of messages in the log file
    --log-auto-indent: string@none                     # Indent multi-line log messages: on, off or a width
    --log-disable*: string@none                        # Disable this logger
    ...tests: [file: string@pytest-targets.file ("::" test: string@pytest-tests.test)?]  # Files, directories or node ids (file::Class::test) to run
]

# Print help, the version, or what is registered.
export extern pytest [
    (
        --help(-h)               # Print help
        | --version(-V)          # Print the version and plugins
        | --markers              # List the registered markers
        | --fixtures             # List the available fixtures
        | --fixtures-per-test    # List the fixtures of each test
        | --cache-show[=]: glob  # Show the cache contents
    )
]
