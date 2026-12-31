# Completions for Rscript, the R scripting front-end (from wch/r-source src/unix/Rscript.c).
# Load with `use Rscript-completions.nu *`.

# Installed R packages discovered from R library directories on disk.
@refresh 5sec
def rscript-installed-packages []: nothing -> table<value: string, description: string> {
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

const RSCRIPT_BASE_PACKAGES = {
    NULL: "Do not attach any default packages on startup"
    base: "Base R functions"
    datasets: "The R Datasets Package"
    utils: "The R Utils Package"
    grDevices: "The R Graphics Devices and Support"
    graphics: "The R Graphics Package"
    stats: "The R Stats Package"
    methods: "Formal Methods and Classes"
}

const RSCRIPT_ENCODINGS = {
    "UTF-8": "UTF-8 Unicode encoding"
    latin1: "ISO-8859-1 Latin-1 encoding"
    ASCII: "7-bit ASCII encoding"
    native.enc: "Current locale native encoding"
}

type rscript-pkg = string@$RSCRIPT_BASE_PACKAGES | string@rscript-installed-packages | string
type rscript-encoding = string@$RSCRIPT_ENCODINGS | string

# Common Rscript startup options (Rscript.c only parses `--` options before file or `-e`)
type rscript-flags = (
    --verbose  # Print information on progress and exact R invocation
    --default-packages=: list<rscript-pkg>  # Comma-separated packages to attach on startup, or NULL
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
    --encoding=: rscript-encoding  # Specify encoding to be used for stdin
    --arch=: string  # Specify a sub-architecture
    --quiet(--silent)  # Do not print startup message
    --no-echo(--slave)  # Make R run as quietly as possible
    --interactive  # Force an interactive session
)

# Print usage or version information for Rscript.
@example "Run a script" "Rscript <path_to_file_R>"
@example "Run a script in vanilla mode (i.e. a blank session that doesn't save the workspace at the end)" "Rscript --vanilla <path_to_file_R>"
@example "Execute one or more R expressions" "Rscript -e <expression1> -e <expression2>"
@example "Display version" "Rscript --version"
export extern Rscript [
    (
        --help  # Print usage and exit
        | --version  # Print version and exit
    )
]

# Run an R script file non-interactively, passing trailing arguments to the script.
@options-first
export extern Rscript [
    ...rscript-flags
    file: path  # R script file to execute
    ...args: string  # Arguments passed to the script via commandArgs(TRUE)
]

# Evaluate one or more R expressions non-interactively.
@options-first
export extern Rscript [
    ...rscript-flags
    (-e: string)+  # R expression to evaluate
    ...args: string  # Arguments passed to the expressions via commandArgs(TRUE)
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
