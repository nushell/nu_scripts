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
    if $path != null and ($path | path exists) and (((date now) - (%ls $path | first | get modified)) < 1day) {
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

# Winget shared options
type winget-flags-1 = (
    --query(-q): string  # The query used to search for a package
    --id: string  # Limit search by ID
    --name: string  # Limit search by name
    --moniker: string  # Limit search by moniker listed
    --tag: string  # Limit search by tag listed
    --cmd: string  # Limit search by command
    --command: string  # Limit search by command
    --exact(-e)  # Uses exact query string
    --source(-s): string@winget-install-source  # Restrict search to source
    --header: string  # Optional REST source HTTP header
    --authentication-mode: string  # Specify authentication window preference (silent, silentPreferred or interactive)
    --authentication-account: string  # Specify the account to be used for authentication
    --accept-source-agreements  # Accept all source agreements during source operations
    --help  # Display the help for this command
    --wait  # Prompts the user to press any key before exiting
    --logs  # Open the default logs location
    --open-logs  # Open the default logs location
    --verbose  # Override the logging setting and create a verbose log
    --verbose-logs  # Override the logging setting and create a verbose log
    --nowarn  # Suppress waring outputs
    --ignore-warnings  # Suppress waring outputs
    --disable-interactivity  # Disable interactive prompts
    --proxy: string  # Use a proxy
    --no-proxy  # Do not use a proxy
)

# Winget shared options
type winget-flags-2 = (
    --manifest(-m): path  # The path to the manifest of the package
    --moniker: string  # Filter results by moniker
    --version(-v): string  # Use the specified version; default is the latest version
    --source(-s): string@winget-install-source  # Find package using the specified source
    --exact(-e)  # Find package using exact match
    --interactive(-i)  # Request interactive installation; user input may be needed
    --silent(-h)  # Request silent installation
    --log(-o): path  # Log location (if supported)
    --help  # Display the help for this command
)

# Install and manage applications.
@example "Search for a package" "winget search <package>"
@example "List all packages installed that can be managed with `winget`" "winget ls -s winget"
@example "Import packages from a file, or export installed packages to a file" "winget <import_export> <--import-file_--output> <path_to_file>"
export extern winget [
    --version(-v)  # Display the version of the tool
    --info         # Display general info of the tool
    --help         # Display the help for this command
]

# Installs the given package
@example "Install a package (use `--source` when package is available from multiple sources)" "winget add <package>"
export extern "winget install(add)" [
    query?: string@winget-install-name          # Package to install
    --query(-q): string@winget-install-name     # The query used to search for a package
    ...winget-flags-2
    --id: string@winget-install-id              # Filter results by id
    --name: string@winget-install-name          # Filter results by name
    --scope: string@[user machine]              # Select install scope (user or machine)
    --locale: string@[ar-SA bn-BD bn-IN cs-CZ da-DK de-AT de-CH de-DE el-GR en-AU en-CA en-GB en-IE en-IN en-NZ en-US en-ZA es-AR es-CL es-CO es-ES es-MX es-US fi-FI fr-BE fr-CA fr-CH fr-FR he-IL hi-IN hu-HU id-ID it-CH it-IT jp-JP ko-KR nl-BE nl-NL no-NO pl-PL pt-BR pt-PT ro-RO ru-RU sk-SK sv-SE ta-IN ta-LK th-TH tr-TR zh-CN zh-HK zh-TW]  # Locale to use (BCP47 format)
    --override: string                     # Override arguments to be passed on to the installer
    --location(-l): path                        # Location to install to (if supported)
    --force                                     # Override the installer hash check
    --accept-package-agreements                 # Accept all licence agreements for packages
    --header: string                       # Optional Windows-Package-Manager REST source HTTP header
    --accept-source-agreements                  # Accept all source agreements during source operations
]

# Show information about a package.
@example "Display information about a package" "winget show <package>"
export extern "winget show(view)" [
    pos_query?: string                     # Package to show
    --query(-q): string                    # The query used to search for a package
    --manifest(-m): string                 # The path to the manifest of the application to show
    --id: string                           # Filter results by id
    --name: string                         # Filter results by name
    --moniker: string                      # Filter results by moniker
    --version(-v): string                  # Use the specified version; default is the latest version
    --source(-s): string@winget-install-source  # Find package using the specified source
    --exact(-e)                                 # Find package using exact match
    --scope: string@[user machine]              # Select install scope (user or machine). Doesn't work rn, use ^winget
    --architecture(-a): string             # Select the architecture to show
    --installer-type: string               # Select the installer type to show
    --locale: string@[ar-SA bn-BD bn-IN cs-CZ da-DK de-AT de-CH de-DE el-GR en-AU en-CA en-GB en-IE en-IN en-NZ en-US en-ZA es-AR es-CL es-CO es-ES es-MX es-US fi-FI fr-BE fr-CA fr-CH fr-FR he-IL hi-IN hu-HU id-ID it-CH it-IT jp-JP ko-KR nl-BE nl-NL no-NO pl-PL pt-BR pt-PT ro-RO ru-RU sk-SK sv-SE ta-IN ta-LK th-TH tr-TR zh-CN zh-HK zh-TW]  # Locale to use (BCP47 format)
    --versions                                  # Show available versions of the application
    --header: string                       # Optional Windows-Package-Manager REST source HTTP header
    --authentication-mode: string          # Specify authentication window preference (silent, silentPreferred or interactive)
    --authentication-account: string       # Specify the account to be used for authentication
    --accept-source-agreements                  # Accept all source agreements during source operations
    --help                                      # Display the help for this command
    --wait                                      # Prompts the user to press any key before exiting
    --logs                                      # Open the default logs location
    --open-logs                                 # Open the default logs location
    --verbose                                   # Used to override the logging setting and create a verbose log
    --verbose-logs                              # Used to override the logging setting and create a verbose log
    --nowarn                                    # Suppresses warning outputs
    --ignore-warnings                           # Suppresses warning outputs
    --disable-interactivity                     # Disable interactive prompts
    --proxy: string                        # Set a proxy to use for this execution
    --no-proxy                                  # Disable the use of proxy for this execution
]

# Manage sources of packages
export extern "winget source" [
    --help  # Display the help for this command
]

# Add a new source
export extern "winget source add" [
    --name(-n): string                            # Name of the source
    --arg(-a): string                             # Argument given to the source
    --type(-t): string@[Microsoft.PreIndexed.Package]  # Type of the source
    --header: string                              # Optional Windows-Package-Manager REST source HTTP header
    --accept-source-agreements                         # Accept all source agreements during source operations
    --help                                             # Display the help for this command
]

# List current sources
@example "List the sources" { winget source list }
@example "Print the sources as raw CLI output" { winget source list --raw }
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
    --name(-n): string  # Name of the source
    --help                   # Display the help for this command
]

