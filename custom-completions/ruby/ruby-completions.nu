# Completions for `ruby`, derived from MRI `ruby.c`, `yjit/src/options.rs`, `rjit.c`, and
# `zjit/src/options.rs`.
#
# Covers short switches (`-0`..`-x`, `-y`), load-path and require flags (`-I`, `-r`), working
# directory relocation (`-C` / `-X` with `@cwd`), `ex[:in]` encoding pairs (`-E` / `--encoding`),
# `--enable` / `--disable` feature lists and `--enable-<feature>` / `--disable-<feature>` spellings,
# `--dump` targets and `+`/`-` modifiers, warning levels and `:category` toggles (`-W`), and YJIT,
# RJIT, and ZJIT compiler options. The script-execution reading carries `@options-first` so flags
# after the script filename belong to the script, while the `-e` evaluation reading keeps completing
# Ruby flags across multiple `-e` expressions.

const ruby_encodings = [
    [value description];
    [UTF-8 "Unicode UTF-8"]
    [ASCII-8BIT "Binary / raw bytes (BINARY)"]
    [BINARY "Alias for ASCII-8BIT"]
    [US-ASCII "7-bit ASCII"]
    [UTF-16LE "UTF-16 little-endian"]
    [UTF-16BE "UTF-16 big-endian"]
    [UTF-32LE "UTF-32 little-endian"]
    [UTF-32BE "UTF-32 big-endian"]
    [ISO-8859-1 "Latin-1 Western European"]
    [ISO-8859-15 "Latin-9 Western European"]
    [Windows-1252 "Windows Western European"]
    [EUC-JP "Extended Unix Code for Japanese"]
    [Windows-31J "Windows-31J / CP932 Japanese"]
    [Shift_JIS "Shift_JIS Japanese"]
    [ISO-2022-JP "JIS Japanese"]
    [GBK "Simplified Chinese GBK"]
    [GB18030 "Chinese National Standard GB18030"]
    [Big5 "Traditional Chinese Big5"]
    [EUC-KR "Korean EUC-KR"]
]

const ruby_kcodes = {options: {case_sensitive: false}, completions: {
    u: "UTF-8"
    e: "EUC-JP"
    s: "Windows-31J (SJIS)"
    n: "ASCII-8BIT (NONE)"
    a: "ASCII-8BIT (ASCII)"
}}

const ruby_features = [
    [value description];
    [all "All toggleable runtime features"]
    [gems "RubyGems prelude (default: enabled)"]
    [did_you_mean "did_you_mean spell checker (default: enabled)"]
    [error_highlight "Columnar error pointer (default: enabled)"]
    [syntax_suggest "Unmatched-keyword diagnostics (default: enabled)"]
    [rubyopt "Read switches from RUBYOPT (default: enabled)"]
    [frozen-string-literal "Freeze all string literals by default"]
    [frozen_string_literal "Freeze all string literals by default"]
    [jit "Default JIT compiler for this build"]
    [yjit "YJIT lazy basic-block versioning JIT"]
    [rjit "RJIT pure-Ruby JIT compiler (Ruby 3.3-3.4)"]
    [zjit "ZJIT method-based JIT compiler (Ruby 3.5+)"]
]

const ruby_debug_features = [
    [value description];
    [frozen-string-literal "Track origin of frozen string literal errors"]
    [frozen_string_literal "Track origin of frozen string literal errors"]
]

const ruby_dumps = [
    [value description];
    [insns "Compiled YARV bytecode instruction sequences"]
    [parsetree "Parser abstract syntax tree (AST)"]
    [yydebug "Parser generator state transitions"]
    [syntax "Check syntax and exit"]
    [version "Print Ruby version and exit"]
    [copyright "Print copyright notice and exit"]
    [usage "Print compact usage message and exit"]
    [help "Print detailed help message and exit"]
]

const ruby_dump_modifiers = [
    [value description];
    [optimize "Enable bytecode peephole optimization"]
    [-optimize "Disable bytecode optimization (for insns)"]
    [+optimize "Enable bytecode optimization (for insns)"]
    [error-tolerant "Error-tolerant parsing (for parsetree, yydebug)"]
    [+error-tolerant "Error-tolerant parsing (for parsetree, yydebug)"]
    [-error-tolerant "Disable error-tolerant parsing"]
    [comment "Include comments in AST (parse.y parsetree)"]
    [+comment "Include comments in AST (parse.y parsetree)"]
    [-comment "Omit comments in AST"]
]

