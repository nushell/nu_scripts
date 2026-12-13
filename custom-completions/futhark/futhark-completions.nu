# Completions for `futhark`, the Futhark data-parallel array language compiler and toolchain.
# Checked against diku-dk/futhark master (`src/Futhark/CLI/*.hs`, `src/Futhark/Compiler/CLI.hs`,
# `src/Futhark/Eval.hs`, `src/Futhark/Util/Options.hs`, and `src/Futhark/Pkg/Types.hs`).
# Load with `use futhark-completions.nu *`.

# --- Sources --------------------------------------------------------------------------------------

const FUTHARK_BACKENDS = {
    c: "Compile to sequential C"
    multicore: "Compile to multicore C"
    ispc: "Compile to multicore ISPC"
    opencl: "Compile to C calling OpenCL"
    cuda: "Compile to C calling CUDA"
    hip: "Compile to C calling AMD HIP"
    wasm: "Compile to WebAssembly via sequential C"
    wasm-multicore: "Compile to WebAssembly via multicore C"
    webgpu: "Compile to JS/WASM calling WebGPU"
    python: "Compile to sequential Python"
    pyopencl: "Compile to Python calling PyOpenCL"
}

const FUTHARK_AUTOTUNE_BACKENDS = {
    opencl: "Autotune OpenCL kernel thresholds (default)"
    cuda: "Autotune CUDA kernel thresholds"
    hip: "Autotune AMD HIP kernel thresholds"
}

const FUTHARK_BENCHCMP_SORT = {
    significant: "Sort program groups by number of significant regressions"
    geomean-significant: "Sort program groups by geometric mean of significant changes"
    geomean-all: "Sort program groups by geometric mean across all datasets"
}

const FUTHARK_BENCHCMP_ORDER = {
    worst-first: "Surface largest regressions first (default)"
    best-first: "Surface largest speedups first"
}

const FUTHARK_PRIMITIVE_TYPES = {
    i8: "8-bit signed integer"
    i16: "16-bit signed integer"
    i32: "32-bit signed integer"
    i64: "64-bit signed integer"
    u8: "8-bit unsigned integer"
    u16: "16-bit unsigned integer"
    u32: "32-bit unsigned integer"
    u64: "64-bit unsigned integer"
    f16: "16-bit IEEE half-precision float"
    f32: "32-bit single-precision float"
    f64: "64-bit double-precision float"
    bool: "Boolean value"
}

const FUTHARK_RUNTIME_OPTS = {
    "-D": "Enable runtime debugging and internal checks"
    "--debugging": "Enable runtime debugging and internal checks"
    "-L": "Print low-overhead runtime logging to stderr"
    "--log": "Print low-overhead runtime logging to stderr"
    "-P": "Collect runtime profiling information"
    "--profile": "Collect runtime profiling information"
    "-b": "Print program result in binary format"
    "--binary-output": "Print program result in binary format"
    "-n": "Do not print the program result"
    "--no-print-result": "Do not print the program result"
    "--print-params": "Print all tunable size parameters"
}

const FUTHARK_COMPILER_PASS_OPTS = {
    "-w": "Disable compiler warnings"
    "--Werror": "Treat compiler warnings as errors"
    "--safe": "Ignore unsafe attributes in code"
    "-v": "Enable verbose compiler diagnostics"
    "--verbose": "Enable verbose compiler diagnostics"
}

const FUTHARK_KNOWN_PKGS = [
    {value: "github.com/diku-dk/cpprandom", description: "Random number generation engines and distributions"}
    {value: "github.com/diku-dk/complex", description: "Complex numbers library"}
    {value: "github.com/diku-dk/containers", description: "Parallel hash maps, sets, and arrays"}
    {value: "github.com/diku-dk/fft", description: "Fast Fourier Transform routines"}
    {value: "github.com/diku-dk/linalg", description: "Linear algebra operations and solvers"}
    {value: "github.com/diku-dk/segmented", description: "Segmented scans, reductions, and expand"}
    {value: "github.com/diku-dk/sobol", description: "Sobol quasi-random sequences"}
    {value: "github.com/diku-dk/sorts", description: "Parallel radix, merge, and bitonic sorts"}
    {value: "github.com/diku-dk/sparse", description: "Sparse matrix representations and operations"}
    {value: "github.com/diku-dk/statistics", description: "Descriptive statistics and distributions"}
]