# Alias of `winget source update`
export extern "winget source refresh" [
    --name(-n): string  # Name of the source
    --help                   # Display the help for this command
]
# Remove current sources
export extern "winget source remove(rm)" [
    --name(-n): string  # Name of the source
    --help                   # Display the help for this command
]

# Reset sources
export extern "winget source reset" [
    --name(-n): string  # Name of the source
    --force                  # Forces the reset of the sources
    --help                   # Display the help for this command
]

# Export current sources
export extern "winget source export" [
    --name(-n): string  # Name of the source
    --help                   # Display the help for this command
]

# Find and show basic info of packages
@example "Search for a package" { winget search firefox }
@example "Find a package by exact id" { winget search --id Mozilla.Firefox --exact }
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
        --accept-source-agreements, # Accept all source agreements during source operations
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
                                (do $flagify accept-source-agreements $accept_source_agreements)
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
@example "List the installed packages" { winget list }
@example "List one package by id" { winget list --id Mozilla.Firefox }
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
        --accept-source-agreements, # Accept all source agreements during source operations
        --upgrade-available # Filter results by available upgrade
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
                        (do $flagify accept-source-agreements $accept_source_agreements)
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
    query?: string                         # Package to pin
    ...winget-flags-1
    --version(-v): string                  # Pin exact version, wildcard * can be used as last part, changes pin behavior to gating
    --force                                     # Override the installer hash check
    --blocking                                  # Block upgrades, even with override arguments, until the pin is removed
    --installed: string                    # Pin a specific installed version
]

