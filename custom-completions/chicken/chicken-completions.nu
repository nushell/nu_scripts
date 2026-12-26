# Completions for CHICKEN Scheme tools: csc (compiler), csi (interpreter),
# and chicken-install (egg extension manager).
#
# Modeled directly from chicken-6.1.0 csc.scm, csi.scm, chicken-install.scm,
# csc.mdoc, csi.mdoc, and chicken-install.mdoc.

const CHICKEN_KEYWORD_STYLES = {
    prefix: "Colon-prefixed keywords (:foo)"
    suffix: "Colon-suffixed keywords (foo:, CHICKEN default)"
    none: "Disable keyword syntax; read colons as symbol chars"
}

const CHICKEN_OPT_LEVELS = {
    "0": "No optimization (-no-usual-integrations -no-compiler-syntax)"
    "1": "Minimal optimization (-optimize-leaf-routines)"
    "2": "Standard safe optimizations (default)"
    "3": "Maximal safe optimizations including global inlining"
    "4": "Maximal unsafe optimizations (-unsafe)"
    "5": "All optimizations including unsafe, block, and no-trace"
}

const CHICKEN_DEBUG_LEVELS = {
    "0": "No debug trace or lambda information"
    "1": "Minimal lambda metadata without call tracing"
    "2": "Standard call trace and lambda info (default)"
    "3": "Full debug instrumentation"
}

const CHICKEN_CORE_UNITS = {
    "chicken.base": "Core CHICKEN base procedures and macros"
    "chicken.bitwise": "Bitwise integer operations"
    "chicken.blob": "Unstructured byte-vector blobs"
    "chicken.condition": "Exception and condition handling"
    "chicken.continuation": "First-class continuation helpers"
    "chicken.csi": "Interactive csi top-level control"
    "chicken.eval": "Dynamic Scheme evaluation and environments"
    "chicken.file": "Filesystem inspection and manipulation"
    "chicken.file.posix": "POSIX file descriptor and stat operations"
    "chicken.fixnum": "Fast word-sized fixnum arithmetic"
    "chicken.flonum": "IEEE floating-point flonum operations"
    "chicken.foreign": "C/C++ Foreign Function Interface (FFI)"
    "chicken.format": "Formatted output (printf, sprintf, fprintf)"
    "chicken.gc": "Garbage collector tuning and finalizers"
    "chicken.io": "Extended port line/byte/string readers"
    "chicken.irregex": "IrRegular Expressions engine"
    "chicken.keyword": "Keyword object operations"
    "chicken.load": "Dynamic code and extension loading"
    "chicken.locative": "Pointers into Scheme data objects"
    "chicken.memory": "Raw pointer and memory block manipulation"
    "chicken.memory.representation": "Low-level object slot inspection"
    "chicken.pathname": "Cross-platform path decomposition and joining"
    "chicken.platform": "OS, architecture, and feature introspection"
    "chicken.port": "Custom and string/process port constructors"
    "chicken.pretty-print": "S-expression pretty printer"
    "chicken.process": "Subprocess spawning, pipes, and signals"
    "chicken.process-context": "Command-line argv, env vars, and working dir"
    "chicken.process.signal": "POSIX signal handlers and masks"
    "chicken.random": "Pseudo-random and OS random number generation"
    "chicken.read-syntax": "Read-table customization"
    "chicken.repl": "Custom REPL loop driver"
    "chicken.sort": "List and vector sorting"
    "chicken.string": "String splitting, searching, and conversion"
    "chicken.syntax": "Low-level hygienic/explicit-renaming macro tools"
    "chicken.tcp": "TCP client and server sockets"
    "chicken.time": "CPU, monotonic, and wall-clock timers"
    "chicken.time.posix": "POSIX calendar time formatting"
    "srfi-4": "Homogeneous numeric vector datatypes"
}

