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
