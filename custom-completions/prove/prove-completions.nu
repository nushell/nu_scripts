# Completions for prove, the Perl Test::Harness TAP test runner (App::Prove 3.52).
# Load with `use prove-completions.nu *`.

const PROVE_STATES = {
    saved: "Run saved tests"
    last: "Run the same tests in the same order as the last saved state"
    failed: "Run only the tests that failed on the last run"
    passed: "Run only the tests that passed on the last run"
    all: "Run all tests in normal order"
    hot: "Run the tests that most recently failed first"
    todo: "Run tests with TODO directives, ordered by TODO count"
    slow: "Run tests in slowest-to-fastest order"
    fast: "Run tests in fastest-to-slowest order"
    new: "Run tests in newest-to-oldest modification order"
    old: "Run tests in oldest-to-newest modification order"
    fresh: "Run test scripts modified since the last test run"
    save: "Save persistent test state to .prove on exit"
    adrian: "Shorthand for hot,all,save (failed first, then all, and save)"
}

const PROVE_SOURCES = {
    Perl: "Perl test scripts (TAP::Parser::SourceHandler::Perl)"
    File: "Static TAP output files (TAP::Parser::SourceHandler::File)"
    Executable: "Compiled or executable test binaries (TAP::Parser::SourceHandler::Executable)"
    RawTAP: "Raw TAP strings (TAP::Parser::SourceHandler::RawTAP)"
    Handle: "Open filehandles or streams (TAP::Parser::SourceHandler::Handle)"
    pgTAP: "PostgreSQL pgTAP SQL test scripts (TAP::Parser::SourceHandler::pgTAP)"
}

const PROVE_FORMATTERS = {
    "TAP::Formatter::Console": "Default interactive terminal formatter"
    "TAP::Formatter::File": "Non-interactive file/CI output formatter"
    "TAP::Formatter::HTML": "HTML test report formatter"
    "TAP::Formatter::JUnit": "JUnit XML report formatter"
    "TAP::Formatter::TeamCity": "TeamCity service-message formatter"
    "TAP::Formatter::GitHubActions": "GitHub Actions workflow annotation formatter"
}

const PROVE_HARNESSES = {
    "TAP::Harness": "Standard TAP test harness"
    "TAP::Harness::Env": "Environment-configured TAP test harness"
    "TAP::Harness::Archive": "Archive TAP output into a tarball"
    "TAP::Harness::JUnit": "JUnit XML output harness"
    "TAP::Harness::Restricted": "Harness that skips prohibited tests"
}

const PROVE_PLUGINS = {
    PassEnv: "Pass selected environment variables to test scripts"
    HTML: "Emit an HTML test report"
    JSON: "Emit JSON test results"
    Pretty: "Pretty-printed console test output"
    ProgressBar: "Display a live progress bar while running tests"
    Notify: "Send a desktop notification when the test run completes"
    MySQLPool: "Provision a pool of temporary MySQL databases for parallel jobs"
    PgPool: "Provision a pool of temporary PostgreSQL databases for parallel jobs"
    TermTable: "Render test summaries using Term::Table"
    Distributed: "Distribute tests across worker nodes"
}

const PROVE_TAP_VERSIONS = {
    "12": "TAP version 12"
    "13": "TAP version 13"
    "14": "TAP version 14"
}

type prove-plugin-spec = [plugin: oneof<string@$PROVE_PLUGINS, string> ("=" args: list<string>)?]
type prove-module-spec = [module: string ("=" args: list<string>)?]
type prove-state-item = [state: string@$PROVE_STATES (":" limit: int)?]
type prove-rule = ["par=" pattern: glob | "seq=" pattern: glob]
type prove-kv-option = [key: text "=" value: text]