def find-futhark-pkg-file [] {
    mut dir = $env.PWD
    loop {
        let candidate = ($dir | path join "futhark.pkg")
        if ($candidate | path exists) and (($candidate | path type) == "file") {
            return $candidate
        }
        let parent = ($dir | path dirname)
        if $parent == $dir {
            return null
        }
        $dir = $parent
    }
}

# Parse `require { <pkgpath> <semver> [#<hash>] }` entries from the nearest `futhark.pkg`.
@refresh --watch [futhark.pkg]
def complete-futhark-required-pkgs [] {
    let manifest = (find-futhark-pkg-file)
    if $manifest == null {
        return []
    }
    let lines = (try { open --raw $manifest | lines } catch { [] })
    mut in_require = false
    mut results = []
    for raw in $lines {
        let clean = ($raw | split row "--" | first | str trim)
        if ($clean | is-empty) {
            continue
        }
        if not $in_require {
            if ($clean =~ '^require\s*\{') {
                $in_require = not ($clean | str ends-with "}")
                let inner = ($clean | str replace -r '^require\s*\{' '' | str replace -r '\}\s*$' '' | str trim)
                if not ($inner | is-empty) {
                    let toks = ($inner | split row -r '\s+')
                    if ($toks | length) >= 2 {
                        $results = ($results | append {
                            value: ($toks | get 0)
                            description: $"Required in futhark.pkg \(v($toks | get 1)\)"
                        })
                    }
                }
            }
        } else {
            if ($clean | str starts-with "}") {
                $in_require = false
            } else {
                let body = ($clean | str replace -r '\}\s*$' '' | str trim)
                let toks = ($body | split row -r '\s+')
                if ($toks | length) >= 2 {
                    $results = ($results | append {
                        value: ($toks | get 0)
                        description: $"Required in futhark.pkg \(v($toks | get 1)\)"
                    })
                }
                if ($clean | str ends-with "}") {
                    $in_require = false
                }
            }
        }
    }
    $results | uniq-by value
}

@refresh --watch [futhark.pkg]
def complete-futhark-pkg-candidates [] {
    ((complete-futhark-required-pkgs) ++ $FUTHARK_KNOWN_PKGS) | uniq-by value
}

type futhark-int-bounds = [min: int ":" max: int]
type futhark-float-bounds = [min: float ":" max: float]
type futhark-backend-choice = string@$FUTHARK_BACKENDS | string
type futhark-runtime-opt = string@$FUTHARK_RUNTIME_OPTS | string
type futhark-compiler-opt = string@$FUTHARK_COMPILER_PASS_OPTS | string
type futhark-gen-type = string@$FUTHARK_PRIMITIVE_TYPES | string

type futhark-common-flags = (
    --version(-V)  # Print version information and exit
    --help(-h)  # Print help and exit
)

type futhark-compiler-args = (
    ...futhark-common-flags
    -o: path  # Name of the compiled binary or output prefix
    --verbose(-v)*[=]: path  # Print verbose diagnostics (optionally dump bad IR to FILE)
    (--library | --executable | --server)?
    -w  # Disable all compiler warnings
    --Werror  # Treat compiler warnings as errors
    --safe  # Ignore `unsafe` expressions in source code
    --entry-point*: string  # Treat function as an additional entry point
    program: path  # Futhark source file (.fut)
)

type futhark-eval-server-flags = (
    --pass-option(-p)*: futhark-runtime-opt  # Pass option to server program being run
    --pass-compiler-option*: futhark-compiler-opt  # Pass option to Futhark compiler
    --skip-compilation  # Use already compiled server-mode program
    --backend: futhark-backend-choice  # Compiler backend to use instead of interpreter
)

# --- Root & Compiler Backends ---------------------------------------------------------------------

# Data-parallel functional array language compiler and toolchain
export extern futhark [
    ...futhark-common-flags
]

# Compile Futhark program to sequential C
export extern "futhark c" [...futhark-compiler-args]

# Compile Futhark program to C calling OpenCL
export extern "futhark opencl" [...futhark-compiler-args]

# Compile Futhark program to C calling CUDA
export extern "futhark cuda" [...futhark-compiler-args]

# Compile Futhark program to C calling AMD HIP
export extern "futhark hip" [...futhark-compiler-args]

# Compile Futhark program to multicore C
export extern "futhark multicore" [...futhark-compiler-args]

# Compile Futhark program to multicore ISPC
export extern "futhark ispc" [...futhark-compiler-args]

