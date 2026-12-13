# Completions for nelua, the Nelua systems programming language compiler (nelua/configer.lua & runner.lua).
# Load with `use nelua-completions.nu *`.

const NELUA_GENERATORS = {
    c: "Generate C source code and compile with a C compiler (default)"
    lua: "Generate Lua source code"
}

const NELUA_COMPILERS = {
    gcc: "GNU C Compiler"
    clang: "LLVM Clang C compiler"
    tcc: "Tiny C Compiler (fast JIT-speed builds)"
    c2m: "MIR lightweight C compiler"
    emcc: "Emscripten WebAssembly C compiler"
    "g++": "GNU C++ Compiler"
    "clang++": "LLVM Clang C++ compiler"
    nvcc: "NVIDIA CUDA compiler driver"
    "zig cc": "Zig drop-in C compiler and cross-compiler"
    cc: "System default C compiler"
}

const NELUA_PRAGMAS = {
    nochecks: "Disable runtime bounds, nil, and overflow checks"
    noinit: "Disable automatic zero-initialization of variables"
    noentrypoint: "Do not emit a C main() entry point"
    nodce: "Disable dead-code elimination of unused symbols"
    nogc: "Disable the garbage collector at startup"
    abort: "Abort immediately on panic/error instead of printing traceback"
    unitname: "Set C symbol prefix / unit name (e.g. unitname='mylib')"
    nocheading: "Omit the generated header comment banner in C output"
    nocfeaturessetup: "Omit _DEFAULT_SOURCE / feature-test macro definitions in C output"
    nocstaticassert: "Omit C _Static_assert type-size checks"
    noctypedefs: "Omit C typedef declarations"
    nocwarnpragmas: "Omit C compiler #pragma diagnostic suppressions"
}

const NELUA_LUA_VERSIONS = [
    "5.1"
    "5.2"
    "5.3"
    "5.4"
]

type nelua-pragma-spec = [pragma: oneof<string@$NELUA_PRAGMAS, string> ("=" value: text)?]
type nelua-define-spec = [name: string ("=" value: text)?]

# Shared Nelua compiler options from lualib/nelua/configer.lua
type nelua-compiler-flags = (
    (
        --code(-c --compile-code)  # Compile the generated backend code only
        | --analyze(-a)  # Analyze and type-check the code only
        | --binary(-b --compile-binary)  # Compile the native binary only without running it
        | --object(-B)  # Compile as a native object file (.o)
        | --assembly(-Y)  # Compile as an assembly file (.s)
        | --static-lib(-A)  # Compile as a static library (.a)
        | --shared-lib(-H)  # Compile as a shared library (.so / .dll / .dylib)
        | --script  # Run input as a Lua script in Nelua's Lua environment
        | --lint(-l)  # Check for syntax errors only
        | --print-ast  # Parse and print the AST only
        | --print-analyzed-ast  # Analyze and print the typed AST only
        | --print-ppcode  # Print the generated Lua preprocessor code only
        | --print-code  # Print the generated backend C/Lua code only
        | --print-assembly  # Compile and print the generated assembly code only
    )?
    --eval(-i -e)  # Evaluate input argument directly as Nelua source code string
    --debug(-d)  # Run executable through GDB to capture crash backtraces
    --sanitize(-S)  # Enable AddressSanitizer and UndefinedBehaviorSanitizer at runtime
    --release(-r)  # Release build (optimize for speed and disable runtime checks)
    --maximum-performance(-M)  # Maximum performance build for benchmarking
    --strip-bin(-s)  # Strip symbol table from the compiled binary
    --boehm-gc  # Link with the Boehm conservative garbage collector
    --timing(-t)  # Show compiler phase timing summary
    --more-timing(-T)  # Show detailed per-pass compiler timing statistics
    --verbose(-V)  # Print loaded config files and executed compiler commands
    --quiet(-q)  # Suppress informational compiler output
    --no-warning(-w)  # Suppress all compiler warning messages
    --no-cache(-C)  # Recompile from scratch without using cached artifacts
    --no-color  # Disable ANSI colored terminal diagnostics
    --turbo(-j)  # Speed up compilation by suspending Lua GC during compile
    --profile-compiler  # Profile the Nelua compiler itself and print report
    --debug-resolve  # Print debug trace of resolved types
    --debug-scope-resolve  # Print count of resolved types per scope
    --runner(-R): string@command | string  # Execute compiled output under a custom runner (e.g. valgrind, wine)
    --output(-o): path  # Output file path (extension selects C, Lua, .o, .a, .so, or binary)
    --define(-D)*: nelua-define-spec  # Define a preprocessor variable (NAME or NAME=expr)
    --pragma(-P)*: nelua-pragma-spec  # Set initial compiler pragma (PRAGMA or PRAGMA=value)
    --generator(-g): string@$NELUA_GENERATORS  # Code generator backend to use (c or lua)
    --add-path(-L)*: directory | string  # Add directory or pattern to Nelua/Lua module search path
    --path: string  # Override full Nelua module search path
    --cc: string@$NELUA_COMPILERS | string@command | string  # C compiler executable to invoke
    --cflags: string  # Additional flags passed to the C compiler
    --ldflags: string  # Additional flags passed to the linker
    --stripflags: string  # Additional flags passed to strip
    --cache-dir: directory  # Directory used for cached C sources and binaries
    --init: string  # Lua initialization chunk or script executed before compilation
    --input: path  # Explicit input source file path
    --lua: string@command | string  # Lua interpreter used when running Lua backend output
    --lua-version: string@$NELUA_LUA_VERSIONS  # Target Lua version for the Lua generator
    --lua-options: string  # Options forwarded to the Lua interpreter
)

# Compile and run a Nelua source file, STDIN ('-'), or evaluated expression.
@options-first
export extern nelua [
    ...nelua-compiler-flags
    input?: path | string@["-"] | string  # Nelua source file, '-' for STDIN, or code string (with -i/-e/--eval)
    ...runargs: string  # Arguments passed to the compiled application
]

# Query Nelua compiler configuration or version information and exit.
export extern nelua [
    ...nelua-compiler-flags
    (
        --config  # Print resolved configuration variables and exit
        | --version(-v)  # Print detailed compiler version and build info
        | --semver  # Print compiler semantic version only
        | --help(-h)  # Display help message and exit
    )
]
