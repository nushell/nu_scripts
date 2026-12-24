# Completions for elm, the Elm 0.19.1 compiler and package tool (from elm/compiler terminal/src/Main.hs).
# Load with `use elm-completions.nu *`.

const ELM_STD_PACKAGES = [
    [author pkg description];
    [elm browser "Browser navigation, subscriptions, and sandboxed/document apps"]
    [elm bytes "Work with sequences of bytes (ArrayBuffer, DataView)"]
    [elm core "Elm's standard libraries (List, Dict, Maybe, Result, String, Task)"]
    [elm file "Select and read files via browser file inputs or drag-and-drop"]
    [elm html "Fast virtual-DOM HTML rendering for Elm"]
    [elm http "Create and send HTTP requests"]
    [elm json "Encode and decode JSON values"]
    [elm parser "Build fast, precise text parsers"]
    [elm project-metadata-utils "Elm package and version metadata utilities"]
    [elm random "Composable pseudo-random value generators"]
    [elm regex "Regular expressions in Elm"]
    [elm svg "Render Scalable Vector Graphics (SVG)"]
    [elm time "POSIX timestamps, Time.Zone, and periodic subscriptions"]
    [elm url "Create and parse URLs for HTTP and single-page routing"]
    [elm virtual-dom "Low-level virtual DOM kernel backing elm/html and elm/svg"]
    [elm-explorations benchmark "Microbenchmarking library for Elm functions"]
    [elm-explorations linear-algebra "Vectors and matrices for WebGL"]
    [elm-explorations markdown "Markdown parsing and rendering in Elm"]
    [elm-explorations test "Unit and fuzz testing for Elm"]
    [elm-explorations webgl "Hardware-accelerated 3D/2D WebGL rendering"]
]

const ELM_DEVNULL = {
    "/dev/null": "Typecheck without writing compiled output (Unix)"
    NUL: "Typecheck without writing compiled output (Windows)"
}

# Packages from the nearest `elm.json` (direct, indirect, and test dependencies) plus `~/.elm` cache and core registry.
@refresh --watch [elm.json]
def elm-known-packages []: nothing -> table<author: string, pkg: string, description: string> {
    let from_elm_json = (
        try {
            mut cur = $env.PWD
            mut found = ""
            while true {
                let candidate = ($cur | path join "elm.json")
                if ($candidate | path exists) {
                    $found = $candidate
                    break
                }
                let parent = ($cur | path dirname)
                if $parent == $cur { break }
                $cur = $parent
            }
            if ($found | is-empty) {
                []
            } else {
                let cfg = (open $found)
                let kind = ($cfg.type? | default "application")
                let groups = if $kind == "package" {
                    [
                        {label: "dependency", map: ($cfg.dependencies? | default {})}
                        {label: "test dependency", map: ($cfg."test-dependencies"? | default {})}
                    ]
                } else {
                    [
                        {label: "direct dependency", map: ($cfg.dependencies?.direct? | default {})}
                        {label: "indirect dependency", map: ($cfg.dependencies?.indirect? | default {})}
                        {label: "test direct dependency", map: ($cfg."test-dependencies"?.direct? | default {})}
                        {label: "test indirect dependency", map: ($cfg."test-dependencies"?.indirect? | default {})}
                    ]
                }
                $groups
                | each {|g|
                    $g.map
                    | transpose name constraint
                    | each {|row|
                        let parts = ($row.name | split row "/")
                        if ($parts | length) == 2 {
                            {author: $parts.0, pkg: $parts.1, description: $"elm.json ($g.label), ($row.constraint)"}
                        } else { null }
                    }
                    | where $it != null
                }
                | flatten
            }
        } catch { [] }
    )

    let from_cache = (
        try {
            let elm_home = ($env.ELM_HOME? | default "~/.elm" | path expand)
            let pkgs_root = ($elm_home | path join "0.19.1" "packages")
            if ($pkgs_root | path exists) {
                %ls --short-names $pkgs_root
                | where type == dir
                | get name
                | each {|author|
                    let author_dir = ($pkgs_root | path join $author)
                    %ls --short-names $author_dir
                    | where type == dir
                    | get name
                    | each {|pkg| {author: $author, pkg: $pkg, description: "Cached in ELM_HOME"} }
                }
                | flatten
            } else { [] }
        } catch { [] }
    )

    $from_elm_json
    | append $from_cache
    | append $ELM_STD_PACKAGES
    | uniq-by author pkg
    | sort-by author pkg
}

