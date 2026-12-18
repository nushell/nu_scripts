use std/assert
use ../from-cpuinfo.nu *

let arm = "processor : 0\nFeatures : fp asimd\nCPU architecture : 8\n\nprocessor : 1\nFeatures : fp asimd\n\n"
let cores = $arm | from cpuinfo
assert equal ($cores | length) 2
assert equal $cores.0 {processor: "0", Features: "fp asimd", CPU_architecture: "8"}
assert equal $cores.1.processor "1"

let x86 = "processor : 0\nflags : fpu sse2\nbugs : spectre_v1 spectre_v2\n\n"
assert equal ($x86 | from cpuinfo) [
    {processor: "0", flags: [fpu sse2], bugs: [spectre_v1 spectre_v2]}
]
