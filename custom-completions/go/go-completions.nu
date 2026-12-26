# Completions for Go 1.24 (`go`), written in the completion language.

# Supported GOOS target operating systems from Go 1.24 `internal/syslist`.
const GO_OS = {
    aix: "IBM AIX"
    android: "Android"
    darwin: "macOS / Darwin"
    dragonfly: "DragonFly BSD"
    freebsd: "FreeBSD"
    hurd: "GNU/Hurd"
    illumos: "illumos"
    ios: "Apple iOS"
    js: "JavaScript (WebAssembly)"
    linux: "Linux"
    netbsd: "NetBSD"
    openbsd: "OpenBSD"
    plan9: "Plan 9 from Bell Labs"
    solaris: "Oracle Solaris"
    wasip1: "WebAssembly System Interface Preview 1"
    windows: "Microsoft Windows"
    zos: "IBM z/OS"
}

# Supported GOARCH target architectures from Go 1.24 `internal/syslist`.
const GO_ARCH = {
    "386": "32-bit x86"
    amd64: "64-bit x86 (x86-64)"
    arm: "32-bit ARM"
    arm64: "64-bit ARM (AArch64)"
    loong64: "64-bit LoongArch"
    mips: "32-bit big-endian MIPS"
    mipsle: "32-bit little-endian MIPS"
    mips64: "64-bit big-endian MIPS"
    mips64le: "64-bit little-endian MIPS"
    ppc64: "64-bit big-endian PowerPC"
    ppc64le: "64-bit little-endian PowerPC"
    riscv64: "64-bit RISC-V"
    s390x: "64-bit IBM z/Architecture"
    wasm: "32-bit WebAssembly"
}

# Known Go 1.24 environment variables from `src/internal/cfg/cfg.go`.
const GO_ENV_VARS = {
    AR: "Archive builder command for cgo"
    CC: "C compiler command for cgo"
    CGO_CFLAGS: "Flags passed to CC when compiling C code"
    CGO_CFLAGS_ALLOW: "Regexp of additional CGO_CFLAGS flags to allow"
    CGO_CFLAGS_DISALLOW: "Regexp of CGO_CFLAGS flags to disallow"
    CGO_CPPFLAGS: "Flags passed to C preprocessor"
    CGO_CPPFLAGS_ALLOW: "Regexp of additional CGO_CPPFLAGS flags to allow"
    CGO_CPPFLAGS_DISALLOW: "Regexp of CGO_CPPFLAGS flags to disallow"
    CGO_CXXFLAGS: "Flags passed to CXX when compiling C++ code"
    CGO_CXXFLAGS_ALLOW: "Regexp of additional CGO_CXXFLAGS flags to allow"
    CGO_CXXFLAGS_DISALLOW: "Regexp of CGO_CXXFLAGS flags to disallow"
    CGO_ENABLED: "Enable or disable cgo support (0 or 1)"
    CGO_FFLAGS: "Flags passed to FC when compiling Fortran code"
    CGO_FFLAGS_ALLOW: "Regexp of additional CGO_FFLAGS flags to allow"
    CGO_FFLAGS_DISALLOW: "Regexp of CGO_FFLAGS flags to disallow"
    CGO_LDFLAGS: "Flags passed to linker for cgo"
    CGO_LDFLAGS_ALLOW: "Regexp of additional CGO_LDFLAGS flags to allow"
    CGO_LDFLAGS_DISALLOW: "Regexp of CGO_LDFLAGS flags to disallow"
    CXX: "C++ compiler command for cgo"
    FC: "Fortran compiler command for cgo"
    GCCGO: "gccgo compiler executable"
    GO111MODULE: "Module-aware mode control (on, off, auto)"
    GO386: "x86 floating-point instruction set (sse2, softfloat)"
    GOAMD64: "x86-64 microarchitecture level (v1, v2, v3, v4)"
    GOARCH: "Target architecture for compilation"
    GOARM: "ARM architecture version and float support (5, 6, 7)"
    GOARM64: "ARM64 architecture version and extensions (v8.0..v9.5)"
    GOAUTH: "Authentication mechanism for private modules (Go 1.24+)"
    GOBIN: "Directory where go install places binaries"
    GOCACHE: "Directory for cached build artifacts"
    GOCACHEPROG: "Subprocess command implementing build cache protocol (Go 1.24+)"
    GODEBUG: "Runtime and compiler debug settings"
    GOENV: "Location of the Go environment configuration file"
    GOEXE: "Executable file name suffix (.exe on Windows)"
    GOEXPERIMENT: "Comma-separated experimental toolchain features"
    GOFIPS140: "FIPS 140-3 cryptographic module mode or version (Go 1.24+)"
    GOFLAGS: "Space-separated default command-line flags for go commands"
    GOGCCFLAGS: "Space-separated arguments supplied to CC"
    GOHOSTARCH: "Architecture of the Go host toolchain binaries"
    GOHOSTOS: "Operating system of the Go host toolchain binaries"
    GOINSECURE: "Comma-separated glob patterns of insecure module prefixes"
    GOMIPS: "MIPS floating-point mode (hardfloat, softfloat)"
    GOMIPS64: "MIPS64 floating-point mode (hardfloat, softfloat)"
    GOMOD: "Absolute path to the main module go.mod file"
    GOMODCACHE: "Directory where downloaded modules are cached"
    GONOPROXY: "Comma-separated glob patterns bypassing module proxy"
    GONOSUMDB: "Comma-separated glob patterns bypassing checksum database"
    GOOS: "Target operating system for compilation"
    GOPATH: "Workspace root directory for legacy GOPATH and module cache"
    GOPPC64: "PowerPC 64-bit ISA level (power8, power9, power10)"
    GOPRIVATE: "Comma-separated glob patterns of private modules"
    GOPROXY: "URL list of Go module proxies"
    GORISCV64: "RISC-V 64-bit user-mode profile (rva20u64, rva22u64, rva23u64)"
    GOROOT: "Root directory of the Go installation"
    GOSUMDB: "Checksum database name and optional public key or URL"
    GOTELEMETRY: "Current telemetry mode"
    GOTMPDIR: "Directory for temporary build sources, packages, and binaries"
    GOTOOLCHAIN: "Go toolchain selection policy (local, auto, go1.24.0+auto)"
    GOTOOLDIR: "Directory where go tool binaries are installed"
    GOVCS: "Version control commands allowed per module path"
    GOVERSION: "Version string of the installed Go tree"
    GOWASM: "Comma-separated WebAssembly features (satconv, signext)"
    GOWORK: "Path to active go.work file, or off"
    GO_EXTLINK_ENABLED: "Whether external linker may be used for cgo"
    PKG_CONFIG: "Path to pkg-config tool"
}

