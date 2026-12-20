def "nu-complete npm" [] {
  let db = stor open

  try {
    # query commanders from in-mem db
    $db | query db "SELECT * FROM npm_commanders_table"
  } catch {
    # if catched error, create table and insert all data
    stor create --table-name npm_commanders_table --columns { value: str, description: str }

    let npm_commanders = ^npm -l
      | lines
      | where $it =~ '\s{4}[a-z\-]+.*\s{4,}'
      | parse -r '\s*(?P<value>[^ ]+)\s*(?P<description>\w.*)'

    $npm_commanders | stor insert --table-name npm_commanders_table

    $npm_commanders
  }
}

export extern "npm" [
  command?: string@"nu-complete npm"
]

def "nu-complete npm run" [] {
  # Match npm's local prefix search without running npm on every keystroke.
  mut dir = $env.PWD
  loop {
    let manifest = ($dir | path join package.json)
    if ($manifest | path exists) {
      let scripts = try { open --raw $manifest | from json --strict | get scripts }
      if ($scripts | describe --detailed).type != 'record' {
        return []
      }
      return ($scripts
        | transpose value description
        | where ($it.description | describe) == 'string')
    }

    let parent = ($dir | path dirname)
    let modules = ($dir | path join node_modules)
    if $parent == $dir or ($modules | path expand | path type) == 'dir' {
      return []
    }
    $dir = $parent
  }
}

export extern "npm run" [
  command?: string@"nu-complete npm run"
  --workspace(-w)
  --include-workspace-root
  --if-present
  --ignore-scripts
  --script-shell
]
