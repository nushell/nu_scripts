use std/assert
use ../from-dmidecode.nu *

let system = "Handle 0x0001, DMI type 1, 27 bytes\nSystem Information\n\tManufacturer: Example\n\tSerial Number: AB:CD:EF"
let raw = "Handle 0x0002, DMI type 126, 4 bytes\nInactive\n\tHeader and Data:\n\t\t7E 04 02 00"

let info = $system | from dmidecode
assert equal $info.0.values {manufacturer: Example, serial_number: 'AB:CD:EF'}

let records = $"# dmidecode 3.6\n\n($system)\n\n\n($raw)\n\n" | from dmidecode
assert equal ($records | length) 2
assert equal $records.0.description 'System Information'
assert equal $records.1.values.header_and_data ['7E 04 02 00']

let bios = "Handle 0x0000, DMI type 0, 26 bytes\nBIOS Information\n\tVendor: Example\n\tCharacteristics:\n\t\tPCI is supported\n\t\tBIOS is upgradeable\n\tBIOS Revision: 1.2"
let values = ($bios | from dmidecode | first | get values)
assert equal $values {vendor: Example, characteristics: ['PCI is supported' 'BIOS is upgradeable'], bios_revision: '1.2'}

let ports = "Handle 0x0003, DMI type 41, 11 bytes\nOnboard Device\n\tDevices:\n\t\tPort: A\n\tStatus: Enabled"
assert equal ($ports | from dmidecode | first | get values) {devices: ['Port: A'], status: Enabled}