# Build modes accepted by `-buildmode`.
const GO_BUILDMODES = {
    archive: "Build non-main packages into .a files"
    c-archive: "Build main package into a C archive file and header"
    c-shared: "Build main package into a C shared library"
    default: "Build main packages into executables and others into .a files"
    shared: "Combine non-main packages into a single shared library"
    exe: "Build main packages into executables"
    pie: "Build main packages into position-independent executables"
    plugin: "Build main packages into a Go plugin"
}

# Module download modes accepted by `-mod`.
const GO_MOD_MODES = {
    readonly: "Reject implicit updates to go.mod and ignore vendor"
    vendor: "Load dependencies from vendor directory"
    mod: "Ignore vendor directory and update go.mod automatically"
}

# Coverage analysis modes accepted by `-covermode`.
const GO_COVERMODES = {
    set: "Record whether each statement runs"
    count: "Count how many times each statement runs"
    atomic: "Thread-safe atomic execution counts"
}

# Compiler backends accepted by `-compiler`.
const GO_COMPILERS = {
    gc: "Standard Go compiler (cmd/compile)"
    gccgo: "GCC frontend for Go"
}

# VCS stamping modes accepted by `-buildvcs`.
const GO_BUILDVCS = {
    "true": "Always stamp VCS metadata into binaries"
    "false": "Never stamp VCS metadata into binaries"
    auto: "Stamp VCS metadata when repository is present"
}

# Profile-guided optimization presets accepted by `-pgo`.
const GO_PGO = {
    auto: "Use default.pgo in main package directory when present"
    off: "Disable profile-guided optimization"
}

# Common Go build constraint tags for `-tags`.
const GO_COMMON_TAGS = {
    cgo: "Enable cgo code paths"
    netgo: "Use pure-Go net package resolver"
    osusergo: "Use pure-Go os/user lookup"
    timetzdata: "Embed timezone database in binary"
    purego: "Prefer pure-Go implementation without assembly or cgo"
    integration: "Include integration tests"
    e2e: "Include end-to-end tests"
    race: "Race detector active"
    unix: "Any Unix-like platform"
}

# Module version query suffixes for `pkg@version`.
const GO_VERSIONS = {
    latest: "Latest tagged release or pre-release"
    upgrade: "Upgrade to newest compatible version"
    patch: "Upgrade to newest patch release"
    none: "Remove dependency from go.mod"
    main: "Latest commit on main branch"
    master: "Latest commit on master branch"
}

# Upgrade policies for `go get -u[=...]`.
const GO_GET_U = {
    patch: "Update dependencies to newer patch releases"
}

# Test shuffle policies for `go test -shuffle`.
const GO_SHUFFLE = {
    off: "Execute tests in deterministic source order"
    on: "Randomize test execution order with clock seed"
}

# Telemetry modes for `go telemetry`.
const GO_TELEMETRY_MODES = {
    off: "Disable all telemetry collection and uploading"
    local: "Collect local telemetry counters without uploading"
    on: "Collect local counters and upload approved reports"
    status: "Print the current telemetry mode"
}

# Package JSON fields selectable in `go list -json=...`.
const GO_LIST_FIELDS = {
    Dir: "Directory containing package sources"
    ImportPath: "Import path of package in dir"
    Name: "Package name"
    Doc: "Package documentation synopsis"
    Target: "Install path"
    Root: "Go root or Go path dir containing this package"
    Module: "Information about package's containing module"
    GoFiles: "List of .go source files"
    CgoFiles: "List of .go source files importing C"
    TestGoFiles: "List of _test.go files in package"
    XTestGoFiles: "List of external _test.go files"
    Imports: "Import paths used by this package"
    Deps: "All transitively imported dependencies"
    Error: "Error loading package, if any"
    Stale: "Whether go install would rebuild the package"
}

# Standard Go vet analyzers for `go vet` and `go test -vet`.
const GO_VET_ANALYZERS = {
    off: "Disable all vet checks during go test"
    all: "Run all available vet analyzers"
    appends: "Check for missing values after append"
    asmdecl: "Report mismatches between assembly files and Go declarations"
    assign: "Check for useless assignments"
    atomic: "Check for common mistakes using sync/atomic"
    bools: "Check for common mistakes involving boolean operators"
    buildtag: "Check //go:build and // +build directives"
    cgocall: "Detect violations of the cgo pointer passing rules"
    composites: "Check for unkeyed composite literals"
    copylocks: "Check for locks erroneously passed by value"
    defers: "Report common mistakes in defer statements"
    directive: "Check Go toolchain directives such as //go:debug"
    errorsas: "Report passing non-pointer or non-error values to errors.As"
    framepointer: "Report assembly that clobbers the frame pointer"
    hostport: "Check format of addresses passed to net.Dial"
    httpmux: "Report using Go 1.22 enhanced ServeMux patterns with older Go versions"
    httpresponse: "Check for mistakes using HTTP responses"
    ifaceassert: "Detect impossible interface-to-interface type assertions"
    loopclosure: "Check references to loop variables from nested functions"
    lostcancel: "Check cancel func returned by context.WithCancel is called"
    nilfunc: "Check for useless comparisons between functions and nil"
    printf: "Check consistency of Printf format strings and arguments"
    shift: "Check for shifts that equal or exceed the width of the integer"
    sigchanyzer: "Check for unbuffered channel of os.Signal"
    slog: "Check for invalid structured logging calls"
    stdmethods: "Check signature of methods of well-known interfaces"
    stdversion: "Report uses of too-new standard library symbols"
    stringintconv: "Check for string(int) conversions"
    structtag: "Check that struct field tags conform to reflect.StructTag.Get"
    testinggoroutine: "Report calls to (*testing.T).Fatal from goroutines started by a test"
    tests: "Check for common mistaken usages of tests and examples"
    timeformat: "Check for calls of (time.Time).Format or time.Parse with 2006-02-01"
    unmarshal: "Report passing non-pointer or non-interface values to unmarshal"
    unreachable: "Check for unreachable code"
    unsafeptr: "Check for invalid conversions of uintptr to unsafe.Pointer"
    unusedresult: "Check for unused results of calls to pure functions"
    waitgroup: "Check for misuses of sync.WaitGroup.Add"
}

# Standard Go toolchain commands under `go tool`.
const GO_STD_TOOLS = {
    addr2line: "Translate addresses to file and line numbers"
    asm: "Go assembler"
    buildid: "Display or update Go build ID in an object or binary"
    cgo: "Generate C bindings for Go packages importing C"
    compile: "Go compiler producing object files"
    covdata: "Manipulate and report Go coverage data files"
    cover: "Analyze coverage profiles"
    dist: "Bootstrap, build, and test the Go distribution"
    distpack: "Package Go distribution archives"
    doc: "Show documentation for package or symbol"
    fix: "Update Go packages to newer APIs"
    link: "Go linker"
    nm: "List symbols defined or used by an object file or executable"
    objdump: "Disassemble object files and executables"
    pack: "Read and write Go .a archive files"
    pprof: "Analyze and visualize profiling data"
    preprofile: "Preprocess pprof profile for PGO"
    test2json: "Convert go test output to machine-readable JSON"
    trace: "View and analyze execution trace files"
    vet: "Run static analysis checks on Go packages"
}

