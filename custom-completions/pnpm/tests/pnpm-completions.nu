# Run with nu custom-completions/pnpm/tests/pnpm-completions.nu
use std/assert
use ../pnpm-completions.nu *

def check-manifests [] {
  assert equal (nu-complete get scripts) []
  assert equal (nu-complete get deps) []

  'scripts:
  build:web: echo build
optionalDependencies:
  fsevents: "^2"
' | save package.yaml
  assert equal (nu-complete get scripts) [[value description]; [build:web "echo build"]]
  assert equal (nu-complete get deps) [fsevents]

  '{"scripts":{"build":"echo json5"}}' | save package.json5
  assert equal (nu-complete get scripts) [[value description]; [build "echo json5"]]
  assert equal (nu-complete get deps) []

  '{"scripts":{"test":"echo test","other":false},
    "dependencies":{"a":"1"},"devDependencies":{"b":"1"},
    "optionalDependencies":{"a":"1","c":"1"},"peerDependencies":{"d":"1"}}' | save package.json
  assert equal (nu-complete get scripts) [[value description]; [test "echo test"]]
  assert equal (nu-complete get deps) [a b c]
  assert equal ('pnpm remove a c' | commandline complete --detailed | get value) [c]

  # Never fall through to a different package while the selected file is being edited.
  for contents in ['{' '{}' '{"scripts":[],"dependencies":42}'] {
    $contents | save --force package.json
    assert equal (nu-complete get scripts) []
    assert equal (nu-complete get deps) []
  }
}

let dir = mktemp -d
try {
  do { cd $dir; check-manifests }
} catch {|err|
  rm -r $dir
  error make $err
}
rm -r $dir