# Discover local *.egg extension names in the workspace alongside popular CHICKEN eggs.
def chicken-eggs []: nothing -> table<value: string, description: string> {
    try {
        let local = (
            glob "*.egg"
            | each {|f| {value: ($f | path parse | get stem), description: "Local workspace egg (.egg)"} }
        )
        let common = [
            {value: "srfi-1", description: "List library (SRFI-1)"}
            {value: "srfi-13", description: "String library (SRFI-13)"}
            {value: "srfi-14", description: "Character-set library (SRFI-14)"}
            {value: "srfi-18", description: "Multithreading support (SRFI-18)"}
            {value: "srfi-69", description: "Basic hash tables (SRFI-69)"}
            {value: "matchable", description: "Hygienic pattern matching"}
            {value: "test", description: "Lightweight unit testing framework"}
            {value: "spiffy", description: "Extensible HTTP web server"}
            {value: "http-client", description: "HTTP/HTTPS client library"}
            {value: "medea", description: "RFC 8259 JSON parser and serializer"}
            {value: "sql-de-lite", description: "SQLite3 database interface"}
            {value: "postgresql", description: "PostgreSQL wire-protocol client"}
            {value: "uri-common", description: "URI parsing and manipulation"}
            {value: "openssl", description: "OpenSSL TLS socket bindings"}
            {value: "breadline", description: "GNU Readline REPL bindings"}
            {value: "apropos", description: "Symbol and documentation search"}
            {value: "chicken-doc", description: "Offline CHICKEN documentation viewer"}
            {value: "coops", description: "CHICKEN Object-Oriented Programming System"}
            {value: "miscmacros", description: "Assorted control-flow macros"}
            {value: "utf8", description: "UTF-8 aware string and char primitives"}
        ]
        ($local ++ $common) | uniq-by value
    } catch { [] }
}

# An egg to install, with an optional version: `NAME` or `NAME:VERSION`.
type chicken-egg-spec = [name: string@chicken-eggs (":" version: text)?]