const ruby_parsers = [
    [value description];
    [prism "Prism Ruby parser (default in Ruby 3.4+)"]
    ["parse.y" "Legacy Bison/Lrama parse.y grammar"]
]

const ruby_warn_levels = [
    [value description];
    ["0" "Silence all warnings ($VERBOSE = nil)"]
    ["1" "Moderate warnings ($VERBOSE = false)"]
    ["2" "Verbose warnings ($VERBOSE = true)"]
]

const ruby_warn_categories = [
    [value description];
    [deprecated "Deprecation warnings"]
    [experimental "Experimental feature warnings"]
    [performance "Performance hazard warnings"]
    [strict_unused_block "Strict unused-block warnings"]
]

const ruby_stdlib = [
    [value description];
    ["bundler/setup" "Configure $LOAD_PATH from Gemfile.lock"]
    [rubygems "RubyGems package loader"]
    [debug "Ruby debug.gem inspector"]
    [json "JSON parser and generator"]
    [yaml "YAML (Psych) serialization"]
    [csv "CSV reader and writer"]
    [erb "Embedded Ruby templating"]
    [optparse "Command-line OptionParser"]
    [pathname "Object-oriented filesystem paths"]
    [fileutils "Filesystem manipulation utilities"]
    [tmpdir "Temporary directory creation"]
    [tempfile "Temporary file management"]
    [uri "URI parsing and building"]
    ["net/http" "HTTP client library"]
    [open-uri "URI open wrapper for Kernel#open"]
    [time "Extended Time parsing and formatting"]
    [date "Date and DateTime classes"]
    [set "Unordered unique collection"]
    [ostruct "OpenStruct dynamic data objects"]
    [securerandom "Cryptographically secure random generator"]
    [digest "Cryptographic hash digests"]
    [openssl "OpenSSL TLS and cryptography bindings"]
    [socket "BSD and TCP/UDP/UNIX sockets"]
    [zlib "Gzip and deflate compression"]
    [stringio "In-memory IO over String"]
    [strscan "Fast lexical StringScanner"]
    [prism "Prism Ruby AST parser"]
    [ripper "Ruby S-expression lexer and parser"]
    [pp "Pretty-printer for Ruby objects"]
    [logger "Rotating application logger"]
    [benchmark "Execution timing utilities"]
    [English "Readable aliases for Perl-style globals"]
]

const ruby_zjit_lir_passes = [
    all
    init
    split
    alloc_regs
    compile_exits
    resolve_parallel_mov
    scratch_split
    live_intervals
]

type ruby-encoding-name = string@$ruby_encodings | string

type ruby-encoding = [
    ext: ruby-encoding-name (":" (int: ruby-encoding-name)?)?
    | ":" int: ruby-encoding-name
]

type ruby-dump-item = string@$ruby_dump_modifiers | [item: string@$ruby_dumps ("+" mod: string@$ruby_dump_modifiers)*]

type ruby-warning-spec = string@$ruby_warn_levels | [":" ("no-")? category: string@$ruby_warn_categories]

# YJIT compiler options
type ruby-yjit-flags = (
    --yjit  # Enable YJIT in-process JIT compiler
    --yjit-mem-size=: int  # Soft limit on YJIT memory usage in MiB
    --yjit-exec-mem-size=: int  # Hard limit on YJIT executable memory in MiB
    --yjit-call-threshold=: int  # Calls before compiling a method with YJIT
    --yjit-cold-threshold=: int  # Global calls after which cold ISEQs are skipped
    --yjit-max-versions=: int  # Maximum specialized block versions per basic block
    --yjit-temp-regs=: int  # Number of temporary registers available to YJIT
    --yjit-stats[=]: string@[quiet]  # Collect YJIT runtime statistics
    --yjit-log[=]: string@[quiet] | path  # Log YJIT compilation events
    --yjit-disable  # Initialize YJIT disabled for lazy RubyVM::YJIT.enable
    --yjit-code-gc  # Run code GC when executable memory reaches limit
    --yjit-c-builtin  # Compile builtin C method invocations
    --yjit-no-type-prop  # Disable YJIT type propagation
    --yjit-perf[=]: string@[fp iseq codegen map]  # Enable frame pointers and perf symbol map
    --yjit-trace-exits[=]: string  # Record Ruby source locations on side exits
    --yjit-trace-exits-sample-rate=: int  # Sample side-exit locations every Nth exit
    --yjit-dump-disasm[=]: directory  # Dump disassembled YJIT code
    --yjit-dump-iseq-disasm=: string  # Dump YARV disassembly for matching ISEQs
    --yjit-dump-insns  # Dump compiled YJIT instructions
    --yjit-verify-ctx  # Verify block context invariants
)

