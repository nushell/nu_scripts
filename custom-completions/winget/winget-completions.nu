# Completions for winget, written in the completion language.
#
# winget is the Windows Package Manager. Packages complete from `winget search` (through winget's
# own search cache in TMP while it is less than a day old), installed packages from `winget list`,
# sources from `winget source list`. `winget search`, `winget list` and `winget source list` are
# also Nushell commands that return tables. winget's `-?` help alias cannot be declared as a short
# flag; use `--help`. Original author: Genna.

# The configured sources.
@refresh 1min
export def winget-install-source [] {
    try { ^winget source list | lines | skip 2 | split column ' ' | get column1 } catch { [] }
}

def winget-flagify [name: string, value: any, --short(-s)] {
    let flag_start = if $short { '-' } else { '--' }
    if $value == null or $value == false {
        []
    } else if $value == true {
        [$"($flag_start)($name)"]
    } else {
        [$"($flag_start)($name)", $"($value)"]
    }
}

def winget-trimLoadingSymbol [] {
    str replace -r r#'^[^\w]*'# ""
}

# The ids of the installed packages.
@refresh 10sec
export def winget-uninstall-package-id [] {
    try { winget list | get id | str trim | where $it != '' } catch { [] }
}

# The names of the installed packages.
@refresh 10sec
export def winget-uninstall-package-name [] {
    try { winget list | get name | str trim | str replace "…" "..." } catch { [] }
}

# Package rows from winget's search cache (`winget-packages.csv` in TMP) while it is less than a
# day old, else from a fresh `winget search`. Read-only: the cache is never written here.
def winget-cached-packages [] {
    let dir = ($env.TMP? | default $env.TEMP?)
    let path = if $dir != null { $dir | path join winget-packages.csv }
    if $path != null and ($path | path exists) and (((date now) - (ls $path | first | get modified)) < 1day) {
        open $path
    } else {
        # Chinese characters break parsing; keep only the well-formed `winget` source rows
        winget search | where source == winget | select name id
    }
}

# The names of the packages to install.
@refresh 10min
export def winget-install-name [] {
    try { winget-cached-packages | get name | str replace "…" "" } catch { [] }
}

# The ids of the packages to install, described by name.
@refresh 10min
export def winget-install-id [] {
    try {
        winget-cached-packages
        | each {|p| {value: ($p.id | str replace "…" ""), description: $p.name} }
    } catch { [] }
}

# Install and manage applications.
export extern winget [
    --version(-v)  # Display the version of the tool
    --info         # Display general info of the tool
    --help         # Display the help for this command
]

# Installs the given package
@alias [add]
export extern "winget install" [
    query?: string@winget-install-name          # Package to install
    --query(-q): string@winget-install-name     # The query used to search for a package
    --manifest(-m): path                        # The path to the manifest of the package
    --id: string@winget-install-id              # Filter results by id
    --name: string@winget-install-name          # Filter results by name
    --moniker: string@none                      # Filter results by moniker
    --version(-v): string@none                  # Use the specified version; default is the latest version
    --source(-s): string@winget-install-source  # Find package using the specified source
    --scope: string@[user machine]              # Select install scope (user or machine)
    --exact(-e)                                 # Find package using exact match
    --interactive(-i)                           # Request interactive installation; user input may be needed
    --silent(-h)                                # Request silent installation
    --locale: string@[ar-SA bn-BD bn-IN cs-CZ da-DK de-AT de-CH de-DE el-GR en-AU en-CA en-GB en-IE en-IN en-NZ en-US en-ZA es-AR es-CL es-CO es-ES es-MX es-US fi-FI fr-BE fr-CA fr-CH fr-FR he-IL hi-IN hu-HU id-ID it-CH it-IT jp-JP ko-KR nl-BE nl-NL no-NO pl-PL pt-BR pt-PT ro-RO ru-RU sk-SK sv-SE ta-IN ta-LK th-TH tr-TR zh-CN zh-HK zh-TW]  # Locale to use (BCP47 format)
    --log(-o): path                             # Log location (if supported)
    --override: string@none                     # Override arguments to be passed on to the installer
    --location(-l): path                        # Location to install to (if supported)
    --force                                     # Override the installer hash check
    --accept_package_agreements                 # Accept all licence agreements for packages
    --header: string@none                       # Optional Windows-Package-Manager REST source HTTP header
    --accept_source_agreements                  # Accept all source agreements during source operations
    --help                                      # Display the help for this command
]

