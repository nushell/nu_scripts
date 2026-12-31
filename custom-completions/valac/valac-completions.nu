# Completions for valac, the Vala compiler, in the completion language (Vala 0.56).

const VALA_COLORS = {
    always: "Always colorize diagnostic output"
    never: "Never colorize diagnostic output"
    auto: "Colorize diagnostics when output is a terminal"
}

const VALA_PROFILES = {
    gobject: "GLib GObject runtime profile (default)"
    "gobject-2.0": "GLib GObject 2.0 runtime profile"
    posix: "Minimal POSIX C library profile"
    libc: "Minimal standard C library profile"
}

const VALA_TARGET_GLIBS = {
    auto: "Detect target GLib version from installed glib-2.0"
    "2.56": "Target GLib 2.56 API"
    "2.58": "Target GLib 2.58 API"
    "2.60": "Target GLib 2.60 API"
    "2.62": "Target GLib 2.62 API"
    "2.64": "Target GLib 2.64 API"
    "2.66": "Target GLib 2.66 API"
    "2.68": "Target GLib 2.68 API"
    "2.70": "Target GLib 2.70 API"
    "2.72": "Target GLib 2.72 API"
    "2.74": "Target GLib 2.74 API"
    "2.76": "Target GLib 2.76 API"
    "2.78": "Target GLib 2.78 API"
    "2.80": "Target GLib 2.80 API"
    "2.82": "Target GLib 2.82 API"
    "2.84": "Target GLib 2.84 API"
}

const VALA_CC_COMPILERS = {
    cc: "System default C compiler"
    gcc: "GNU C compiler"
    clang: "LLVM Clang C compiler"
    zig: "Zig C compiler driver"
}

const VALA_FALLBACK_PKGS = [
    glib-2.0
    gobject-2.0
    gio-2.0
    gio-unix-2.0
    gmodule-2.0
    gtk4
    "gtk+-3.0"
    libadwaita-1
    libsoup-3.0
    json-glib-1.0
    gee-0.8
    cairo
    pango
    gdk-pixbuf-2.0
    gstreamer-1.0
    sqlite3
    posix
    linux
]

# The installed VAPI packages, or pkg-config's packages when there are none.
@refresh 30sec
def vala-packages []: nothing -> table<name: string, description: string> {
    let vapi_files = (
        [
            "vapi/*.vapi"
            "/usr/share/vala/vapi/*.vapi"
            "/usr/share/vala-*/vapi/*.vapi"
            "/usr/local/share/vala/vapi/*.vapi"
            "/usr/local/share/vala-*/vapi/*.vapi"
        ]
        | each {|pat| try { glob $pat } catch { [] } }
        | flatten
    )
    let from_vapi = (
        $vapi_files
        | each {|f|
            {
                name: ($f | path parse | get stem)
                description: "Vala VAPI package binding"
            }
        }
    )
    let from_pkgconfig = if ($from_vapi | is-empty) {
        try {
            ^pkg-config --list-all
            | complete
            | get stdout
            | lines
            | parse --regex '^(?<name>\S+)\s+(?<description>.+)$'
            | update description { str trim }
        } catch { [] }
    } else {
        []
    }
    let combined = ($from_vapi | append $from_pkgconfig)
    if ($combined | is-empty) {
        $VALA_FALLBACK_PKGS | each {|p| {name: $p, description: "Standard Vala package binding"} }
    } else {
        $combined | uniq-by name
    }
}

type vala-pkg-name = string@vala-packages.name | [custom: string]
type vala-target-glib = string@$VALA_TARGET_GLIBS | [custom: string]
type vala-cc-cmd = string@$VALA_CC_COMPILERS | [custom: string]

