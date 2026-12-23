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
