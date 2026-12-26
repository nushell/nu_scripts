# Completions for cargo-embed (probe-rs), which flashes a microcontroller and opens RTT and GDB as
# Embed.toml says, in the completion language.
# Load with `use cargo-embed-completions.nu *`.

# --- Sources --------------------------------------------------------------------------------------

const CARGO_EMBED_PROTOCOLS = {
    swd: "Serial Wire Debug"
    jtag: "JTAG"
}

# Common debug probes, by USB vendor and product ID.
@refresh once
def cargo-embed-usb-probes []: nothing -> table<vid: string, pid: string, description: string> {
    [
        [vid pid description];
        ["0483" "3748" "STMicroelectronics ST-LINK/V2"]
        ["0483" "374b" "STMicroelectronics ST-LINK/V2-1"]
        ["0483" "374e" "STMicroelectronics ST-LINK/V3"]
        ["0483" "374f" "STMicroelectronics ST-LINK/V3 (bridge)"]
        ["0483" "3754" "STMicroelectronics ST-LINK/V3E"]
        ["1366" "0101" "SEGGER J-Link"]
        ["1366" "0105" "SEGGER J-Link OB"]
        ["1366" "1015" "SEGGER J-Link Plus / Ultra"]
        ["0d28" "0204" "ARM DAPLink / CMSIS-DAP"]
        ["2e8a" "000c" "Raspberry Pi Debug Probe (CMSIS-DAP)"]
        ["2e8a" "0004" "Raspberry Pi Picoprobe"]
        ["303a" "1001" "Espressif USB JTAG/serial debug unit"]
        ["0403" "6010" "FTDI FT2232H dual-channel JTAG/SWD"]
        ["0403" "6014" "FTDI FT232H single-channel JTAG/SWD"]
        ["1a86" "8010" "WCH-LinkE RISC-V / ARM SWD probe"]
        ["1fc9" "0090" "NXP LPC-Link2"]
        ["03eb" "2141" "Microchip Atmel-ICE"]
        ["1d50" "6018" "Black Magic Probe"]
    ]
}

# The profiles of Embed.toml, .embed.toml, Embed.local.toml and .embed.local.toml (or their JSON and
# YAML forms), and of `--config-file`.
@refresh --watch [Embed.toml .embed.toml Embed.local.toml .embed.local.toml Embed.json Embed.yaml Embed.yml]
def cargo-embed-profiles [--config-file: string, --work-dir: string]: nothing -> table<value: string, description: string> {
    let base = if ($work_dir | is-empty) { $env.PWD } else { $work_dir }
    mut files = []
    for stem in [".embed" "Embed" ".embed.local" "Embed.local"] {
        for ext in ["toml" "json" "yaml" "yml"] {
            let p = $base | path join $"($stem).($ext)"
            if ($p | path exists) { $files = ($files | append $p) }
        }
    }
    if ($config_file | is-not-empty) and ($config_file | path exists) {
        $files = ($files | append $config_file)
    }
    let from_files = $files | each {|f|
        try {
            open $f | transpose value section
            | where {|r| (($r.section | describe) | str starts-with "record") }
            | each {|r|
                let chip = $r.section | get -o general.chip | default ""
                let proto = $r.section | get -o probe.protocol | default ""
                let rtt = if ($r.section | get -o rtt.enabled | default false) { "RTT" } else { "" }
                let gdb = if ($r.section | get -o gdb.enabled | default false) { "GDB" } else { "" }
                let parts = ([$chip $proto $rtt $gdb] | where $it != "" | str join " · ")
                let src = $f | path basename
                {value: $r.value, description: (if ($parts | is-empty) { $"Profile in ($src)" } else { $"($parts) (($src))" })}
            }
        } catch { [] }
    } | flatten
    let default_row = [{value: default, description: "Built-in default Embed profile"}]
    ($from_files ++ ($default_row | where value not-in ($from_files | get -o value | default []))) | uniq-by value
}