# Help commands and additional help topics from Go 1.24 `alldocs.go`.
const GO_HELP_TOPICS = {
    bug: "Start a bug report"
    build: "Compile packages and dependencies"
    clean: "Remove object files and cached files"
    doc: "Show documentation for package or symbol"
    env: "Print Go environment information"
    fix: "Update packages to use new APIs"
    fmt: "Gofmt (reformat) package sources"
    generate: "Generate Go files by processing source"
    get: "Add dependencies to current module and install them"
    install: "Compile and install packages and dependencies"
    list: "List packages or modules"
    mod: "Module maintenance"
    work: "Workspace maintenance"
    run: "Compile and run Go program"
    telemetry: "Manage telemetry data and settings"
    test: "Test packages"
    tool: "Run specified go tool"
    version: "Print Go version"
    vet: "Report likely mistakes in packages"
    buildconstraint: "Build constraints (//go:build)"
    buildjson: "Build -json encoding"
    buildmode: "Build modes"
    c: "Calling between Go and C"
    cache: "Build and test caching"
    environment: "Environment variables"
    filetype: "File types"
    goauth: "GOAUTH environment variable"
    "go.mod": "The go.mod file"
    gopath: "GOPATH environment variable"
    goproxy: "Module proxy protocol"
    importpath: "Import path syntax"
    modules: "Modules, module versions, and more"
    module-auth: "Module authentication using go.sum"
    packages: "Package lists and patterns"
    private: "Configuration for downloading non-public code"
    testflag: "Testing flags"
    testfunc: "Testing functions"
    vcs: "Controlling version control with GOVCS"
}

# Subtopics for `go help mod ...` and `go help work ...`.
const GO_HELP_SUBTOPICS = {
    download: "Download modules to local cache"
    edit: "Edit go.mod or go.work from tools or scripts"
    graph: "Print module requirement graph"
    init: "Initialize new module or workspace"
    sync: "Sync workspace build list to modules"
    tidy: "Add missing and remove unused modules"
    use: "Add modules to workspace file"
    vendor: "Make vendored copy of dependencies"
    verify: "Verify dependencies have expected content"
    why: "Explain why packages or modules are needed"
}

# Locate an ancestor file (`go.mod` or `go.work`) walking upward from PWD.
def go-find-up [filename: string]: nothing -> string {
    mut dir = $env.PWD
    loop {
        let candidate = ($dir | path join $filename)
        if ($candidate | path exists) {
            return $candidate
        }
        let parent = ($dir | path dirname)
        if $parent == $dir {
            return ""
        }
        $dir = $parent
    }
    ""
}

# Module dependencies parsed from `go.mod` (`require` and `replace` directives).
@refresh 5sec
export def go-mod-deps []: nothing -> table<value: string, description: string> {
    let gomod = (go-find-up "go.mod")
    if ($gomod | is-empty) { return [] }
    let raw = (try { open --raw $gomod } catch { return [] })
    mut rows = []
    mut mode = ""
    for line in ($raw | lines) {
        let clean = ($line | split row "//" | first | str trim)
        if ($clean | is-empty) { continue }
        if $clean == ")" {
            $mode = ""
            continue
        }
        if ($clean | str starts-with "require (") {
            $mode = "require"
            continue
        }
        if ($clean | str starts-with "replace (") {
            $mode = "replace"
            continue
        }
        if ($clean | str starts-with "module ") {
            let m = ($clean | str replace "module " "" | str trim | str trim --char '"')
            $rows = ($rows | append {value: $m, description: "Current Go module"})
        } else if ($clean | str starts-with "require ") {
            let parts = ($clean | str replace "require " "" | str trim | split row -r '\s+')
            if ($parts | length) >= 2 {
                $rows = ($rows | append {value: $parts.0, description: $"go.mod require ($parts.1)"})
            }
        } else if ($clean | str starts-with "replace ") {
            let parts = ($clean | str replace "replace " "" | str trim | split row -r '\s+')
            if ($parts | length) >= 1 {
                $rows = ($rows | append {value: $parts.0, description: "go.mod replace target"})
            }
        } else if $mode == "require" {
            let parts = ($clean | split row -r '\s+')
            if ($parts | length) >= 2 {
                $rows = ($rows | append {value: $parts.0, description: $"go.mod require ($parts.1)"})
            }
        } else if $mode == "replace" {
            let parts = ($clean | split row -r '\s+')
            if ($parts | length) >= 1 {
                $rows = ($rows | append {value: $parts.0, description: "go.mod replace target"})
            }
        }
    }
    $rows | uniq-by value
}

# Go 1.24 `tool` directives parsed from `go.mod`, merged with standard `go tool` tools.
@refresh 5sec
export def go-tools []: nothing -> table<value: string, description: string> {
    mut rows = ($GO_STD_TOOLS | transpose value description)
    let gomod = (go-find-up "go.mod")
    if ($gomod | is-not-empty) {
        let raw = (try { open --raw $gomod } catch { "" })
        mut in_tool = false
        for line in ($raw | lines) {
            let clean = ($line | split row "//" | first | str trim)
            if ($clean | is-empty) { continue }
            if $clean == ")" {
                $in_tool = false
                continue
            }
            if ($clean | str starts-with "tool (") {
                $in_tool = true
                continue
            }
            if ($clean | str starts-with "tool ") {
                let pkg = ($clean | str replace "tool " "" | str trim | str trim --char '"')
                if ($pkg | is-not-empty) {
                    $rows = ($rows | append {value: $pkg, description: "go.mod tool directive"})
                    let short = ($pkg | path basename)
                    if $short != $pkg {
                        $rows = ($rows | append {value: $short, description: $"go.mod tool (($pkg))"})
                    }
                }
            } else if $in_tool {
                let pkg = ($clean | split row -r '\s+' | first | default "" | str trim --char '"')
                if ($pkg | is-not-empty) {
                    $rows = ($rows | append {value: $pkg, description: "go.mod tool directive"})
                    let short = ($pkg | path basename)
                    if $short != $pkg {
                        $rows = ($rows | append {value: $short, description: $"go.mod tool (($pkg))"})
                    }
                }
            }
        }
    }
    $rows | uniq-by value
}

# Go 1.24 `tool` directives declared in `go.mod` only (for `-droptool`).
@refresh 5sec
export def go-mod-tools []: nothing -> table<value: string, description: string> {
    go-tools | where description =~ '^go\.mod tool'
}