# Show information about a package.
@alias [view]
export extern "winget show" [
    pos_query?: string@none                     # Package to show
    --query(-q): string@none                    # The query used to search for a package
    --manifest(-m): string@none                 # The path to the manifest of the application to show
    --id: string@none                           # Filter results by id
    --name: string@none                         # Filter results by name
    --moniker: string@none                      # Filter results by moniker
    --version(-v): string@none                  # Use the specified version; default is the latest version
    --source(-s): string@winget-install-source  # Find package using the specified source
    --exact(-e)                                 # Find package using exact match
    --scope: string@[user machine]              # Select install scope (user or machine). Doesn't work rn, use ^winget
    --architecture(-a): string@none             # Select the architecture to show
    --installer-type: string@none               # Select the installer type to show
    --locale: string@[ar-SA bn-BD bn-IN cs-CZ da-DK de-AT de-CH de-DE el-GR en-AU en-CA en-GB en-IE en-IN en-NZ en-US en-ZA es-AR es-CL es-CO es-ES es-MX es-US fi-FI fr-BE fr-CA fr-CH fr-FR he-IL hi-IN hu-HU id-ID it-CH it-IT jp-JP ko-KR nl-BE nl-NL no-NO pl-PL pt-BR pt-PT ro-RO ru-RU sk-SK sv-SE ta-IN ta-LK th-TH tr-TR zh-CN zh-HK zh-TW]  # Locale to use (BCP47 format)
    --versions                                  # Show available versions of the application
    --header: string@none                       # Optional Windows-Package-Manager REST source HTTP header
    --authentication-mode: string@none          # Specify authentication window preference (silent, silentPreferred or interactive)
    --authentication-account: string@none       # Specify the account to be used for authentication
    --accept_source_agreements                  # Accept all source agreements during source operations
    --help                                      # Display the help for this command
    --wait                                      # Prompts the user to press any key before exiting
    --logs                                      # Open the default logs location
    --open-logs                                 # Open the default logs location
    --verbose                                   # Used to override the logging setting and create a verbose log
    --verbose-logs                              # Used to override the logging setting and create a verbose log
    --nowarn                                    # Suppresses warning outputs
    --ignore-warnings                           # Suppresses warning outputs
    --disable-interactivity                     # Disable interactive prompts
    --proxy: string@none                        # Set a proxy to use for this execution
    --no-proxy                                  # Disable the use of proxy for this execution
]

# Manage sources of packages
export extern "winget source" [
    --help  # Display the help for this command
]

# Add a new source
export extern "winget source add" [
    --name(-n): string@none                            # Name of the source
    --arg(-a): string@none                             # Argument given to the source
    --type(-t): string@[Microsoft.PreIndexed.Package]  # Type of the source
    --header: string@none                              # Optional Windows-Package-Manager REST source HTTP header
    --accept_source_agreements                         # Accept all source agreements during source operations
    --help                                             # Display the help for this command
]

# List current sources
@example "List the sources" "winget source list"
@example "Print the sources as raw CLI output" "winget source list --raw"
export def "winget source list" [
        pos_name?: string, # Name of the source
        --name(-n): string, # Name of the source
        --raw, # Output the raw CLI output instead of structured data
        --show-help(-?) # Display the help for this command
] {
        # `--help` is reserved for Nushell's own help of this command: winget's is `--show-help`.
        let flagify = { |name, value| winget-flagify $name $value }
        let params = ([
                "source"
                "list"
                $pos_name
                (do $flagify name $name)
                (do $flagify help $show_help)
        ] | compact --empty)

        if $raw or $show_help {
                ^winget ...$params
        } else {
                let output = (^winget ...$params | lines)
                if ($output | length) == 1 {
                        $"(ansi light_red)($output | first)(ansi reset)"
                } else {
                        $output | skip 2 | split column -c ' ' | rename Name Argument
                }
        }
}
export alias "winget source ls" = winget source list

