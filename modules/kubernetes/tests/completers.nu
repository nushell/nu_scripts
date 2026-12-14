use std/assert

# Every completer must use the current completer inputs (`buffer`, `place`).
# Nushell warns when a completer still declares the legacy `context`/`offset`
# inputs, so trigger each one and check that no such warning is printed.
const modules = path self ../..
const kubernetes = path self ..

let script = $"
use '($kubernetes)' *
use '($kubernetes)/complete.nu' *
def res [a: string@'nu-complete kube res'] {}
def res-name [a: string@'nu-complete kube res via name'] {}
def jsonpath [--p: string@'nu-complete kube jsonpath'] {}
def nodes [a: string@'nu-complete kube nodes'] {}
def deploys [a: string@'nu-complete kube deploys'] {}
def deploys-pods [a: string@'nu-complete kube deploys and pods'] {}
def ctns [--c: string@'nu-complete kube ctns'] {}
def port [a: string@'nu-complete kube port'] {}
def cp [a: string@'nu-complete kube cp'] {}
[
    'res ' 'res-name ' 'jsonpath --p ' 'nodes ' 'deploys ' 'deploys-pods '
    'ctns --c ' 'port ' 'cp ' 'kgh ' 'kah name '
] | each {|line| $line | commandline complete } | ignore
"

let result = ^$nu.current-exe --no-config-file --include-path $modules --commands $script | complete
assert equal $result.exit_code 0 $result.stderr
assert not ($result.stderr | str contains 'Positional completer input deprecated') $result.stderr