# Workspace module directories parsed from `go.work` `use` directives.
@refresh 5sec
export def go-work-dirs []: nothing -> table<value: string, description: string> {
    let gowork = (go-find-up "go.work")
    if ($gowork | is-empty) { return [] }
    let raw = (try { open --raw $gowork } catch { return [] })
    mut rows = []
    mut in_use = false
    for line in ($raw | lines) {
        let clean = ($line | split row "//" | first | str trim)
        if ($clean | is-empty) { continue }
        if $clean == ")" {
            $in_use = false
            continue
        }
        if ($clean | str starts-with "use (") {
            $in_use = true
            continue
        }
        if ($clean | str starts-with "use ") {
            let d = ($clean | str replace "use " "" | str trim | str trim --char '"')
            if ($d | is-not-empty) {
                $rows = ($rows | append {value: $d, description: "go.work module directory"})
            }
        } else if $in_use {
            let d = ($clean | str trim --char '"')
            if ($d | is-not-empty) {
                $rows = ($rows | append {value: $d, description: "go.work module directory"})
            }
        }
    }
    $rows | uniq-by value
}

# Package patterns, local `./...` directories, workspace modules, and `go.mod` packages.
@refresh 5sec
export def go-packages []: nothing -> table<value: string, description: string> {
    mut rows = [
        {value: "./...", description: "All packages in current directory tree"}
        {value: ".", description: "Package in current directory"}
        {value: "all", description: "All packages in main module(s) and dependencies"}
        {value: "std", description: "All packages in the Go standard library"}
        {value: "cmd", description: "Go repository commands and internal libraries"}
        {value: "tool", description: "All tools defined by tool directives in go.mod (Go 1.24+)"}
    ]
    let subdirs = (try {
        %ls | where type == dir | get name
        | where {|d| not ($d | str starts-with ".") and $d != "vendor" and $d != "testdata" }
        | each {|d| {value: $"./($d)/...", description: $"Packages under ./($d)"} }
    } catch { [] })
    $rows = ($rows | append $subdirs)
    let work_dirs = (go-work-dirs | each {|w| {value: $"($w.value)/...", description: $w.description} })
    $rows = ($rows | append $work_dirs)
    $rows = ($rows | append (go-mod-deps))
    $rows | uniq-by value
}

# Build constraint tag preset or custom user build tag.
type go-tag = string@$GO_COMMON_TAGS | [custom: string]

# PGO profile preset (`auto`, `off`) or profile file path.
type go-pgo-val = string@$GO_PGO | [profile: path]

# Go package pattern or local `.go` file/directory path.
type go-pkg-arg = string@go-packages | [target: path]

# Module or package query with optional `@version` suffix.
type go-mod-spec = [pkg: string@go-packages ("@" version: string@$GO_VERSIONS)?] | [custom: string]

# `path@version` requirement argument for `go mod edit -require` / `-exclude`.
type go-require-spec = [mod: string@go-mod-deps "@" ver: string] | [spec: string]

# `old[@v]=new[@v]` replacement argument for `go mod edit -replace` / `go work edit -replace`.
type go-replace-spec = [old: string@go-mod-deps "=" new: string] | [spec: string]

# `KEY=VALUE` assignment for `go env -w`, with GOOS and GOARCH value completion.
type go-env-assign = ["GOOS=" os: string@$GO_OS] | ["GOARCH=" arch: string@$GO_ARCH] | [var: string@$GO_ENV_VARS "=" val: text]

# Field name for `go list -json=...`.
type go-list-field = string@$GO_LIST_FIELDS | [field: string]

# Analyzer name for `go test -vet=...`.
type go-vet-analyzer = string@$GO_VET_ANALYZERS | [analyzer: string]

# Shared Go 1.24 build flags (`go help build`).
type go-build-flags = (
    -C: directory@cwd                  # Change to dir before running the command
    -a[=]: bool                        # Force rebuilding of packages that are already up-to-date
    -n[=]: bool                        # Print the commands but do not run them
    -p: int                            # Number of programs that can be run in parallel
    -race[=]: bool                     # Enable data race detection
    -msan[=]: bool                     # Enable interoperation with memory sanitizer
    -asan[=]: bool                     # Enable interoperation with address sanitizer
    -cover[=]: bool                    # Enable code coverage analysis
    -covermode: string@$GO_COVERMODES  # Set the mode for coverage analysis
    -coverpkg: list<string>            # Apply coverage analysis to comma-separated package patterns
    -v[=]: bool                        # Print the names of packages as they are compiled
    -work[=]: bool                     # Print temporary work directory name and keep it upon exit
    -x[=]: bool                        # Print the commands as they are executed
    -asmflags*: string                 # Arguments to pass on each go tool asm invocation
    -buildmode: string@$GO_BUILDMODES  # Build mode to use
    -buildvcs: string@$GO_BUILDVCS     # Whether to stamp binaries with version control information
    -compiler: string@$GO_COMPILERS    # Name of compiler to use (gc or gccgo)
    -gccgoflags*: string               # Arguments to pass on each gccgo compiler/linker invocation
    -gcflags*: string                  # Arguments to pass on each go tool compile invocation
    -installsuffix: string             # Suffix to use in the directory of package installation
    -json[=]: bool                     # Emit build output in JSON format
    -ldflags*: string                  # Arguments to pass on each go tool link invocation
    -linkshared[=]: bool               # Build code that will be linked against shared libraries
    -mod: string@$GO_MOD_MODES         # Module download mode to use (readonly, vendor, or mod)
    -modcacherw[=]: bool               # Leave newly-created directories in module cache read-write
    -modfile: path                     # Read and possibly write an alternate go.mod file
    -overlay: path                     # Read a JSON config file that provides an overlay for build operations
    -pgo: go-pgo-val                   # File path of profile for profile-guided optimization, auto, or off
    -pkgdir: directory                 # Install and load all packages from dir instead of usual locations
    -tags: list<go-tag>                # Comma-separated list of additional build tags to consider satisfied
    -trimpath[=]: bool                 # Remove all file system paths from the resulting executable
    -toolexec: string                  # Program to use to invoke toolchain programs like vet and asm
)

# Go is a tool for managing Go source code.
export extern go [
    (-h | -help | --help)?             # Show usage help
]

# Start a bug report in the default browser.
export extern "go bug" []

# Compile packages and dependencies.
@example "Compile a 'package main' file (output will be the filename without extension)" "go build <path_to_main_go>"
@example "Compile, specifying the output filename" "go build -o <path_to_binary> <path_to_source_go>"
@example "Compile a package" "go build -o <path_to_binary> <path_to_package>"
@example "Compile a main package into an executable, enabling data race detection" "go build -race -o <path_to_executable> <path_to_main_package>"
@example "Compile a source file into a named executable" "go build -o <executable> <file>.go"
@example "Building an Executable" "go build -o=/tmp/foo . # Compile the package in the current directory"
@example "Building an Executable" "go build -o=/tmp/foo ./cmd/foo # Compile the package in the ./cmd/foo directory"
@example "Build cache" "go build -a -o=/tmp/foo . # Force all packages to be rebuilt"
@example "Using Compiler and Linker Flags" 'go build -gcflags="-m -m" -o=/tmp/foo . # print optimization decisions'
@example "Using Compiler and Linker Flags" 'go build -gcflags="all=-m" -o=/tmp/foo . # optimization decisions for dependencies too'
@example "Using Compiler and Linker Flags" 'go build -gcflags="all=-N -l" -o=/tmp/foo . # disable optimizations and inlining'
@example "Using Compiler and Linker Flags" 'go build -ldflags="-X main.version=1.2.3" -o=/tmp/foo . # add a version number'
@example "Using Compiler and Linker Flags" 'go build -ldflags="-s -w" -o=/tmp/foo . # strip debug information from the binary'
@example "Checking for Race Conditions" "go build -race -o=/tmp/foo . # not for production"
export extern "go build" [
    ...packages: go-pkg-arg            # Packages or .go files to compile
    -o: path                           # Force build to write the resulting executable or object to output
    ...go-build-flags
]

