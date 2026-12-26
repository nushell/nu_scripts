# Completions for R and R CMD tools (from wch/r-source R.sh.in, CommandLineArgs.c, and src/scripts/*).
# Load with `use R-completions.nu *`.

# Installed R packages discovered from R library directories on disk.
@refresh 5sec
def r-installed-packages []: nothing -> table<value: string, description: string> {
    try {
        let sep = if $nu.os-info.name == "windows" { ";" } else { ":" }
        let env_dirs = [
            ($env.R_LIBS_USER? | default "")
            ($env.R_LIBS_SITE? | default "")
            ($env.R_LIBS? | default "")
        ]
        | each {|s| if ($s | is-empty) { [] } else { $s | split row $sep } }
        | flatten
        | where $it != ""

        let std_globs = [
            "~/R/*-library/*"
            "~/Library/R/*/library"
            "/usr/local/lib/R/site-library"
            "/usr/lib/R/site-library"
            "/usr/lib/R/library"
            "/usr/lib64/R/library"
            "/opt/homebrew/lib/R/*/site-library"
        ]
        | each {|g| try { glob --no-file ($g | path expand) } catch { [] } }
        | flatten

        $env_dirs
        | each {|d| $d | path expand }
        | append $std_globs
        | uniq
        | where {|d| $d | path exists }
        | each {|lib|
            try {
                glob --no-dir ($lib | path join "*" "DESCRIPTION")
                | each {|desc|
                    let pkg = ($desc | path dirname | path basename)
                    {value: $pkg, description: $"Installed in ($lib)"}
                }
            } catch { [] }
        }
        | flatten
        | uniq-by value
        | sort-by value
    } catch { [] }
}

const R_GUIS = {
    options: {case_sensitive: false}
    completions: {
        X11: "X11 window system GUI (default on Unix)"
        Tk: "Tcl/Tk graphical interface"
        aqua: "macOS Aqua GUI"
        none: "No graphical interface"
    }
}

const R_ENCODINGS = {
    "UTF-8": "UTF-8 Unicode encoding"
    latin1: "ISO-8859-1 Latin-1 encoding"
    ASCII: "7-bit ASCII encoding"
    native.enc: "Current locale native encoding"
}

const R_DATA_COMPRESS = {
    gzip: "gzip compression (default)"
    bzip2: "bzip2 compression"
    xz: "xz LZMA2 compression"
    none: "No compression"
}

const R_RESAVE_DATA = {
    gzip: "Re-save data with gzip compression (default)"
    best: "Re-save data choosing optimal compression"
    no: "Do not re-save package data"
}

const R_COMPACT_PDF = {
    no: "Do not compact PDF files (default)"
    qpdf: "Compact PDFs using qpdf"
    gs: "Compact PDFs using Ghostscript"
    "gs+qpdf": "Compact PDFs using both Ghostscript and qpdf"
    both: "Alias for gs+qpdf"
}

const R_BUILD_COMPRESSION = {
    gzip: "gzip .tar.gz archive (default)"
    none: "Uncompressed .tar archive"
    bzip2: "bzip2 .tar.bz2 archive"
    xz: "xz .tar.xz archive"
    zstd: "Zstandard .tar.zstd archive"
}

const R_CHECK_SUBDIRS = {
    default: "Default check behavior (yes for tarballs, no otherwise)"
    yes: "Run checks on package subdirectories"
    no: "Skip package subdirectory checks"
}

const R_RDCONV_TYPES = {
    txt: "Plain text documentation"
    html: "HTML documentation"
    latex: "LaTeX documentation"
    example: "Extracted R example code"
}

const R_OS_NAMES = {
    unix: "Unix-alike platform conditionals"
    windows: "Windows platform conditionals"
}

const R_SWEAVE_CLEAN = {
    default: "Remove intermediate files"
    keepOuts: "Keep intermediate output files such as .tex"
}

const R_JAVA_VARS = {
    JAVA: "Path to Java interpreter executable"
    JAVA_HOME: "Home directory of the Java environment"
    JAVAC: "Path to Java compiler"
    JAVAH: "Path to Java header and stub generator"
    JAR: "Path to Java archive tool"
    JAVA_LD_LIBRARY_PATH: "Runtime library path needed for JNI"
    JAVA_CPPFLAGS: "C preprocessor flags for compiling JNI code"
    JAVA_LIBS: "Linker flags for compiling JNI code"
}