# Driver program for the CHICKEN Scheme-to-C compiler.
@at-most-one [-M -N]
@example "Compile one or more C# files to a CIL executable" "csc <path_to_input_file1_cs> <path_to_input_file2_cs>"
@example "Specify the output filename" "csc /out:<path_to_file> <path_to_input_file_cs>"
@example "Compile into a `.dll` library instead of an executable" "csc /target:library <path_to_input_file_cs>"
@example "Reference another assembly" "csc /reference:<path_to_library_dll> <path_to_input_file_cs>"
@example "Embed a resource" "csc /resource:<path_to_resource_file> <path_to_input_file_cs>"
@example "Automatically generate XML documentation" "csc /doc:<path_to_output_xml> <path_to_input_file_cs>"
@example "Specify an icon" "csc /win32icon:<path_to_icon_ico> <path_to_input_file_cs>"
@example "Strongly-name the resulting assembly with a keyfile" "csc /keyfile:<path_to_keyfile> <path_to_input_file_cs>"
export extern csc [
    -help(-h --help)                                                        # Display csc usage text and exit
    -verbose(-v)                                                            # Show compiler notes and tool invocations
    -vv                                                                     # Display translation progress details
    -vvv                                                                    # Display all compilation stage details
    -version                                                                # Display CHICKEN Scheme compiler version
    -release                                                                # Display CHICKEN release number and exit
    -output-file(-o): path                                                  # Specify target output executable or object file
    -include-path(-I)*: directory                                           # Add directory to Scheme include search path
    "-I<dir>"*: directory                                                   # Pass -I<dir> include directory to C compiler
    -to-stdout                                                              # Write translated C code to standard output
    -shared(-s -dynamic)                                                    # Generate dynamically loadable shared object
    -feature(-D)*: string                                                   # Register cond-expand feature identifier
    "-D<feature>"*: string                                                  # Register feature identifier (glued form)
    -no-feature*: string                                                    # Disable built-in feature identifier
    "-c++"                                                                  # Compile via an intermediate C++ (.cpp) file
    -objc                                                                   # Compile via an intermediate Objective-C (.m) file
    -case-insensitive(-i)                                                   # Read symbols case-insensitively
    -keyword-style(-K): string@$CHICKEN_KEYWORD_STYLES                      # Select keyword syntax style (prefix/suffix/none)
    -no-parentheses-synonyms                                                # Disable [ ] and { } list delimiter synonyms
    -no-symbol-escape                                                       # Disable |...| escaped symbol syntax
    -r7rs-syntax                                                            # Disable CHICKEN extensions to strict R7RS syntax
    -compile-syntax                                                         # Make macros available at run time
    -emit-import-library(-j)*: string                                       # Write compile-time module import library
    -emit-all-import-libraries(-J)                                          # Emit import libraries for all defined modules
    -no-compiler-syntax                                                     # Disable expansion of compiler macros
    -module(-m): string                                                     # Wrap compiled code inside named module
    -module-registration(-M)                                                # Always generate module registration code
    -no-module-registration(-N)                                             # Omit module registration code
    -explicit-use(-x)                                                       # Do not implicitly use library and eval units
    -check-syntax(-P)                                                       # Stop compilation after macro-expansion pass
    -analyze-only(-A)                                                       # Stop compilation after first analysis pass
    -no-warnings(-w)                                                        # Disable compiler warnings
    -debug-level: string@$CHICKEN_DEBUG_LEVELS                              # Set level of generated debug information (0..3)
    -d0                                                                     # Debug level 0 (no trace or lambda info)
    -d1                                                                     # Debug level 1 (minimal lambda metadata)
    -d2                                                                     # Debug level 2 (standard call trace, default)
    -d3                                                                     # Debug level 3 (full debug instrumentation)
    -no-trace                                                               # Disable call-trace debugging instrumentation
    -no-lambda-info                                                         # Omit procedure lambda metadata strings
    -profile                                                                # Instrument executable to emit profiling data
    -accumulate-profile                                                     # Append profiling output instead of overwriting
    -profile-name: path                                                     # Set output filename for profiling data
    -types(-consult-types-file)*: path                                      # Load additional type database file
    -optimize-level: string@$CHICKEN_OPT_LEVELS                             # Set optimization preset level (0..5)
    -O                                                                      # Enable optimization level 1
    -O0                                                                     # Optimization level 0 (no optimization)
    -O1                                                                     # Optimization level 1 (minimal)
    -O2                                                                     # Optimization level 2 (standard safe, default)
    -O3                                                                     # Optimization level 3 (maximal safe)
    -O4                                                                     # Optimization level 4 (maximal unsafe)
    -O5                                                                     # Optimization level 5 (aggressive unsafe + block)
    -optimize-leaf-routines                                                 # Enable leaf routine optimization
    -no-usual-integrations                                                  # Allow standard procedures to be redefined
    -unsafe(-u)                                                             # Disable runtime type and bounds safety checks
    -local                                                                  # Assume globals are modified only in current file
    -block(-b)                                                              # Enable whole-file block compilation
    -disable-interrupts                                                     # Disable timer/signal interrupts in compiled code
    -fixnum-arithmetic(-f)                                                  # Assume all numbers and arithmetic are fixnums
    -disable-stack-overflow-checks                                          # Disable C stack overflow detection
    -inline                                                                 # Enable procedure inlining
    -inline-limit: int                                                      # Set inlining size threshold
    -inline-global                                                          # Enable cross-module procedure inlining
    -specialize                                                             # Specialize primitive calls based on flow types
    -emit-inline-file(-oi): path                                            # Write globally inlinable procedures to file
    -consult-inline-file*: path                                             # Load cross-module inline definitions file
    -emit-types-file(-ot): path                                             # Write inferred type declarations to file
    -scrutinize                                                             # Enable static type scrutiny pass
    -no-argc-checks                                                         # Disable procedure argument count checks
    -no-bound-checks                                                        # Disable variable boundness checks
    -no-procedure-checks                                                    # Disable non-procedure call target checks
    -no-procedure-checks-for-usual-bindings                                 # Skip call checks on standard bindings
    -no-procedure-checks-for-toplevel-bindings                              # Skip call checks on top-level bindings
    -strict-types                                                           # Assume variable types remain invariant
    -lfa2                                                                   # Run secondary lightweight flow-analysis pass
    -unroll-limit: int                                                      # Set unrolling limit for self-recursive calls
    -merge-reusable-closures                                                # Enable closure allocation reuse
    -merge-shareable-closures                                               # Enable identical closure sharing
    -unit: string                                                           # Compile file as a named library unit
    -uses*: string@$CHICKEN_CORE_UNITS | string                             # Declare named library unit as used
    -heap-size: string                                                      # Initial/fixed heap size of executable
    -nursery(-stack-size): string                                           # Nursery (first-generation stack) size
    -extend(-X)*: path                                                      # Load Scheme macro/extension file before compile
    -prelude*: string                                                       # Prepend Scheme expression before source file
    -postlude*: string                                                      # Append Scheme expression after source file
    -prologue*: path                                                        # Include Scheme file before main source file
    -epilogue*: path                                                        # Include Scheme file after main source file
    -embedded(-e)                                                           # Compile for C embedding without generating main()
    -gui                                                                    # Compile as platform GUI application
    -link*: string@chicken-eggs | string                                    # Statically link named extension library
    -require-extension(-R)*: string@$CHICKEN_CORE_UNITS | string@chicken-eggs | string # Require and import extension
    -dll(-library)                                                          # Compile multiple units into dynamic library
    -libdir: directory                                                      # Override runtime library directory
    -C*: string                                                             # Pass raw option string to C compiler
    -L*: string                                                             # Pass raw option string to linker
    "-L<dir>"*: directory                                                   # Add library search directory to linker
    "-l<lib>"*: string                                                      # Link against C shared/static library
    "-F<dir>"*: directory                                                   # Add macOS framework header path to C compiler
    -framework*: string                                                     # Link against macOS framework
    -rpath*: directory                                                      # Add directory to runtime ELF/Mach-O rpath
    "-Wl,<opts>"*: list<string>                                             # Pass comma-separated options to linker
    -k                                                                      # Keep intermediate generated .c/.o files
    -c                                                                      # Compile to object file (.o) without linking
    -t                                                                      # Stop after translating Scheme to C (.c)
    -cc: string@command                                                     # Override C compiler executable
    -cxx: string@command                                                    # Override C++ compiler executable
    -ld: string@command                                                     # Override linker executable
    -static                                                                 # Link statically with CHICKEN runtime and eggs
    -strip                                                                  # Strip symbol table from resulting binary
    -home                                                                   # Print CHICKEN support home directory and exit
    -cflags                                                                 # Print required C compiler flags and exit
    -ldflags                                                                # Print required linker flags and exit
    -libs                                                                   # Print required runtime libraries and exit
    -cc-name                                                                # Print default C compiler command and exit
    -cxx-name                                                               # Print default C++ compiler command and exit
    -ld-name                                                                # Print default linker command and exit
    -dry-run                                                                # Print build commands without executing them
    -debug: string                                                          # Enable internal compiler debug modes
    -compiler: path                                                         # Override underlying chicken translator binary
    -raw                                                                    # Omit implicit CHICKEN runtime init/exit code
    -emit-external-prototypes-first                                         # Emit define-external prototypes before foreign code
    -regenerate-import-libraries                                            # Always rewrite import libraries even if unchanged
    -ignore-repository                                                      # Do not search egg repository for extensions
    -keep-shadowed-macros                                                   # Preserve shadowed macro bindings
    -host                                                                   # Compile for host system when cross-compiling
    -private-repository                                                     # Load extensions relative to executable directory
    -deployed                                                               # Configure rpath for self-contained deployment dir
    -no-elevation                                                           # Embed Windows manifest avoiding UAC elevation
    --
    ...files: path                                                          # Scheme, C, C++, Objective-C, or object files
]

