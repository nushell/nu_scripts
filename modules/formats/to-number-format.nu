export def number-format [
    num                             # Number to format
    --thousands_delim (-t) = ' '    # Thousands delimiter: number-format 1000 -t ': 1'000
    --whole_part_length (-w) = 0    # Length of padding whole-part digits: number-format 123 -w 6:    123
    --decimal_digits (-d) = 0       # Number of digits after decimal delimiter: number-format 1000.1234 -d 2: 1000.12
    --denom (-D) = ""               # Denom `--denom "Wt": number-format 1000 --denom 'Wt': 1000Wt
] {

    let parts = (
        $num
        | into string
        | split row "."
    )

    let sign = if ($parts.0 | str starts-with '-') { '-' } else { '' }
    let grouped = (
        $parts.0
        | str replace -r '^-' ''
        | split chars
        | reverse
        | chunks 3
        | each { reverse | str join }
        | reverse
        | str join $thousands_delim
    )
    let whole_part = $"($sign)($grouped)"

    let padded = (
        if $whole_part_length == 0 {
            $whole_part
        } else {
            $whole_part
            | fill -w $whole_part_length -c ' ' -a r
        }
    )

    let dec_part = (
        if ($parts | length) == 1 {
            "0"
        } else {
            $parts.1
        }
    )

    let dec_part2 = (
        if $decimal_digits == 0 {
            ""
        } else {
            $".($dec_part | str substring ..<$decimal_digits)" | fill -w ($decimal_digits + 1) -c '0' -a l
        }
    )

    let out = $"(ansi green)($padded)($dec_part2)(ansi reset)(ansi green_bold)($denom)(ansi reset)"
    $out
}