# Options of the Vala compiler
type vala-compiler-flags = (
    --vapidir*: directory                                 # Look for package bindings in DIRECTORY
    --girdir*: directory                                  # Look for .gir files in DIRECTORY
    --metadatadir*: directory                             # Look for GIR .metadata files in DIRECTORY
    --pkg*: vala-pkg-name                                 # Include binding for PACKAGE
    --gresources*: path                                   # XML of GResources
    --gresourcesdir*: directory                           # Look for resources in DIRECTORY
    --enable-checking                                     # Enable additional run-time checks
    --enable-deprecated                                   # Enable deprecated features
    --hide-internal                                       # Hide symbols marked as internal
    --enable-experimental                                 # Enable experimental features
    --disable-warnings                                    # Disable compiler warnings
    --fatal-warnings                                      # Treat warnings as fatal
    --disable-since-check                                 # Do not check whether used symbols exist in local packages
    --keep-going(-k)                                      # Continue as much as possible after an error
    --enable-experimental-non-null                        # Enable experimental enhancements for non-null types
    --enable-gobject-tracing                              # Enable GObject creation tracing
    --cc: vala-cc-cmd                                     # Use COMMAND as C compiler command
    --Xcc(-X)*: string                                    # Pass OPTION to the C compiler
    --pkg-config: string                                  # Use COMMAND as pkg-config command
    --dump-tree: path                                     # Write code tree to FILE
    --save-temps                                          # Keep temporary generated files
    --define(-D)*: string                                 # Define preprocessor SYMBOL
    --main: string                                        # Use SYMBOL as entry point
    --nostdpkg                                            # Do not include standard packages
    --disable-assert                                      # Disable assertions
    --run-args: string                                    # Arguments passed to directly compiled executable
    --abi-stability                                       # Enable support for ABI stability
    --debug(-g)                                           # Produce debug information
    --thread                                              # Enable multithreading support (legacy flag)
    --enable-mem-profiler                                 # Enable GLib memory profiler
    (--quiet(-q) | --verbose(-v))?                        # Quiet or verbose console diagnostics
    (--color[=]: string@$VALA_COLORS | --no-color)?       # Enable or disable colored diagnostic output
    --profile[=]: string@$VALA_PROFILES                   # Select minimum Vala runtime dependency profile
    --target-glib: vala-target-glib                       # Target version of GLib for code generation
    (--enable-version-header | --disable-version-header)? # Control writing Vala build version in generated files
    --help                                                # Show help options
)


# GIR repository filename shaped as `NAME-VERSION.gir` (e.g. `Foo-1.0.gir`).
type valac-gir-name = [namespace: text "-" major: int ("." minor: int)+ ".gir"]

# Compile Vala (`.vala`), Genie (`.gs`), GIR (`.gir`), and C source files.
@requires [--internal-vapi] [--header]
@requires [--internal-vapi] [--internal-header]
@requires [--gir] [--library]
@example "Compile a vala file, with gtk+" "valac <path_to_file_vala> --pkg <gtk_-3_0>"
@example "Display help" "valac --help"
@example "Display version" "valac --version"
export extern valac [
    ...vala-compiler-flags
    --vapi: path                                          # Output VAPI file name
    --library: string                                     # Library name to generate
    --shared-library: string                              # Shared library name used in generated .gir
    --gir: valac-gir-name                                 # GObject-Introspection repository file name (NAME-VERSION.gir)
    --basedir(-b): directory                              # Base source directory
    --directory(-d): directory                            # Output directory (defaults to current working directory)
    (
        --ccode(-C)                                       # Output C code without compiling to binary
        | --compile(-c)                                   # Compile to object files but do not link
    )?
    --header(-H): path                                    # Output C header file
    --use-header                                          # Use C header file (deprecated and ignored)
    --includedir: directory                               # Directory used to include the C header file
    --internal-header(-h): path                           # Output internal C header file
    --internal-vapi: path                                 # Output VAPI with internal API (requires --header and --internal-header)
    (
        --fast-vapi: path                                 # Output fast VAPI without performing symbol resolution
        | --use-fast-vapi*: path                          # Use --fast-vapi output during this compile
    )?
    --vapi-comments                                       # Include documentation comments in generated VAPI
    --deps: path                                          # Write make-style dependency information to FILE
    --depfile: path                                       # Write make-style external dependency information to FILE
    --symbols: path                                       # Output exported symbols file
    --list-sources                                        # Output list of all source and binding files used
    --output(-o): path                                    # Place compiled output in FILE
    ...sources: path                                      # Vala, Genie, VAPI, GIR, or C input files
]

# Display Vala compiler or API version information.
export extern valac [
    (
        --version                                         # Display Vala compiler version number
        | --api-version                                   # Display Vala API version number
    )
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
