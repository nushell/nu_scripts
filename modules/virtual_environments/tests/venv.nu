use std/assert
use ../venv.nu

# No Python installation is needed: activation only changes the environment.
let original = $env.PATH
let first = ('./venv-one' | path expand)
let second = ('./venv-two' | path expand)

venv activate $first
let active = $env.PATH
venv activate $first
assert equal $env.PATH $active

venv activate $second
assert equal $env.VIRTUAL_ENV 'venv-two'
assert equal ($env.PATH | first 2) [$second ($second | path join bin)]
assert equal ($env.PATH | skip 2) $original
venv deactivate
assert equal $env.PATH $original
assert ('VENV_OLD_PATH' not-in $env)
assert ('VIRTUAL_ENV' not-in $env)