# Elm source files (`*.elm`) below the working directory.
@refresh once
def elm-source-files []: nothing -> table<value: string, description: string> {
    try {
        glob --depth 5 --no-dir "**/*.elm" --exclude ["**/elm-stuff/**" "**/.*/**"]
        | each {|f| {value: ($f | path relative-to $env.PWD), description: "Elm module"} }
        | sort-by value
    } catch { [] }
}

type elm-package = [author: oneof<string@elm-known-packages.author, string> "/" pkg: oneof<string@elm-known-packages.pkg, string>]
type elm-semver = [major: int "." minor: int "." patch: int]

# Compiler and package tool for the Elm functional frontend programming language.
@example "Install a package" "elm package install evancz/elm-html"
export extern elm [
    --help  # Display overview of Elm commands
    --version  # Print the Elm compiler version
]

# Open an interactive Elm programming session (REPL).
export extern "elm repl" [
    --interpreter: string@command  # Alternate JavaScript interpreter executable (e.g. node, bun, deno)
    --no-colors  # Disable ANSI colors in REPL output
    --help  # Show help for elm repl
]

# Start an Elm project by creating a starter `elm.json` file and `src/` directory.
export extern "elm init" [
    --help  # Show help for elm init
]

# Start the local Elm development dashboard server (default http://localhost:8000).
export extern "elm reactor" [
    --port: int  # TCP port for the development server (default 8000)
    --help  # Show help for elm reactor
]

# Compile Elm source files into JavaScript or HTML.
@example "Compile an Elm file, output the result to an `index.html` file" "elm make <source>"
@example "Compile an Elm file, output the result to a JavaScript file" "elm make <source> --output=<destination>.js"
@example "Default compilation" "elm make HelloWorld.elm -> index.html"
@example "Custom name" "elm make HelloWorld.elm --output hw.js"
@example "Compile multiple files" "elm make HelloWorld.elm MyModule.elm --output hw.js"
@example "Compile with warnings" "elm make HelloWorld.elm --warn"
@example "Save result to a HTML" "elm make HelloWorld.elm --output hw.html"
export extern "elm make" [
    (
        --debug  # Enable the time-travelling debugger (incompatible with --optimize)
        | --optimize  # Enable record field shortening and unboxing optimizations
    )?
    --output: string@$ELM_DEVNULL | path  # Output `.js` or `.html` file path, or `/dev/null`
    --report: string@[json]  # Format compiler diagnostics (`json` for editor tooling)
    --docs: path  # Generate package documentation JSON to file
    --help  # Show help for elm make
    ...files: string@elm-source-files | path  # Elm source files to compile
]

# Fetch and add an `author/package` dependency from package.elm-lang.org to `elm.json`.
@example "Install Elm package from <https://package.elm-lang.org>" "elm install <author>/<package>"
export extern "elm install" [
    --help  # Show help for elm install
    package?: elm-package  # Package name in `author/package` format (e.g. `elm/http`)
]

# Compute and apply the next semantic version number in `elm.json` based on API changes.
export extern "elm bump" [
    --help  # Show help for elm bump
]

# Detect public API changes in the local package against published versions.
export extern "elm diff" [
    --help  # Show help for elm diff
    v1?: elm-semver  # First version to compare (compares local code against latest if omitted)
    v2?: elm-semver  # Second version to compare in the current package
]

# Detect public API changes between two versions of any published Elm package.
export extern "elm diff" [
    --help  # Show help for elm diff
    package: elm-package  # Published package in `author/package` format
    v1: elm-semver  # Baseline semantic version (`MAJOR.MINOR.PATCH`)
    v2: elm-semver  # Target semantic version (`MAJOR.MINOR.PATCH`)
]

# Verify and publish the current Elm package to package.elm-lang.org.
export extern "elm publish" [
    --help  # Show help for elm publish
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
# Some examples are from cheat.sheets (https://github.com/chubin/cheat.sheets), under the MIT license.