# Compile Futhark program to WebAssembly via sequential C
export extern "futhark wasm" [...futhark-compiler-args]

# Compile Futhark program to WebAssembly via multicore C
export extern "futhark wasm-multicore" [...futhark-compiler-args]

# Compile Futhark program to JS/WASM calling WebGPU
export extern "futhark webgpu" [...futhark-compiler-args]

# Compile Futhark program to sequential Python
export extern "futhark python" [...futhark-compiler-args]

# Compile Futhark program to Python calling PyOpenCL
export extern "futhark pyopencl" [...futhark-compiler-args]

# --- Evaluation, REPL & Testing Tools -------------------------------------------------------------

# Autotune threshold parameters for GPU backends
export extern "futhark autotune" [
    ...futhark-common-flags
    --runs(-r): int  # Run each test case at least NUM times
    --backend: string@$FUTHARK_AUTOTUNE_BACKENDS  # GPU backend used for tuning (default: opencl)
    --futhark: string@command  # Futhark binary used for compilation operations
    --pass-option*: futhark-runtime-opt  # Pass runtime option to tuned server binary
    --tuning: string  # Extension used for output tuning file (default: tuning)
    --timeout: int  # Initial tuning timeout per dataset in seconds
    --skip-compilation  # Use an already compiled server binary
    --verbose(-v)*  # Enable verbose tuning diagnostics (repeatable)
    --spec-file: path  # Read test specification from external file
    program: path  # Futhark program to autotune
]

# Benchmark Futhark programs
@requires [--profile] [--json]
export extern "futhark bench" [
    ...futhark-common-flags
    --runs(-r): int  # Minimum runs per dataset
    --backend: futhark-backend-choice  # Compiler backend to benchmark (default: c)
    --futhark: string@command  # Futhark binary used for subcommands
    --runner: string@command  # Wrapper program used to execute compiled binaries
    --pass-option(-p)*: futhark-runtime-opt  # Pass option to benchmarked binaries
    --pass-compiler-option*: futhark-compiler-opt  # Pass option to compiler
    --json: path  # Write benchmark results in JSON format to FILE
    --timeout: int  # Abort dataset after SECONDS
    --skip-compilation  # Use already compiled server-mode binaries
    --exclude-case*: string  # Skip test cases carrying TAG
    --ignore-files*: string  # Ignore benchmark files matching REGEX
    --entry-point(-e): string  # Only benchmark the specified entry point
    (--tuning: string | --no-tuning)?
    --cache-extension: string  # Use program cache files with EXTENSION
    --no-convergence-phase  # Disable automatic statistical convergence runs
    --convergence-max-seconds: int  # Cap convergence phase at NUM seconds
    --concurrency: int  # Number of benchmark programs to compile concurrently
    --spec-file: path  # Read benchmark test specification from FILE
    --verbose(-v)*  # Enable verbose logging (repeatable)
    --profile(-P)  # Collect profiling data into the `--json` output
    (...programs: path)+  # Futhark benchmark files or directories
]

# Compare two JSON benchmark result files
export extern "futhark benchcmp" [
    ...futhark-common-flags
    --sort-by: string@$FUTHARK_BENCHCMP_SORT  # Metric used to sort program groups
    --order: string@$FUTHARK_BENCHCMP_ORDER  # Sort order for program groups
    file_a: path  # Baseline benchmark JSON file
    file_b: path  # Comparison benchmark JSON file
]

# Type-check a Futhark program without generating code
export extern "futhark check" [
    ...futhark-common-flags
    -w  # Disable all warnings
    --Werror  # Treat warnings as errors
    program: path  # Futhark source file
]

# Syntax-check a Futhark program without type-checking
export extern "futhark check-syntax" [
    ...futhark-common-flags
    program: path  # Futhark source file
]

# Compare two Futhark data files for value equality within tolerance
export extern "futhark datacmp" [
    ...futhark-common-flags
    file_a: path  # First Futhark data file
    file_b: path  # Second Futhark data file
]

# Extract a named test dataset from a Futhark program
export extern "futhark dataget" [
    ...futhark-common-flags
    program: path  # Futhark program containing test blocks
    dataset: string  # Dataset description or unambiguous substring
]

