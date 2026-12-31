# Completions for `irb` (Interactive Ruby), derived from `ruby/irb` `lib/irb/init.rb` and
# `lib/irb/lc/help-message`.
#
# Supports both `--no-*` and IRB's historic hyphenless `--no*` spellings (`--noinspect`,
# `--noecho`, `--noreadline`, `--nomultiline`, `--nosingleline`, `--noautocomplete`,
# `--nocolorize`, `--noverbose`), case-insensitive `--prompt(-m --prompt-mode)` modes,
# `ex[:in]` encodings (`-E` / `--encoding`), and `@options-first` so arguments after a
# `programfile` pass straight to `ARGV`.

const irb_encodings = [
    [value description];
    [UTF-8 "Unicode UTF-8"]
    [ASCII-8BIT "Binary / raw bytes (BINARY)"]
    [US-ASCII "7-bit ASCII"]
    [UTF-16LE "UTF-16 little-endian"]
    [UTF-16BE "UTF-16 big-endian"]
    [ISO-8859-1 "Latin-1 Western European"]
    [Windows-1252 "Windows Western European"]
    [EUC-JP "Extended Unix Code for Japanese"]
    [Windows-31J "Windows-31J / CP932 Japanese"]
    [Shift_JIS "Shift_JIS Japanese"]
]

const irb_prompts = {
    options: {case_sensitive: false}
    completions: {
        default: "Standard prompt showing object, line number, and nesting"
        classic: "Classic prompt with indentation level"
        simple: "Minimal `>> ` prompt"
        inf-ruby: "Prompt tailored for Emacs inf-ruby-mode"
        xmp: "XMP filter style (`==>result`)"
        null: "No prompt string (non-TTY default)"
    }
}

const irb_inspectors = [
    [value description];
    [default "Kernel#inspect output"]
    [pp "PrettyPrint multi-line inspector"]
    [yaml "YAML serialized output"]
    [marshal "Marshal.dump output"]
    [raw "Kernel#to_s raw string output"]
]

const irb_warn_levels = [
    [value description];
    ["0" "Silence warnings ($VERBOSE = nil)"]
    ["1" "Medium warnings ($VERBOSE = false)"]
    ["2" "Verbose warnings ($VERBOSE = true)"]
]

const irb_context_modes = [
    [value description];
    [0 "Create proc on TOPLEVEL_BINDING"]
    [1 "Evaluate in temporary file"]
    [2 "Evaluate in temporary file via Thread"]
    [3 "Create function on TOPLEVEL_BINDING"]
    [4 "Copy of TOPLEVEL_BINDING (default)"]
    [5 "Fresh root main binding"]
]

const irb_stdlib = [
    [value description];
    ["bundler/setup" "Configure $LOAD_PATH from Gemfile.lock"]
    [debug "Ruby debug.gem inspector"]
    [json "JSON parser and generator"]
    [yaml "YAML (Psych) serialization"]
    [csv "CSV reader and writer"]
    [pathname "Object-oriented filesystem paths"]
    [fileutils "Filesystem manipulation utilities"]
    [uri "URI parsing and building"]
    ["net/http" "HTTP client library"]
    [open-uri "URI open wrapper"]
    [time "Extended Time parsing and formatting"]
    [date "Date and DateTime classes"]
    [set "Unordered unique collection"]
    [securerandom "Cryptographically secure random generator"]
    [openssl "OpenSSL TLS and cryptography bindings"]
    [pp "Pretty-printer for Ruby objects"]
    [prism "Prism Ruby AST parser"]
    [ripper "Ruby S-expression lexer and parser"]
    [benchmark "Execution timing utilities"]
]

type irb-encoding-name = string@$irb_encodings | string

type irb-encoding = [
    ext: irb-encoding-name (":" (int: irb-encoding-name)?)?
    | ":" int: irb-encoding-name
]

# Start an Interactive Ruby (IRB) REPL session or execute an IRB script.
@options-first
@example "Start the interactive shell with the simple prompt" "irb --simple-prompt"
@example "Start the interactive shell without reading the configuration file" "irb -f"
@example "Display help" "irb -h"
@example "Display version" "irb -v"
export extern irb [
    -f  # Suppress reading ~/.irbrc and local .irbrc
    -d  # Set $DEBUG and $VERBOSE to true
    -r*: string@$irb_stdlib | string  # Require library module before starting session
    -I*: directory  # Prepend directory to $LOAD_PATH
    -U  # Set default external and internal encodings to UTF-8
    --encoding(-E): irb-encoding  # Set default external[:internal] encodings
    -w  # Enable deprecation and verbose warnings
    -W?: string@$irb_warn_levels  # Set warning level (0=silent, 1=medium, 2=verbose)
    (
        --inspect?: string@$irb_inspectors | string  # Use inspect (or named inspector) for output
        | --no-inspect(--noinspect)  # Don't use inspect for output
    )?
    --[no-]readline(--noreadline)  # Enable or disable single-line Readline input mode
    --[no-]multiline(--nomultiline --reidline --noreidline)  # Enable or disable Reline multiline editor
    --[no-]singleline(--nosingleline --legacy)  # Enable or disable single-line editor mode
    --[no-]autocomplete(--noautocomplete)  # Enable or disable inline completion menu
    --[no-]colorize(--nocolorize)  # Enable or disable ANSI syntax highlighting
    --[no-]echo(--noecho)  # Show or hide evaluated expression results
    --[no-]echo-on-assignment(--noecho-on-assignment)  # Show or hide results of assignment expressions
    --[no-]truncate-echo-on-assignment(--notruncate-echo-on-assignment)  # Truncate long assignment results
    --[no-]verbose(--noverbose)  # Enable or disable verbose IRB status output
    --no-pager(--nopager)  # Disable paging for help and long command output
    --[no-]banner(--nobanner)  # Show or suppress the IRB startup banner
    --[no-]script(--noscript)  # Treat first positional as script file, or leave in ARGV
    --regexp-completor  # Use regexp-based completion engine
    --type-completor  # Use Prism/RBS type-based completion engine
    --prompt(-m --prompt-mode): string@$irb_prompts  # Switch IRB prompt style
    --inf-ruby-mode  # Use prompt suitable for Emacs inf-ruby-mode
    --simple-prompt(--sample-book-mode)  # Use simple `>> ` prompt mode
    --noprompt(--no-prompt)  # Disable prompt output (null prompt mode)
    --single-irb  # Share self binding across sub-irb sessions
    --tracer  # Display execution trace for every evaluated command
    --back-trace-limit: int  # Number of top and bottom backtrace frames to display
    --context-mode: int@$irb_context_modes  # Workspace Binding creation method (0..5)
    --extra-doc-dir*: directory  # Add extra RI documentation directory for doc dialog
    --version(-v)  # Print IRB version and exit
    --help(-h)  # Print summary of options and exit
    programfile?: path  # Optional Ruby script to execute inside IRB
    ...args: string  # Arguments passed to the IRB session or script
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
