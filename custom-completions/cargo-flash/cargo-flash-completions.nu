# Completions for cargo-flash (probe-rs), which builds a Cargo project and flashes it onto a
# microcontroller, in the completion language.
# Load with `use cargo-flash-completions.nu *`.

# --- Sources --------------------------------------------------------------------------------------

const CARGO_FLASH_PROTOCOLS = {
    swd: "Serial Wire Debug"
    jtag: "JTAG"
}

const CARGO_FLASH_LOG_LEVELS = {
    error: "Log errors only"
    warn: "Log warnings and errors (default)"
    info: "Log informational messages"
    debug: "Log detailed probe-rs debug messages"
    trace: "Log low-level wire protocol trace events"
}

const CARGO_FLASH_FORMATS = {
    target: "The chip's own format, usually ELF (default)"
    elf: "ELF"
    bin: "A raw binary image"
    binary: "Same as bin"
    hex: "Intel HEX"
    ihex: "Same as hex"
    intelhex: "Same as hex"
    idf: "An ESP-IDF application image"
    "esp-idf": "Same as idf"
    espidf: "Same as idf"
    uf2: "USB Flashing Format"
}

const CARGO_FLASH_IDF_MODES = {
    qio: "Quad I/O (4 pins for address & data)"
    qout: "Quad Output (4 pins for data)"
    dio: "Dual I/O (2 pins for address & data)"
    dout: "Dual Output (2 pins for data)"
}

const CARGO_FLASH_IDF_FREQS = {
    "12mhz": "12 MHz SPI flash clock"
    "15mhz": "15 MHz SPI flash clock"
    "16mhz": "16 MHz SPI flash clock"
    "20mhz": "20 MHz SPI flash clock"
    "24mhz": "24 MHz SPI flash clock"
    "26mhz": "26 MHz SPI flash clock"
    "30mhz": "30 MHz SPI flash clock"
    "40mhz": "40 MHz SPI flash clock (default)"
    "48mhz": "48 MHz SPI flash clock"
    "60mhz": "60 MHz SPI flash clock"
    "80mhz": "80 MHz SPI flash clock"
}