const R_CONFIG_VARS = {
    AR: "Command to make static libraries"
    BLAS_LIBS: "Flags for linking against external BLAS libraries"
    CC: "C compiler command"
    CFLAGS: "C compiler flags"
    CC17: "C17 compiler command"
    C17FLAGS: "C17 compiler flags"
    CC23: "C23 compiler command"
    C23FLAGS: "C23 compiler flags"
    CC90: "C90 compiler command"
    C90FLAGS: "C90 compiler flags"
    CC99: "C99 compiler command"
    C99FLAGS: "C99 compiler flags"
    CPICFLAGS: "Special flags for compiling C PIC shared library code"
    CPPFLAGS: "C/C++ preprocessor flags"
    CXX: "Default C++ compiler command"
    CXXFLAGS: "Default C++ compiler flags"
    CXXPICFLAGS: "Special flags for compiling C++ PIC shared library code"
    CXX17: "C++17 compiler command"
    CXX17STD: "Flag enabling C++17 support"
    CXX17FLAGS: "C++17 compiler flags"
    CXX17PICFLAGS: "C++17 PIC shared library flags"
    CXX20: "C++20 compiler command"
    CXX20STD: "Flag enabling C++20 support"
    CXX20FLAGS: "C++20 compiler flags"
    CXX20PICFLAGS: "C++20 PIC shared library flags"
    CXX23: "C++23 compiler command"
    CXX23STD: "Flag enabling C++23 support"
    CXX23FLAGS: "C++23 compiler flags"
    CXX23PICFLAGS: "C++23 PIC shared library flags"
    CXX26: "C++26 compiler command"
    CXX26STD: "Flag enabling C++26 support"
    CXX26FLAGS: "C++26 compiler flags"
    CXX26PICFLAGS: "C++26 PIC shared library flags"
    DYLIB_EXT: "File extension for dynamic libraries"
    DYLIB_LD: "Command for linking dynamic libraries"
    DYLIB_LDFLAGS: "Special flags used by DYLIB_LD"
    FC: "Fortran compiler command"
    FFLAGS: "Fixed-form Fortran compiler flags"
    FCFLAGS: "Free-form Fortran 9x compiler flags"
    FLIBS: "Linker flags needed to link Fortran code"
    FPICFLAGS: "Fortran PIC shared library flags"
    JAR: "Java archive tool command"
    JAVA: "Java interpreter command"
    JAVAC: "Java compiler command"
    JAVAH: "Java header and stub generator command"
    JAVA_HOME: "Path to the Java distribution home"
    JAVA_LIBS: "Flags for linking against Java libraries"
    JAVA_CPPFLAGS: "C preprocessor flags for JNI programs"
    LAPACK_LIBS: "Flags for linking against external LAPACK libraries"
    LIBnn: "Library location directory name (lib or lib64)"
    LDFLAGS: "Linker flags"
    LTO: "Link-Time Optimization flags"
    LTO_FC: "Fortran Link-Time Optimization flags"
    LTO_LD: "Linker Link-Time Optimization flags"
    MAKE: "Make command"
    NM: "Command to display symbol tables"
    OBJC: "Objective-C compiler command"
    OBJCFLAGS: "Objective-C compiler flags"
    RANLIB: "Command to index static libraries"
    SAFE_FFLAGS: "Conformant Fortran compiler flags"
    SHLIB_CFLAGS: "Additional CFLAGS when building shared objects"
    SHLIB_CXXFLAGS: "Additional CXXFLAGS when building shared objects"
    SHLIB_CXXLD: "Command for linking C++ shared objects"
    SHLIB_CXXLDFLAGS: "Special flags for SHLIB_CXXLD"
    SHLIB_CXX17LD: "Command for linking C++17 shared objects"
    SHLIB_CXX17LDFLAGS: "Special flags for SHLIB_CXX17LD"
    SHLIB_CXX20LD: "Command for linking C++20 shared objects"
    SHLIB_CXX20LDFLAGS: "Special flags for SHLIB_CXX20LD"
    SHLIB_CXX23LD: "Command for linking C++23 shared objects"
    SHLIB_CXX23LDFLAGS: "Special flags for SHLIB_CXX23LD"
    SHLIB_CXX26LD: "Command for linking C++26 shared objects"
    SHLIB_CXX26LDFLAGS: "Special flags for SHLIB_CXX26LD"
    SHLIB_EXT: "File extension for shared objects"
    SHLIB_FFLAGS: "Additional FFLAGS when building shared objects"
    SHLIB_LD: "Command for linking C/Fortran shared objects"
    SHLIB_LDFLAGS: "Special flags for SHLIB_LD"
    TCLTK_CPPFLAGS: "Preprocessor flags for Tcl/Tk headers"
    TCLTK_LIBS: "Linker flags for Tcl/Tk libraries"
    COMPILED_BY: "Compiler name and version used to build R (Windows)"
    LOCAL_SOFT: "Path to local software collection (Windows)"
    R_TOOLS_SOFT: "Path to Rtools software collection (Windows)"
    OBJDUMP: "Command to dump object files (Windows)"
}

