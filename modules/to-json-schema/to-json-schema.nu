# Converts specific JSON to JSON schema.
def to-json-schema [schema: int, url: string, json: string] {
    if $schema not-in [4 7] {
        error make { msg: $"'http://json-schema.org/draft-0($schema)/schema' is not supported yet." }
    }
    if $url == "" {
        error make { msg: "Documentation url can't be empty." }
    }

    def json-type [value: any] {
        match ($value | describe --detailed | get type) {
            nothing => 'null'
            bool => 'boolean'
            int | float => 'number'
            list => 'array'
            record => 'object'
            _ => 'string'
        }
    }

    def properties [data: record, url: string] {
        if ($data | is-empty) { return {} }

        $data | items {|key, value|
            let title = ($key | str replace -ra '[A-Z]' { $" ($in | str lowercase)" })
            let description = $"($title)\n($url)"
            let type = (json-type $value)
            mut prop = {title: $title, description: $description, type: $type}

            if $type == 'object' {
                $prop.properties = (properties $value $url)
                $prop.additionalProperties = false
            } else {
                if $key =~ 'width|height|size' { $prop.minimum = 0 }
                if $type == 'array' {
                    let article = if $title =~ '^[aeiouy]' { 'An' } else { 'A' }
                    let singular = ($title | str replace -r '^(.*)s$' ($article + ' $1'))
                    mut item = {description: $"($singular)\n($url)"}
                    let types = ($value | each {|v| json-type $v } | uniq | sort)
                    if ($types | is-not-empty) {
                        $item.type = if ($types | length) == 1 { $types.0 } else { $types }
                    }
                    # JSON numbers such as 1 and 1.0 compare equal even though uniq distinguishes them.
                    $prop.uniqueItems = ($value | sort-by {|v| $v } | window 2 | all {|pair| $pair.0 != $pair.1 })
                    $prop.items = $item
                }
                if $key =~ '^([Mm]y|[Ss]ample|[Ee]xample)[A-Z]' {
                    $prop.examples = [$value]
                } else {
                    $prop.default = $value
                }
            }
            {name: $key, schema: $prop}
        } | transpose --header-row --ignore-titles --as-record
    }

    {
        '$schema': $"http://json-schema.org/draft-0($schema)/schema"
        title: 'config'
        description: 'A config'
        type: 'object'
        properties: (properties ($json | from json --strict) $url)
    } | to json
}