# Update current sources
export extern "winget source update" [
    --name(-n): string@none  # Name of the source
    --help                   # Display the help for this command
]

# Alias of `winget source update`
export extern "winget source refresh" [
    --name(-n): string@none  # Name of the source
    --help                   # Display the help for this command
]
# Remove current sources
@alias [rm]
export extern "winget source remove" [
    --name(-n): string@none  # Name of the source
    --help                   # Display the help for this command
]

# Reset sources
export extern "winget source reset" [
    --name(-n): string@none  # Name of the source
    --force                  # Forces the reset of the sources
    --help                   # Display the help for this command
]

# Export current sources
export extern "winget source export" [
    --name(-n): string@none  # Name of the source
    --help                   # Display the help for this command
]

# Find and show basic info of packages
@example "Search for a package" "winget search firefox"
@example "Find a package by exact id" "winget search --id Mozilla.Firefox --exact"
export def "winget search" [
        pos_query?: string,
        --query(-q): string, # The query used to search for a package
        --id: string, # Filter results by id
        --name: string, # Filter results by name
        --moniker: string, # Filter results by moniker
        --tag: string, # Filter results by tag
        --command: string, # Filter results by command
        --source(-s): string@winget-install-source, # Find package using the specified source
        --count(-n): int, # Show no more than specified number of results
        --exact(-e), # Find package using exact match
        --header: string, # Optional Windows-Package-Manager REST source HTTP header
        --accept_source_agreements, # Accept all source agreements during source operations
        --raw, # Output the raw CLI output instead of structured data
        --show-help(-?) # Display the help for this command
] {
        # `--help` is reserved by Nushell for the command's own help: winget's is `--show-help`.
        let flagify = { |name, value| winget-flagify $name $value }

        let params = [
                        "search"
                        $"($pos_query)"
                ]
                | append (
                        [
                                (do $flagify query $query)
                                (do $flagify id $id)
                                (do $flagify name $name)
                                (do $flagify moniker $moniker)
                                (do $flagify tag $tag)
                                (do $flagify command $command)
                                (do $flagify source $source)
                                (do $flagify count $count)
                                (do $flagify exact $exact)
                                (do $flagify header $header)
                                (do $flagify accept_source_agreements $accept_source_agreements)
                                (do $flagify help $show_help)
                        ]
                        | flatten
                        | where { not ($in | is-empty) }
                )

        let output = ^winget ...$params
                | winget-trimLoadingSymbol
        if $raw or $show_help {
                $output
        } else {
                let lines = ($output | detect columns --guess) | rename name id version match source
                if ($lines | length) == 1 {
                        print -e $"(ansi light_red)($output)(ansi reset)"
                        null
                } else {
                        $lines
                }
        }
}
export alias "winget find" = winget search

