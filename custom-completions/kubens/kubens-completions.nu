# Completions for kubens (Kubernetes namespace switcher by ahmetb)

def kubens-kubeconfig-paths []: nothing -> list<string> {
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

def kubens-yaml-docs [file: string]: nothing -> list<any> {
  try {
    let info = (%ls -D $file | first)
    if ($info.size > 262144b) {
      return []
    }
    let parsed = (open --raw $file | from yaml)
    let kind_desc = ($parsed | describe)
    if ($kind_desc | str starts-with "record") {
      [$parsed]
    } else if ($kind_desc | str starts-with "list") or ($kind_desc | str starts-with "table") {
      $parsed | where {|item| ($item | describe | str starts-with "record") }
    } else {
      []
    }
  } catch {
    []
  }
}

# List Kubernetes namespaces from kubeconfig contexts, standard namespaces, and local manifests
@refresh 5sec --watch [~/.kube/config kubeconfig kubeconfig.yaml]
def kubens-namespaces []: nothing -> table<name: string, description: string> {
  let kc_files = (kubens-kubeconfig-paths | where {|p| $p | path exists })
  let kc_docs = (
    $kc_files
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

  let current_ctx = (
    $kc_docs
    | each {|d| $d."current-context"? | default "" | into string | str trim }
    | where {|c| not ($c | is-empty) }
    | first
    | default ""
  )

  let contexts = (
    $kc_docs
    | each {|d| $d.contexts? | default [] }
    | flatten
    | where {|entry| ($entry.name? | default "" | into string | str trim) != "" }
    | uniq-by name
  )

  let active_ns = (
    $contexts
    | where {|c| ($c.name | into string) == $current_ctx }
    | each {|c| $c.context?.namespace? | default "default" | into string | str trim }
    | first
    | default ""
  )

  let from_kc = (
    $contexts
    | each {|c|
      let ctx_name = ($c.name | into string)
      let ns = ($c.context?.namespace? | default "" | into string | str trim)
      if ($ns | is-empty) {
        null
      } else {
        let prefix = if ($ns == $active_ns and $current_ctx != "") { "[current] " } else { "" }
        {name: $ns, description: $"($prefix)Configured in kubeconfig context ($ctx_name)"}
      }
    }
    | where {|r| $r != null }
  )

  let manifest_files = (
    [
      (try { glob *.yaml } catch { [] })
      (try { glob *.yml } catch { [] })
      (try { glob k8s/*.yaml } catch { [] })
      (try { glob k8s/*.yml } catch { [] })
      (try { glob manifests/*.yaml } catch { [] })
      (try { glob manifests/*.yml } catch { [] })
      (try { glob deploy/*.yaml } catch { [] })
      (try { glob deploy/*.yml } catch { [] })
    ]
    | flatten
    | uniq
    | first 32
  )

  let from_manifests = (
    $manifest_files
    | each {|file|
      let rel = ($file | path basename)
      kubens-yaml-docs $file
      | each {|doc|
        let k = ($doc.kind? | default "" | into string)
        let meta_name = ($doc.metadata?.name? | default "" | into string | str trim)
        let meta_ns = ($doc.metadata?.namespace? | default "" | into string | str trim)
        let direct_ns = ($doc.namespace? | default "" | into string | str trim)
        [
          (if ($k == "Namespace" and $meta_name != "") {
            {name: $meta_name, description: $"Namespace manifest in ($rel)"}
          } else { null })
          (if ($meta_ns != "") {
            {name: $meta_ns, description: $"Referenced by ($k | default 'resource') in ($rel)"}
          } else { null })
          (if ($direct_ns != "" and ($doc.apiVersion? != null or $k != "")) {
            {name: $direct_ns, description: $"Referenced in ($rel)"}
          } else { null })
        ]
      }
      | flatten
      | where {|x| $x != null }
    }
    | flatten
  )

  let builtins = [
    {
      name: "default"
      description: (if $active_ns == "default" { "[current] Standard default Kubernetes namespace" } else { "Standard default Kubernetes namespace" })
    }
    {name: "kube-system", description: "Kubernetes control-plane and system add-ons namespace"}
    {name: "kube-public", description: "Publicly readable cluster info namespace"}
    {name: "kube-node-lease", description: "Node heartbeat Lease objects namespace"}
  ]

  [$from_kc $from_manifests $builtins]
  | flatten
  | uniq-by name
}

# List or switch active Kubernetes namespace in the current context
@example "List namespaces in the active context" { kubens }
@example "Switch active namespace to kube-system" { kubens kube-system }
@example "Switch back to the previous namespace" { kubens - }
@example "Show the currently active namespace" { kubens -c }
@example "Change the active namespace" "kubens <name>"
@example "Change the active namespace of current context" "kubens <namespaces>"
export extern kubens [
  --help(-h) # Show usage information
  (
    --current(-c) # Show the current namespace
    | --unset(-u) # Unset the namespace in current context (resets to default)
    | namespace: string@kubens-namespaces.name | string@["-"] | string # Namespace to switch to, or - for previous
  )?
]

# Force switch to a namespace even if it does not exist yet
@example "Force switch to a namespace before creating it" { kubens -f feature-preview }
export extern kubens [
  --help(-h) # Show usage information
  --force(-f) # Force namespace switch even if namespace does not exist
  namespace: string@kubens-namespaces.name | string # Target namespace name
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
