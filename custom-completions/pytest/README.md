# pytest completions

Completions for [pytest](https://docs.pytest.org/en/latest/). The ``pytest`` framework makes it easy to write small tests, yet scales to support complex functional testing for applications and libraries.

Test node ids (`tests/test_x.py::TestClass::test_fn`) complete from the test files, `-m` from the
registered markers, `-k` from the test names, and `-W`, `-o` and `-p` take warning filters, ini
options and plugins.

## Usage

```nushell
use pytest-completions.nu *
```
or
```nushell
source pytest-completions.nu
```