# Display installed packages in a structured way.
@example "List the installed packages" "winget list"
@example "List one package by id" "winget list --id Mozilla.Firefox"
export def "winget list" [
        pos_query?: string,
        --query(-q): string, # The query used to search for a package
        --id: string, # Filter results by id
        --name: string, # Filter results by name
        --moniker: string, # Filter results by moniker
        --tag: string, # Filter results by tag
        --command: string, # Filter results by command
        --source(-s): string@winget-install-source, # Find package using the specified source
        --count(-n): int, # Show no more than specified number of results
        --exact(-e), # Find package using exact match
        --header: string, # Optional Windows-Package-Manager REST source HTTP header
        --accept_source_agreements, # Accept all source agreements during source operations
        --upgrade_available # Filter results by available upgrade
        --raw, # Output the raw CLI output instead of structured data
        --show-help(-?) # Display the help for this command
] {
        # `--help` is reserved by Nushell for the command's own help: winget's is `--show-help`.
        let flagify = { |name, value| winget-flagify $name $value }

        let params = (
                [
                        "list"
                ]
                | append (
                [
                        $"($pos_query)"
                        (do $flagify query $query)
                        (do $flagify id $id)
                        (do $flagify name $name)
                        (do $flagify moniker $moniker)
                        (do $flagify tag $tag)
                        (do $flagify command $command)
                        # (do $flagify source $source) # see comment below
                        (do $flagify count $count)
                        (do $flagify exact $exact)
                        (do $flagify header $header)
                        (do $flagify accept_source_agreements $accept_source_agreements)
                        (do $flagify upgrade-available $upgrade_available)
                        (do $flagify help $show_help)
                ]
                | flatten
                | where { not ($in | is-empty) })
        )

        let output = ^winget ...$params
        | winget-trimLoadingSymbol
        if $show_help or $raw {
                $output
        } else {
                let lines = ($output | detect columns --guess) | rename name id version available source
                if ($lines | length) == 1 {
                        print -e $"(ansi light_red)($output)(ansi reset)"
                        null        
                } else {
                        $lines
                        # Because of a bug: https://github.com/microsoft/winget-cli/issues/4236
                        # we need to filter it with the "where" command
                        | if ($source | is-not-empty) { $in | where source == $source } else { $in }
                }
        }
}
export alias "winget ls" = winget list

# Add a pin. This subcommand requires that you specify the exact package to pin. If there is any ambiguity, you will be prompted to further filter the add subcommand to an exact application.
export extern "winget pin add" [
    query?: string@none                         # Package to pin
    --query(-q): string@none                    # The query used to search for a package
    --id: string@none                           # Limit search by ID
    --name: string@none                         # Limit search by name
    --moniker: string@none                      # Limit search by moniker listed
    --tag: string@none                          # Limit search by tag listed
    --cmd: string@none                          # Limit search by command
    --command: string@none                      # Limit search by command
    --exact(-e)                                 # Uses exact query string
    --version(-v): string@none                  # Pin exact version, wildcard * can be used as last part, changes pin behavior to gating
    --source(-s): string@winget-install-source  # Restrict search to source
    --header: string@none                       # Optional REST source HTTP header
    --authentication-mode: string@none          # Specify authentication window preference (silent, silentPreferred or interactive)
    --authentication-account: string@none       # Specify the account to be used for authentication
    --accept-source-agreements                  # Accept all source agreements during source operations
    --force                                     # Override the installer hash check
    --blocking                                  # Block from upgrading until the pin is removed, preventing override arguments. Changes pin behavior to be blocking
    --installed: string@none                    # Pin a specific installed version
    --help                                      # Display the help for this command
    --wait                                      # Prompts the user to press any key before exiting
    --logs                                      # Open the default logs location
    --open-logs                                 # Open the default logs location
    --verbose                                   # Override the logging setting and create a verbose log
    --verbose-logs                              # Override the logging setting and create a verbose log
    --nowarn                                    # Suppress waring outputs
    --ignore-warnings                           # Suppress waring outputs
    --disable-interactivity                     # Disable interactive prompts
    --proxy: string@none                        # Use a proxy
    --no-proxy                                  # Do not use a proxy
]

# Remove a pin. This subcommand requires that you specify the exact package pin to remove. If there is any ambiguity, you will be prompted to further filter the remove subcommand to an exact application.
export extern "winget pin remove" [
    query?: string@none                         # Package to unpin
    --query(-q): string@none                    # The query used to search for a package
    --id: string@none                           # Limit search by ID
    --name: string@none                         # Limit search by name
    --moniker: string@none                      # Limit search by moniker listed
    --source(-s): string@winget-install-source  # Restrict search to source
    --tag: string@none                          # Limit search by tag listed
    --cmd: string@none                          # Limit search by command
    --command: string@none                      # Limit search by command
    --exact(-e)                                 # Uses exact query string
    --header: string@none                       # Optional REST source HTTP header
    --authentication-mode: string@none          # Specify authentication window preference (silent, silentPreferred or interactive)
    --authentication-account: string@none       # Specify the account to be used for authentication
    --accept-source-agreements                  # Accept all source agreements during source operations
    --installed: string@none                    # Pin a specific installed version
    --help                                      # Display the help for this command
    --wait                                      # Prompts the user to press any key before exiting
    --logs                                      # Open the default logs location
    --open-logs                                 # Open the default logs location
    --verbose                                   # Override the logging setting and create a verbose log
    --verbose-logs                              # Override the logging setting and create a verbose log
    --nowarn                                    # Suppress waring outputs
    --ignore-warnings                           # Suppress waring outputs
    --disable-interactivity                     # Disable interactive prompts
    --proxy: string@none                        # Use a proxy
    --no-proxy                                  # Do not use a proxy
]