# The chips Embed.toml names, and common probe-rs chips.
@refresh --watch [Embed.toml .embed.toml]
def cargo-embed-chips [--config-file: string, --work-dir: string]: nothing -> table<value: string, description: string> {
    let base = if ($work_dir | is-empty) { $env.PWD } else { $work_dir }
    let cfg_chips = ["Embed.toml" ".embed.toml" ($config_file | default "")] | where $it != "" | each {|fn|
        let p = if ($fn | path type) == "file" { $fn } else { $base | path join $fn }
        if ($p | path exists) {
            try {
                open $p | transpose prof sec | each {|r|
                    let c = $r.sec | get -o general.chip | default ""
                    if ($c | is-empty) { null } else { {value: $c, description: $"Configured in [($r.prof).general]"} }
                } | compact
            } catch { [] }
        } else { [] }
    } | flatten
    let common = [
        [value description];
        ["nRF52840_xxAA" "Nordic nRF52840 Cortex-M4F SoC"]
        ["nRF52832_xxAA" "Nordic nRF52832 Cortex-M4F SoC"]
        ["nRF5340_xxAA" "Nordic nRF5340 dual-core Cortex-M33 SoC"]
        ["nRF9160_xxAA" "Nordic nRF9160 LTE-M/NB-IoT SiP"]
        ["RP2040" "Raspberry Pi RP2040 dual-core Cortex-M0+"]
        ["RP235x" "Raspberry Pi RP2350 Cortex-M33 / Hazard3"]
        ["STM32F103C8" "STMicroelectronics STM32F103C8 (Blue Pill)"]
        ["STM32F401RETx" "STMicroelectronics STM32F401RE (Nucleo-F401RE)"]
        ["STM32F411CEUx" "STMicroelectronics STM32F411CE (Black Pill)"]
        ["STM32G431CBTx" "STMicroelectronics STM32G431CB Cortex-M4"]
        ["STM32H743ZITx" "STMicroelectronics STM32H743ZI Cortex-M7"]
        ["STM32U575ZITx" "STMicroelectronics STM32U575ZI Cortex-M33"]
        ["STM32WB55RGVx" "STMicroelectronics STM32WB55RG BLE/802.15.4"]
        ["esp32c3" "Espressif ESP32-C3 RISC-V"]
        ["esp32c6" "Espressif ESP32-C6 RISC-V"]
        ["esp32h2" "Espressif ESP32-H2 RISC-V"]
        ["esp32s3" "Espressif ESP32-S3 Xtensa LX7"]
        ["ATSAMD21G18A" "Microchip SAM D21 Cortex-M0+"]
        ["ATSAMD51J19A" "Microchip SAM D51 Cortex-M4F"]
        ["LPC55S69JBD100" "NXP LPC55S69 dual Cortex-M33"]
        ["CH32V003F4P6" "WCH CH32V003 QingKe RISC-V"]
        ["CH32V307VCT6" "WCH CH32V307 QingKe RISC-V"]
    ]
    ($cfg_chips ++ $common) | uniq-by value
}

# The presets of ~/.config/probe-rs/config.toml.
@refresh --watch [~/.config/probe-rs/config.toml]
def cargo-embed-presets []: nothing -> table<value: string, description: string> {
    let cfg = $nu.home-dir | path join ".config/probe-rs/config.toml"
    if not ($cfg | path exists) { return [] }
    try {
        open $cfg | get -o presets | default {} | columns | each {|p|
            {value: $p, description: "probe-rs configuration preset"}
        }
    } catch { [] }
}