# Remove object files and cached files.
@example "Print the remove commands instead of actually removing anything" "go clean -n"
@example "Delete the build cache" "go clean -cache"
@example "Delete all cached test results" "go clean -testcache"
@example "Delete the module cache" "go clean -modcache"
@example "Build cache" "go clean -cache # Remove everything from the build cache"
export extern "go clean" [
    ...packages: go-pkg-arg            # Packages to clean
    -i[=]: bool                        # Remove corresponding installed archive or binary
    -r[=]: bool                        # Apply recursively to all dependencies of the packages
    -cache[=]: bool                    # Remove the entire go build cache
    -testcache[=]: bool                # Expire all test results in the go build cache
    -modcache[=]: bool                 # Remove the entire module download cache
    -fuzzcache[=]: bool                # Remove files stored in the go build cache for fuzz testing
    ...go-build-flags
]

# Show documentation for package or symbol.
@example "Show package documentation and exported symbols" "go doc <encoding_json>"
@example "Show also documentation of symbols" "go doc -all <encoding_json>"
@example "Show also sources" "go doc -all -src <encoding_json>"
@example "Show a specific symbol" "go doc -all -src <encoding_json_Number>"
@example "View simplified documentation for the strings package" "go doc strings"
@example "View full documentation for the strings package" "go doc -all strings"
@example "View documentation for the strings.Replace function" "go doc strings.Replace"
@example "View documentation for the database/sql.DB type" "go doc sql.DB"
@example "View documentation for the database/sql.DB.Query method" "go doc sql.DB.Query"
@example "View the source code for the strings.Replace function" "go doc -src strings.Replace"
export extern "go doc" [
    ...query: go-pkg-arg               # Package, symbol, or method/field to document
    -C: directory@cwd                  # Change to dir before running the command
    -all[=]: bool                      # Show all documentation for the package
    -c[=]: bool                        # Respect case when matching symbols
    -cmd[=]: bool                      # Treat a command (package main) like a regular package
    -http[=]: bool                     # Serve HTML docs over HTTP and open in browser
    -short[=]: bool                    # One-line representation for each symbol
    -src[=]: bool                      # Show the full source code for the symbol
    -u[=]: bool                        # Show documentation for unexported as well as exported symbols
]

# Print Go environment information or modify user defaults.
@example "Show a specific environment variable" "go env <GOPATH>"
@example "Set an environment variable to a value" "go env -w <GOBIN>=<path_to_directory>"
@example "Reset an environment variable's value" "go env -u <GOBIN>"
@example "Build cache" "go env GOCACHE # Check where your build cache is"
@example "Viewing Environment Information" "go env # List all environment variables."
@example "Viewing Environment Information" "go env -w GOPATH=/foo/bar # Set GOPATH environment variable to /foo/bar"
export extern "go env" [
    ...vars: string@$GO_ENV_VARS       # Environment variables to print
    -C: directory@cwd                  # Change to dir before running the command
    -json[=]: bool                     # Print the environment in JSON format
    -changed[=]: bool                  # Print only settings whose effective value differs from default
    -u*: string@$GO_ENV_VARS           # Unset default setting for named environment variables
    -w*: go-env-assign                 # Change default setting of environment variable (NAME=VALUE)
]

# Update packages to use new APIs.
@example "Update packages to use new APIs" "go fix <packages>"
@example "Upgrading the code to a New Go Release" "go fix ./..."
export extern "go fix" [
    ...packages: go-pkg-arg            # Packages to update
    -fix: list<string>                 # Comma-separated list of fixes to run
    ...go-build-flags
]

# Reformat package sources with gofmt.
@example "Format a specific Go package in your import path (`$GOPATH/src`)" "go fmt <path_to_package>"
@example "Format the package in the current directory and all subdirectories (note the `...`)" "go fmt <value>"
@example "Print what format commands would've been run, without modifying anything" "go fmt -n"
@example "Print which format commands are run as they are run" "go fmt -x"
export extern "go fmt" [
    ...packages: go-pkg-arg            # Packages to format
    -C: directory@cwd                  # Change to dir before running the command
    -n[=]: bool                        # Print commands that would be executed
    -x[=]: bool                        # Print commands as they are executed
    -mod: string@$GO_MOD_MODES         # Module download mode (readonly or vendor)
    -modfile: path                     # Alternate go.mod file to read
]

# Generate Go files by processing `//go:generate` directives in source.
export extern "go generate" [
    ...packages: go-pkg-arg            # Files or packages to scan for directives
    -run: string                       # Regular expression selecting directives whose full text matches
    -skip: string                      # Regular expression suppressing directives whose full text matches
    ...go-build-flags
]

# Add dependencies to current module and install them.
@example "Add a specified package to `go.mod` in module-mode or install the package in GOPATH-mode" "go get <example_com_pkg>"
@example "Modify the package with a given version in module-aware mode" "go get <example_com_pkg>@<v1_2_3>"
@example "Remove a specified package" "go get <example_com_pkg>@<none>"
@example "Update a package to its latest release" "go get -u example.com/pkg"
@example "Update direct and indirect dependencies" "go get -u ./..."
@example "Update direct, indirect, and test dependencies" "go get -u -t ./..."
@example "Download and install a package, specified by its import path" "go get <path_to_package>"
@example "Download and install a package, specified by its import path" "go get package_path"
@example "Fetch dependencies" "go get github.com/foo/bar@v1.2.3"
@example "Fetch dependencies" "go get github.com/foo/bar@8e1b8d3"
@example "Upgrade the dependency" "go get -u github.com/foo/bar"
@example "Comparing changes between benchmarks" "go get golang.org/x/tools/cmd/benchcmp@latest # Install the compare tool."
export extern "go get" [
    ...packages: go-mod-spec           # Package or module queries (pkg@version)
    -t[=]: bool                        # Consider modules needed to build tests of specified packages
    -u[=]: string@$GO_GET_U            # Update modules providing dependencies (or -u=patch)
    -tool[=]: bool                     # Add or remove a go.mod tool directive for requested packages (Go 1.24+)
    ...go-build-flags
]

