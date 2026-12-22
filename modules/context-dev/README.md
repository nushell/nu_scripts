# Context.dev web search rows

Turn a web search response into rows you can group by host, filter, or save as
CSV. Install [Nushell](https://www.nushell.sh/book/installation.html) and run
these commands from the repository root. No extra plugins are needed.

## Group saved results by host

Save the JSON response from the [Context.dev web search API](https://docs.context.dev/search/web.md)
as `search.json`. This command reads only the saved file. It does not use a key
or make a request.

```nu
use modules/context-dev/context-dev.nu
open search.json | context-dev rows | histogram host
```

Use `select rank title url` to keep a list of sources or `save results.csv` to
export the rows. Search fields are untrusted: import CSV columns as plain text
in spreadsheets, or use `save results.json` instead.

Hosts come from the result URLs, not from a separate lookup.
Rows keep their original search rank, so gaps mean entries lacked a usable
HTTP or HTTPS URL. The command does not open any result URLs.

## Search for new results

Set `CONTEXT_DEV_API_KEY` in your environment using your own
[API key](https://www.context.dev/dashboard/api-keys). Then run:

```nu
context-dev search 'Nushell table commands' --limit 5 | select rank title url
```

This sends the query to Context.dev in one keyed web search request, which may
use credits. Do not include secrets in queries. The module does not follow
redirects or fall back to anonymous search.

Run the offline checks with `nu --no-config-file modules/context-dev/tests/results.nu`.