# Workspace packages, binaries, examples and features, read from Cargo.toml, and embedded targets.
@refresh --watch [Cargo.toml .cargo/config.toml]
def cargo-embed-workspace [--manifest-path: string, --work-dir: string]: nothing -> table<name: string, kind: string, description: string> {
    mut at = if ($manifest_path | is-not-empty) {
        $manifest_path | path dirname
    } else if ($work_dir | is-not-empty) {
        $work_dir
    } else {
        $env.PWD
    }
    mut roots = []
    loop {
        let candidate = $at | path join Cargo.toml
        if ($candidate | path exists) { $roots = ($roots | append $candidate) }
        let up = $at | path dirname
        if $up == $at { break }
        $at = $up
    }
    let members = $roots | each {|m|
        let dir = $m | path dirname
        let globs = try { open $m | get -o workspace.members | default [] } catch { [] }
        $globs | each {|g| try { glob ($dir | path join $g "Cargo.toml") } catch { [] } } | flatten
    } | flatten
    let targets = [
        {name: "thumbv6m-none-eabi", kind: target, description: "ARM Cortex-M0 / M0+"}
        {name: "thumbv7m-none-eabi", kind: target, description: "ARM Cortex-M3"}
        {name: "thumbv7em-none-eabi", kind: target, description: "ARM Cortex-M4 / M7 (soft float)"}
        {name: "thumbv7em-none-eabihf", kind: target, description: "ARM Cortex-M4F / M7F (hard float)"}
        {name: "thumbv8m.main-none-eabihf", kind: target, description: "ARM Cortex-M33F / M55"}
        {name: "riscv32imc-unknown-none-elf", kind: target, description: "32-bit RISC-V IMC"}
        {name: "riscv32imac-unknown-none-elf", kind: target, description: "32-bit RISC-V IMAC"}
    ]
    let ws = (($roots ++ $members) | uniq) | each {|f|
        try {
            let dir = $f | path dirname
            let d = open $f
            let pkg = $d | get -o package.name | default ""
            let pkg_rows = if ($pkg | is-empty) { [] } else { [{name: $pkg, kind: package, description: "Workspace package"}] }
            let bin_rows = ($d | get -o bin | default []) | each {|b|
                if (($b.name? | default "") != "") { {name: $b.name, kind: bin, description: $"Binary in ($pkg)"} } else { null }
            } | compact
            let default_bin = if ($pkg | is-not-empty) and (($dir | path join "src/main.rs") | path exists) {
                [{name: $pkg, kind: bin, description: $"Default binary of ($pkg)"}]
            } else { [] }
            let ex_dir = $dir | path join "examples"
            let ex_rows = if ($ex_dir | path exists) {
                try {
                    %ls $ex_dir | where type == file and ($it.name | str ends-with ".rs") | each {|e|
                        {name: ($e.name | path parse | get stem), kind: example, description: $"Example in ($pkg)"}
                    }
                } catch { [] }
            } else { [] }
            let feat_rows = ($d | get -o features | default {} | columns) | each {|ft|
                {name: $ft, kind: feature, description: $"Feature of ($pkg)"}
            }
            $pkg_rows ++ $bin_rows ++ $default_bin ++ $ex_rows ++ $feat_rows
        } catch { [] }
    } | flatten
    ($ws ++ $targets) | uniq-by name
}

# A debug probe, `VID:PID[-INTERFACE][:SERIAL]`
type cargo-embed-probe-selector = [
    vid: string@cargo-embed-usb-probes.vid
    ":"
    pid: string@cargo-embed-usb-probes.pid
    ("-" interface: int@[0 1 2 3])?
    (":" serial: string)?
]

# --- cargo embed ----------------------------------------------------------------------------------

# Print help or the version.
export extern "cargo embed" [
    (
        --help(-h)  # Print help
        | --version(-V)  # Print the version
    )
]

# Build, flash, and open the RTT and GDB sessions Embed.toml configures.
@at-most-one [--bin --example]
@at-most-one [--all-features --no-default-features]
export extern "cargo embed" [
    config_profile?: string@cargo-embed-profiles  # Profile of Embed.toml (default: default)
    --config-file: path  # Another configuration file (.toml, .json, .yaml)
    --chip: string@cargo-embed-chips  # Chip to flash
    --probe: cargo-embed-probe-selector  # Debug probe to use, `VID:PID[-INTERFACE][:SERIAL]`
    --protocol: string@$CARGO_EMBED_PROTOCOLS  # Wire protocol of the probe
    --speed: int  # Wire speed in kHz
    --connect-under-reset  # Hold the reset line while connecting
    --disable-progressbars  # Don't show progress bars
    --work-dir: directory  # Run from this directory
    --path: path  # Flash this firmware file instead of building
    --preset: string@cargo-embed-presets  # probe-rs configuration preset
    --bin: string@cargo-embed-workspace.name(kind: bin)  # Binary to build
    --example: string@cargo-embed-workspace.name(kind: example)  # Example to build
    --package(-p): string@cargo-embed-workspace.name(kind: package)  # Package to build
    --release  # Build with the release profile
    --target: string@cargo-embed-workspace.name(kind: target) | string  # Target triple
    --manifest-path: path  # Path to Cargo.toml
    --no-default-features  # Don't activate the default feature
    --all-features  # Activate all features
    --features*: list<string@cargo-embed-workspace.name(kind: feature)>  # Features to activate
    --help(-h)  # Print help
    --
    ...cargo_args: string  # Arguments for cargo build
]