type r-encoding = string@$R_ENCODINGS | string
type r-compile-target = path | [var: string "=" value: text]
type r-check-install = string@[fake skip no] | ["check:" log: path] | ["check+fake:" log: path]
type r-vignette-engine = [pkg: string "::" engine: string] | string

# Common R session startup and memory options
type r-session-flags = (
    --encoding: r-encoding  # Specify encoding to be used for stdin
    --[no-]save  # Save or do not save workspace at the end of the session
    --no-environ  # Do not read the site and user environment files
    --no-site-file  # Do not read the site-wide Rprofile
    --no-init-file  # Do not read the user R profile
    --restore  # Restore previously saved objects at startup
    --no-restore-data  # Do not restore previously saved objects
    --no-restore-history  # Do not restore the R history file
    --no-restore  # Do not restore anything
    --vanilla  # Combine --no-save, --no-restore, --no-site-file, --no-init-file, and --no-environ
    --no-readline  # Do not use readline for command-line editing
    --max-connections=: int  # Set max number of connections
    --max-ppsize=: int  # Set max size of protect stack
    --min-nsize=: string  # Set min number of fixed-size cons cells (e.g. 500K)
    --min-vsize=: string  # Set vector heap minimum in bytes (e.g. 4M)
    --quiet(-q --silent)  # Do not print startup message
    --no-echo(-s --slave)  # Make R run as quietly as possible
    --verbose  # Print more information about progress
)

# Root R front-end options
type r-root-flags = (
    --help(-h)  # Print short help message and exit
    --version  # Print version info and exit
    --print-home  # Print path to R home directory and exit
    ...r-session-flags
    --interactive  # Force an interactive session
    --debugger(-d): string@command  # Run R through debugger
    --debugger-args=: string  # Pass arguments to the debugger
    --gui(-g): string@$R_GUIS  # Use specified graphical user interface
    --arch=: string  # Specify a sub-architecture
    -e*: string  # Execute R expression and exit
    -f: path  # Take input from file
    --file=: path  # Take input from file
)

# Start R, a system for statistical computation and graphics.
@options-first
@at-most-one [-e -f --file]
@requires [--debugger-args] [--debugger]
@example "Start R in vanilla mode (i.e. a blank session that doesn't save the workspace at the end)" "R --vanilla"
@example "Execute a file" "R -f <path_to_file_R>"
@example "Execute an R expression and then exit" "R -e <expr>"
@example "Run R with a debugger" "R -d <debugger>"
@example "Display version" "R --version"
export extern R [
    ...r-root-flags
    --args?: (--, ...args: string)  # Skip the rest of the command line; the words after it are read with commandArgs(TRUE)
]

# Print path to the R home directory and exit.
export extern "R RHOME" [
]

# Invoke an R development or package tool via the R CMD interface.
export extern "R CMD" [
    --help(-h)  # Print short help message and exit
]

# Print help or version for R CMD BATCH.
export extern "R CMD BATCH" [
    (
        --help(-h)  # Print short help message and exit
        | --version(-v)  # Print version info and exit
    )
]

