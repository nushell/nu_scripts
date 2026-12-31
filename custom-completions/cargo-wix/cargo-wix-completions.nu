# Completions for cargo-wix, which builds a Windows installer (.msi) with the WiX Toolset, in the
# completion language. Load with `use cargo-wix-completions.nu *`.

# --- Sources --------------------------------------------------------------------------------------

const CARGO_WIX_TEMPLATES = {
    WXS: "The WiX source, wix/main.wxs"
    Apache-2.0: "The Apache 2.0 license, as an RTF EULA"
    GPL-3.0: "The GPL 3.0 license, as an RTF EULA"
    MIT: "The MIT license, as an RTF EULA"
}

const CARGO_WIX_TIMESTAMPS = {
    Comodo: "Comodo's timestamp server"
    Verisign: "Verisign's timestamp server"
}

const CARGO_WIX_CULTURES = {
    en-US: "English (United States, default)"
    en-GB: "English (United Kingdom)"
    de-DE: "German"
    es-ES: "Spanish"
    fr-FR: "French"
    it-IT: "Italian"
    ja-JP: "Japanese"
    ko-KR: "Korean"
    nl-NL: "Dutch"
    pl-PL: "Polish"
    pt-BR: "Portuguese (Brazil)"
    pt-PT: "Portuguese (Portugal)"
    ru-RU: "Russian"
    sv-SE: "Swedish"
    tr-TR: "Turkish"
    uk-UA: "Ukrainian"
    zh-CN: "Chinese (Simplified)"
    zh-TW: "Chinese (Traditional)"
}

const CARGO_WIX_PROFILES = {
    release: "The release profile (default)"
    dev: "The dev profile"
}

# The output of a program, or nothing when it fails or is missing; never installs toolchains.
def cargo-wix-quietly [command: closure]: nothing -> string {
    let run = try { with-env {RUSTUP_AUTO_INSTALL: '0'} { do $command | complete } } catch { return '' }
    if $run.exit_code == 0 { $run.stdout } else { '' }
}

# The packages of the workspace (`cargo metadata --no-deps --offline`).
def cargo-wix-packages []: nothing -> table<value: string, description: string> {
    let meta = try { cargo-wix-quietly { ^cargo metadata --format-version 1 --no-deps --offline --color never } | from json } catch { {} }
    $meta.packages? | default [] | each {|p| {value: $p.name, description: $"v($p.version)"} }
}

# The profiles of Cargo.toml, and Cargo's own.
def cargo-wix-profiles []: nothing -> table<value: string, description: string> {
    let custom = if ('Cargo.toml' | path exists) {
        try { open Cargo.toml | get -o profile | default {} | columns | each {|p| {value: $p, description: 'profile of Cargo.toml'} } } catch { [] }
    } else { [] }
    $custom ++ ($CARGO_WIX_PROFILES | transpose value description) | uniq-by value
}

# The Windows targets rustc knows.
@refresh once
def cargo-wix-targets []: nothing -> list<string> {
    cargo-wix-quietly { ^rustc --print target-list } | lines | where $it =~ 'windows'
}

# Options of the WiX source and EULA that `init` and `print` write
type cargo-wix-template-flags = (
    --banner(-b): path  # Image for the banner of the dialogs (493x58 .bmp)
    --binary(-B)*: path  # Executable to install, instead of the package's binaries
    --description(-d): string  # Description of the product
    --dialog(-D): path  # Image for the welcome dialog (493x312 .bmp)
    --eula(-e): path  # License agreement to show (.rtf)
    --license(-l): path  # License file to install with the product
    --manufacturer(-m): string  # Manufacturer of the product
    --owner(-O): string  # Copyright holder for a generated EULA
    --package(-p): string@cargo-wix-packages  # Package of the workspace
    --path-guid: string  # GUID of the PATH component
    --product-icon: path  # Icon for Add/Remove Programs (.ico)
    --product-name: string  # Name of the product
    --upgrade-guid: string  # GUID of the UpgradeCode
    --url(-u): string  # Help URL for Add/Remove Programs
    --year(-y): string  # Copyright year for a generated EULA
    --verbose(-v)*  # Say more
    --help(-h)  # Print help
)

# --- cargo wix ------------------------------------------------------------------------------------

# Build the project and an .msi installer for it.
export extern "cargo wix" [
    input?: path  # Cargo.toml of the package
    --bin-path(-b): directory  # Directory of the WiX Toolset's candle and light
    --culture(-c): string@$CARGO_WIX_CULTURES | string  # Culture of the installer's dialogs
    --compiler-arg(-C)*: string  # Argument for the WiX compiler (candle)
    --linker-arg(-L)*: string  # Argument for the WiX linker (light)
    --dbg-build(-d)  # Build with the dev profile
    --dbg-name(-D)  # Add -debug to the installer's name
    --profile: string@cargo-wix-profiles  # Build with this profile
    --target(-t): string@cargo-wix-targets  # Build for this target
    --include(-I)*: path  # Another WiX source to compile
    --install-version(-i): string  # Version of the installer, instead of the package's
    --locale(-l): path  # WiX localization file (.wxl)
    --name(-n): string  # Name of the installer file
    --no-build  # Use the binaries already built
    --target-bin-dir: directory  # Directory of the built binaries
    --nocapture  # Show the output of cargo, candle and light
    --install  # Run the installer once it is built
    --output(-o): path  # File or directory to write the installer to (default: target/wix)
    --package(-p): string@cargo-wix-packages  # Package of the workspace
    --verbose(-v)*  # Say more
    --help(-h)  # Print help
    --version(-V)  # Print the version
]

# Remove target/wix.
export extern "cargo wix clean" [
    input?: path  # Cargo.toml of the package
    --verbose(-v)*  # Say more
    --help(-h)  # Print help
]

# Write wix/main.wxs, and a license, from Cargo.toml.
export extern "cargo wix init" [
    input?: path  # Cargo.toml of the package
    --force  # Overwrite the files that exist
    --output(-o): directory  # Directory to write to (default: wix)
    ...cargo-wix-template-flags
]

# Print a template: the WiX source or a license.
export extern "cargo wix print" [
    template: string@$CARGO_WIX_TEMPLATES  # Template to print
    input?: path  # Cargo.toml of the package
    --output(-o): path  # File to write to (default: stdout)
    ...cargo-wix-template-flags
]

# Remove target/wix and wix.
export extern "cargo wix purge" [
    input?: path  # Cargo.toml of the package
    --verbose(-v)*  # Say more
    --help(-h)  # Print help
]

# Sign the installer with signtool.
export extern "cargo wix sign" [
    input?: path  # Cargo.toml of the package
    --bin-path(-b): directory  # Directory of signtool
    --description(-d): string  # Description shown when the installer asks for elevation
    --homepage(-u): string  # Homepage shown when the installer asks for elevation
    --installer(-i): path  # Installer to sign
    --nocapture  # Show the output of signtool
    --product-name: string  # Product name shown when the installer asks for elevation
    --package(-p): string@cargo-wix-packages  # Package of the workspace
    --timestamp(-t): string@$CARGO_WIX_TIMESTAMPS | string  # Timestamp server, by name or URL
    --verbose(-v)*  # Say more
    --help(-h)  # Print help
]