# Show help for a command or help topic.
export extern "go help" [
    topic?: string@$GO_HELP_TOPICS     # Command or topic to display help for
    subtopic?: string@$GO_HELP_SUBTOPICS  # Subcommand (e.g. under mod or work)
]

# Compile and install packages and dependencies.
@example "Compile and install a specific local package" "go install <path_to_package>"
@example "Install the latest version of a program, ignoring `go.mod` in the current directory" "go install <golang_org_x_tools_gopls>@<latest>"
@example "Install a program at the version selected by `go.mod` in the current directory" "go install <golang_org_x_tools_gopls>"
export extern "go install" [
    ...packages: go-mod-spec           # Packages or pkg@version executables to install
    ...go-build-flags
]

# List packages or modules.
@example "List packages" "go list ./..."
@example "List standard packages" "go list std"
@example "List packages in JSON format" "go list -json time net/http"
@example "List module dependencies and available updates" "go list -m -u all"
@example "Show all the dependencies of the module" "go list -m all"
export extern "go list" [
    ...packages: go-pkg-arg            # Packages or modules to list
    -f: string                         # Alternate Go text/template format for the list
    -json[=]: list<go-list-field>      # Print data in JSON format (optionally limited to comma-separated fields)
    -m[=]: bool                        # List modules instead of packages
    -u[=]: bool                        # Add information about available upgrades (with -m)
    -versions[=]: bool                 # Set Module's Versions list to all known versions (with -m)
    -retracted[=]: bool                # Report information about retracted module versions (with -m)
    -compiled[=]: bool                 # Set CompiledGoFiles to the Go source files presented to compiler
    -deps[=]: bool                     # Iterate over not just named packages but also all their dependencies
    -e[=]: bool                        # Process erroneous packages instead of failing immediately
    -export[=]: bool                   # Set Export field to file containing up-to-date export information
    -find[=]: bool                     # Identify named packages without resolving dependencies
    -test[=]: bool                     # Report test binaries for named packages as well
    -C: directory@cwd                  # Change to dir before running the command
    -a[=]: bool                        # Force rebuilding of packages
    -n[=]: bool                        # Print commands without running them
    -p: int                            # Number of parallel builds
    -race[=]: bool                     # Enable data race detection
    -msan[=]: bool                     # Enable memory sanitizer
    -asan[=]: bool                     # Enable address sanitizer
    -cover[=]: bool                    # Enable coverage analysis
    -covermode: string@$GO_COVERMODES  # Set coverage mode
    -coverpkg: list<string>            # Comma-separated coverage target patterns
    -v[=]: bool                        # Verbose package output
    -work[=]: bool                     # Keep temporary work directory
    -x[=]: bool                        # Print commands as executed
    -asmflags*: string                 # Flags for go tool asm
    -buildmode: string@$GO_BUILDMODES  # Build mode
    -buildvcs: string@$GO_BUILDVCS     # VCS metadata stamping policy
    -compiler: string@$GO_COMPILERS    # Compiler backend
    -gccgoflags*: string               # Flags for gccgo
    -gcflags*: string                  # Flags for go tool compile
    -installsuffix: string             # Package installation directory suffix
    -ldflags*: string                  # Flags for go tool link
    -linkshared[=]: bool               # Link against shared libraries
    -mod: string@$GO_MOD_MODES         # Module download mode
    -modcacherw[=]: bool               # Leave module cache read-write
    -modfile: path                     # Alternate go.mod file
    -overlay: path                     # JSON build overlay file
    -pgo: go-pgo-val                   # Profile-guided optimization file or mode
    -pkgdir: directory                 # Custom package installation directory
    -tags: list<go-tag>                # Comma-separated build tags
    -trimpath[=]: bool                 # Strip file system paths
    -toolexec: string                  # Wrapper program for toolchain commands
]

# Module maintenance commands.
export extern "go mod" []

# Download modules to local cache.
export extern "go mod download" [
    ...modules: go-mod-spec            # Modules or module patterns to download
    -C: directory@cwd                  # Change to dir before running the command
    -json[=]: bool                     # Print sequence of JSON objects describing downloaded modules
    -reuse: path                       # File containing previous JSON output from go mod download -json
    -x[=]: bool                        # Print commands download executes
]

# Edit go.mod from tools or scripts.
export extern "go mod edit" [
    gomod?: path                       # Path to go.mod file (defaults to current module's go.mod)
    -C: directory@cwd                  # Change to dir before running the command
    -fmt[=]: bool                      # Reformat the go.mod file without making other changes
    -module: string                    # Change the module's path
    -go: string                        # Set the expected Go language version
    -toolchain: string                 # Set the Go toolchain line
    -require*: go-require-spec         # Add a requirement on the given module path and version (path@version)
    -droprequire*: string@go-mod-deps | string  # Drop a requirement on the given module path
    -exclude*: go-require-spec         # Add an exclusion for the given module path and version (path@version)
    -dropexclude*: string@go-mod-deps | string  # Drop an exclusion for the given module path and version
    -replace*: go-replace-spec         # Add a module replacement (old[@v]=new[@v])
    -dropreplace*: string@go-mod-deps | string  # Drop a replacement of the given module path and version
    -retract*: string                  # Add a retraction for version or [low,high] interval
    -dropretract*: string              # Drop a retraction for version or [low,high] interval
    -tool*: string                     # Add a tool directive for the given package path (Go 1.24+)
    -droptool*: string@go-mod-tools | string  # Drop a tool directive for the given package path (Go 1.24+)
    -godebug*: [key: string "=" val: text]  # Add a godebug key=value directive
    -dropgodebug*: string              # Drop any existing godebug lines with the given key
    (
        -print[=]: bool                # Print final go.mod in text format instead of writing back to disk
        | -json[=]: bool               # Print final go.mod in JSON format instead of writing back to disk
    )?
]

# Print module requirement graph.
export extern "go mod graph" [
    -C: directory@cwd                  # Change to dir before running the command
    -go: string                        # Report the module graph as loaded by the given Go version
    -x[=]: bool                        # Print commands graph executes
]

# Initialize new module in current directory.
@example "Initialize new module in current directory" "go mod init <module_name>"
export extern "go mod init" [
    module_path?: string               # Module import path for the new go.mod
    -C: directory@cwd                  # Change to dir before running the command
]

# Add missing and remove unused modules.
export extern "go mod tidy" [
    -C: directory@cwd                  # Change to dir before running the command
    -e[=]: bool                        # Attempt to proceed despite errors encountered while loading packages
    -v[=]: bool                        # Print information about removed modules to stderr
    -x[=]: bool                        # Print commands tidy executes
    -diff[=]: bool                     # Do not modify files; print necessary changes as a unified diff
    -go: string                        # Update the go directive in go.mod to the given version
    -compat: string                    # Preserve additional checksums needed by the given Go version
]