# Run R non-interactively in batch mode with input from infile.
export extern "R CMD BATCH" [
    --no-timing  # Do not report timings at end of run
    ...r-session-flags
    --debugger(-d): string@command  # Run R through debugger
    --gui(-g): string@$R_GUIS  # Use specified GUI
    --arch=: string  # Specify a sub-architecture
    --
    infile: path  # Input R script file
    outfile?: path  # Output file (defaults to infile.Rout)
]

# Compile C, C++, Fortran, or Objective-C source files for use with R.
export extern "R CMD COMPILE" [
    --help(-h)  # Print short help message and exit
    --version(-v)  # Print version info and exit
    -D<macro>*: string  # Define C preprocessor macro
    ...targets: r-compile-target  # Source files or MAKEVAR=VALUE overrides
]

# Build a shared object for dynamic loading from source or object files.
@at-most-one [-o --output]
export extern "R CMD SHLIB" [
    --help(-h)  # Print short help message and exit
    --version(-v)  # Print version info and exit
    -o: path  # Output file name for the built shared library
    --output=: path  # Output file name for the built shared library
    --clean(-c)  # Remove intermediate files created during compilation
    --preclean  # Remove intermediate files created during a previous run
    --dry-run(-n)  # Show commands that would be executed without running them
    --debug(-d)  # Build a debug shared library (Windows)
    --[no-]use-LTO  # Enable or disable Link-Time Optimization
    (
        --use-C90  # Use C90 standard
        | --use-C99  # Use C99 standard
        | --use-C17  # Use C standard at most C17
        | --use-C23  # Use C standard at least C23
    )?
    -L<dir>*: directory  # Add directory to linker library search path
    -l<lib>*: string  # Link against named shared or static library
    "-Wl,<args>"*: string  # Pass comma-separated options directly to the linker
    ...files: path  # Source or object files to compile into the shared object
]

# Print help or version for R CMD INSTALL.
export extern "R CMD INSTALL" [
    (
        --help(-h)  # Print short help message and exit
        | --version(-v)  # Print INSTALL version info and exit
    )
]

# Install add-on R packages from source directories or tarballs.
@at-most-one [-l --library]
export extern "R CMD INSTALL" [
    --clean(-c)  # Remove files created during installation
    --preclean  # Remove files created during a previous run
    --debug(-d)  # Turn on debugging messages
    -l: directory  # Install packages to library tree directory
    --library=: directory  # Install packages to library tree directory
    --no-configure  # Do not run the package configure script
    --no-docs  # Do not install HTML, LaTeX, or examples help
    --[no-]html  # Build or do not build HTML help
    --latex  # Install LaTeX help
    --example  # Install R code for help examples
    --fake  # Perform minimal install for testing purposes
    (
        --no-lock  # Install without using a lock directory
        | --lock  # Use a per-library lock directory
        | --pkglock  # Use a per-package lock directory
    )?
    --build  # Build binary archive of the installed package(s)
    --sign  # Sign the installed package(s)
    --install-tests  # Install package-specific tests
    --no-R  # Suppress installation of R code
    --no-libs  # Suppress installation of shared libraries
    --no-data  # Suppress installation of package datasets
    --no-help  # Suppress installation of help pages
    --no-demo  # Suppress installation of package demos
    --no-exec  # Suppress installation of exec scripts
    --no-inst  # Suppress installation of inst directory files
    --no-multiarch  # Build only the main sub-architecture
    --libs-only  # Only install the libs directory
    --data-compress=: string@$R_DATA_COMPRESS  # Compression used for lazy-loading data
    --resave-data  # Re-save data files as compactly as possible
    --compact-docs  # Re-compress PDF files under inst/doc
    (
        "--with-keep.source"  # Keep source references when installing R code
        | "--without-keep.source"  # Omit source references when installing R code
    )?
    (
        "--with-keep.parse.data"  # Keep parse data when installing R code
        | "--without-keep.parse.data"  # Omit parse data when installing R code
    )?
    --[no-]byte-compile  # Byte-compile or do not byte-compile R code
    --[no-]staged-install  # Use or skip staged installation via temporary directory
    --no-test-load  # Skip testing whether installed package can be loaded
    --no-clean-on-error  # Do not remove partially installed package on error
    --merge-multiarch  # Multi-arch install by merging from a single tarball
    (
        --use-vanilla  # Do not read any Renviron or Rprofile files
        | --no-vanilla  # Read standard Renviron and Rprofile files
    )?
    --[no-]use-LTO  # Enable or disable Link-Time Optimization
    (
        --use-C90  # Use C90 standard
        | --use-C99  # Use C99 standard
        | --use-C17  # Use C standard at most C17
        | --use-C23  # Use C standard at least C23
    )?
    --configure-args*=: string  # Arguments passed to package configure scripts
    --configure-vars*=: string  # Environment variables passed to configure scripts
    --strip  # Strip installed shared object(s)
    --strip-lib  # Strip static and dynamic libraries under lib/
    --dsym  # Generate dSYM debug directory (macOS)
    --built-timestamp=: string  # Timestamp for Built entry in DESCRIPTION
    (...pkgs: path)+  # Package source directories or tarball archives
]