# Generate random Futhark values or convert data streams on stdin
export extern "futhark dataset" [
    ...futhark-common-flags
    --seed(-s): int  # RNG seed for generated values
    --generate(-g)*: futhark-gen-type  # Generate value of Futhark TYPE (or literal)
    --text*  # Output subsequent values in Futhark text format
    --binary(-b)*  # Output subsequent values in binary Futhark data format
    --type(-t)*  # Output value types instead of values
    --i8-bounds*: futhark-int-bounds  # Inclusive MIN:MAX range for i8 values
    --i16-bounds*: futhark-int-bounds  # Inclusive MIN:MAX range for i16 values
    --i32-bounds*: futhark-int-bounds  # Inclusive MIN:MAX range for i32 values
    --i64-bounds*: futhark-int-bounds  # Inclusive MIN:MAX range for i64 values
    --u8-bounds*: futhark-int-bounds  # Inclusive MIN:MAX range for u8 values
    --u16-bounds*: futhark-int-bounds  # Inclusive MIN:MAX range for u16 values
    --u32-bounds*: futhark-int-bounds  # Inclusive MIN:MAX range for u32 values
    --u64-bounds*: futhark-int-bounds  # Inclusive MIN:MAX range for u64 values
    --f16-bounds*: futhark-float-bounds  # Inclusive MIN:MAX range for f16 values
    --f32-bounds*: futhark-float-bounds  # Inclusive MIN:MAX range for f32 values
    --f64-bounds*: futhark-float-bounds  # Inclusive MIN:MAX range for f64 values
]

# List locations and names of all top-level definitions in a program
export extern "futhark defs" [
    ...futhark-common-flags
    program: path  # Futhark source file
]

# Run internal Futhark compiler passes and IR pipelines directly
export extern "futhark dev" [
    ...futhark-common-flags
    --verbose(-v)*[=]: path  # Print pass diagnostics (optionally log bad IR to FILE)
    --Werror  # Treat warnings as errors
    -w  # Disable all warnings
    --type-check(-t)  # Print the type-checked program and stop
    --no-check  # Disable IR type-checking between passes
    --pretty-print  # Parse and pretty-print the surface AST
    --backend: string@$FUTHARK_BACKENDS  # Run compiler backend on final pipeline IR
    --compile-imp-seq  # Lower pipeline result to ImpSequential on stdout
    --compile-imp-gpu  # Lower pipeline result to ImpGPU on stdout
    --compile-imp-webgpu  # Lower pipeline result to ImpWebGPU on stdout
    --compile-imp-multicore  # Lower pipeline result to ImpMC on stdout
    --print(-p)  # Print resulting IR (default action)
    --print-aliases  # Print resulting IR annotated with alias info
    --fusion-graph  # Print SOAC fusion graph in Graphviz format
    --print-last-use-gpu  # Print GPU last-use analysis
    --print-interference-gpu  # Print GPU memory interference graph
    --print-mem-alias-gpu  # Print GPU memory alias information
    --memory-access-pattern(-z)  # Print memory access pattern analysis
    --call-graph  # Print resulting SOACS call graph
    --metrics(-m)  # Print AST operation metrics of resulting IR
    --run-soacs[=]: string  # Interpret SOACS IR entry point (default: main)
    --run-gpu[=]: string  # Interpret GPU IR entry point (default: main)
    --defunctorise  # Partially evaluate module constructs
    --normalise  # Defunctorise and fully normalise program
    --monomorphise  # Defunctorise, normalise, and monomorphise program
    --lift-lambdas  # Run frontend through lambda-lifting
    --defunctionalise  # Run frontend through defunctionalisation
    --ast  # Print raw Haskell AST instead of pretty-printed IR
    --safe  # Ignore `unsafe` expressions
    --strip-provenance  # Strip source-location provenance annotations
    --entry-points*: string  # Register additional entry point NAME
    (--library | --executable | --server)?
    --first-order-transform(-f)*  # Transform all SOACs into sequential for-loops
    --fuse(-o)*[=]: int  # Fuse SOACs (optionally cap fusion gas at INT)
    --inline-aggressively*  # Aggressively inline and remove dead functions
    --inline-conservatively*  # Conservatively inline and remove dead functions
    --remove-dead-functions*  # Remove functions unreachable from entry points
    --ad*  # Apply automatic differentiation passes
    --ad-innermost*  # Apply innermost automatic differentiation pass
    --optimise-array-layout-gpu*  # Transform GPU array layouts for coalesced locality
    --optimise-array-layout-mc*  # Transform multicore array layouts for locality
    --add-global-params*  # Thread global names explicitly into device functions
    --no-grid*  # Strip grid info from segmented GPU operations
    --optimise-generalized-reductions*  # Specialise generalized reductions or histograms
    --tile-loops*  # Tile stream loops inside GPU kernels
    --hist-accs*  # Convert eligible accumulations into histograms
    --unstream*  # Sequentialise remaining stream SOACs
    --sink*  # Move memory loads closer to their uses
    --reduce-device-synchronizations*  # Move host statements to device to cut syncs
    --flatten*[=]: string  # Flatten nested parallelism (optional comma-separated ATTRS)
    --extract-multicore-parallelism*  # Extract flat multicore parallelism from SOACS
    --explicit-allocations(-a)*  # Lower IR to explicit memory allocations
    --double-buffer-gpu*  # Double-buffer sequential loop memory in GPU kernels
    --double-buffer-mc*  # Double-buffer sequential loop memory in multicore tasks
    --expand-allocations*  # Expand per-thread memory allocations in GPU kernels
    --memory-block-merging*  # Merge non-interfering GPU memory blocks
    --lift-allocations*  # Hoist allocations in SeqMem IR
    --lift-allocations-gpu*  # Hoist allocations in GPUMem IR
    --lower-allocations*  # Sink allocations in SeqMem IR
    --lower-allocations-gpu*  # Sink allocations in GPUMem IR
    --short-circuit*  # Perform array short-circuiting on SeqMem IR
    --short-circuit-mc*  # Perform array short-circuiting on MCMem IR
    --short-circuit-gpu*  # Perform array short-circuiting on GPUMem IR
    --cse*  # Perform common subexpression elimination
    --simplify(-e)*  # Run core simplification pass
    --standard(-s)*  # Run default optimised SOACS pipeline
    --gpu*  # Run optimised GPU kernels pipeline
    --gpu-mem*  # Run full GPUMem compilation pipeline
    --seq*  # Run sequential CPU pipeline
    --seq-mem*  # Run sequential CPU + explicit memory pipeline
    --mc*  # Run multicore compilation pipeline
    --mc-mem*  # Run multicore + explicit memory pipeline
    program: path  # Input `.fut` or `.fut_*` IR file
]

