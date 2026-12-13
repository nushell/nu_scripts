# Completions for `perl` (Perl 5 interpreter), derived from `Perl/perl5` `perl.c` and `util.c`.
#
# Models all single-letter and grouped switches (`-0`..`-X`), `-C` Unicode bitmasks and letter
# combinations (`IOESioDALa`), `-D` internal debugger flags (`psltocPmfrxuUhXDSTRJvCAqMBLiyK`),
# `-d`/`-dt` `Devel::*` debugger modules, `-m`/`-M` `[-]Module[=import,...]` use/no directives
# (completing both core pragmas/modules and local `lib/**/*.pm` + `cpanfile` modules),
# `-V[:configvar]`, `-x[dir]` with `@cwd`, and `@options-first` script / `-e` / `-E` readings.

const perl_unicode_presets = [
    [value description];
    ["0" "Disable all -C Unicode features"]
    [I "STDIN is UTF-8 (1)"]
    [O "STDOUT is UTF-8 (2)"]
    [E "STDERR is UTF-8 (4)"]
    [S "STDIN, STDOUT, and STDERR are UTF-8 (7)"]
    [i "UTF-8 is the default PerlIO layer for input streams (8)"]
    [o "UTF-8 is the default PerlIO layer for output streams (16)"]
    [D "Default PerlIO input and output streams are UTF-8 (24)"]
    [A "@ARGV elements are expected to be UTF-8 (32)"]
    [L "Apply Unicode I/O and @ARGV flags only if locale is UTF-8 (64)"]
    [a "Enable UTF-8 cache consistency assertions (256)"]
    [SD "UTF-8 on stdio and default filehandles"]
    [SA "UTF-8 on stdio and @ARGV"]
    [SAD "UTF-8 on stdio, default filehandles, and @ARGV"]
    [SLA "Locale-conditional UTF-8 on stdio and @ARGV"]
]

const perl_debug_presets = [
    [value description];
    [p "Tokenizing and parsing"]
    [s "Stack snapshots"]
    [l "Context (loop) stack processing"]
    [t "Trace opcode execution"]
    [o "Method and overloading resolution"]
    [c "String/numeric conversions"]
    [P "Print profiling info and source file input state"]
    [m "Memory and SV allocation"]
    [f "Format processing"]
    [r "Regular expression compilation and execution"]
    [x "Syntax tree (optree) dump"]
    [u "Tainting checks"]
    [h "Hash randomization debug output"]
    [X "Scratchpad allocation"]
    [D "Global destruction and cleanup"]
    [S "Op slab allocation"]
    [T "Lexer tokenizing"]
    [R "Include reference counts in variable dumps"]
    [J "Jump over opcodes inside package DB"]
    [v "Verbose modifier for other -D flags"]
    [C "Copy-on-write string handling"]
    [A "Internal structure consistency assertions"]
    [q "Suppress EXECUTING startup banner"]
    [M "Smart-match resolution trace"]
    [B "Dump subroutine and BEGIN/CHECK definitions"]
    [L "Locale configuration trace"]
    [i "PerlIO layer processing trace"]
    [y "Transliteration (tr///, y///) compilation and execution"]
    [K "Mutex locking trace"]
    [tls "Trace execution, context stack, and value stack"]
    [rv "Verbose regular expression compilation and matching"]
    [xv "Verbose syntax optree dump"]
]

const perl_devel_modules = [
    [value description];
    [NYTProf "Devel::NYTProf statement and subroutine profiler"]
    [Confess "Devel::Confess full stack traces on warnings and errors"]
    [Trace "Devel::Trace line-by-line execution tracer"]
    [Cover "Devel::Cover code coverage analyzer"]
    [DProf "Devel::DProf execution profiler"]
    [ptkdb "Devel::ptkdb Tk GUI debugger"]
    [hdb "Devel::hdb browser-based HTML debugger"]
    [REPL "Devel::REPL interactive shell"]
]