# Shared options accepted by csi before REPL, files, or -s/-ss/-sx script modes.
type csi-common-flags = (
    -help(-h --help)                                                        # Display csi usage and exit
    -version                                                                # Display CHICKEN version and exit
    -release                                                                # Print CHICKEN release number and exit
    -case-insensitive(-i)                                                   # Enable case-insensitive symbol reader
    -eval(-e)*: string                                                      # Evaluate given Scheme expression
    -print(-p)*: string                                                     # Evaluate and print expression result(s)
    -pretty-print(-P)*: string                                              # Evaluate and pretty-print expression result(s)
    -feature(-D)*: string                                                   # Register cond-expand feature identifier
    -no-feature*: string                                                    # Disable built-in feature identifier
    -quiet(-q)                                                              # Do not print startup banner
    -no-init(-n)                                                            # Do not load ~/.csirc or XDG csirc init file
    -batch(-b)                                                              # Terminate after processing command-line options
    -no-warnings(-w)                                                        # Disable all interpreter warnings
    -keyword-style(-K): string@$CHICKEN_KEYWORD_STYLES                      # Select keyword syntax (prefix, suffix, none)
    -no-parentheses-synonyms                                                # Disable [ ] and { } list delimiter synonyms
    -no-symbol-escape                                                       # Disable |...| escaped symbol syntax
    -r7rs-syntax                                                            # Disable CHICKEN extensions to R7RS syntax
    -setup-mode                                                             # Prefer current directory when locating extensions
    -require-extension(-R)*: string@$CHICKEN_CORE_UNITS | string@chicken-eggs | string # Import extension before running
    -include-path(-I)*: directory                                           # Add directory to Scheme include path
)