# Make vendored copy of dependencies.
export extern "go mod vendor" [
    -C: directory@cwd                  # Change to dir before running the command
    -e[=]: bool                        # Attempt to proceed despite errors encountered while loading packages
    -v[=]: bool                        # Print names of vendored modules and packages to stderr
    -o: directory                      # Create the vendor directory at the given path instead of ./vendor
]

# Verify dependencies have expected content.
export extern "go mod verify" [
    -C: directory@cwd                  # Change to dir before running the command
]

# Explain why packages or modules are needed.
@example "Sho why is that a dependency?" "go mod why -m golang.org/x/sys"
export extern "go mod why" [
    ...packages: go-pkg-arg            # Packages or modules to explain
    -C: directory@cwd                  # Change to dir before running the command
    -m[=]: bool                        # Treat arguments as a list of modules rather than packages
    -vendor[=]: bool                   # Ignore tests of dependencies outside the main module
]

# Workspace maintenance commands.
export extern "go work" []

# Edit go.work from tools or scripts.
export extern "go work edit" [
    gowork?: path                      # Path to go.work file (defaults to active go.work)
    -C: directory@cwd                  # Change to dir before running the command
    -fmt[=]: bool                      # Reformat the go.work file without making other changes
    -use*: directory                   # Add a use directive for the given module directory
    -dropuse*: string@go-work-dirs | directory  # Drop a use directive for the given module directory
    -replace*: go-replace-spec         # Add a replacement (old[@v]=new[@v])
    -dropreplace*: string@go-mod-deps | string  # Drop a replacement of the given module path and version
    -go: string                        # Set the expected Go language version
    -toolchain: string                 # Set the Go toolchain line
    -godebug*: [key: string "=" val: text]  # Add a godebug key=value directive
    -dropgodebug*: string              # Drop any existing godebug lines with the given key
    (
        -print[=]: bool                # Print final go.work in text format instead of writing back to disk
        | -json[=]: bool               # Print final go.work in JSON format instead of writing back to disk
    )?
]

# Initialize workspace file (`go.work`).
export extern "go work init" [
    ...moddirs: directory              # Module directories to include in the new go.work
    -C: directory@cwd                  # Change to dir before running the command
]

# Sync workspace build list back to workspace modules.
export extern "go work sync" [
    -C: directory@cwd                  # Change to dir before running the command
]

# Add modules to workspace file.
export extern "go work use" [
    ...moddirs: directory              # Module directories to add to go.work
    -C: directory@cwd                  # Change to dir before running the command
    -r[=]: bool                        # Recursively search directories for go.mod files
]

# Make vendored copy of workspace dependencies.
export extern "go work vendor" [
    -C: directory@cwd                  # Change to dir before running the command
    -e[=]: bool                        # Attempt to proceed despite errors while loading packages
    -v[=]: bool                        # Print names of vendored modules and packages to stderr
    -o: directory                      # Create the vendor directory at the given path instead of ./vendor
]

# Compile and run Go program.
@options-first
@example "Run a Go file" "go run <path_to_file_go>"
@example "Run a main Go package" "go run <path_to_package>"
@example "Compile and run a source file (it has to contain a `main` package)" "go run <file>.go"
@example "Compile and run a source file (it has to contain a main package)" "go run file.go"
@example "Run the package in the current directory" "go run ."
@example "Run the package in the ./cmd/foo directory" "go run ./cmd/foo/"
export extern "go run" [
    package: go-pkg-arg                # Main Go package or .go source file to compile and run
    ...arguments: string               # Arguments passed directly to the compiled program
    -exec: string                      # Invoke binary using xprog runner
    ...go-build-flags
]

# Manage Go telemetry data and settings.
export extern "go telemetry" [
    mode?: string@$GO_TELEMETRY_MODES  # Telemetry mode to set (off, local, on) or status
]

# Test packages and benchmarks.
@example "Test the packages in the current directory and all subdirectories" "go test -v ./..."
@example "Test the package in the current directory and run all benchmarks" "go test -v -bench ."
@example "Test the package in the current directory and run all benchmarks for 50 seconds" "go test -v -bench . -benchtime 50s"
@example "Test the package with coverage analysis" "go test -cover"
@example "Run all tests in the current directory" "go test ."
@example "Run all tests in the current directory and sub-directories" "go test ./..."
@example "Run all tests in the ./foo/bar directory" "go test ./foo/bar"
@example "Testing with race detector" "go test -race ./..."
@example "Bypass the test cache when running tests" "go test -count=1 ./..."
@example "Run the test with the exact name TestFooBar" "go test -v -run=^TestFooBar$ ."
@example "Run tests whose names start with TestFoo" "go test -v -run=^TestFoo ."
@example "Run the Baz subtest of the TestFooBar test only" "go test -v -run=^TestFooBar$/^Baz$ ."
@example "Handy flag - skip long running tests" "go test -short ./..."
@example "Handy flag - don't run further tests after a failure" "go test -failfast ./..."
@example "Test all module dependencies" "go test all"
@example "Stress testing" "go test -run=^TestFooBar$ -count=500 ."
@example "Running and Comparing Benchmarks" "go test -bench=. ./... # Run all benchmarks and tests"
@example "Running and Comparing Benchmarks" "go test -run=^$ -bench=. ./... # Run all benchmarks (and no tests)"
@example "Running and Comparing Benchmarks" "go test -run=^$ -bench=^BenchmarkFoo$ ./... # Run only the BenchmarkFoo benchmark (and no tests)"
@example "Running and Comparing Benchmarks" "go test -bench=. -benchmem ./... # Forces the output of memory allocation statistics"
@example "Running and Comparing Benchmarks" "go test -bench=. -benchtime=5s ./... # Run each benchmark test for at least 5 seconds"
@example "Running and Comparing Benchmarks" "go test -bench=. -benchtime=500x ./... # Run each benchmark test for exactly 500 iterations"
@example "Running and Comparing Benchmarks" "go test -bench=. -count=3 ./... # Repeat each benchmark test 3 times over"
@example "Running and Comparing Benchmarks" "go test -bench=. -cpu=1,4,8 ./... # Run benchmarks with GOMAXPROCS set to 1, 4 and 8"
@example "Comparing changes between benchmarks" "go test -run=^$ -bench=. -benchmem ./... o> /tmp/old.txt # Measure benchmark before changes"
@example "Comparing changes between benchmarks" "go test -run=^$ -bench=. -benchmem ./... o> /tmp/new.txt # Measure benchmark after changes"
@example "Trace generation" "go test -run=^$ -bench=^BenchmarkFoo$ -trace=/tmp/trace.out ."
export extern "go test" [
    ...packages: go-pkg-arg            # Packages to test
    -c[=]: bool                        # Compile the test binary to pkg.test in current directory without running
    -exec: string                      # Run test binary using xprog
    -o: path                           # Compile the test binary to the named file
    -args: ...string                   # Pass remainder of the command line directly to the test binary
    -bench: string                     # Run only those benchmarks matching a regular expression
    -benchmem[=]: bool                 # Print memory allocation statistics for benchmarks
    -benchtime: string                 # Run enough iterations of each benchmark to take t (e.g. 1s or 100x)
    -blockprofile: path                # Write a goroutine blocking profile to the specified file
    -blockprofilerate: int             # Control detail in goroutine blocking profiles
    -count: int                        # Run each test, benchmark, and fuzz seed n times
    -coverprofile: path                # Write a coverage profile to the file after all tests pass
    -cpu: list<int>                    # Specify comma-separated GOMAXPROCS values for tests or benchmarks
    -cpuprofile: path                  # Write a CPU profile to the specified file before exiting
    -failfast[=]: bool                 # Do not start new tests after the first test failure
    -fullpath[=]: bool                 # Show full file names in the error messages
    -fuzz: string                      # Run the fuzz test matching the regular expression
    -fuzztime: string                  # Run enough iterations of the fuzz target during fuzzing (e.g. 30s or 1000x)
    -fuzzminimizetime: string          # Time or iterations spent minimizing a failing fuzz input
    -list: string                      # List tests, benchmarks, fuzz tests, or examples matching regexp
    -memprofile: path                  # Write an allocation profile to the file after all tests pass
    -memprofilerate: int               # Enable more precise memory profiles by setting runtime.MemProfileRate
    -mutexprofile: path                # Write a mutex contention profile to the specified file
    -mutexprofilefraction: int         # Sample 1 in n stack traces of goroutines holding a contended mutex
    -outputdir: directory              # Place output files from profiling in the specified directory
    -parallel: int                     # Allow parallel execution of up to n test functions
    -run: string                       # Run only those tests, examples, and fuzz seeds matching regexp
    -short[=]: bool                    # Tell long-running tests to shorten their run time
    -shuffle: int | string@$GO_SHUFFLE  # Randomize execution order of tests and benchmarks (off, on, or seed N)
    -skip: string                      # Do not run tests, examples, fuzz tests, or benchmarks matching regexp
    -timeout: string                   # Panic test binary if it runs longer than duration d (e.g. 10m, 0)
    -trace: path                       # Write an execution trace to the specified file before exiting
    -vet: list<go-vet-analyzer>        # Configure the invocation of go vet during go test (or off)
    ...go-build-flags
]

