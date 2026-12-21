use std/assert
use ../to-number-format.nu *

assert equal (number-format 0 | ansi strip) '0'
assert equal (number-format 1000 | ansi strip) '1 000'
assert equal (number-format 123456 -t ',' | ansi strip) '123,456'
assert equal (number-format (-123) | ansi strip) '-123'
assert equal (number-format (-1234567.89) -t ',' -d 2 | ansi strip) '-1,234,567.89'
assert equal (number-format 1234.567 -d 2 | ansi strip) '1 234.56'
assert equal (number-format 12 -w 5 -d 2 -D 'kg' | ansi strip) '   12.00kg'