# List all current pins
export extern "winget pin list" [
    query?: string@none                         # Package to list the pins of
    --query(-q): string@none                    # The query used to search for a package
    --id: string@none                           # Limit search by ID
    --name: string@none                         # Limit search by name
    --moniker: string@none                      # Limit search by moniker listed
    --source(-s): string@winget-install-source  # Restrict search to source
    --tag: string@none                          # Limit search by tag listed
    --cmd: string@none                          # Limit search by command
    --command: string@none                      # Limit search by command
    --exact(-e)                                 # Uses exact query string
    --header: string@none                       # Optional REST source HTTP header
    --authentication-mode: string@none          # Specify authentication window preference (silent, silentPreferred or interactive)
    --authentication-account: string@none       # Specify the account to be used for authentication
    --accept-source-agreements                  # Accept all source agreements during source operations
    --help                                      # Display the help for this command
    --wait                                      # Prompts the user to press any key before exiting
    --logs                                      # Open the default logs location
    --open-logs                                 # Open the default logs location
    --verbose                                   # Override the logging setting and create a verbose log
    --verbose-logs                              # Override the logging setting and create a verbose log
    --nowarn                                    # Suppress waring outputs
    --ignore-warnings                           # Suppress waring outputs
    --disable-interactivity                     # Disable interactive prompts
    --proxy: string@none                        # Use a proxy
    --no-proxy                                  # Do not use a proxy
]

# Reset all pins. Without --force, shows all that would be removed. With --force, removes them.
export extern "winget pin reset" [
    --force                                     # Direct run the command and continue with non security related issues
    --source(-s): string@winget-install-source  # Restrict search to source
    --help                                      # Display the help for this command
    --wait                                      # Prompts the user to press any key before exiting
    --logs                                      # Open the default logs location
    --open-logs                                 # Open the default logs location
    --verbose                                   # Override the logging setting and create a verbose log
    --verbose-logs                              # Override the logging setting and create a verbose log
    --nowarn                                    # Suppress waring outputs
    --ignore-warnings                           # Suppress waring outputs
    --disable-interactivity                     # Disable interactive prompts
    --proxy: string@none                        # Use a proxy
    --no-proxy                                  # Do not use a proxy
]

def "winget upgrades" [] {
    let output = ^winget upgrade | winget-trimLoadingSymbol
        
    # Do nothing when no upgrades available
    if ( ($output | str starts-with 'No') or ($output | str starts-with '0') ) { return }
        
    let lines = $output | lines
    let head = $lines | first
    let rest = $lines | skip 2
        
    let colnames = [ Name Id Version Available Source ]
    # We must be unicode aware in determining and using index; winget uses `…` elippses to hide overflow
    let cols = $colnames | each {|col| $head | {name: $col i: ($head | str index-of $col --grapheme-clusters) } }
        
    let dirty = $rest | each {|line|
        let chars = $line | split chars
        {
            name:      ( $chars | slice ($cols.0.i)..($cols.1.i - 1) | str join | str trim )
            id:        ( $chars | slice ($cols.1.i)..($cols.2.i - 1) | str join | str trim )
            version:   ( $chars | slice ($cols.2.i)..($cols.3.i - 1) | str join | str trim )
            available: ( $chars | slice ($cols.3.i)..($cols.4.i - 1) | str join | str trim )
            source:    ( $chars | slice ($cols.4.i).. | str join | str trim )
        }
    }
    # Reject footer lines, in a best effort approach, because there is no clear separator or definitely identifiable form change.
    # We expect `x upgrades available.` to follow the table. Then maybe `x package(s) have version numbers that cannot be determined. Use --include-unknown to see all results.`
    return ($dirty | take until {|x| $x.source == '' })
}

