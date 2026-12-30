# Convert from contents of /proc/cpuinfo to structured data
export def "from cpuinfo" [] {
    lines
    | split list ''
    | where { is-not-empty }
    | each {
        split column --number 2 ':'
        | str trim
        | str replace -a ' ' '_' column0
        | transpose -r -d
        | update flags? { split row ' ' | where { is-not-empty } }
        | update bugs? { split row ' ' | where { is-not-empty } }
    }
}