# RJIT compiler options (Ruby 3.3-3.4)
type ruby-rjit-flags = (
    --rjit  # Enable pure-Ruby RJIT compiler
    --rjit-exec-mem-size=: int  # Size of RJIT executable memory block in MiB
    --rjit-call-threshold=: int  # Calls before compiling with RJIT
    --rjit-stats  # Collect RJIT runtime statistics
    --rjit-disable  # Initialize RJIT disabled for lazy RubyVM::RJIT.enable
    --rjit-trace  # Allow TracePoint events while RJIT code runs
    --rjit-trace-exits  # Trace RJIT side-exit locations
    --rjit-dump-disasm  # Dump all disassembled RJIT machine code
    --rjit-verify-ctx  # Verify RJIT compilation context invariants
)

# ZJIT compiler options (Ruby 3.5+)
type ruby-zjit-flags = (
    --zjit  # Enable ZJIT method-based JIT compiler
    --zjit-mem-size=: int  # Soft limit on ZJIT memory usage in MiB
    --zjit-exec-mem-size=: int  # Hard limit on ZJIT executable memory in MiB
    --zjit-call-threshold=: int  # Calls before compiling with ZJIT
    --zjit-num-profiles=: int  # Profiled runs collected before ZJIT compilation
    --zjit-num-exits-until-invalidate=: int  # Side exits before invalidating compiled method
    --zjit-max-versions=: int  # Maximum compiled versions per ISEQ
    --zjit-inline-threshold=: int  # Callee size threshold for ZJIT inlining
    --zjit-inline-budget=: int  # Total inlining budget per compiled method
    --zjit-inline-max-iterations=: int  # Maximum inlining pass iterations
    --zjit-inline-deny=: list<string>  # Qualified method names excluded from inlining
    --zjit-stats[=]: path  # Collect ZJIT statistics (optionally to file)
    --zjit-stats-quiet  # Collect ZJIT statistics without exit report
    --zjit-disable  # Initialize ZJIT disabled for lazy RubyVM::ZJIT.enable
    --zjit-disable-hir-opt  # Disable ZJIT HIR optimization passes
    --zjit-debug  # Emit ZJIT compiler debug diagnostics
    --zjit-perf[=]: string@[iseq hir]  # Emit Linux perf map symbols
    --zjit-log-compiled-iseqs=: path  # Write compiled ISEQ names to file
    --zjit-trace-exits[=]: string  # Trace ZJIT side exits
    --zjit-trace-exits-sample-rate=: int  # Sample ZJIT side exits every Nth exit
    --zjit-trace-fallbacks  # Trace compilation fallbacks to interpreter
    --zjit-trace-fallbacks-sample-rate=: int  # Sample compilation fallbacks every Nth event
    --zjit-trace-compiles  # Trace ZJIT method compilations
    --zjit-trace-invalidation  # Trace ZJIT invalidation events
    --zjit-dump-hir[=]*: string@[all debug] | directory  # Dump optimized ZJIT HIR
    --zjit-dump-hir-opt[=]*: string@[all debug] | directory  # Dump optimized ZJIT HIR
    --zjit-dump-hir-init[=]: string@[all debug]  # Dump initial unoptimized ZJIT HIR
    --zjit-dump-hir-map  # Dump HIR-to-ISEQ instruction map
    --zjit-dump-hir-graphviz[=]: path  # Write HIR control-flow graph as Graphviz DOT
    --zjit-dump-hir-iongraph  # Dump HIR in IonGraph JSON format
    --zjit-dump-lir[=]: list<string@$ruby_zjit_lir_passes>  # Dump ZJIT LIR compiler stages
    --zjit-dump-disasm[=]: directory  # Dump disassembled ZJIT machine code
)