# Print help or version for R CMD REMOVE.
export extern "R CMD REMOVE" [
    (
        --help(-h)  # Print short help message and exit
        | --version(-v)  # Print REMOVE version info and exit
    )
]

# Remove installed add-on packages from an R library tree.
@at-most-one [-l --library]
export extern "R CMD REMOVE" [
    -l: directory  # Remove packages from specified library tree
    --library=: directory  # Remove packages from specified library tree
    (...pkgs: string@r-installed-packages | string)+  # Installed package names to remove
]

# Print help or version for R CMD build.
export extern "R CMD build" [
    (
        --help(-h)  # Print short help message and exit
        | --version(-v)  # Print build version info and exit
    )
]

# Build R source package tarballs from package directories.
export extern "R CMD build" [
    --force  # Force removal of existing INDEX file
    --keep-empty-dirs  # Do not remove empty directories
    --no-build-vignettes  # Do not rebuild package vignettes
    --no-manual  # Do not build PDF manual for Rd Sexpr validation
    (
        --resave-data[=]: string@$R_RESAVE_DATA  # Re-save data files compactly
        | --no-resave-data  # Do not re-save data files
    )?
    --compact-vignettes[=]: string@$R_COMPACT_PDF  # Compact PDF files under inst/doc
    --compression=: string@$R_BUILD_COMPRESSION  # Tarball compression algorithm
    --install-dependencies[=]: string  # Install missing package dependencies before building vignettes
    --md5  # Add MD5 checksums file
    --sha256  # Add SHA256 checksums file
    --sign  # Sign the built tarball with GnuPG (implies --sha256)
    --log  # Write build log to pkg-00build.log
    --user=: string@users  # Explicitly set tarball creator name in Packaged field
    (...pkgdirs: directory)+  # Package source directories to build
]

# Print help or version for R CMD check.
@example "Check R packages from package sources" "R CMD check <path_to_package_source>"
export extern "R CMD check" [
    (
        --help(-h)  # Print short help message and exit
        | --version(-v)  # Print check version info and exit
    )
]

# Check R packages from source directories or tarballs.
@at-most-one [-l --library]
@at-most-one [-o --output]
export extern "R CMD check" [
    -l: directory  # Library directory used for test installation
    --library=: directory  # Library directory used for test installation
    -o: directory  # Directory for pkg.Rcheck output directory
    --output=: directory  # Directory for pkg.Rcheck output directory
    --no-clean  # Do not clean output directory before checking
    --no-codoc  # Do not check for code/documentation mismatches
    --no-examples  # Do not run examples in Rd files
    --no-install  # Skip installation and associated runtime tests
    --no-tests  # Do not run test scripts in tests/
    --no-manual  # Do not build PDF and HTML manuals
    --no-vignettes  # Do not run R code in vignettes or build outputs
    --no-build-vignettes  # Do not build vignette outputs
    --ignore-vignettes  # Skip all checks on vignettes
    --run-demo  # Run R scripts in demo/ subdirectory
    --run-dontrun  # Run \dontrun sections in Rd examples
    --run-donttest  # Run \donttest sections in Rd examples
    --use-gct  # Enable gctorture(TRUE) when running examples and tests
    --use-valgrind  # Run examples, tests, and vignettes under valgrind
    --timings  # Record execution timings for examples
    --install-args=: string  # Command-line arguments passed to R CMD INSTALL
    --test-dir=: directory  # Subdirectory containing test scripts
    --no-stop-on-test-error  # Continue running tests after first failure
    --check-subdirs=: string@$R_CHECK_SUBDIRS  # Run checks on package subdirectories
    --as-cran  # Enable CRAN incoming package check customizations
    --install=: r-check-install  # Installation check mode
    --extra-arch  # Run only runtime tests needed for an additional sub-architecture
    --[no-]multiarch  # Run runtime tests on all or only main sub-architecture
    --force-multiarch  # Run tests on all sub-archs even without compiled code
    (...pkgs: path)+  # Package source directories or tarballs to check
]