const perl_config_vars = [
    [value description];
    [version "Perl release version (e.g. 5.40.0)"]
    [archname "Target architecture name"]
    [archlib "Architecture-dependent core library directory"]
    [privlib "Architecture-independent core library directory"]
    [sitelib "Site-specific pure-Perl library directory"]
    [sitearch "Site-specific XS library directory"]
    [vendorlib "Vendor pure-Perl library directory"]
    [vendorarch "Vendor XS library directory"]
    [installbin "User executable installation directory"]
    [cc "C compiler command used to build Perl"]
    [ccflags "C compiler flags"]
    [optimize "Compiler optimization flags"]
    [ld "Dynamic linker command"]
    [ldflags "Linker flags"]
    [libs "Linked system C libraries"]
    [useithreads "Whether interpreter threads are enabled"]
    [usemultiplicity "Whether multiple interpreter instances are supported"]
    [useshrplib "Whether libperl was built as a shared library"]
]

const perl_core_modules = [
    [value description];
    [strict "Restrict unsafe constructs (vars, refs, subs)"]
    [warnings "Lexical warning categories control"]
    [utf8 "Interpret Perl source code as UTF-8"]
    [feature "Enable modern lexical language features"]
    ["v5.36" "Enable Perl 5.36 feature bundle, strict, warnings, signatures"]
    ["v5.38" "Enable Perl 5.38 feature bundle including `class`"]
    ["v5.40" "Enable Perl 5.40 feature bundle"]
    [autodie "Replace functions with ones that throw exceptions on failure"]
    [experimental "Enable experimental Perl features without warnings"]
    [lib "Manipulate @INC at compile time"]
    [blib "Use MakeMaker uninstalled build tree (`blib/`)"]
    [open "Set default PerlIO layers for input and output"]
    [Carp "Alternative warn and die locations for modules"]
    ["Data::Dumper" "Stringify Perl data structures"]
    ["JSON::PP" "Pure-Perl JSON encoder and decoder"]
    ["List::Util" "General-purpose list subroutines (`first`, `sum`, `uniq`)"]
    ["Scalar::Util" "General-purpose scalar subroutines (`blessed`, `reftype`)"]
    ["File::Basename" "Parse file paths into directory, filename, and suffix"]
    ["File::Find" "Traverse a directory tree"]
    ["File::Path" "Create or remove directory trees (`make_path`, `remove_tree`)"]
    ["File::Spec" "Portably perform operations on file names"]
    ["File::Temp" "Safely create temporary files and directories"]
    ["Getopt::Long" "Extended processing of command-line options"]
    ["HTTP::Tiny" "Minimal HTTP/1.1 client"]
    ["Time::HiRes" "High-resolution alarm, sleep, gettimeofday, and timers"]
    ["Time::Piece" "Object-oriented date and time objects"]
    ["Digest::SHA" "NIST SHA-1/224/256/384/512 family digests"]
    [Encode "Character encoding conversions"]
    [Storable "Persistence for Perl data structures"]
    [POSIX "IEEE Std 1003.1 interface"]
    ["Test::More" "Standard framework for writing test scripts"]
    [DBI "Database independent interface for Perl"]
    [Mojolicious "Real-time web framework (`ojo` one-liners)"]
    [ojo "Mojolicious fun one-liners (`-Mojo`)"]
]

