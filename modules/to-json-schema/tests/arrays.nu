use std/assert
source ../to-json-schema.nu

for draft in [4 7] {
    let input = '{"mixed":[1,"one",null,2],"files":["a","a"],"empty":[],"nested":{"values":[false,{}]}}'
    let props = (to-json-schema $draft 'https://example.org' $input | from json | get properties)
    assert equal $props.mixed.items.type ['null' number string]
    assert equal $props.files.items.type string
    assert equal $props.files.uniqueItems false
    assert equal $props.mixed.uniqueItems true
    assert equal $props.nested.properties.values.items.type [boolean object]
    assert ('type' not-in $props.empty.items)
}

# Keep JSON equality and the existing property conventions without jq.
let input = '{"amounts":[1,2,1.0],"pairs":[{"a":1,"b":2},{"b":2,"a":1}],"outer":{"myWidth":4,"empty":{},"a.b":null}}'
let props = (to-json-schema 7 'https://example.org' $input | from json | get properties)
assert equal $props.amounts.uniqueItems false
assert equal $props.amounts.items.description "An amount\nhttps://example.org"
assert equal $props.pairs.items.type object
assert equal $props.pairs.uniqueItems false
assert equal $props.outer.additionalProperties false
assert equal $props.outer.properties.myWidth.title 'my width'
assert equal $props.outer.properties.myWidth.examples [4]
assert equal $props.outer.properties.empty.properties {}
assert equal $props.outer.properties.'a.b'.type 'null'