# Generate HTML API documentation for a directory of Futhark files
export extern "futhark doc" [
    ...futhark-common-flags
    (--output-directory(-o): directory)  # Output directory for generated HTML documentation
    --verbose(-v)  # Print status messages on stderr
    dir: directory  # Source directory containing `.fut` files
]

# Evaluate Futhark expressions passed as command-line arguments
export extern "futhark eval" [
    ...futhark-common-flags
    --file(-f): path  # Load Futhark source file before evaluating expressions
    --no-warnings(-w)  # Suppress compiler warnings when loading `--file`
    ...futhark-eval-server-flags
    (...exprs: string)+  # Futhark expressions to evaluate
]

# Reformat Futhark source files (or stdin when no files are given)
export extern "futhark fmt" [
    ...futhark-common-flags
    --check  # Check formatting and exit non-zero without modifying files
    ...files: path  # Futhark source files to format
]

# Print structural hash of a Futhark program's AST
export extern "futhark hash" [
    ...futhark-common-flags
    program: path  # Futhark source file
]

# Print all non-builtin `.fut` files imported by a program
export extern "futhark imports" [
    ...futhark-common-flags
    program: path  # Futhark source file
]

# Process a literate Futhark program into Markdown and media assets
export extern "futhark literate" [
    ...futhark-common-flags
    --backend: futhark-backend-choice  # Backend used to compile directives (default: c)
    --futhark: string@command  # Futhark binary used for subcommands
    --pass-option(-p)*: futhark-runtime-opt  # Pass option to server binary
    --pass-compiler-option*: futhark-compiler-opt  # Pass option to compiler
    --skip-compilation  # Reuse existing compiled server binary
    --verbose(-v)*  # Enable verbose progress logging (repeatable)
    --output(-o): path  # Output Markdown file path
    --stop-on-error  # Abort without writing Markdown if any directive fails
    program: path  # Literate `.fut` file
]

# Run the Futhark Language Server Protocol (LSP) server over stdio
export extern "futhark lsp" []

# Analyse profiling JSON or benchmark JSON into summary/HTML reports
export extern "futhark profile" [
    ...futhark-common-flags
    ...files: path  # Benchmark or profiling JSON files
]