# Remove a pin. This subcommand requires that you specify the exact package pin to remove. If there is any ambiguity, you will be prompted to further filter the remove subcommand to an exact application.
export extern "winget pin remove" [
    query?: string                         # Package to unpin
    ...winget-flags-1
    --installed: string                    # Pin a specific installed version
]

# List all current pins
export extern "winget pin list" [
    query?: string                         # Package to list the pins of
    ...winget-flags-1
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
    --proxy: string                        # Use a proxy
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
@example "Upgrade all packages to the latest versions" "winget upgrade -r"
export extern "winget upgrade(update)" [
    query?: string                         # Package to upgrade
    --query(-q): string                    # The query used to search for a package
    ...winget-flags-2
    --id: string                           # Filter results by id
    --name: string                         # Filter results by name
    --override: string                     # Override arguments to be passed on to the installer
    --location(-l): path                        # Location to install to (if supported)
    --force                                     # Override the installer hash check
    --accept-package-agreements                 # Accept all licence agreements for packages
    --header: string                       # Optional Windows-Package-Manager REST source HTTP header
    --accept-source-agreements                  # Accept all source agreements during source operations
    --all                                       # Update all installed packages to latest if available
]

# Uninstalls the given package
@example "Remove a package (Note: `remove` can also be used instead of `uninstall`)" "winget rm <package>"
export extern "winget uninstall(remove rm)" [
    query?: string@winget-uninstall-package-name       # Package to uninstall
    --query(-q): string@winget-uninstall-package-name  # The query used to search for a package
    ...winget-flags-2
    --id: string@winget-uninstall-package-id           # Filter results by id
    --name: string@winget-uninstall-package-name       # Filter results by name
]

# Helper to hash installer files
export extern "winget hash" [
    file?: path       # File to be hashed
    --file(-f): path  # File to be hashed
    --msix(-m)        # Input file will be treated as msix; signature hash will be provided if signed
    --help            # Display the help for this command
]

# Validates a manifest file
@example "Validate manifests before submitting a PR to the winget-pkgs repository" "winget validate <path_to_manifest>"
export extern "winget validate" [
    manifest?: path   # The path to the manifest to be validated
    --manifest: path  # The path to the manifest to be validated
    --help            # Display the help for this command
]

# Open settings or set administrator settings
export extern "winget settings" [
    --enable: string   # Enables the specific administrator setting
    --disable: string  # Disables the specific administrator setting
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
    --accept-source-agreements                  # Accept all source agreements during source operations
    --help                                      # Display the help for this command
]

# Install every package of an export file.
export extern "winget import" [
    import_file?: path           # File describing the packages to install
    --import-file(-i): path      # File describing the packages to install
    --ignore-unavailable         # Ignore unavailable packages
    --ignore-versions            # Ignore package versions
    --accept-package-agreements  # Accept all licence agreements for packages
    --accept-source-agreements   # Accept all source agreements during source operations
]

# Manage pins, which hold packages back from upgrades.
export extern "winget pin" [
    --help  # Display the help for this command
]

# Download the installer of a package without installing it.
export extern "winget download" [
    query?: string@winget-install-name               # Package to download
    --query(-q): string@winget-install-name          # The query used to search for a package
    --manifest(-m): path                             # The path to the manifest of the package
    --id: string@winget-install-id                   # Filter results by id
    --name: string@winget-install-name               # Filter results by name
    --moniker: string                                # Filter results by moniker
    --version(-v): string                            # Use the specified version; default is the latest version
    --source(-s): string@winget-install-source       # Find package using the specified source
    --scope: string@[user machine]                   # Select the installer scope
    --architecture(-a): string@[x86 x64 arm arm64]   # Select the architecture
    --installer-type: string@[msix msi appx exe zip inno nullsoft wix burn portable]  # Select the installer type
    --locale: string                                 # Locale to use (BCP47 format)
    --download-directory(-d): directory              # Directory to save the installer in
    --exact(-e)                                      # Find package using exact match
    --log(-o): path                                  # Log location (if supported)
    --ignore-security-hash                           # Ignore the installer hash check
    --skip-dependencies                              # Skip the dependencies of the package
    --skip-microsoft-store-package-license           # Skip the offline license of Microsoft Store packages
    --platform: string@[Windows.Desktop Windows.Universal Windows.IoT Windows.Team Windows.Holographic]  # Select the target platform
    --os-version: string                             # Select the target OS version
    --header: string                                 # Optional Windows-Package-Manager REST source HTTP header
    --authentication-mode: string@[silent silentPreferred interactive]  # Specify authentication window preference
    --authentication-account: string                 # Specify the account to be used for authentication
    --accept-package-agreements                      # Accept all licence agreements for packages
    --accept-source-agreements                       # Accept all source agreements during source operations
    --help                                           # Display the help for this command
]

# Repair an installed package.
export extern "winget repair" [
    query?: string@winget-uninstall-package-name       # Package to repair
    --query(-q): string@winget-uninstall-package-name  # The query used to search for a package
    --manifest(-m): path                               # The path to the manifest of the package
    --id: string@winget-uninstall-package-id           # Filter results by id
    --name: string@winget-uninstall-package-name       # Filter results by name
    --moniker: string                                  # Filter results by moniker
    --version(-v): string                              # Use the specified version
    --source(-s): string@winget-install-source         # Find package using the specified source
    --exact(-e)                                        # Find package using exact match
    (
        --interactive(-i)                              # Request interactive repair; user input may be needed
        | --silent(-h)                                 # Request silent repair
    )?
    --log(-o): path                                    # Log location (if supported)
    --force                                            # Run even when checks other than security fail
    --accept-package-agreements                        # Accept all licence agreements for packages
    --accept-source-agreements                         # Accept all source agreements during source operations
    --help                                             # Display the help for this command
]

# Bring the system to the state a configuration file describes.
export extern "winget configure" [
    file?: path                                # The configuration file
    --file(-f): path                           # The configuration file
    --module-path: directory                   # Where to keep the modules the configuration needs
    --processor-path: path                     # The DSC v3 processor to use
    --history(-h): string                      # A configuration of the history, by its identifier
    --accept-configuration-agreements          # Accept the configuration's security warning
    --suppress-initial-details                 # Do not show the details of the configuration first
    --enable                                   # Enable the configuration feature
    --disable                                  # Disable the configuration feature
    --help                                     # Display the help for this command
]

# Show the details of a configuration file.
export extern "winget configure show" [
    file?: path                                # The configuration file
    --file(-f): path                           # The configuration file
    --history(-h): string                      # A configuration of the history, by its identifier
    --output(-o): path                         # Write the configuration of the history to this file
    --help                                     # Display the help for this command
]

# Check whether the system is in the state a configuration file describes.
export extern "winget configure test" [
    file?: path                                # The configuration file
    --file(-f): path                           # The configuration file
    --module-path: directory                   # Where to keep the modules the configuration needs
    --history(-h): string                      # A configuration of the history, by its identifier
    --accept-configuration-agreements          # Accept the configuration's security warning
    --suppress-initial-details                 # Do not show the details of the configuration first
    --help                                     # Display the help for this command
]

# Validate a configuration file.
export extern "winget configure validate" [
    file?: path                                # The configuration file
    --file(-f): path                           # The configuration file
    --module-path: directory                   # Where to keep the modules the configuration needs
    --help                                     # Display the help for this command
]

# Write the installed packages, or one resource, as a configuration file.
export extern "winget configure export" [
    --output(-o): path                                # The configuration file to write
    --package-id: string@winget-uninstall-package-id  # Export this installed package
    --module: string                                  # The module of the resource to export
    --resource: string                                # The resource to export
    --all                                             # Export every installed package
    --include-versions                                # Include package versions
    --source(-s): string@winget-install-source        # Export packages from the specified source
    --help                                            # Display the help for this command
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