# Common debug probes, by USB vendor and product ID.
@refresh once
def cargo-flash-usb-probes []: nothing -> table<vid: string, pid: string, description: string> {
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

# Common wire speeds in kHz; any other speed is fine too.
const CARGO_FLASH_SPEEDS = {
    "100": "For recovery or long wires"
    "400": "Slow"
    "1000": "1 MHz"
    "4000": "4 MHz"
    "8000": "8 MHz"
    "12000": "12 MHz (J-Link, ST-LINK V3)"
    "24000": "24 MHz (ST-LINK V3)"
}

# Common probe-rs chips; any other chip name is fine too.
const CARGO_FLASH_CHIPS = {
    nRF52840_xxAA: "Nordic nRF52840"
    nRF52832_xxAA: "Nordic nRF52832"
    nRF5340_xxAA: "Nordic nRF5340"
    nRF9160_xxAA: "Nordic nRF9160"
    RP2040: "Raspberry Pi RP2040"
    RP235x: "Raspberry Pi RP2350"
    STM32F103C8: "STM32F103C8 (Blue Pill)"
    STM32F401RETx: "STM32F401RE (Nucleo-F401RE)"
    STM32F411CEUx: "STM32F411CE (Black Pill)"
    STM32G431CBTx: "STM32G431CB"
    STM32H743ZITx: "STM32H743ZI"
    STM32U575ZITx: "STM32U575ZI"
    STM32WB55RGVx: "STM32WB55RG"
    esp32c3: "Espressif ESP32-C3"
    esp32c6: "Espressif ESP32-C6"
    esp32h2: "Espressif ESP32-H2"
    esp32s3: "Espressif ESP32-S3"
    ATSAMD21G18A: "Microchip SAM D21"
    ATSAMD51J19A: "Microchip SAM D51"
    LPC55S69JBD100: "NXP LPC55S69"
    CH32V003F4P6: "WCH CH32V003"
    CH32V307VCT6: "WCH CH32V307"
}

# The presets of ~/.config/probe-rs/config.toml.
@refresh --watch [~/.config/probe-rs/config.toml]
def cargo-flash-presets []: nothing -> table<value: string, description: string> {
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
def cargo-flash-workspace [--manifest-path: string, --work-dir: string]: nothing -> table<name: string, kind: string, description: string> {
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
type cargo-flash-probe-selector = [
    vid: string@cargo-flash-usb-probes.vid
    ":"
    pid: string@cargo-flash-usb-probes.pid
    ("-" interface: int@[0 1 2 3])?
    (":" serial: string)?
]

# --- cargo flash ----------------------------------------------------------------------------------

# Print help or the version.
export extern "cargo flash" [
    (
        --help(-h)  # Print help
        | --version(-V)  # Print the version
    )
]

# Build the project and flash it onto a microcontroller.
@at-most-one [--bin --example]
@at-most-one [--all-features --no-default-features]
export extern "cargo flash" [
    --reset-halt  # Halt the core after flashing
    --log: string@$CARGO_FLASH_LOG_LEVELS  # Log level (default: warn)
    --path: path  # Flash this firmware file instead of building
    --work-dir: directory  # Run from this directory
    --chip: string@$CARGO_FLASH_CHIPS | string  # Chip to flash
    --chip-description-path: path  # A chip family description (YAML) of your own
    --protocol: string@$CARGO_FLASH_PROTOCOLS  # Wire protocol of the probe
    --probe: cargo-flash-probe-selector  # Debug probe to use, `VID:PID[-INTERFACE][:SERIAL]`
    --speed: int@$CARGO_FLASH_SPEEDS | int  # Wire speed in kHz
    --connect-under-reset  # Hold the reset line while connecting
    --non-interactive  # Fail instead of asking which probe to use
    --dry-run  # Use a simulated probe, touching no hardware
    --allow-erase-all  # Allow erasing the whole chip, protected regions included
    --disable-progressbars  # Don't show progress bars
    --disable-double-buffering  # Don't double-buffer the flash loader
    --restore-unwritten  # Keep the bytes of erased sectors the image doesn't cover
    --flash-layout: path  # Write a picture (SVG) of the flash layout here
    --preverify  # Skip the sectors that already hold the image
    --verify  # Verify the flash after writing it
    --chip-erase  # Erase the whole flash before writing
    --read-flasher-rtt  # Print the flash algorithm's RTT output
    --reset  # Reset the chip after flashing
    --binary-format(--format): string@$CARGO_FLASH_FORMATS  # Format of the firmware file (default: target)
    --base-address: string  # Load address of a raw binary
    --skip: int  # Bytes to skip at the start of a raw binary (default: 0)
    --skip-section*: string  # ELF section to leave out
    --idf-bootloader: path  # ESP-IDF bootloader to use
    --idf-partition-table: path  # ESP-IDF partition table to use
    --idf-target-app-partition: string  # ESP-IDF partition to write the application to
    --idf-flash-mode: string@$CARGO_FLASH_IDF_MODES  # ESP-IDF SPI flash mode
    --idf-flash-freq: string@$CARGO_FLASH_IDF_FREQS  # ESP-IDF SPI flash frequency
    --host: string  # Address of a remote probe-rs server
    --token: string  # Token for the remote probe-rs server
    --preset: string@cargo-flash-presets  # probe-rs configuration preset
    --bin: string@cargo-flash-workspace.name(kind: bin)  # Binary to build
    --example: string@cargo-flash-workspace.name(kind: example)  # Example to build
    --package(-p): string@cargo-flash-workspace.name(kind: package)  # Package to build
    --release  # Build with the release profile
    --target: string@cargo-flash-workspace.name(kind: target) | string  # Target triple
    --manifest-path: path  # Path to Cargo.toml
    --no-default-features  # Don't activate the default feature
    --all-features  # Activate all features
    --features*: list<string@cargo-flash-workspace.name(kind: feature)>  # Features to activate
    --help(-h)  # Print help
    --
    ...cargo_args: string  # Arguments for cargo build
]
