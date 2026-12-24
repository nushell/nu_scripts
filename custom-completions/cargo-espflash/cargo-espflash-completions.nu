# Completions for cargo-espflash, which builds and flashes Espressif ESP32 chips, in the completion
# language.
# Load with `use cargo-espflash-completions.nu *`.

# --- Sources --------------------------------------------------------------------------------------

const CARGO_ESPFLASH_CHIPS = {
    esp32: "ESP32 (dual-core Xtensa LX6)"
    esp32c2: "ESP32-C2 / ESP8684 (RISC-V)"
    esp32c3: "ESP32-C3 / ESP8685 (RISC-V)"
    esp32c5: "ESP32-C5 (dual-band Wi-Fi 6 RISC-V)"
    esp32c6: "ESP32-C6 (Wi-Fi 6 / 802.15.4 RISC-V)"
    esp32c61: "ESP32-C61 (Wi-Fi 6 RISC-V)"
    esp32h2: "ESP32-H2 (Bluetooth LE / 802.15.4 RISC-V)"
    esp32p4: "ESP32-P4 (high-performance dual-core RISC-V)"
    esp32s2: "ESP32-S2 (single-core Xtensa LX7)"
    esp32s3: "ESP32-S3 (dual-core Xtensa LX7)"
}

const CARGO_ESPFLASH_MODES = {
    qio: "Quad I/O (4 pins for address and data)"
    qout: "Quad Output (4 pins for data)"
    dio: "Dual I/O (2 pins for address and data, default)"
    dout: "Dual Output (2 pins for data)"
}

const CARGO_ESPFLASH_SIZES = {
    "256kb": "256 KB SPI flash"
    "512kb": "512 KB SPI flash"
    "1mb": "1 MB SPI flash"
    "2mb": "2 MB SPI flash"
    "4mb": "4 MB SPI flash (default)"
    "8mb": "8 MB SPI flash"
    "16mb": "16 MB SPI flash"
    "32mb": "32 MB SPI flash"
    "64mb": "64 MB SPI flash"
    "128mb": "128 MB SPI flash"
    "256mb": "256 MB SPI flash"
}