# Upgrades the given package
@alias [update]
export extern "winget upgrade" [
    query?: string@none                         # Package to upgrade
    --query(-q): string@none                    # The query used to search for a package
    --manifest(-m): path                        # The path to the manifest of the package
    --id: string@none                           # Filter results by id
    --name: string@none                         # Filter results by name
    --moniker: string@none                      # Filter results by moniker
    --version(-v): string@none                  # Use the specified version; default is the latest version
    --source(-s): string@winget-install-source  # Find package using the specified source
    --exact(-e)                                 # Find package using exact match
    --interactive(-i)                           # Request interactive installation; user input may be needed
    --silent(-h)                                # Request silent installation
    --log(-o): path                             # Log location (if supported)
    --override: string@none                     # Override arguments to be passed on to the installer
    --location(-l): path                        # Location to install to (if supported)
    --force                                     # Override the installer hash check
    --accept_package_agreements                 # Accept all licence agreements for packages
    --header: string@none                       # Optional Windows-Package-Manager REST source HTTP header
    --accept_source_agreements                  # Accept all source agreements during source operations
    --all                                       # Update all installed packages to latest if available
    --help                                      # Display the help for this command
]

# Uninstalls the given package
@alias [remove rm]
export extern "winget uninstall" [
    query?: string@winget-uninstall-package-name       # Package to uninstall
    --query(-q): string@winget-uninstall-package-name  # The query used to search for a package
    --manifest(-m): path                               # The path to the manifest of the package
    --id: string@winget-uninstall-package-id           # Filter results by id
    --name: string@winget-uninstall-package-name       # Filter results by name
    --moniker: string@none                             # Filter results by moniker
    --version(-v): string@none                         # Use the specified version; default is the latest version
    --source(-s): string@winget-install-source         # Find package using the specified source
    --exact(-e)                                        # Find package using exact match
    --interactive(-i)                                  # Request interactive installation; user input may be needed
    --silent(-h)                                       # Request silent installation
    --log(-o): path                                    # Log location (if supported)
    --help                                             # Display the help for this command
]

# Helper to hash installer files
export extern "winget hash" [
    file?: path       # File to be hashed
    --file(-f): path  # File to be hashed
    --msix(-m)        # Input file will be treated as msix; signature hash will be provided if signed
    --help            # Display the help for this command
]

# Validates a manifest file
export extern "winget validate" [
    manifest?: path   # The path to the manifest to be validated
    --manifest: path  # The path to the manifest to be validated
    --help            # Display the help for this command
]

# Open settings or set administrator settings
export extern "winget settings" [
    --enable: string@none   # Enables the specific administrator setting
    --disable: string@none  # Disables the specific administrator setting
    --help                  # Display the help for this command
]

# Shows the status of experimental features
export extern "winget features" [
    --help  # Display the help for this command
]

# Exports a list of the installed packages
export extern "winget export" [
    output?: path                               # File where the result is to be written
    --output(-o): path                          # File where the result is to be written
    --source(-s): string@winget-install-source  # Export packages from the specified source
    --include-versions                          # Include package versions in produced file
    --accept_source_agreements                  # Accept all source agreements during source operations
    --help                                      # Display the help for this command
]

# Install every package of an export file.
export extern "winget import" [
    import_file?: path           # File describing the packages to install
    --import-file(-i): path      # File describing the packages to install
    --ignore-unavailable         # Ignore unavailable packages
    --ignore-versions            # Ignore package versions
    --accept_package_agreements  # Accept all licence agreements for packages
    --accept_source_agreements   # Accept all source agreements during source operations
]
