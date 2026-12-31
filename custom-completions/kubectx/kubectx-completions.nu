# Completions for kubectx (Kubernetes context switcher by ahmetb)

def kubectx-kubeconfig-paths []: nothing -> list<string> {
  let raw = ($env.KUBECONFIG? | default "" | str trim)
  if ($raw | is-empty) {
    [("~/.kube/config" | path expand)]
  } else {
    $raw
    | split row ":"
    | each {|part| $part | split row ";" }
    | flatten
    | each {|p| $p | str trim }
    | where {|p| not ($p | is-empty) }
    | each {|p| $p | path expand }
  }
}

# List Kubernetes contexts from $env.KUBECONFIG or ~/.kube/config
@refresh 5sec --watch [~/.kube/config kubeconfig kubeconfig.yaml]
def kubectx-contexts []: nothing -> table<name: string, description: string> {
  let files = (kubectx-kubeconfig-paths | where {|p| $p | path exists })
  if ($files | is-empty) {
    return []
  }

  let docs = (
    $files
    | each {|f|
      try {
        let parsed = (open --raw $f | from yaml)
        if ($parsed | describe | str starts-with "record") { $parsed } else { null }
      } catch {
        null
      }
    }
    | where {|d| $d != null }
  )

  if ($docs | is-empty) {
    return []
  }

  let current = (
    $docs
    | each {|d| $d."current-context"? | default "" | into string | str trim }
    | where {|c| not ($c | is-empty) }
    | first
    | default ""
  )

  $docs
  | each {|d| $d.contexts? | default [] }
  | flatten
  | where {|entry| ($entry.name? | default "" | into string | str trim) != "" }
  | uniq-by name
  | each {|entry|
    let name = ($entry.name | into string)
    let ctx = ($entry.context? | default {})
    let cluster = ($ctx.cluster? | default "" | into string)
    let user = ($ctx.user? | default "" | into string)
    let ns = ($ctx.namespace? | default "" | into string)
    let parts = (
      [
        (if $name == $current { "[current]" } else { "" })
        (if $cluster != "" { $"cluster=($cluster)" } else { "" })
        (if $user != "" { $"user=($user)" } else { "" })
        (if $ns != "" { $"ns=($ns)" } else { "" })
      ]
      | where {|s| $s != "" }
    )
    let desc = if ($parts | is-empty) { "Kubernetes context" } else { $parts | str join " " }
    {name: $name, description: $desc}
  }
}

type kubectx-source-context = string@kubectx-contexts.name | string@["."]
type kubectx-rename-spec = [new_name: string "=" old_name: kubectx-source-context]

# List, switch, or rename Kubernetes contexts
@example "List all available Kubernetes contexts" { kubectx }
@example "Switch to a specific context" { kubectx prod-us-east }
@example "Switch back to the previous context" { kubectx - }
@example "Rename an existing context" { kubectx prod=gke_proj_us-central1_prod }
@example "Rename the current context" { kubectx local=. }
@example "Switch to a named context" "kubectx <name>"
@example "Rename a named context" "kubectx <alias>=<name>"
@example "Show the current named context" "kubectx -c"
@example "Delete a named context" "kubectx -d <name>"
export extern kubectx [
  --help(-h) # Show usage information
  (
    --current(-c) # Show the current context name
    | --unset(-u) # Unset the current context in kubeconfig
    | context: kubectx-rename-spec | string@kubectx-contexts.name | string@["-"] | string # Context to switch to, - for previous, or NEW=OLD to rename
  )?
]

# Delete one or more contexts from kubeconfig
@example "Delete a context from kubeconfig" { kubectx -d old-cluster }
@example "Delete the current context" { kubectx -d . }
export extern kubectx [
  --help(-h) # Show usage information
  --delete(-d): ...kubectx-source-context # Delete one or more contexts (use . for current)
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
