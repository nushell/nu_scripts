# Run with `nu custom-completions/pytest/tests/pytest-completions.nu`.
use std/assert
use ../pytest-completions.nu *

def offers [line: string]: nothing -> list<string> {
    completion preview $line | get value | sort
}

assert equal (offers 'pytest --log-file-mode ') [a w]
assert equal (offers 'pytest --assert ') [plain rewrite]
assert equal (offers 'pytest -m sk') [skip skipif]

# Node ids complete the tests written in the file before `::`.
let dir = mktemp --directory
mkdir ($dir | path join tests)
"def test_alpha():\n    pass\n\nclass TestBeta:\n    def test_one(self):\n        pass\n" | save ($dir | path join tests test_x.py)
cd $dir
assert equal (offers 'pytest tests/test_x.py::') [TestBeta TestBeta::test_one test_alpha]
assert equal (offers 'pytest -k test_a') [test_alpha]
cd -
rm --recursive $dir
