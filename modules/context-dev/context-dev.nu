const invalid_response = 'Expected a Context.dev search response with a results list'

# Search the public web and return composable Nushell rows.
export def search [
    query: string # Search terms, up to 500 characters
    --limit (-l): int = 5 # Results to request, from 1 to 10
]: nothing -> table {
    let query = $query | str trim
    if ($query | str length --chars) not-in 1..500 {
        error make {msg: 'Provide a query of 1 to 500 characters'}
    }
    if $limit not-in 1..10 {
        error make {msg: 'The result limit must be between 1 and 10'}
    }

    let key = $env.CONTEXT_DEV_API_KEY? | default ''
    if ($key | is-empty) or $key =~ '[\s\p{Cc}\p{Cf}]' {
        error make {msg: 'Set CONTEXT_DEV_API_KEY to a valid key before searching'}
    }

    let request = {query: $query, index: {id: web}, limit: $limit}
    let response = try {
        http post --full --raw --allow-errors --redirect-mode manual --max-time 20sec --content-type application/json --headers {Authorization: $'Bearer ($key)'} 'https://api.context.dev/v1/search' $request
    } catch { null }

    let status = $response.status?
    if $status == null {
        error make {msg: 'Could not complete the Context.dev search request'}
    }
    if $status != 200 {
        error make {msg: $'Context.dev search returned HTTP ($status)'}
    }

    let payload = try { $response.body | from json } catch { null }
    if not ($payload | describe | str starts-with record) {
        error make {msg: $invalid_response}
    }
    $payload | rows | first $limit
}

# Convert a saved search response into ranked rows without making a request.
export def rows []: record -> table {
    let results = $in.results?
    let kind = $results | describe
    if not (($kind | str starts-with list) or ($kind | str starts-with table)) {
        error make {msg: $invalid_response}
    }

    $results | enumerate | each {|item|
        let entry = $item.item
        if not ($entry | describe | str starts-with record) { return null }
        let url = $entry.url?
        if ($url | describe) != string or $url !~ '(?i)^https?://' or $url =~ '[\s\p{Cc}\p{Cf}\\]' {
            return null
        }
        let parsed = try { $url | url parse } catch { null }
        if ($parsed.host? | is-empty) or ($parsed.username? | is-not-empty) or ($parsed.password? | is-not-empty) {
            return null
        }

        {
            rank: ($item.index + 1)
            host: $parsed.host
            title: (one-line $entry.title?)
            url: $url
            description: (one-line $entry.description?)
            published_at: (one-line $entry.published_at?)
        }
    }
}

def one-line [value: any]: nothing -> any {
    if ($value | describe) == string {
        $value | ansi strip | str replace --all --regex '[\p{Cc}\p{Cf}]+' ' ' | str trim
    }
}