# Print help or version for R CMD LINK.
export extern "R CMD LINK" [
    (
        --help(-h)  # Print short help message and exit
        | --version(-v)  # Print LINK version info and exit
    )
]

# Link executable programs against the R shared library via libtool.
export extern "R CMD LINK" [
    ...linkcmd: string@command  # Compiler link command line
]

# Post-process profiling information generated by Rprof().
export extern "R CMD Rprof" [
    --help(-h)  # Print short help message and exit
    --version(-v)  # Print version info and exit
    --lines  # Print source line profiling information
    (
        --total  # Print only by total time
        | --self  # Print only by self time
        | --linesonly  # Print only by line (implies --lines)
    )?
    --min%total=: int  # Minimum percentage threshold for by-total table
    --min%self=: int  # Minimum percentage threshold for by-self table
    file?: path  # Profiling output file (defaults to Rprof.out)
]

# Print help or version for R CMD Rdconv.
export extern "R CMD Rdconv" [
    (
        --help(-h)  # Print short help message and exit
        | --version(-v)  # Print version info and exit
    )
]

# Convert an Rd documentation file to txt, html, latex, or example R code.
@at-most-one [-t --type]
@at-most-one [-o --output]
@at-most-one [--os --OS]
export extern "R CMD Rdconv" [
    -t: string@$R_RDCONV_TYPES  # Target output format
    --type=: string@$R_RDCONV_TYPES  # Target output format
    --encoding=: r-encoding  # Output encoding
    --package=: string  # Package name for rendered documentation
    -o: path  # Output file path (`-` for stdout)
    --output=: path  # Output file path (`-` for stdout)
    --os=: string@$R_OS_NAMES  # Target operating system name
    --OS=: string@$R_OS_NAMES  # Target operating system name
    --RdMacros=: list<string>  # Comma-separated packages providing Rd macros
    file: path  # Input .Rd file
]

# Print help or version for R CMD Rd2txt.
export extern "R CMD Rd2txt" [
    (
        --help(-h)  # Print short help message and exit
        | --version(-v)  # Print version info and exit
    )
]

# Convert an Rd documentation file to formatted plain text.
@at-most-one [-o --output]
@at-most-one [--os --OS]
export extern "R CMD Rd2txt" [
    --encoding=: r-encoding  # Output encoding
    --package=: string  # Package name for rendered documentation
    -o: path  # Output file path (`-` for stdout)
    --output=: path  # Output file path (`-` for stdout)
    --os=: string@$R_OS_NAMES  # Target operating system name
    --OS=: string@$R_OS_NAMES  # Target operating system name
    --RdMacros=: list<string>  # Comma-separated packages providing Rd macros
    file: path  # Input .Rd file
]

# Print help or version for R CMD Rd2pdf.
export extern "R CMD Rd2pdf" [
    (
        --help(-h)  # Print short help message and exit
        | --version(-v)  # Print version info and exit
    )
]

# Generate PDF documentation from Rd files or a package directory.
@at-most-one [-o --output]
@at-most-one [--os --OS]
export extern "R CMD Rd2pdf" [
    --quiet(-q)  # Suppress output except errors
    --batch  # Run non-interactively in batch mode
    --pdf  # Generate PDF output
    --only-meta  # Only typeset package metadata
    --no-clean  # Keep temporary LaTeX build directory
    --no-preview  # Do not open PDF previewer
    --encoding=: r-encoding  # Default input encoding
    --outputEncoding=: r-encoding  # Default output encoding
    --os=: string@$R_OS_NAMES  # OS subdirectory to use
    --OS=: string@$R_OS_NAMES  # OS subdirectory to use
    -o: path  # Output PDF file path
    --output=: path  # Output PDF file path
    --force  # Overwrite existing output PDF file
    --title=: string  # Document title
    --no-index  # Do not generate an index
    --no-description  # Do not typeset package DESCRIPTION
    --internals  # Include internal Rd documentation entries
    --build-dir=: directory  # Working directory for LaTeX build
    --RdMacros=: list<string>  # Comma-separated packages providing Rd macros
    (...files: path)+  # Rd files or package directory
]