# Discover Perl modules from core list, local `lib/**/*.pm`, and `cpanfile`.
def perl-modules []: nothing -> table<value: string, description: string> {
    mut rows = $perl_core_modules

    if ("lib" | path exists) {
        let local_pms = (
            try {
                glob lib/**/*.pm --no-dir
                | each {|p|
                    let rel = ($p | path relative-to ("lib" | path expand))
                    let mod = ($rel | str replace --regex '\.pm$' '' | str replace --all '/' '::' | str replace --all '\' '::')
                    {value: $mod, description: "Local lib/ module"}
                }
            } catch { [] }
        )
        $rows = ($local_pms | append $rows)
    }

    if ("cpanfile" | path exists) {
        let cpan_mods = (
            try {
                open --raw cpanfile
                | lines
                | parse --regex '^\s*(?:requires|recommends|suggests|test_requires|build_requires)\s+[''"](?<mod>[A-Za-z0-9_:]+)[''"]'
                | each {|r| {value: $r.mod, description: "cpanfile dependency"} }
            } catch { [] }
        )
        $rows = ($cpan_mods | append $rows)
    }

    $rows | uniq-by value
}

type perl-unicode-spec = int | string@$perl_unicode_presets | [("I" | "O" | "E" | "S" | "i" | "o" | "D" | "A" | "L" | "a")+ ]

type perl-debug-spec = int | string@$perl_debug_presets | [("p" | "s" | "l" | "t" | "o" | "c" | "P" | "m" | "f" | "r" | "x" | "u" | "U" | "h" | "X" | "D" | "S" | "T" | "R" | "J" | "v" | "C" | "A" | "q" | "M" | "B" | "L" | "i" | "y" | "K")+ ]

type perl-debugger-spec = [
    "t"
    | ("t")? (":" | "=") ("-")? debugger: oneof<string@$perl_devel_modules, string> ("=" opts: list<string>)?
]

type perl-module-spec = [
    ("-")? module: string@perl-modules.value ("=" imports: list<string>)?
]

# Perl 5 interpreter options
type perl-common-flags = (
    -0[=]: string  # Input record separator ($\0 if omitted; octal or 0xHEX; 0777 slurps)
    -a  # Autosplit mode with -n or -p (splits $_ into @F)
    -C[=]: perl-unicode-spec  # Enable Unicode features by number or letters (IOESioDALa)
    -c  # Check syntax only (runs BEGIN and UNITCHECK/CHECK blocks)
    -d[=]: perl-debugger-spec  # Run program under Perl debugger (`-d`, `-dt`, `-d[t]:MOD[=args]`)
    -D[=]: perl-debug-spec  # Set internal Perl debugging flags (requires -DDEBUGGING build)
    -f  # Disable executing `$sitelib/sitecustomize.pl` at startup
    -F<pattern>: string  # Split pattern for `-a` autosplit (slashes optional)
    -g  # Slurp entire input files at once (alias for `-0777`)
    --help(-h -?)  # Print usage summary and exit
    -i[=]: string  # Edit `<>` files in-place (with optional backup extension)
    -I*: directory  # Prepend directory to `@INC` module search path
    -l[=]: string  # Enable automatic line-ending processing (optional octal terminator)
    -m*: perl-module-spec  # Execute `use Module ();` (or `no Module ();` with `-`) before program
    -M*: perl-module-spec  # Execute `use Module;` (or `use Module split(/,/,q{...});`) before program
    -n  # Wrap program in `while (<>) { ... }` input loop
    -p  # Wrap program in `while (<>) { ... }` loop and print each line
    -s  # Parse `-xxx[=val]` switches after script filename into `$xxx` globals
    -S  # Search `PATH` environment variable for programfile
    -t  # Enable taint checks in warning mode
    -T  # Enable strict fatal taint checks
    -u  # Dump core after compiling program
    -U  # Allow unsafe operations
    --version(-v)  # Print Perl version, patchlevel, and license
    -V[=]*: [":" configvar: oneof<string@$perl_config_vars, string>]  # Print Perl configuration summary or Config.pm variable
    -w  # Enable useful warnings across all loaded code
    -W  # Force-enable all warnings regardless of lexical `no warnings`
    -X  # Force-disable all warnings regardless of lexical `use warnings`
    -x[=]: directory@cwd  # Strip text before `#!perl` line and optionally chdir to directory
)

# Run the Perl 5 interpreter on a script file or standard input.
@options-first
@example "Print lines from `stdin` matching `regex1` and case insensitive `regex2`" "perl -n -e 'print if m/regex1/ and m/regex2/i'"
@example "Say ([-E]) first match group, using a `regex`, ignoring space (x) in `regex`" "perl -n -E 'say $1 if m/<before> ( <group_regex> ) <after>/x'"
@example "In-place, with backup, substitute all occurrence (g) of `regex` with a replacement" "perl -i'.bak' -p -e 's/regex/<replacement>/g' <path_to_files>"
@example "Parse and execute a Perl script" "perl script.pl"
@example "Check syntax errors on a Perl script" "perl -c script.pl"
@example "Parse and execute a perl statement" "perl -e perl_statement"
@example "Import module before execution of a perl statement" "perl -Mmodule -e perl_statement"
@example "Run a Perl script in debug mode, using perldebug" "perl -d script.pl"
@example "Loop over all lines of a file, editing them in-place using a find/replace expression" "perl -p -i -e 's/find/replace/g' filename"
@example "Run a find/replace expression on a file, saving the original file with a given extension" "perl -p -i'.old' -e 's/find/replace/g' filename"
@example "Perl method of listing out the environment variables, sans values" r#'perl -e 'print("$_\n") foreach keys(%ENV)''#
@example "Output the columns and lines of the current terminal" r#'perl -e 'use Term::ReadKey "GetTerminalSize"; my ($Cols, $Lines) = GetTerminalSize(); print("${Cols}x$Lines\n")''#
@example "List out all of the aliases within the provided file" r#'perl -ne '/^[[:space:]]+alias/ and print(tr/\t//dr)' "$HOME/.bash_aliases"'#
@example "Alternative logic approach" r#'perl -ne 'print(tr/\t//dr) if /^[[:space:]]+alias/' "$HOME/.bash_aliases"'#
@example "See if the current user has a non-empty password value" r#'perl -ne '/^$ARGV[0]::$</ and print(STDERR "WARNING: User has an empty password.\n")' /etc/passwd ichy'#
@example "Display the current user's UID and GID in a format ideal for chmod(1)" r#'perl -e 'print("$<:" . (split(" ", $)))[0] . "\n")''#
@example "Permissions allowing, output the first 512 bytes of an MBR storage device, - where the partition table should be stored, using Perl's read() function" r#'perl -e 'open(my $FH, "</dev/sda"); read($FH, my $Data, 512); close($FH); print("$Data\n")''#
@example "View the perl version (long and short version)" "perl -v"
@example "View the perl version (long and short version)" "perl -V"
@example "Run a program" "perl <program> [args]"
@example "Syntax check a program" "perl -cw <program>"
@example "Force warnings everywhere in the program" "perl -W <program>"
@example "Add path1 to the module search path: The PERL5LIB env var does this too" "perl -I <path1> <program> [args]"
@example "Start the program in the perl debugger: See https://perldoc.perl.org/perldebug)" "perl -d <program>"
@example "Specify the program text as the argument to -e" "perl -e <program_text>"
@example "Specify the program text as the argument to -e" r#'perl -e 'print "Hello World!\n"''#
@example "Enable Unicode" "perl -C -e <program_text>"
@example "Specify the program text and enable new features" r#'perl -E 'say "Hello World!"''#
@example "Specify the program text and enable new features" "perl -M<module>[=import,list] -E <program_text>"
@example "Compile then decompile a program with B::Deparse" "perl -MO=Deparse -E <program_text>"
@example "Process files line-by-line (output on your own)" "perl -ne <program_text> [files]"
@example "Process files line-by-line (output $_ at each loop iteration)" "perl -pe <program_text> [files]"
@example "Read an entire file (or STDIN) into one big string" "perl -0777 -ne <program_text> [files]"
@example "Read an entire file (or STDIN) into one big string" "perl -0777 -pe <program_text> [files]"
@example "Read an entire file (or STDIN) into one big string" "perl -g -pe <program_text> [files]"
@example "Split input lines on whitespace with -a, put into @F" "perl -ane  <program_text>"
@example "-a implies -n" "perl -ae  <program_text>"
@example "Splits lines on alternate separator with -F" "perl -aF<separator> -e <program_text>"
@example "In-place editing with -p and backup original with -i" "perl -pie <program_text> [files]"
@example "In-place editing with -p and backup original with -i" "perl -pi.bak -e <program_text> [files]"
@example "Replace double newlines with single newline" r#'perl -pe '$/=""; s/(\n)+/$1/' my-file'#
export extern perl [
    ...perl-common-flags
    programfile?: path  # Perl script file to run
    ...args: string  # Arguments passed to the script in `@ARGV`
]

# Evaluate one or more inline Perl expressions (`-e` or `-E`).
@options-first
export extern perl [
    ...perl-common-flags
    (
        -e*: string  # One line of Perl code to execute
        | -E*: string  # One line of Perl code with all current optional features enabled
    )+
    ...args: string  # Input files for `<>` or arguments in `@ARGV`
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
# Some examples are from cheat.sheets (https://github.com/chubin/cheat.sheets), under the MIT license.
