use std/assert
use ../../capture-foreign-env

# On macOS /bin/sh prints the -n argument of echo and a trailing newline.
let changes = ('export A=one; export Z=two' | capture-foreign-env)
assert equal $changes.A 'one'
assert equal $changes.Z 'two'
assert ($changes | columns | all {|key| not ($key | str contains (char newline)) })

# Shell output and values can both contain the old text separator.
let value = "first=1\n<ENV_CAPTURE_EVAL_FENCE>last"
let script = $"printf 'output without newline'; export CAPTURE_TEST='($value)'"
let changes = ($script | capture-foreign-env)
assert equal $changes.CAPTURE_TEST $value