# Print help or version for R CMD Stangle.
export extern "R CMD Stangle" [
    (
        --help(-h)  # Print short help message and exit
        | --version(-v)  # Print version info and exit
    )
]

# Extract S/R code chunks from Sweave or vignette documentation.
export extern "R CMD Stangle" [
    --engine=: r-vignette-engine  # Vignette engine (`pkg::engine`)
    --encoding=: r-encoding  # Input file encoding
    --options=: list<string>  # Comma-separated Stangle/engine options
    file: path  # Vignette source file
]

# Print help or version for R CMD Sweave.
export extern "R CMD Sweave" [
    (
        --help(-h)  # Print short help message and exit
        | --version(-v)  # Print version info and exit
    )
]

# Process Sweave or custom vignette documentation files.
export extern "R CMD Sweave" [
    --driver=: string  # Sweave driver name
    --engine=: r-vignette-engine  # Vignette engine (`pkg::engine`)
    --encoding=: r-encoding  # Default input encoding
    --clean[=]: string@$R_SWEAVE_CLEAN  # Remove intermediate build files
    --options=: list<string>  # Comma-separated Sweave/engine options
    --pdf  # Compile output directly to PDF
    --compact[=]: string@$R_COMPACT_PDF  # Compact generated PDF output
    file: path  # Vignette source file
]

# Print help or version for R CMD Rdiff.
export extern "R CMD Rdiff" [
    (
        --help(-h)  # Print short help message and exit
        | --version(-v)  # Print version info and exit
    )
]

# Diff two R output files ignoring R startup headers and pointer addresses.
export extern "R CMD Rdiff" [
    --forEx(-e)  # Apply example-output normalization (forEx = TRUE)
    from_file: path | string@["-"]  # Reference output file (`-` for stdin)
    to_file: path  # Target output file to compare
    exit_status?: int  # Exit status returned when differences are found
]

# Obtain R build and compiler configuration information.
export extern "R CMD config" [
    --help(-h)  # Print short help message and exit
    --version(-v)  # Print version info and exit
    --cppflags  # Print preprocessor flags for embedding R
    --ldflags  # Print linker flags for linking against R
    --no-user-files  # Ignore user Makevars customization under ~/.R
    --no-site-files  # Ignore site Makevars.site customization under R_HOME/etc
    --all  # Print names and values of all configuration variables
    var?: string@$R_CONFIG_VARS  # Configuration variable to query
]

# Detect current Java installation and update R's Java configuration.
export extern "R CMD javareconf" [
    --help(-h -help)  # Print help message and exit
    --version(-v)  # Print version info and exit
    --dry-run(-n)  # Detect Java without modifying configuration files
    -e?: string@command  # Export detected Java variables and run program (or shell)
    ...vars: [var: oneof<string@$R_JAVA_VARS, string> "=" value: text]  # Override Java detection variables (VAR=VALUE)
]

# Create Emacs Etags or Vi Ctags tag files from C, R, and Rd sources.
@at-most-one [-o --output]
export extern "R CMD rtags" [
    --help(-h)  # Print short help message and exit
    --version(-v)  # Print version info and exit
    -o: path  # Write tag output to file
    --output=: path  # Write tag output to file
    --no-c  # Do not tag C and C++ files
    --no-R  # Do not tag R source files
    --no-Rd  # Do not tag Rd documentation files
    --ctags  # Write Vi-style Ctags format instead of Emacs Etags
    --append(-a)  # Append to existing output tag file
    --verbose(-V)  # Print names of processed files
    path?: directory  # Root source directory to tag (defaults to current directory)
]

# Create directory hierarchies including parent directories.
export extern "R CMD mkinstalldirs" [
    --help(-h)  # Print help message and exit
    --version  # Print version info and exit
    -m: string  # Octal or symbolic permission mode for created directories
    --
    ...dirs: directory  # Directories to create
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