# Shared prove options from App::Prove::process_args
type prove-options = (
    (
        --verbose(-v)  # Print all test lines and set TEST_VERBOSE=1
        | --quiet(-q)  # Suppress some test output while running tests
        | --QUIET(-Q)  # Only print summary results
    )?
    --lib(-l)  # Add 'lib' to @INC for your tests (-Ilib)
    --blib(-b)  # Add 'blib/lib' and 'blib/arch' to @INC for your tests
    --shuffle(-s)  # Run the tests in random order
    --[no]color(-c)  # Enable or disable colored test output
    --[no]colour  # Enable or disable coloured test output (British spelling)
    --[no]count  # Show or hide the X/Y test count when not verbose
    --dry(-D)  # Dry run: show tests that would have run without executing them
    --failures(-f)  # Show failed tests
    --comments(-o)  # Show TAP diagnostic comments
    --ignore-exit  # Ignore exit status from test scripts
    --merge(-m)  # Merge test scripts' STDERR with their STDOUT
    --recurse(-r)  # Recursively descend into directories
    --reverse  # Run the tests in reverse order
    --parse(-p)  # Show full list of TAP parse errors, if any
    --directives  # Only show results with TODO or SKIP directives
    --timer  # Print elapsed time after each test
    --trap  # Trap SIGINT (Ctrl-C) and print summary on interrupt
    --normalize  # Normalize TAP output in verbose output
    (
        -T  # Enable Perl taint checks (-T)
        | -t  # Enable Perl taint warnings (-t)
    )?
    (
        -W  # Enable fatal Perl warnings (-W)
        | -w  # Enable Perl warnings (-w)
    )?
    --norc  # Do not process default .proverc option files
    --rc*: path  # Process additional options from an rcfile
    -I*: directory  # Additional library directory to pass to perl -I
    -M*: prove-module-spec  # Load a Perl module (Module or Module=arg1,arg2)
    -P*: prove-plugin-spec  # Load an App::Prove::Plugin (Plugin or Plugin=arg1,arg2)
    --exec(-e): string@command | string  # Interpreter command to run tests ('' for compiled binaries)
    --ext*: string  # File extension for test discovery (default: .t)
    --harness: string@$PROVE_HARNESSES | string  # TAP harness class to instantiate
    --formatter: string@$PROVE_FORMATTERS | string  # Result formatter class to use
    --source*: string@$PROVE_SOURCES | string  # Load and/or configure a TAP::Parser::SourceHandler
    --archive(-a): path  # Store resulting TAP in an archive file (requires TAP::Harness::Archive)
    --jobs(-j): int  # Run N test jobs in parallel
    --state*: list<prove-state-item>  # Control persistent test selection, ordering, and saving
    --statefile: path  # Store persistent state in this file instead of .prove
    --rules*: prove-rule  # Parallel vs sequential scheduling rule (par=glob or seq=glob)
    --tapversion: string@$PROVE_TAP_VERSIONS | string  # Default TAP protocol version
    --help(-h -?)  # Display short help message
    --man(-H)  # Display full manual page for prove
    --version(-V)  # Display prove / App::Prove version
)

# Run tests through a TAP harness.
export extern prove [
    ...prove-options
    ...tests: path | string@["-"]  # Test files, directories, or '-' to read test list from STDIN
]

# Run tests through a TAP harness and forward arguments after '::' to every test script.
@options-first
export extern prove [
    ...prove-options
    ...operands: path | string@["-" "::"]  # Test files or directories, then '::' and the scripts' arguments
]

# Options for TAP::Parser::SourceHandler::Perl when --source Perl is active.
export extern "prove --source Perl" [
    --perl-option*: prove-kv-option  # Key=value configuration option for SourceHandler::Perl
]

# Options for TAP::Parser::SourceHandler::File when --source File is active.
export extern "prove --source File" [
    --file-option*: prove-kv-option  # Key=value configuration option for SourceHandler::File (e.g. extensions=.tap)
]

# Options for TAP::Parser::SourceHandler::Executable when --source Executable is active.
export extern "prove --source Executable" [
    --executable-option*: prove-kv-option  # Key=value configuration option for SourceHandler::Executable
]

# Options for TAP::Parser::SourceHandler::RawTAP when --source RawTAP is active.
export extern "prove --source RawTAP" [
    --rawtap-option*: prove-kv-option  # Key=value configuration option for SourceHandler::RawTAP
]

# Options for TAP::Parser::SourceHandler::Handle when --source Handle is active.
export extern "prove --source Handle" [
    --handle-option*: prove-kv-option  # Key=value configuration option for SourceHandler::Handle
]

# Options for TAP::Parser::SourceHandler::pgTAP when --source pgTAP is active.
export extern "prove --source pgTAP" [
    --pgtap-option*: prove-kv-option  # Key=value configuration option for SourceHandler::pgTAP (e.g. pset=format=html)
]
