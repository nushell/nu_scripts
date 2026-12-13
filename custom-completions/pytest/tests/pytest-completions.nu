# Run with `nu custom-completions/pytest/tests/pytest-completions.nu`.
use std/assert
use ../pytest-completions.nu *

def offers [line: string]: nothing -> list<string> {
    debug complete $line | get declared.offers.value | sort
}

assert equal (offers 'pytest --log-file-mode ') [a w]
assert equal (offers 'pytest --assert ') [plain rewrite]
assert equal (offers 'pytest -m sk') [skip skipif]

# Warning filter sequence: action -> message -> category -> module -> lineno.
assert equal (offers 'pytest -W ') [always default error ignore module once]
assert ('DeprecationWarning' in (offers 'pytest -W ignore::'))
assert ('PytestWarning' in (offers 'pytest -W error:deprecated:'))

# Ini override sequence (`option=value`) with value narrowing by key.
assert ('junit_family' in (offers 'pytest -o '))
assert equal (offers 'pytest -o junit_family=') [xunit1 xunit2]
assert equal (offers 'pytest -o tmp_path_retention_policy=') [all failed none]

# Plugin disabling via `-p no:<plugin>`.
assert ('doctest' in (offers 'pytest -p no:'))

# `-r` takes outcome letters, any number of them.
assert ('E' in (offers 'pytest -r '))
assert ('s' in (offers 'pytest -r fE'))

# Node ids complete the tests written in the file before `::`.
let dir = mktemp --directory
mkdir ($dir | path join tests)
"def test_alpha():\n    pass\n\nclass TestBeta:\n    def test_one(self):\n        pass\n" | save ($dir | path join tests test_x.py)
cd $dir
assert equal (offers 'pytest tests/test_x.py::') [TestBeta TestBeta::test_one test_alpha]
assert equal (offers 'pytest -k test_a') [test_alpha]
cd -
rm --recursive $dir