# Query semantic type and definition location at a 1-based line and column
export extern "futhark query" [
    ...futhark-common-flags
    program: path  # Futhark source file
    line: int  # 1-based line number
    col: int  # 1-based column number
]

# Run interactive Futhark Read-Eval-Print Loop
export extern "futhark repl" [
    ...futhark-common-flags
    ...futhark-eval-server-flags
    program?: path  # Optional Futhark file to load on startup
]

# Execute a Futhark program through the reference interpreter
export extern "futhark run" [
    ...futhark-common-flags
    --entry-point(-e): string  # Entry point function to execute (default: main)
    --no-warnings(-w)  # Suppress type-checker warnings
    program: path  # Futhark source file
]

# Run test suites and property-based tests embedded in Futhark programs
export extern "futhark test" [
    ...futhark-common-flags
    (--typecheck(-t) | --interpreted(-i) | --interpret-soacs | --interpret-gpu | --compiled(-c) | --compile(-C) | --structure(-s) | --internalise(-I))?
    --no-terminal(--notty)  # Emit plain line-based progress instead of ANSI status table
    --backend: futhark-backend-choice  # Compiler backend under test (default: c)
    --futhark: string@command  # Futhark binary used for subcommands
    --runner: string@command  # Wrapper program used to run compiled test binaries
    --exclude*: string  # Exclude test cases carrying TAG
    --pass-option(-p)*: futhark-runtime-opt  # Pass option to compiled test binaries
    --pass-compiler-option*: futhark-compiler-opt  # Pass option to compiler
    (--tuning: string | --no-tuning)?
    --cache-extension: string  # Use cache files with EXTENSION
    --concurrency: int  # Number of test programs to run concurrently
    --entry-point(-e): string  # Only test entry points named NAME
    --num-tests(-n): int  # Property-based tests to run per property (default: 100)
    --max-size(-m): int  # Maximum generator size parameter for properties (default: 50)
    --seed: int  # Fixed RNG seed for property generators
    --num-tries: int  # Shrinker attempts before giving up (default: 5)
    (...programs: path)+  # Futhark test files or directories
]

# Express gratitude to the Futhark compiler
export extern "futhark thanks" [
    ...futhark-common-flags
]

# Print lexical tokens scanned from a Futhark source file
export extern "futhark tokens" [
    ...futhark-common-flags
    program: path  # Futhark source file
]

# --- Package Manager (`futhark pkg`) --------------------------------------------------------------

# Manage local Futhark packages (`futhark.pkg` and `lib/`)
export extern "futhark pkg" [
    ...futhark-common-flags
]

# Add or update a required package in `futhark.pkg`
export extern "futhark pkg add" [
    ...futhark-common-flags
    --verbose(-v)  # Print package solver diagnostics to stderr
    pkgpath: string@complete-futhark-pkg-candidates  # Package URI path (e.g. github.com/diku-dk/linalg)
    version?: string  # Semantic version constraint (defaults to newest release)
]

# Verify that `futhark.pkg` dependencies are satisfiable and `lib/` is valid
export extern "futhark pkg check" [
    ...futhark-common-flags
    --verbose(-v)  # Print package solver diagnostics to stderr
]

# Create a new `futhark.pkg` manifest and `lib/<pkgpath>` skeleton
export extern "futhark pkg init" [
    ...futhark-common-flags
    --verbose(-v)  # Print diagnostics to stderr
    pkgpath: string  # Package URI path for the new package
]

# Reformat `futhark.pkg` canonically
export extern "futhark pkg fmt" [
    ...futhark-common-flags
]

# Populate `lib/` according to `futhark.pkg`
export extern "futhark pkg sync" [
    ...futhark-common-flags
    --verbose(-v)  # Print download and extraction diagnostics to stderr
]

# Remove a required package from `futhark.pkg`
export extern "futhark pkg remove" [
    ...futhark-common-flags
    --verbose(-v)  # Print diagnostics to stderr
    pkgpath: string@complete-futhark-required-pkgs  # Required package path from `futhark.pkg`
]

# Upgrade all dependencies in `futhark.pkg` to their newest versions
export extern "futhark pkg upgrade" [
    ...futhark-common-flags
    --verbose(-v)  # Print upgrade diagnostics to stderr
]

# List available published versions for a Futhark package
export extern "futhark pkg versions" [
    ...futhark-common-flags
    --verbose(-v)  # Print registry lookup diagnostics to stderr
    pkgpath: string@complete-futhark-pkg-candidates  # Package URI path to query
]