# Interactive CHICKEN Scheme interpreter and REPL.
export extern csi [
    ...csi-common-flags
    -script(-s): (script: path, --, ...args: string)                        # Execute file as Scheme script and end csi options
    -ss: (script: path, --, ...args: string)                                # Execute file as Scheme script calling main, and end csi options
    -sx: (script: path, --, ...args: string)                                # Execute file as Scheme script tracing each expression, and end csi options
    ...files: path                                                          # Scheme files to load before entering REPL
    --
    ...args: string                                                         # Extra command-line arguments after --
]

# Download, compile, and install extension libraries (eggs) for CHICKEN Scheme.
@at-most-one [-host -target]
export extern chicken-install [
    -help(-h --help)                                                        # Show chicken-install usage and exit
    -version                                                                # Show chicken-install version and exit
    -verbose(-v)                                                            # Print detailed diagnostic output during install
    -force                                                                  # Install without confirmation on version mismatch
    -keep(-k)                                                               # Keep temporary build directories and files
    -sudo(-s)                                                               # Elevate filesystem install privileges via sudo/$SUDO
    -retrieve(-r)*                                                          # Fetch egg sources only (-r -r fetches recursively)
    -recursive                                                              # Recursively retrieve transitive egg dependencies
    -dry-run                                                                # Print generated build/install script paths only
    -list-versions                                                          # List available remote versions for given eggs
    -purge                                                                  # Remove cached egg files (or entire cache)
    -host                                                                   # Compile extensions for host platform only
    -target                                                                 # Compile extensions for cross target only
    -test                                                                   # Run included egg test suite after building
    -no-install(-n)                                                         # Build egg in cache without installing
    -no-install-dependencies                                                # Do not build or install missing dependencies
    -update-db(-u)                                                          # Rebuild module export database in repository
    -repository                                                             # Print egg installation repository path and exit
    -defaults: path                                                         # Use alternate setup.defaults configuration file
    -override: path                                                         # Pin egg versions from override file
    -from-list*: path                                                       # Install eggs listed in chicken-status -list file
    -cached                                                                 # Install solely from local cache without network
    -location(-l)*: directory                                               # Search local directory for egg sources
    -feature(-D)*: string                                                   # Register cond-expand feature for egg builds
    --
    ...eggs: chicken-egg-spec                                               # Eggs to install (NAME or NAME:VERSION)
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