const CARGO_ESPFLASH_FREQS = {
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

const CARGO_ESPFLASH_XTAL_FREQS = {
    "26mhz": "26 MHz crystal frequency"
    "32mhz": "32 MHz crystal frequency"
    "40mhz": "40 MHz crystal frequency (default)"
    "48mhz": "48 MHz crystal frequency"
}

const CARGO_ESPFLASH_BEFORE_RESET = {
    "default-reset": "Use DTR/RTS lines to enter ROM bootloader (default)"
    "no-reset": "Skip DTR/RTS reset and sync immediately"
    "no-reset-no-sync": "Skip both DTR/RTS reset and serial sync"
    "usb-reset": "Reset sequence for built-in USB-JTAG-Serial peripheral"
}

const CARGO_ESPFLASH_AFTER_RESET = {
    "hard-reset": "Hard reset via RTS line into normal boot (default)"
    "no-reset": "Leave chip in ROM serial bootloader"
    "no-reset-no-stub": "Leave chip in RAM flasher stub"
    "watchdog-reset": "Hard reset via internal RTC watchdog"
}

const CARGO_ESPFLASH_IMAGE_FORMATS = {
    "esp-idf": "ESP-IDF Second Stage Bootloader application image (default)"
}

const CARGO_ESPFLASH_LOG_FORMATS = {
    serial: "Raw UTF-8 serial UART stream"
    defmt: "rzcobs-framed defmt structured logging"
}

const CARGO_ESPFLASH_UNWIND_TABLES = {
    auto: "Prefer .debug_frame, falling back to .eh_frame (default)"
    "debug-frame": "Unwind stack dumps using .debug_frame only"
    "eh-frame": "Unwind stack dumps using .eh_frame only"
}

const CARGO_ESPFLASH_DATA_PARTS = {
    ota: "OTA data selection partition"
    phy: "PHY init data partition"
    nvs: "Non-volatile storage (NVS) partition"
    coredump: "Core dump partition"
    "nvs-keys": "NVS encryption keys partition"
    efuse: "Virtual eFuse partition"
    undefined: "Undefined data partition"
    esphttpd: "ESPHTTPD filesystem partition"
    fat: "FAT filesystem partition"
    spiffs: "SPIFFS filesystem partition"
    littlefs: "LittleFS filesystem partition"
}

const CARGO_ESPFLASH_SHELLS = {
    bash: "Bash"
    elvish: "Elvish"
    fish: "fish"
    powershell: "PowerShell"
    zsh: "Zsh"
}

const CARGO_ESPFLASH_TARGETS = {
    "riscv32imc-unknown-none-elf": "ESP32-C2 / ESP32-C3 bare-metal RISC-V"
    "riscv32imac-unknown-none-elf": "ESP32-C5 / ESP32-C6 / ESP32-H2 / ESP32-P4 bare-metal RISC-V"
    "riscv32imc-esp-espidf": "ESP32-C2 / ESP32-C3 with ESP-IDF std"
    "riscv32imac-esp-espidf": "ESP32-C6 / ESP32-H2 / ESP32-P4 with ESP-IDF std"
    "xtensa-esp32-none-elf": "ESP32 bare-metal Xtensa"
    "xtensa-esp32-espidf": "ESP32 with ESP-IDF std"
    "xtensa-esp32s2-none-elf": "ESP32-S2 bare-metal Xtensa"
    "xtensa-esp32s2-espidf": "ESP32-S2 with ESP-IDF std"
    "xtensa-esp32s3-none-elf": "ESP32-S3 bare-metal Xtensa"
    "xtensa-esp32s3-espidf": "ESP32-S3 with ESP-IDF std"
}

# Common baud rates; any other rate is fine too.
const CARGO_ESPFLASH_BAUDS = {
    "9600": "Slow UART"
    "57600": "57 600 Bd"
    "74880": "The ROM's log rate with a 26 MHz crystal"
    "115200": "Monitor and ROM default"
    "230400": "230 400 Bd"
    "460800": "Fast flashing"
    "921600": "Faster flashing"
    "1500000": "1.5 MBd"
    "2000000": "2 MBd"
}

# A baud rate: a common one, or any other.
type cargo-espflash-baud = int@$CARGO_ESPFLASH_BAUDS | int

# The serial ports under /dev, and the one espflash.toml names.
@refresh live
def cargo-espflash-ports []: nothing -> table<value: string, description: string> {
    let from_cfg = if ("espflash.toml" | path exists) {
        try {
            let p = open espflash.toml | get -o connection.serial | default ""
            if ($p | is-empty) { [] } else { [{value: $p, description: "Configured in espflash.toml"}] }
        } catch { [] }
    } else { [] }
    let devs = ["/dev/ttyUSB*" "/dev/ttyACM*" "/dev/cu.usb*" "/dev/cu.SLAB*" "/dev/cu.wchusb*"] | each {|pat|
        try { glob $pat | each {|d| {value: $d, description: "Serial device"} } } catch { [] }
    } | flatten
    ($from_cfg ++ $devs) | uniq-by value
}

# The partition labels of `--partition-table`, or of the table espflash.toml or partitions.csv gives.
@refresh --watch [partitions.csv espflash.toml]
def cargo-espflash-partitions [--partition-table: string]: nothing -> table<value: string, description: string> {
    let candidate = if ($partition_table | is-not-empty) {
        $partition_table
    } else if ("espflash.toml" | path exists) {
        try { open espflash.toml | get -o idf.partition_table | default "partitions.csv" } catch { "partitions.csv" }
    } else {
        "partitions.csv"
    }
    if not ($candidate | path exists) or not ($candidate | str ends-with ".csv") { return [] }
    try {
        open --raw $candidate | lines
        | where {|l| ($l | str trim) != "" and not (($l | str trim) | str starts-with "#") }
        | each {|l|
            let cols = $l | split row "," | each { str trim }
            if ($cols | length) >= 3 {
                {value: ($cols | get 0), description: $"($cols | get 1) / ($cols | get 2)"}
            } else { null }
        } | compact | uniq-by value
    } catch { [] }
}

# Workspace packages, binaries, examples and features, read from Cargo.toml.
@refresh --watch [Cargo.toml]
def cargo-espflash-workspace []: nothing -> table<name: string, kind: string, description: string> {
    mut at = $env.PWD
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
    (($roots ++ $members) | uniq) | each {|f|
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
    } | flatten | uniq-by name
}

# Connection options
type cargo-espflash-connect-flags = (
    --after(-a): string@$CARGO_ESPFLASH_AFTER_RESET  # Reset action after operation (default: hard-reset)
    --baud(-B): cargo-espflash-baud  # Baud rate for flashing
    --before(-b): string@$CARGO_ESPFLASH_BEFORE_RESET  # Reset action before connecting (default: default-reset)
    --chip(-c): string@$CARGO_ESPFLASH_CHIPS  # Expected ESP32 target chip
    --confirm-port  # Ask confirmation before auto-connecting to a recognized port
    --list-all-ports  # Include non-USB serial ports during port discovery
    --no-stub  # Use ROM bootloader directly without loading RAM flasher stub
    --port(-p): string@cargo-espflash-ports  # Serial port connected to the target device
    --non-interactive  # Never prompt interactively for port or reset selection
)

# Monitor options
type cargo-espflash-monitor-flags = (
    --monitor-baud(-r): cargo-espflash-baud  # Baud rate of the monitor (default: 115200)
    --elf: path  # ELF binary from which to load debug/defmt symbols
    --rom-elf: path  # Custom ROM ELF image for symbol resolution
    --no-reset  # Do not reset the chip when opening monitor (with --non-interactive)
    --log-format(-L): string@$CARGO_ESPFLASH_LOG_FORMATS  # Serial stream encoding (serial or defmt)
    --output-format(-F): string  # defmt output format preset (`oneline`, `full`, or custom template)
    --processors: list<string>  # Comma-separated external log processor executables
    (
        --no-addresses  # Disable PC symbol address decoding in monitor output
        | --all-addresses  # Attempt to resolve all hex addresses including ROM lines
    )?
    --unwind-tables: string@$CARGO_ESPFLASH_UNWIND_TABLES  # DWARF unwind table section for stack dumps
)

# SPI flash settings
type cargo-espflash-spi-flags = (
    --flash-freq(-f): string@$CARGO_ESPFLASH_FREQS  # SPI flash clock frequency
    --flash-mode(-m): string@$CARGO_ESPFLASH_MODES  # SPI flash wiring mode
    --flash-size(-s): string@$CARGO_ESPFLASH_SIZES  # Total SPI flash size
)

# Build and image options
type cargo-espflash-build-flags = (
    --bin: string@cargo-espflash-workspace.name(kind: bin)  # Binary target to build
    --example: string@cargo-espflash-workspace.name(kind: example)  # Example target to build
    --features*: list<string@cargo-espflash-workspace.name(kind: feature)>  # Comma-delimited Cargo features
    --no-default-features  # Do not activate the `default` feature
    --frozen  # Require Cargo.lock and cache are up to date
    --locked  # Require Cargo.lock is up to date
    --package: string@cargo-espflash-workspace.name(kind: package)  # Workspace package to build
    --release  # Build with the release profile
    --target: string@$CARGO_ESPFLASH_TARGETS  # Rust build target triple
    --target-dir: directory  # Directory for generated Cargo build artifacts
    -Z*: string  # Unstable nightly-only Cargo flags
    ...cargo-espflash-spi-flags
    --format: string@$CARGO_ESPFLASH_IMAGE_FORMATS  # Application image format (default: esp-idf)
    --min-chip-rev: string  # Minimum chip revision in `MAJOR.MINOR` format (default: 0.0)
    --mmu-page-size: string  # Custom MMU page size (e.g. 0x10000)
    --ignore-app-descriptor  # Skip verifying presence of ESP-IDF app descriptor
    --bootloader: path  # Custom ESP-IDF second-stage bootloader binary
    --partition-table: path  # Custom CSV or binary ESP-IDF partition table
    --partition-table-offset: string  # Flash offset for the partition table (e.g. 0x8000)
    --target-app-partition: string@cargo-espflash-partitions  # Partition label to write the app image into
)

# --- cargo espflash -------------------------------------------------------------------------------

# Flash Espressif chips from a Cargo project.
@global [--skip-update-check]
export extern "cargo espflash" [
    --skip-update-check(-S)  # Do not check crates.io for newer cargo-espflash versions
]

# Print help or the version.
export extern "cargo espflash" [
    (
        --help(-h)  # Print help
        | --version(-V)  # Print the version
    )
]

# Print the chip, crystal frequency, flash size, features and MAC address.
export extern "cargo espflash board-info" [
    ...cargo-espflash-connect-flags
    --help(-h)  # Print help
]

# Print the MD5 checksum of a flash region.
export extern "cargo espflash checksum-md5" [
    address: string  # Start flash address (decimal or `0x...` hex)
    size: string  # Region length in bytes (decimal or `0x...` hex)
    ...cargo-espflash-connect-flags
    --help(-h)  # Print help
]

# Print the completion script of a shell.
export extern "cargo espflash completions" [
    shell: string@$CARGO_ESPFLASH_SHELLS  # Target shell
    --help(-h)  # Print help
]

# Erase the whole flash.
export extern "cargo espflash erase-flash" [
    ...cargo-espflash-connect-flags
    --help(-h)  # Print help
]

# Erase partitions by their labels.
export extern "cargo espflash erase-parts" [
    ...partitions: list<string@cargo-espflash-partitions>  # Partition labels to erase
    --partition-table: path  # Input partition table file
    --package: string@cargo-espflash-workspace.name(kind: package)  # Workspace package providing partition table
    ...cargo-espflash-connect-flags
    --help(-h)  # Print help
]

# Erase a sector-aligned flash region.
export extern "cargo espflash erase-region" [
    address: string  # Sector-aligned start address (multiple of 0x1000)
    size: string  # Sector-aligned size in bytes (multiple of 0x1000)
    ...cargo-espflash-connect-flags
    --help(-h)  # Print help
]

# Build the project and flash it.
@at-most-one [--bin --example]
export extern "cargo espflash flash" [
    ...cargo-espflash-build-flags
    ...cargo-espflash-connect-flags
    --monitor(-M)  # Open the interactive serial monitor after flashing
    ...cargo-espflash-monitor-flags
    --ram  # Load and execute the application directly in RAM without writing flash
    --no-verify  # Skip verifying flash contents after writing
    --no-skip  # Re-flash segments even when target MD5 checksum already matches
    --erase-parts*: list<string@cargo-espflash-partitions>  # Partition labels to erase before flashing
    --erase-data-parts*: list<string@$CARGO_ESPFLASH_DATA_PARTS>  # Data partition subtypes to erase
    --force  # Bypass chip revision and compatibility checks
    --help(-h)  # Print help
]

# Hold the chip in reset.
export extern "cargo espflash hold-in-reset" [
    ...cargo-espflash-connect-flags
    --help(-h)  # Print help
]

# List the serial ports.
export extern "cargo espflash list-ports" [
    --list-all-ports(-a)  # Include non-USB / PCI serial ports
    --name-only(-n)  # Print port device paths only (for scripting)
    --help(-h)  # Print help
]

# Open the serial monitor without flashing.
export extern "cargo espflash monitor" [
    ...cargo-espflash-connect-flags
    ...cargo-espflash-monitor-flags
    --help(-h)  # Print help
]

# Print or convert a partition table between CSV and binary.
@at-most-one [--to-binary --to-csv]
export extern "cargo espflash partition-table" [
    partition_table: path  # Input partition table file (.csv or .bin)
    --output(-o): path  # Output file path (defaults to stdout)
    --to-binary  # Convert CSV partition table into binary representation
    --to-csv  # Convert binary partition table into CSV representation
    --help(-h)  # Print help
]

# Read a flash region into a file.
export extern "cargo espflash read-flash" [
    address: string  # Start flash address (decimal or `0x...` hex)
    size: string  # Number of bytes to read (decimal or `0x...` hex)
    file: path  # Destination file to write flash dump into
    --block-size: string  # Packet read block size (default: 0x1000)
    --max-in-flight: int  # Maximum unacknowledged packets in flight (default: 64)
    ...cargo-espflash-connect-flags
    --help(-h)  # Print help
]

# Reset the chip.
export extern "cargo espflash reset" [
    ...cargo-espflash-connect-flags
    --help(-h)  # Print help
]

# Build the project and save its image to a file.
@at-most-one [--bin --example]
@requires [--skip-padding] [--merge]
export extern "cargo espflash save-image" [
    file: path  # Output file or directory path for the generated image
    --chip: string@$CARGO_ESPFLASH_CHIPS  # Target ESP32 chip model to format image for
    --merge  # Merge bootloader, partition table, and app segments into one binary
    --skip-padding  # Do not pad merged image out to full `--flash-size` (requires --merge)
    --xtal-freq(-x): string@$CARGO_ESPFLASH_XTAL_FREQS  # Target crystal frequency
    ...cargo-espflash-build-flags
    --help(-h)  # Print help
]

# Write a binary file to a flash address.
export extern "cargo espflash write-bin" [
    address: string  # Flash destination address (decimal or `0x...` hex)
    file: path  # Raw binary file to write
    ...cargo-espflash-connect-flags
    --monitor(-M)  # Open the interactive serial monitor after writing
    ...cargo-espflash-monitor-flags
    --help(-h)  # Print help
]