# Run specified Go toolchain or `go.mod` tool.
@options-first
@example "Run the go link tool" "go tool link <path_to_main_o>"
@example "Print the command that would be executed, but do not execute it (similar to `whereis`)" "go tool -n <command> <arguments>"
@example "View documentation for a specified tool" "go tool <command> --help"
@example "List all available cross-compilation targets" "go tool dist list"
@example "List available checks that can be run with go vet" "go tool vet help"
@example "View details and flags for a particular check" "go tool vet help <check_name>"
@example "Using Compiler and Linker Flags" "go tool compile -help # complete list of available compiler flags"
@example "Using Compiler and Linker Flags" "go tool link -help # list of available linker flags"
@example "Trace generation" "go tool trace /tmp/trace.out # Works only on Chrome / Chromium at the moment"
export extern "go tool" [
    tool?: string@go-tools | string    # Standard Go tool or go.mod tool directive to invoke
    ...args: string                    # Arguments passed to the invoked tool
    -C: directory@cwd                  # Change to dir before running the command
    -n[=]: bool                        # Print command that would be executed without running it
    ...go-build-flags
]

# Print Go version of the toolchain or compiled binaries.
@example "Display the Go version used to build a specific executable file" "go version <path_to_executable>"
export extern "go version" [
    ...files: path                     # Executables or directories to inspect for embedded Go build info
    -C: directory@cwd                  # Change to dir before running the command
    -m[=]: bool                        # Print each executable's embedded module version information
    -v[=]: bool                        # Report unrecognized files when scanning directories
    -json[=]: bool                     # Print build info in JSON format (with -m)
]

# Report likely mistakes in packages.
@example "Check the Go package in the specified path" "go vet <path_to_file_or_directory>"
@example "Display offending lines plus `n` lines of surrounding context" "go vet -c=<n>"
@example "Output analysis and errors in JSON format" "go vet -json"
export extern "go vet" [
    ...packages: go-pkg-arg            # Packages to analyze
    -vettool: path                     # Select a different analysis tool with alternative or additional checks
    -appends[=]: bool                  # Check for missing values after append
    -asmdecl[=]: bool                  # Check mismatches between assembly files and Go declarations
    -assign[=]: bool                   # Check for useless assignments
    -atomic[=]: bool                   # Check for common mistakes using sync/atomic
    -bools[=]: bool                    # Check for common mistakes involving boolean operators
    -buildtag[=]: bool                 # Check //go:build and // +build directives
    -cgocall[=]: bool                  # Detect violations of cgo pointer passing rules
    -composites[=]: bool               # Check for unkeyed composite literals
    -copylocks[=]: bool                # Check for locks erroneously passed by value
    -defers[=]: bool                   # Report common mistakes in defer statements
    -directive[=]: bool                # Check Go toolchain directives
    -errorsas[=]: bool                 # Report invalid second argument to errors.As
    -framepointer[=]: bool             # Report assembly that clobbers the frame pointer
    -hostport[=]: bool                 # Check format of addresses passed to net.Dial
    -httpmux[=]: bool                  # Report Go 1.22 ServeMux pattern compatibility issues
    -httpresponse[=]: bool             # Check for mistakes using HTTP responses
    -ifaceassert[=]: bool              # Detect impossible interface-to-interface assertions
    -loopclosure[=]: bool              # Check references to loop variables from nested functions
    -lostcancel[=]: bool               # Check context cancel function is called
    -nilfunc[=]: bool                  # Check for useless function comparisons with nil
    -printf[=]: bool                   # Check Printf format strings and arguments
    -shift[=]: bool                    # Check for shifts equal to or exceeding integer width
    -sigchanyzer[=]: bool              # Check for unbuffered os.Signal channels
    -slog[=]: bool                     # Check structured log/slog calls
    -stdmethods[=]: bool               # Check signatures of well-known interface methods
    -stdversion[=]: bool               # Report uses of too-new standard library symbols
    -stringintconv[=]: bool            # Check for string(int) conversions
    -structtag[=]: bool                # Check reflect.StructTag syntax
    -testinggoroutine[=]: bool         # Report t.Fatal calls from child goroutines
    -tests[=]: bool                    # Check mistaken test/example signatures
    -timeformat[=]: bool               # Check suspicious time.Format layouts
    -unmarshal[=]: bool                # Report non-pointer arguments to unmarshal
    -unreachable[=]: bool              # Check for unreachable code
    -unsafeptr[=]: bool                # Check invalid uintptr to unsafe.Pointer conversions
    -unusedresult[=]: bool             # Check unused results of pure functions
    -waitgroup[=]: bool                # Check for misuses of sync.WaitGroup.Add
    ...go-build-flags
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
# Some examples are from cheat.sheets (https://github.com/chubin/cheat.sheets), under the MIT license.