# Ruby interpreter options
type ruby-common-flags = (
    -0[=]: string  # Input record separator ($/) as octal digits
    -a  # Autosplit input lines ($_) into $F under -n or -p
    -c  # Check syntax only without executing
    -C(-X): directory@cwd  # Change working directory before executing
    --debug(-d)[=]: list<string@$ruby_debug_features>  # Set $DEBUG = true or enable debug features
    "--debug-<feature: string@$ruby_debug_features>"*  # Enable a specific debug feature
    --encoding(-E): ruby-encoding  # Set default external[:internal] encodings
    --external-encoding: ruby-encoding-name  # Set default external encoding
    --internal-encoding: ruby-encoding-name  # Set default internal encoding
    -F<pattern>: string  # Input field separator pattern ($;) for -a
    -i[=]: string  # Edit ARGF files in-place (with optional backup extension)
    -I*: directory  # Prepend directory to $LOAD_PATH ($:)
    -K[=]: string@$ruby_kcodes  # Legacy 1.8 source and external character set
    -l  # Enable automatic line-ending processing ($\ = $/)
    -n  # Wrap program in `while gets; ... end` loop
    -p  # Wrap program in `while gets; ... end` loop and print $_
    -r*: string@$ruby_stdlib | string  # Require library before running script
    -s  # Parse `-name[=val]` switches after script into `$name` globals
    -S  # Search RUBYPATH and PATH for script file
    -U  # Set default internal encoding to UTF-8
    -v  # Print version and set $VERBOSE = true
    --verbose  # Set $VERBOSE = true and ignore stdin when no script is given
    -w  # Enable verbose warnings (equivalent to -v without version)
    -W[=]*: ruby-warning-spec  # Set warning level (0..2) or toggle :[no-]category
    -x[=]: directory@cwd  # Run script from `#!ruby` line, optionally in directory
    --yydebug(-y)  # Enable Yacc/Lrama parser debug log
    --jit  # Enable default JIT compiler for this build
    --backtrace-limit: int  # Maximum number of backtrace frames printed
    --copyright  # Print Ruby copyright notice and exit
    --crash-report: path  # Set file path template for crash reports
    --enable*: list<string@$ruby_features>  # Enable comma-separated runtime features
    "--enable-<feature: string@$ruby_features>"*  # Enable a runtime feature
    --disable*: list<string@$ruby_features>  # Disable comma-separated runtime features
    "--disable-<feature: string@$ruby_features>"*  # Disable a runtime feature
    --dump*: list<ruby-dump-item>  # Dump parser or bytecode artifacts
    --parser: string@$ruby_parsers  # Select Ruby grammar parser (prism or parse.y)
    --version  # Print Ruby version and exit
    --help(-h)  # Display help message and exit
    ...ruby-yjit-flags
    ...ruby-rjit-flags
    ...ruby-zjit-flags
)

# Run the Ruby interpreter on a script file or standard input.
@options-first
@example "Execute a Ruby script" "ruby <path_to_script_rb>"
@example "Execute a single Ruby command in the command-line" 'ruby -e "<command>"'
@example "Check for syntax errors on a given Ruby script" "ruby -c <path_to_script_rb>"
@example "Start the built-in HTTP server on port 8080 in the current directory" "ruby -run -e httpd"
@example "Locally execute a Ruby binary without installing the required library it depends on" "ruby -I <path_to_library_folder> -r <library_require_name> <path_to_bin_folder_bin_name>"
@example "Display version" "ruby -v"
@example "Invoke Ruby; a dynamic, reflective, object-oriented, general-purpose programming language; from the command line to run the provided script" "ruby foo.rb"
@example "Execute Ruby code directly from the command-line" r#'ruby -e 'puts "Hello world"''#
@example "The `-n` switch allows Ruby to execute code within a `while gets` loop" "ruby -ne 'puts $_' file.txt"
@example "Serve the current directory" "ruby -run -e httpd . -p <port>"
@example "Execute a script file" "ruby <file>"
@example "Execute one line of script" "ruby -e 'command'"
@example "Check script file syntax" "ruby -c <file>"
@example "Specify $LOAD_PATH directory" "ruby -Idirectory"
@example "Specify $LOAD_PATH directory" "ruby -Ispec spec/test_spec.rb"
export extern ruby [
    ...ruby-common-flags
    script?: path  # Ruby script file to run (`-` for stdin)
    ...args: string  # Arguments passed to the script in ARGV
]

# Evaluate one or more inline Ruby expressions (`-e`).
@options-first
export extern ruby [
    ...ruby-common-flags
    (-e*: string)+  # Inline Ruby code to evaluate
    ...args: string  # Input files for ARGF or script arguments in ARGV
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
# Some examples are from cheat.sheets (https://github.com/chubin/cheat.sheets), under the MIT license.
