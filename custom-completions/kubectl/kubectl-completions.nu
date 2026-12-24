# Completions for kubectl, written in the completion language.
#
# Objects are typed both ways kubectl reads them: `deploy/web` and `deploy web`. The type
# completes from the cluster's `api-resources` (names and short names), and the names narrow
# by that type and by the `--namespace`/`--context`/`--kubeconfig` written anywhere on the
# line. Contexts, clusters and users come from `kubectl config view` and refresh when
# ~/.kube/config changes; namespaces and objects are re-read every few seconds. Containers
# (`-c`) and ports (`port-forward`) are read from the pod or workload written before them, and
# label selectors (`-l app=…`) offer the labels of that type of object. `-o` knows every
# output format, including `jsonpath=…` and `custom-columns=…`, and `kubectl exec POD -- …`,
# `kubectl run … -- …` and `kubectl debug … -- …` complete the command they run. The global
# options may follow any subcommand, and the aliases of kuberc complete like what they stand for.
#
# Every provider runs a read-only `kubectl get`/`config view`/`api-resources` with a short
# request timeout and yields nothing when kubectl is missing or the cluster is unreachable.

# ------------------------------------------------------------------------------ data

# Flags that point kubectl at the kubeconfig, context and namespace the line names.
def kubectl-target [kubeconfig: any, context: any, namespace: any]: nothing -> list<string> {
    [
        ...(if $kubeconfig != null { [--kubeconfig $kubeconfig] } else { [] })
        ...(if $context != null { [--context $context] } else { [] })
        ...(if $namespace != null { [--namespace $namespace] } else { [] })
    ]
}

# Run a read-only kubectl query as JSON; the parsed output, or null on any failure.
def kubectl-json [args: list<string>]: nothing -> any {
    try {
        let out = ^kubectl ...$args -o json --request-timeout=5s | complete
        if $out.exit_code != 0 { return null }
        $out.stdout | from json
    } catch { null }
}

# The objects a `kubectl get` returns, as a list (a single object is a list of one).
def kubectl-items [what: list<string>, kubeconfig: any, context: any, namespace: any]: nothing -> list<any> {
    let got = kubectl-json [...(kubectl-target $kubeconfig $context $namespace) get ...$what]
    if $got == null { [] } else if ($got.kind? | default '') == 'List' or 'items' in $got { $got.items? | default [] } else { [$got] }
}

# A one-line summary of an object: its state where kubectl has one, and its age.
def kubectl-summary []: record -> string {
    let it = $in
    let status = $it.status? | default {}
    let spec = $it.spec? | default {}
    let state = match ($it.kind? | default '') {
        'Pod' => {
            let restarts = $status.containerStatuses? | default [] | reduce --fold 0 {|c, n| $n + ($c.restartCount? | default 0) }
            let node = $spec.nodeName? | default 'unscheduled'
            $"($status.phase? | default 'Unknown') on ($node), ($restarts) restarts"
        }
        'Deployment' | 'StatefulSet' | 'ReplicaSet' | 'ReplicationController' => $"($status.readyReplicas? | default 0)/($spec.replicas? | default 0) ready"
        'DaemonSet' => $"($status.numberReady? | default 0)/($status.desiredNumberScheduled? | default 0) ready"
        'Service' => $"($spec.type? | default 'ClusterIP') ($spec.clusterIP? | default '')"
        'Ingress' => ($spec.rules? | default [] | each {|r| $r.host? | default '*' } | str join ', ')
        'Node' => {
            let ready = $status.conditions? | default [] | where type == 'Ready' | get 0?.status? | default 'Unknown'
            $"(if $ready == 'True' { 'Ready' } else { 'NotReady' }), ($status.nodeInfo?.kubeletVersion? | default '')"
        }
        'Job' => $"($status.succeeded? | default 0)/($spec.completions? | default 1) succeeded"
        'CronJob' => $"schedule ($spec.schedule? | default '')"
        'ConfigMap' => $"($it.data? | default {} | columns | length) keys"
        'Secret' => $"($it.type? | default ''), ($it.data? | default {} | columns | length) keys"
        'Namespace' | 'PersistentVolume' | 'PersistentVolumeClaim' => ($status.phase? | default '')
        _ => ''
    }
    let age = try { $it.metadata.creationTimestamp | into datetime | date humanize } catch { '' }
    [$state $"created ($age)"] | where $it != '' and $it != 'created ' | str join ', '
}

# Objects of one type by name, with a summary.
def kubectl-object-rows [kind: any, kubeconfig: any, context: any, namespace: any]: nothing -> table<name: string, description: string> {
    if ($kind | is-empty) or ($kind | str contains ',') { return [] }
    kubectl-items [$kind] $kubeconfig $context $namespace
    | each {|o| {name: $o.metadata.name, description: ($o | kubectl-summary)} }
}

# The parsed kubeconfig (credentials redacted).
def kubectl-config [kubeconfig: any]: nothing -> record {
    kubectl-json [...(kubectl-target $kubeconfig null null) config view] | default {}
}

# Contexts of the kubeconfig, with their cluster, user and namespace.
@refresh --watch [~/.kube/config]
def kubectl-contexts [--kubeconfig: path]: nothing -> table<context: string, description: string> {
    let config = kubectl-config $kubeconfig
    let current = $config.current-context? | default ''
    $config.contexts? | default [] | each {|c|
        let mark = if $c.name == $current { ' (current)' } else { '' }
        let ns = $c.context?.namespace? | default 'default'
        {context: $c.name, description: $"cluster ($c.context?.cluster?), user ($c.context?.user?), namespace ($ns)($mark)"}
    }
}

# Clusters of the kubeconfig, with their server.
@refresh --watch [~/.kube/config]
def kubectl-clusters [--kubeconfig: path]: nothing -> table<cluster: string, description: string> {
    kubectl-config $kubeconfig | get -o clusters | default [] | each {|c|
        {cluster: $c.name, description: ($c.cluster?.server? | default '')}
    }
}

# Users of the kubeconfig.
@refresh --watch [~/.kube/config]
def kubectl-users [--kubeconfig: path]: nothing -> table<user: string, description: string> {
    kubectl-config $kubeconfig | get -o users | default [] | each {|u|
        let how = $u.user? | default {} | columns | str join ', '
        {user: $u.name, description: (if $how == '' { 'user' } else { $"user \(($how)\)" })}
    }
}

# Namespaces of the cluster, with their phase.
@refresh 10sec
def kubectl-namespaces [--context: string, --kubeconfig: path]: nothing -> table<namespace: string, description: string> {
    kubectl-items [namespaces] $kubeconfig $context null
    | each {|o| {namespace: $o.metadata.name, description: ($o | kubectl-summary)} }
}

# Resource types used when the cluster can't be asked.
const kubectl_builtin_kinds = [
    [kind description];
    [pods "Pod (po)"] [deployments "Deployment (deploy)"] [services "Service (svc)"]
    [configmaps "ConfigMap (cm)"] [secrets "Secret"] [namespaces "Namespace (ns)"] [nodes "Node (no)"]
    [ingresses "Ingress (ing)"] [statefulsets "StatefulSet (sts)"] [daemonsets "DaemonSet (ds)"]
    [replicasets "ReplicaSet (rs)"] [jobs "Job"] [cronjobs "CronJob (cj)"] [events "Event (ev)"]
    [persistentvolumeclaims "PersistentVolumeClaim (pvc)"] [persistentvolumes "PersistentVolume (pv)"]
    [serviceaccounts "ServiceAccount (sa)"] [endpoints "Endpoints (ep)"] [roles "Role"]
    [rolebindings "RoleBinding"] [clusterroles "ClusterRole"] [clusterrolebindings "ClusterRoleBinding"]
    [horizontalpodautoscalers "HorizontalPodAutoscaler (hpa)"] [networkpolicies "NetworkPolicy (netpol)"]
    [storageclasses "StorageClass (sc)"] [customresourcedefinitions "CustomResourceDefinition (crd)"]
    [all "Every common type"]
]

# Resource types the cluster serves, by name and short name, with kind, group and scope.
@refresh once
def kubectl-kinds [--context: string, --kubeconfig: path]: nothing -> table<kind: string, description: string> {
    let live = try {
        let out = ^kubectl ...(kubectl-target $kubeconfig $context null) api-resources --no-headers --request-timeout=5s | complete
        if $out.exit_code != 0 { [] } else { $out.stdout | lines }
    } catch { [] }
    let rows = $live
    | parse --regex '^(?<name>\S+)\s+(?:(?<short>[a-z0-9,]+)\s+)?(?<api>\S+)\s+(?<namespaced>true|false)\s+(?<kind>\S+)'
    | each {|r|
        let scope = if $r.namespaced == 'true' { 'namespaced' } else { 'cluster-wide' }
        let shorts = $r.short | default '' | split row ',' | where $it != ''
        let also = if ($shorts | is-empty) { '' } else { $" \(($shorts | str join ', ')\)" }
        let short_rows = $shorts | each {|s| {kind: $s, description: $"($r.name): ($r.kind)"} }
        [{kind: $r.name, description: $"($r.kind)($also), ($r.api), ($scope)"}] ++ $short_rows
    }
    | flatten
    if ($rows | is-empty) { $kubectl_builtin_kinds } else { $rows ++ [{kind: all, description: 'Every common type'}] }
}

# Objects of the type written on the line, by name, with their state and age.
@refresh 5sec
def kubectl-names [kind?: string, --namespace: string, --context: string, --kubeconfig: path]: nothing -> table<name: string, description: string> {
    kubectl-object-rows $kind $kubeconfig $context $namespace
}

# Pods, with their phase, node and restarts.
@refresh 5sec
def kubectl-pods [--namespace: string, --context: string, --kubeconfig: path]: nothing -> table<pod: string, description: string> {
    kubectl-object-rows pods $kubeconfig $context $namespace | rename pod
}

# Nodes, with their readiness and kubelet version.
@refresh 10sec
def kubectl-nodes [--context: string, --kubeconfig: path]: nothing -> table<node: string, description: string> {
    kubectl-object-rows nodes $kubeconfig $context null | rename node
}

# Certificate signing requests.
@refresh 5sec
def kubectl-csrs [--context: string, --kubeconfig: path]: nothing -> table<csr: string, description: string> {
    kubectl-items [certificatesigningrequests] $kubeconfig $context null | each {|o|
        let state = $o.status?.conditions? | default [] | get type? | str join ', '
        {csr: $o.metadata.name, description: $"($o.spec?.username? | default ''), (if $state == '' { 'Pending' } else { $state })"}
    }
}

# Roles of the namespace.
@refresh 10sec
def kubectl-roles [--namespace: string, --context: string, --kubeconfig: path]: nothing -> table<role: string, description: string> {
    kubectl-object-rows roles $kubeconfig $context $namespace | rename role
}

# Cluster roles.
@refresh 10sec
def kubectl-clusterroles [--context: string, --kubeconfig: path]: nothing -> table<clusterrole: string, description: string> {
    kubectl-object-rows clusterroles $kubeconfig $context null | rename clusterrole
}

# Service accounts of the namespace.
@refresh 10sec
def kubectl-serviceaccounts [--namespace: string, --context: string, --kubeconfig: path]: nothing -> table<serviceaccount: string, description: string> {
    kubectl-object-rows serviceaccounts $kubeconfig $context $namespace | rename serviceaccount
}

# The object a container or port belongs to: `pod`, or `kind/name` of a workload.
def kubectl-owner [pod: any, kind: any, name: any]: nothing -> any {
    if ($kind | is-not-empty) and ($name | is-not-empty) { $"($kind)/($name)" } else if ($pod | is-not-empty) { $"pod/($pod)" } else { null }
}

# The pod template of an object: a pod's own spec, a workload's template, a cron job's job template.
def kubectl-pod-spec []: record -> record {
    let it = $in
    $it.spec?.jobTemplate?.spec?.template?.spec? | default $it.spec?.template?.spec? | default $it.spec? | default {}
}

# Containers of an object (`pod/NAME` or `TYPE/NAME`), with their image.
def kubectl-container-rows [owner: any, kubeconfig: any, context: any, namespace: any]: nothing -> table<container: string, description: string> {
    if $owner == null { return [] }
    let spec = kubectl-items [$owner] $kubeconfig $context $namespace | get 0? | default {} | kubectl-pod-spec
    [[field prefix]; [containers ''] [initContainers 'init, '] [ephemeralContainers 'ephemeral, ']]
    | each {|group|
        $spec | get -o $group.field | default [] | each {|c| {container: $c.name, description: $"($group.prefix)($c.image? | default '')"} }
    }
    | flatten
}

# Containers of the pod or workload written on the line, with their image.
@refresh 5sec
def kubectl-containers [
    pod?: string, kind?: string, name?: string
    --namespace: string, --context: string, --kubeconfig: path
]: nothing -> table<container: string, description: string> {
    kubectl-container-rows (kubectl-owner $pod $kind $name) $kubeconfig $context $namespace
}

# Containers of the workload written on the line as TYPE/NAME.
@refresh 5sec
def kubectl-object-containers [kind?: string, name?: string, --namespace: string, --context: string, --kubeconfig: path]: nothing -> table<container: string, description: string> {
    kubectl-container-rows (kubectl-owner null $kind $name) $kubeconfig $context $namespace
}

# Ports of the pod, service or workload written on the line.
@refresh 5sec
def kubectl-ports [
    pod?: string, kind?: string, name?: string
    --namespace: string, --context: string, --kubeconfig: path
]: nothing -> table<port: string, description: string> {
    let owner = kubectl-owner $pod $kind $name
    if $owner == null { return [] }
    let it = kubectl-items [$owner] $kubeconfig $context $namespace | get 0? | default {}
    if ($it.kind? | default '') == 'Service' {
        $it.spec?.ports? | default [] | each {|p|
            {port: ($p.port | into string), description: $"($p.name? | default 'port') → ($p.targetPort? | default $p.port)/($p.protocol? | default 'TCP')"}
        }
    } else {
        $it | kubectl-pod-spec | get -o containers | default [] | each {|c|
            $c.ports? | default [] | each {|p|
                {port: ($p.containerPort | into string), description: $"($c.name): ($p.name? | default 'port')/($p.protocol? | default 'TCP')"}
            }
        } | flatten
    }
}

# Labels of the objects of the type written on the line (pods by default), by key and value.
@refresh 5sec
def kubectl-labels [kind?: string, --namespace: string, --context: string, --kubeconfig: path]: nothing -> table<key: string, value: string, description: string> {
    let what = if ($kind | is-empty) or ($kind | str contains ',') { 'pods' } else { $kind }
    kubectl-items [$what] $kubeconfig $context $namespace
    | each {|o| $o.metadata?.labels? | default {} | transpose key value }
    | flatten
    | group-by --to-table key value
    | each {|g| {key: $g.key, value: ($g.value | into string), description: $"($g.items | length) objects"} }
}

# Labels of pods, by key and value.
@refresh 5sec
def kubectl-pod-labels [--namespace: string, --context: string, --kubeconfig: path]: nothing -> table<key: string, value: string, description: string> {
    kubectl-labels pods --namespace $namespace --context $context --kubeconfig $kubeconfig
}

# Resource types whose rollouts kubectl manages.
const kubectl_rollout_kinds = [
    [kind description];
    [deployment Deployment] [deployments Deployment] [deploy Deployment]
    [daemonset DaemonSet] [daemonsets DaemonSet] [ds DaemonSet]
    [statefulset StatefulSet] [statefulsets StatefulSet] [sts StatefulSet]
]

# Resource types `scale` and `autoscale` accept.
const kubectl_scale_kinds = [
    [kind description];
    [deployment Deployment] [deploy Deployment] [replicaset ReplicaSet] [rs ReplicaSet]
    [statefulset StatefulSet] [sts StatefulSet] [replicationcontroller ReplicationController] [rc ReplicationController]
]

# Resource types that select pods, for `logs`, `exec`, `attach`, `debug` and `port-forward`.
const kubectl_pod_kinds = [
    [kind description];
    [pod Pod] [pods Pod] [po Pod] [deployment Deployment] [deploy Deployment]
    [statefulset StatefulSet] [sts StatefulSet] [daemonset DaemonSet] [ds DaemonSet]
    [replicaset ReplicaSet] [rs ReplicaSet] [job Job] [service Service] [svc Service] [node "Node (debug only)"]
]

# Resource types `expose` makes a service for.
const kubectl_expose_kinds = [
    [kind description];
    [pod Pod] [po Pod] [service Service] [svc Service] [deployment Deployment] [deploy Deployment]
    [replicaset ReplicaSet] [rs ReplicaSet] [replicationcontroller ReplicationController] [rc ReplicationController]
]

# Output formats.
const kubectl_formats = {
    json: "JSON"
    yaml: "YAML"
    name: "TYPE/NAME only"
    wide: "Table with extra columns (get only)"
    kyaml: "Kubernetes YAML dialect"
}

# Common JSONPath templates.
const kubectl_jsonpaths = {
    "{.metadata.name}": "Name of the object"
    "{.items[*].metadata.name}": "Names of the listed objects"
    "{range .items[*]}{.metadata.name}{'\\n'}{end}": "One name per line"
    "{.status.phase}": "Phase"
    "{.spec.containers[*].image}": "Container images"
    "{.items[*].status.podIP}": "Pod IPs"
    "{.data}": "Data of a ConfigMap or Secret"
    "{.metadata.labels}": "Labels"
}

# Common custom columns.
const kubectl_columns = {
    "NAME:.metadata.name": "Name"
    "NAMESPACE:.metadata.namespace": "Namespace"
    "STATUS:.status.phase": "Phase"
    "NODE:.spec.nodeName": "Node"
    "IP:.status.podIP": "Pod IP"
    "IMAGE:.spec.containers[*].image": "Container images"
    "AGE:.metadata.creationTimestamp": "Creation time"
}

# Common field paths (for --sort-by).
const kubectl_field_paths = {
    ".metadata.name": "Name"
    ".metadata.namespace": "Namespace"
    ".metadata.creationTimestamp": "Creation time"
    ".status.phase": "Phase"
    ".spec.nodeName": "Node"
    ".status.startTime": "Start time"
    ".lastTimestamp": "Last time (events)"
    ".status.containerStatuses[0].restartCount": "Restarts"
}

# Fields `--field-selector` accepts for most types.
const kubectl_selector_fields = {
    "metadata.name": "Name"
    "metadata.namespace": "Namespace"
    "status.phase": "Pod phase"
    "spec.nodeName": "Node of a pod"
    "spec.restartPolicy": "Restart policy of a pod"
    "spec.schedulerName": "Scheduler of a pod"
    "spec.serviceAccountName": "Service account of a pod"
    "status.podIP": "Pod IP"
    type: "Event or secret type"
    reason: "Event reason"
    "involvedObject.name": "Object an event is about"
    "involvedObject.kind": "Kind of object an event is about"
}

# Dry-run strategies.
const kubectl_dry_run = {
    none: "Submit the request"
    client: "Only print the object that would be sent"
    server: "Submit without persisting the result"
}

# Deletion cascades.
const kubectl_cascade = {
    background: "Delete dependents in the background"
    foreground: "Delete dependents before the owner"
    orphan: "Leave dependents behind"
}

# Schema validation modes.
const kubectl_validate = {
    strict: "Reject unknown or duplicate fields"
    warn: "Warn about unknown or duplicate fields"
    ignore: "No schema validation"
    "true": "Same as strict"
    "false": "Same as ignore"
}

# Taint effects.
const kubectl_taint_effects = {
    NoSchedule: "Don't schedule new pods"
    PreferNoSchedule: "Avoid scheduling new pods"
    NoExecute: "Evict running pods too"
}

# Verbs of `auth can-i`.
const kubectl_verbs = {
    get: "Read one object"
    list: "List objects"
    watch: "Watch objects"
    create: "Create objects"
    update: "Replace objects"
    patch: "Patch objects"
    delete: "Delete objects"
    deletecollection: "Delete many objects"
    impersonate: "Impersonate users or groups"
    use: "Use (pod security policies)"
    bind: "Bind roles"
    escalate: "Escalate roles"
    "*": "Every verb"
}

# Debugging profiles.
const kubectl_debug_profiles = {
    legacy: "Backwards-compatible defaults"
    general: "Reasonable defaults"
    baseline: "Compatible with the baseline pod security standard"
    restricted: "Compatible with the restricted pod security standard"
    netadmin: "Network administration privileges"
    sysadmin: "System administration privileges"
}

# An output format: a name, a JSONPath or Go template, or custom columns.
type kubectl-output = string@$kubectl_formats
    | ["jsonpath=" kubectl-jsonpath] | ["jsonpath-as-json=" kubectl-jsonpath] | ["jsonpath-file=" path]
    | ["custom-columns=" kubectl-column ("," kubectl-column)*] | ["custom-columns-file=" path]
    | ["go-template=" text] | ["go-template-file=" path]

# A JSONPath template.
type kubectl-jsonpath = string@$kubectl_jsonpaths | text

# A custom column: `HEADER:.json.path`.
type kubectl-column = string@$kubectl_columns | [text ":" text]

# A label selector: `app=web,tier!=db`; keys and values come from the objects of the type on the line.
type kubectl-selector = list<[key: string@kubectl-labels.key (("=" | "==" | "!=") value: string@kubectl-labels.value)?]>

# A label selector of pods.
type kubectl-pod-selector = list<[key: string@kubectl-pod-labels.key (("=" | "==" | "!=") value: string@kubectl-pod-labels.value)?]>

# A field selector: `status.phase=Running,spec.nodeName!=n1`.
type kubectl-field-selector = list<[string@$kubectl_selector_fields ("=" | "==" | "!=") text]>

# A `key=value` pair of free text.
type kubectl-pair = [text "=" text]

# A kubeconfig-relative or cluster path for `kubectl cp`: `[namespace/]pod:path`, or a local path.
type kubectl-cp-path = [(namespace: string@kubectl-namespaces "/")? pod: string@kubectl-pods ":" text] | path

# ------------------------------------------------------------------------------ kubectl

# The aliases of kuberc (`$KUBERC`, or ~/.kube/kuberc), as the command and arguments they stand for.
def kubectl-kuberc-aliases []: nothing -> table<name: string, expansion: string> {
    let rc = $env.KUBERC? | default ('~/.kube/kuberc' | path expand)
    try { open --raw $rc | from yaml | get -o aliases | default [] } catch { [] } | each {|a|
        let words = [$a.command? ...($a.prependArgs? | default [])] | where ($it | is-not-empty)
        {name: $a.name, expansion: ($words | str join ' ')}
    }
}

# Options of the commands that create or change objects
type kubectl-flags-2 = (
    --save-config  # Save the configuration in an annotation
    --validate[=]: string@$kubectl_validate  # Schema validation
    --field-manager: string  # Name of the field manager
    --dry-run[=]: string@$kubectl_dry_run  # Only show what would be created
    --output(-o): kubectl-output  # Output format
    --show-managed-fields  # Keep managedFields when printing JSON or YAML
    --allow-missing-template-keys[=]: bool  # Ignore missing fields or map keys in templates
)

# Files and kustomizations to read objects from
type kubectl-flags-3 = (
    --filename(-f)*: path  # File, directory or URL of the objects
    --kustomize(-k): directory  # Kustomization directory
    --recursive(-R)  # Process the directory of -f recursively
    --output(-o): kubectl-output  # Output format
)

# Control a Kubernetes cluster.
#
# Every option here may also follow a subcommand, as `kubectl get pods -n kube-system`.
@global
@expand kubectl-kuberc-aliases
@example "Search for available plugins" "kubectl krew search"
@example "Install a plugin" "kubectl krew install <plugin_name>"
@example "List installed plugins" "kubectl krew list"
@example "Update the local plugin index" "kubectl krew update"
@example "Upgrade all installed plugins" "kubectl krew upgrade"
@example "Get information about a plugin" "kubectl krew info <plugin_name>"
@example "Uninstall a plugin" "kubectl krew uninstall <plugin_name>"
@example "Display list of all available commands" "kubectl -h"
@example "Display an explanation of a specific command" "kubectl command_name -h"
export extern kubectl [
    --namespace(-n): string@kubectl-namespaces  # Namespace of the request
    --context: string@kubectl-contexts          # Kubeconfig context to use
    --kubeconfig: path                          # Kubeconfig file to use
    --cluster: string@kubectl-clusters          # Kubeconfig cluster to use
    --user: string@kubectl-users                # Kubeconfig user to use
    --server(-s): string                        # Address and port of the API server
    --token: string                             # Bearer token for the API server
    --as: string                                # Username to impersonate
    --as-group*: string                         # Group to impersonate
    --as-uid: string                            # UID to impersonate
    --as-user-extra*: kubectl-pair              # Extra user information to impersonate (key=value)
    --username: string                          # Username for basic authentication
    --password: string                          # Password for basic authentication
    --request-timeout: string                   # Time to wait for one request, such as 30s (0: no limit)
    --insecure-skip-tls-verify                  # Do not verify the server's certificate
    --tls-server-name: string                   # Server name to check the certificate against
    --certificate-authority: path               # Certificate file of the certificate authority
    --client-certificate: path                  # Client certificate file for TLS
    --client-key: path                          # Client key file for TLS
    --proxy-url: string                         # Proxy for requests to the API server
    --kuberc: path                              # Preferences file to use instead of ~/.kube/kuberc
    --cache-dir: directory                      # Directory of the discovery cache
    --disable-compression                       # Do not compress responses from the server
    --match-server-version                      # Require the server version to match the client's
    --profile: string@[none cpu heap goroutine threadcreate block mutex trace]  # Profile to capture
    --profile-output: path                      # File to write the profile to
    --warnings-as-errors                        # Treat warnings from the server as errors
    --v(-v): int                                # Log verbosity
    --vmodule: string                           # Per-file verbosity, pattern=N,…
    --log-flush-frequency: string               # Maximum seconds between log flushes
    --help(-h)                                  # Show help
]

# ------------------------------------------------------------------- basic commands

# Create an object from a file or from stdin.
@example "Create a resource using the resource definition file" "kubectl create -f <path_to_file_yml>"
@example "Create a resource from `stdin`" "kubectl create -f -"
export extern "kubectl create" [
    --filename(-f)*: path                       # File, directory or URL of the manifests
    --kustomize(-k): directory                  # Kustomization directory
    --recursive(-R)                             # Process the directory of -f recursively
    --selector(-l): string                 # Label selector to filter on
    --edit                                      # Edit the object before creating it
    --raw: string                          # Raw URI to POST to the server
    ...kubectl-flags-2
    --windows-line-endings                      # With --edit, use Windows line endings
    --template: string                     # Template for -o go-template or jsonpath
]

# Create a deployment.
@example "Create a deployment" "kubectl create deploy <deployment_name> --image <image>"
@example "Create a deployment with replicas" "kubectl create deploy <deployment_name> --image <image> --replicas <number_of_replicas>"
export extern "kubectl create deployment(deploy)" [
    --image*: string                       # Image of a container (repeatable)
    --replicas(-r): int                         # Number of replicas
    --port: int                                 # Port the container exposes
    ...kubectl-flags-2
    name: string                           # Name of the deployment
    --                                          # Command and arguments follow
    ...command: string@(remote name)            # Command of the container
]

# Create a namespace.
@example "Create a namespace" "kubectl create ns <namespace_name>"
export extern "kubectl create namespace(ns)" [
    ...kubectl-flags-2
    name: string                           # Name of the namespace
]

# Create a config map from files, directories or literal values.
export extern "kubectl create configmap(cm)" [
    --from-file*: [(text "=")? path]            # File or directory, optionally under a key (key=path)
    --from-literal*: kubectl-pair               # Key and literal value (key=value)
    --from-env-file*: path                      # File of key=value lines
    --append-hash                               # Append a hash of the content to the name
    ...kubectl-flags-2
    name: string                           # Name of the config map
]

# Create a secret.
export extern "kubectl create secret" []

# Create a secret from files, directories or literal values.
export extern "kubectl create secret generic" [
    --from-file*: [(text "=")? path]            # File or directory, optionally under a key (key=path)
    --from-literal*: kubectl-pair               # Key and literal value (key=value)
    --from-env-file*: path                      # File of key=value lines
    --type: string                         # Type of the secret
    --append-hash                               # Append a hash of the content to the name
    ...kubectl-flags-2
    name: string                           # Name of the secret
]

# Create a TLS secret from a certificate and key.
export extern "kubectl create secret tls" [
    --cert: path                                # PEM certificate file
    --key: path                                 # PEM private key file
    --append-hash                               # Append a hash of the content to the name
    ...kubectl-flags-2
    name: string                           # Name of the secret
]

# Create a secret for a container registry.
export extern "kubectl create secret docker-registry" [
    --docker-server: string                # Registry server
    --docker-username: string              # Registry user name
    --docker-password: string              # Registry password
    --docker-email: string                 # Registry email
    --from-file*: [(text "=")? path]            # Docker config file, optionally under a key
    --append-hash                               # Append a hash of the content to the name
    ...kubectl-flags-2
    name: string                           # Name of the secret
]

# Create a service.
@example "Create a service" "kubectl create svc <service_type> <service_name> --tcp <port>:<target_port>"
export extern "kubectl create service(svc)" []

# Create a ClusterIP service.
export extern "kubectl create service clusterip" [
    --tcp*: list<[int ":" int]>                 # Port and target port (port:targetPort)
    --clusterip: string                    # Cluster IP, or None for a headless service
    ...kubectl-flags-2
    name: string                           # Name of the service
]

# Create a NodePort service.
export extern "kubectl create service nodeport" [
    --tcp*: list<[int ":" int]>                 # Port and target port (port:targetPort)
    --node-port: int                            # Port on every node
    ...kubectl-flags-2
    name: string                           # Name of the service
]

# Create a LoadBalancer service.
export extern "kubectl create service loadbalancer" [
    --tcp*: list<[int ":" int]>                 # Port and target port (port:targetPort)
    ...kubectl-flags-2
    name: string                           # Name of the service
]

# Create an ExternalName service.
export extern "kubectl create service externalname" [
    --external-name: string                # DNS name the service points to
    --tcp*: list<[int ":" int]>                 # Port and target port (port:targetPort)
    ...kubectl-flags-2
    name: string                           # Name of the service
]

# Create a job, or run a cron job now.
export extern "kubectl create job" [
    --image: string                        # Image of the container
    --from: [kind: string@[cronjob cronjobs cj] "/" name: string@kubectl-names]  # Cron job to run (cronjob/NAME)
    ...kubectl-flags-2
    name: string                           # Name of the job
    --                                          # Command and arguments follow
    ...command: string@(remote name)            # Command of the container
]

# Create a cron job.
export extern "kubectl create cronjob(cj)" [
    --image: string                        # Image of the container
    --schedule: string                     # Cron schedule, such as "*/5 * * * *"
    --restart: string@[OnFailure Never]         # Restart policy of the job's pods
    ...kubectl-flags-2
    name: string                           # Name of the cron job
    --                                          # Command and arguments follow
    ...command: string@(remote name)            # Command of the container
]

# Create an ingress.
export extern "kubectl create ingress(ing)" [
    --rule*: string                        # Rule host/path=service:port[,tls[=secret]]
    --class: string                        # Ingress class
    --default-backend: string              # Default backend service:port
    --annotation*: kubectl-pair                 # Annotation (key=value)
    ...kubectl-flags-2
    name: string                           # Name of the ingress
]

# Create a service account.
export extern "kubectl create serviceaccount(sa)" [
    ...kubectl-flags-2
    name: string                           # Name of the service account
]

# Request a token for a service account.
export extern "kubectl create token" [
    --audience*: string                        # Audience of the token
    --duration: string                         # Lifetime of the token, such as 1h
    --bound-object-kind: string@[Pod Secret Node]   # Kind of object the token is bound to
    --bound-object-name: string                # Name of that object
    --bound-object-uid: string                 # UID of that object
    --output(-o): kubectl-output                    # Output format
    serviceaccount: string@kubectl-serviceaccounts  # Service account
]

# Create a role.
export extern "kubectl create role" [
    --verb*: list<string@$kubectl_verbs>        # Verbs the rule allows
    --resource*: list<string@kubectl-kinds>     # Resources the rule applies to (resource.group/subresource)
    --resource-name*: string                    # Only these objects of the resources
    ...kubectl-flags-2
    name: string                                # Name of the role
]

# Create a cluster role.
export extern "kubectl create clusterrole" [
    --verb*: list<string@$kubectl_verbs>        # Verbs the rule allows
    --resource*: list<string@kubectl-kinds>     # Resources the rule applies to (resource.group/subresource)
    --resource-name*: string                    # Only these objects of the resources
    --non-resource-url*: string                 # URL the rule applies to, such as /healthz
    --aggregation-rule: list<kubectl-pair>      # Labels of the cluster roles to aggregate (key=value)
    ...kubectl-flags-2
    name: string                                # Name of the cluster role
]

# Create a role binding for a role or cluster role.
export extern "kubectl create rolebinding" [
    (
        --role: string@kubectl-roles                  # Role to bind
        | --clusterrole: string@kubectl-clusterroles  # Cluster role to bind
    )
    --user*: string                              # User to bind the role to
    --group*: string                             # Group to bind the role to
    --serviceaccount*: [namespace: string@kubectl-namespaces ":" string@kubectl-serviceaccounts.serviceaccount]  # Service account (namespace:name)
    ...kubectl-flags-2
    name: string                                 # Name of the role binding
]

# Create a cluster role binding.
export extern "kubectl create clusterrolebinding" [
    --clusterrole: string@kubectl-clusterroles  # Cluster role to bind
    --user*: string                        # User to bind the role to
    --group*: string                       # Group to bind the role to
    --serviceaccount*: [namespace: string@kubectl-namespaces ":" string@kubectl-serviceaccounts.serviceaccount]  # Service account (namespace:name)
    ...kubectl-flags-2
    name: string                           # Name of the cluster role binding
]

# Create a pod disruption budget.
export extern "kubectl create poddisruptionbudget(pdb)" [
    --selector: kubectl-pod-selector            # Label selector of the pods to protect
    (
        --min-available: string                 # Pods that must stay available (number or percentage)
        | --max-unavailable: string             # Pods that may be unavailable (number or percentage)
    )?
    ...kubectl-flags-2
    name: string                                # Name of the pod disruption budget
]

# Create a priority class.
export extern "kubectl create priorityclass(pc)" [
    --value: int                                # Priority of the pods of the class
    --global-default                            # Use the class for pods that name none
    --description: string                       # What the class is for
    --preemption-policy: string@[PreemptLowerPriority Never]  # Whether the pods preempt pods of lower priority
    ...kubectl-flags-2
    name: string                                # Name of the priority class
]

# Create a resource quota.
export extern "kubectl create quota(resourcequota)" [
    --hard: list<kubectl-pair>                  # Limits, such as cpu=4,pods=10
    --scopes: list<string@[Terminating NotTerminating BestEffort NotBestEffort PriorityClass CrossNamespacePodAffinity]>  # Scopes the quota applies to
    ...kubectl-flags-2
    name: string                                # Name of the resource quota
]

# Expose a pod, service or workload as a new service.
@example "Create a service for a resource, which will be served from container port to node port" "kubectl expose <resource_type> <resource_name> --port <node_port> --target-port <container_port>"
@example "Create a service for a resource identified by a file" "kubectl expose -f <path_to_file_yml> --port <node_port> --target-port <container_port>"
@example "Create a service with a name, to serve to a node port which will be same for container port" "kubectl expose <resource_type> <resource_name> --port <node_port> --name <service_name>"
export extern "kubectl expose" [
    --port: int                                     # Port the service serves on
    --target-port: string                      # Port or port name of the pods
    --protocol: string@[TCP UDP SCTP]               # Protocol of the port
    --type: string@[ClusterIP NodePort LoadBalancer ExternalName]  # Type of the service
    --name: string                             # Name of the new service
    --selector: string                         # Pod selector of the service
    --labels(-l): string                       # Labels of the service
    --external-ip: string                      # External IP of the service
    --load-balancer-ip: string                 # IP of the load balancer
    --cluster-ip: string                       # Cluster IP, or None for a headless service
    --session-affinity: string@[None ClientIP]      # Session affinity
    --override-type: string@[json merge strategic]  # Patch method of --overrides
    --overrides: string                        # Inline JSON patch of the generated object
    --filename(-f)*: path                           # File, directory or URL of the object to expose
    --kustomize(-k): directory                      # Kustomization directory
    --recursive(-R)                                 # Process the directory of -f recursively
    --dry-run[=]: string@$kubectl_dry_run              # Only show what would be created
    --output(-o): kubectl-output                    # Output format
    --save-config                                   # Save the configuration in an annotation
    --field-manager: string                    # Name of the field manager
    resource?: [kind: string@$kubectl_expose_kinds ("/" name: string@kubectl-names)?]  # Object to expose (TYPE/NAME or TYPE)
    object_name?: string@kubectl-names.name         # Name of the object
]

# Run an image in a new pod.
@example "Run an `nginx` pod and expose port 80" "kubectl run <nginx-dev> --image nginx --port 80"
@example "Run an `nginx` pod, setting the `$TEST_VAR` environment variable" 'kubectl run <nginx-dev> --image nginx --env "<TEST_VAR>=<testing>"'
@example "Simulate creating an `nginx` container, showing the API calls that would be made" "kubectl run <nginx-dev> --image nginx --dry-run=<none_server_client>"
@example "Run an Ubuntu pod interactively, never restart it, and remove it when it exits" "kubectl run <temp-ubuntu> --image ubuntu:22.04 --restart Never --rm -- /bin/bash"
@example "Run an Ubuntu pod, overriding the default command with echo, and specifying custom arguments" "kubectl run <temp-ubuntu> --image ubuntu:22.04 --command -- echo <argument1> <argument2>"
export extern "kubectl run" [
    --detach-keys: string                      # Override key sequence for detaching
    --image: string                            # Image to run
    --env*: kubectl-pair                            # Environment variable (NAME=value)
    --labels(-l): list<kubectl-pair>                # Labels of the pod
    --annotations*: kubectl-pair                    # Annotation of the pod
    --port: int                                     # Port the container exposes
    --expose                                        # Also create a ClusterIP service on --port
    --restart: string@[Always OnFailure Never]      # Restart policy of the pod
    --image-pull-policy: string@[Always IfNotPresent Never]  # When to pull the image
    --command                                       # Use the arguments after -- as the command, not as arguments
    --rm                                            # Delete the pod when it exits (with --attach)
    --stdin(-i)                                     # Keep stdin open
    --tty(-t)                                       # Allocate a TTY
    --attach                                        # Wait for the pod and attach to it
    --leave-stdin-open                              # Keep stdin open after the first attach
    --quiet(-q)                                     # Only print the output of the session
    --privileged                                    # Run the container privileged
    --overrides: string                        # Inline JSON override of the generated object
    --override-type: string@[json merge strategic]  # Patch method of --overrides
    --pod-running-timeout: string              # How long to wait for the pod to run
    --dry-run[=]: string@$kubectl_dry_run              # Only show what would be created
    --output(-o): kubectl-output                    # Output format
    --save-config                                   # Save the configuration in an annotation
    --field-manager: string                    # Name of the field manager
    name: string                               # Name of the pod
    --                                              # Command or arguments follow
    ...command: string@(remote name)                # Command (with --command) or arguments of the container
]

# Change fields of objects.
export extern "kubectl set" []

# Set an image of a pod template.
@example "Update the image of a container in a deployment" "kubectl set image deploy/<deployment_name> <container_name>=<image>"
@example "Update the image of all containers in a deployment" "kubectl set image deploy/<deployment_name> *=<image>"
export extern "kubectl set image" [
    --all                                       # Every object of the type
    --selector(-l): kubectl-selector            # Label selector to filter on
    ...kubectl-flags-3
    --local                                     # Change local files only, not the server
    --dry-run[=]: string@$kubectl_dry_run          # Only show what would change
    --field-manager: string                # Name of the field manager
    resource: [kind: string@kubectl-kinds ("/" name: string@kubectl-names)?]  # Object to change (TYPE/NAME or TYPE)
    ...images: [(container: string@kubectl-object-containers "=" text) | name: string@kubectl-names]  # New images (container=image)
]

# Set environment variables of a pod template.
@example "Set an environment variable on a deployment" "kubectl set env deploy/<deployment_name> <variable_name>=<value>"
@example "Remove an environment variable from a deployment" "kubectl set env deploy/<deployment_name> <variable_name>-"
@example "Import environment variables from a secret or ConfigMap" "kubectl set env --from <secret_configmap>/<resource_name> deploy/<deployment_name>"
export extern "kubectl set env" [
    --env(-e)*: kubectl-pair                    # Variable to set (NAME=value)
    --from: [kind: string@[configmap cm secret] "/" name: string@kubectl-names]  # Config map or secret to read variables from
    --prefix: string                       # Prefix of the variables read with --from
    --keys*: string                        # Keys of --from to read
    --containers(-c): string@kubectl-object-containers.container  # Containers to change (wildcards allowed)
    --list                                      # List the variables
    --resolve                                   # With --list, show the values of secrets and config maps
    --overwrite                                 # Allow changing existing variables
    --all                                       # Every object of the type
    --selector(-l): kubectl-selector            # Label selector to filter on
    --filename(-f)*: path                       # File, directory or URL of the objects
    --recursive(-R)                             # Process the directory of -f recursively
    --local                                     # Change local files only, not the server
    --dry-run[=]: string@$kubectl_dry_run          # Only show what would change
    --output(-o): kubectl-output                # Output format
    resource: [kind: string@kubectl-kinds ("/" name: string@kubectl-names)?]  # Object to change (TYPE/NAME or TYPE)
    ...vars: [(text "=" text) | (text "-") | name: string@kubectl-names]  # Variables to set (NAME=value) or remove (NAME-)
]

# Set the resource requests and limits of a pod template.
@example "Set resource limits (CPU and memory) on a deployment" "kubectl set resources deploy/<deployment_name> --limits cpu=<cpu_limit>,memory=<memory_limit>"
export extern "kubectl set resources" [
    --limits: list<kubectl-pair>                # Limits, such as cpu=200m,memory=512Mi
    --requests: list<kubectl-pair>              # Requests, such as cpu=100m,memory=256Mi
    --containers(-c): string@kubectl-object-containers.container  # Containers to change (wildcards allowed)
    --all                                       # Every object of the type
    --selector(-l): kubectl-selector            # Label selector to filter on
    --local                                     # Change local files only, not the server
    ...kubectl-flags-3
    --dry-run[=]: string@$kubectl_dry_run       # Only show what would change
    --field-manager: string                     # Name of the field manager
    resource?: [kind: string@kubectl-kinds ("/" name: string@kubectl-names)?]  # Workload (TYPE/NAME or TYPE)
    ...names: string@kubectl-names.name         # Names of workloads of that type
]

# Set the selector of an object.
export extern "kubectl set selector" [
    --all                                       # Every object of the type
    --local                                     # Change local files only, not the server
    --resource-version: string                  # Only change if this is the current version
    ...kubectl-flags-3
    --dry-run[=]: string@$kubectl_dry_run       # Only show what would change
    --field-manager: string                     # Name of the field manager
    resource?: [kind: string@kubectl-kinds ("/" name: string@kubectl-names)?]  # Type, or TYPE/NAME
    ...selector: [(key: string@kubectl-labels.key "=" text) | name: string@kubectl-names]  # Name, then the selector (key=value)
]

# Set the service account of a pod template.
@example "Update the service account of a deployment" "kubectl set sa deploy/<deployment_name> <service_account_name>"
export extern "kubectl set serviceaccount(sa)" [
    --all                                       # Every object of the type
    --local                                     # Change local files only, not the server
    ...kubectl-flags-3
    --dry-run[=]: string@$kubectl_dry_run       # Only show what would change
    --field-manager: string                     # Name of the field manager
    resource?: [kind: string@kubectl-kinds ("/" name: string@kubectl-names)?]  # Workload (TYPE/NAME or TYPE)
    ...names: [name: string@kubectl-names | serviceaccount: string@kubectl-serviceaccounts]  # Name of the workload, then the service account
]

# Set the users, groups and service accounts of a role binding.
export extern "kubectl set subject" [
    --user*: string                             # User to bind the role to
    --group*: string                            # Group to bind the role to
    --serviceaccount*: [namespace: string@kubectl-namespaces ":" string@kubectl-serviceaccounts.serviceaccount]  # Service account (namespace:name)
    --all                                       # Every binding of the type
    --selector(-l): kubectl-selector            # Label selector to filter on
    --local                                     # Change local files only, not the server
    ...kubectl-flags-3
    --dry-run[=]: string@$kubectl_dry_run       # Only show what would change
    --field-manager: string                     # Name of the field manager
    resource?: [kind: string@[rolebinding rolebindings clusterrolebinding clusterrolebindings] ("/" name: string@kubectl-names)?]  # Binding (TYPE/NAME or TYPE)
    ...names: string@kubectl-names.name         # Names of bindings of that type
]

# Explain the fields of a resource type.
@example "Show documentation for a resource" "kubectl explain <pods_nodes_deployments>"
@example "Show documentation for a sub-resource or field of an object" "kubectl explain <pod_spec_containers>"
@example "Show documentation for a specific versioned resource" "kubectl explain <ingress_v1_networking_k8s_io>"
@example "Show all fields recursively for a resource" "kubectl explain po --recursive"
@example "Display help" "kubectl explain --help"
@example "Display an explanation of a specific field" "kubectl explain <pods_spec_containers>"
@example "Display an explanation of a specific resource" "kubectl explain resource_name"
@example "Display an explanation of a specific field of resource" "kubectl explain resource_name.field_name"
@example "Print resource documentation" "kubectl explain <resource>"
export extern "kubectl explain" [
    --recursive(-R)                                   # Print the fields of the fields
    --max-depth: int                             # Max recursion depth with --recursive
    --api-version: string                        # API version (group/version) of the type
    --output(-o): string@[plaintext plaintext-openapiv2]  # Output format
    field: [kind: string@kubectl-kinds ("." text)*]   # Type, or a field path such as pods.spec.containers
]

# Display objects.
@example "Get all namespaces in the current cluster" "kubectl get ns"
@example "Get nodes in a specified namespace" "kubectl get no -n <namespace>"
@example "Get pods in a specified namespace" "kubectl get po -n <namespace>"
@example "Get deployments in a specified namespace" "kubectl get deploy -n <namespace>"
@example "Get services in a specified namespace" "kubectl get svc -n <namespace>"
@example "Get other resources" "kubectl get <persistentvolumeclaims_secret>"
@example "Get all resources in all namespaces" "kubectl get all -A"
@example "Get Kubernetes objects defined in a YAML manifest file" "kubectl get -f <path_to_manifest_yaml>"
@example "List information about a resource with more details" "kubectl get <pods_service_deployment_ingress> -o wide"
@example "List all resources with different types" "kubectl get all"
@example "Order events by `creationTimestamp`" "kubectl get events --sort-by='.metadata.creationTimestamp'"
@example "Get nodes (add option '-o wide' for details)" "kubectl get nodes"
@example "Get namespaces" "kubectl get namespaces"
@example "Get pods from namespace (add option '-o wide' for details)" "kubectl get pods -n <namespace>"
@example "Get pods from all namespace (add option '-o wide' for details)" "kubectl get pods --all-namespaces"
@example "Get services from namespace" "kubectl get services -n <namespace>"
@example "Get deployments" "kubectl get deployments -n <namespace>"
export extern "kubectl get" [
    --output(-o): kubectl-output                          # Output format
    --template: string                               # Template for -o go-template or jsonpath
    --selector(-l): kubectl-selector                      # Label selector to filter on
    --field-selector: kubectl-field-selector              # Field selector to filter on
    --all-namespaces(-A)                                  # List objects across all namespaces
    (
        --watch(-w)                                       # Watch for changes after listing
        | --watch-only                                    # Watch for changes without listing first
    )?
    --output-watch-events                                 # With --watch, print the event types
    --show-labels                                         # Show the labels as the last column
    --show-kind                                           # Show the type of each object
    --label-columns(-L): list<string@kubectl-labels.key>  # Labels to show as columns
    --sort-by: string@$kubectl_field_paths | text         # Sort by a JSONPath field
    --no-headers                                          # Do not print headers
    --ignore-not-found                                    # Treat "not found" as success
    --chunk-size: int                                     # Return large lists in chunks of this size
    --server-print[=]: bool                               # Let the server print the table columns
    --raw: string                                    # Raw URI to GET from the server
    --subresource: string@[status scale]                  # Subresource to fetch
    (
        --filename(-f)*: path                             # File, directory or URL of the objects
        | --kustomize(-k): directory                      # Kustomization directory
    )?
    --recursive(-R)                                       # Process the directory of -f recursively
    resource?: [kind: string@kubectl-kinds ("/" name: string@kubectl-names)?]  # Type (pods,svc), or TYPE/NAME
    ...names: string@kubectl-names.name                   # Names of objects of that type
]

# Edit an object on the server in $EDITOR.
@example "Edit a pod in the default namespace" "kubectl edit po/<pod_name>"
@example "Edit a deployment in the default namespace" "kubectl edit deploy/<deployment_name>"
@example "Edit a service in the default namespace" "kubectl edit svc/<service_name>"
@example "Edit all entries of a given resource in a given namespace" "kubectl edit <resource> -n <namespace>"
@example "Edit a resource in JSON format" "kubectl edit <resource>/<resource_name> -o json"
@example "Edit deployments" "kubectl edit deployment/<name> -n <namespace>"
export extern "kubectl edit" [
    ...kubectl-flags-3
    --output-patch                              # Print the patch of the edit
    --save-config                               # Save the configuration in an annotation
    --validate[=]: string@$kubectl_validate        # Schema validation
    --windows-line-endings                      # Use Windows line endings
    --subresource: string@[status]              # Subresource to edit
    --field-manager: string                # Name of the field manager
    resource?: [kind: string@kubectl-kinds ("/" name: string@kubectl-names)?]  # Type, or TYPE/NAME
    ...names: string@kubectl-names.name         # Names of objects of that type
]

# Delete objects by file, type and name, or selector.
@example "Delete a specific pod" "kubectl delete po <pod_name>"
@example "Delete a specific deployment" "kubectl delete deploy <deployment_name>"
@example "Delete a specific node" "kubectl delete no <node_name>"
@example "Delete all pods in a specified namespace" "kubectl delete po --all -n <namespace>"
@example "Delete all deployments and services in a specified namespace" "kubectl delete deploy,svc --all -n <namespace>"
@example "Delete all nodes" "kubectl delete no --all"
@example "Delete resources defined in a YAML manifest" "kubectl delete -f <path_to_manifest_yaml>"
export extern "kubectl delete" [
    --all                                       # Every object of the type in the namespace
    --all-namespaces(-A)                        # Across all namespaces
    --selector(-l): kubectl-selector            # Label selector to filter on
    --field-selector: kubectl-field-selector    # Field selector to filter on
    --cascade[=]: string@$kubectl_cascade          # How to delete dependents
    --force                                     # Delete at once, without waiting for confirmation of termination
    --grace-period: int                         # Seconds the objects get to terminate (-1: their own default)
    --now                                       # Ask for immediate shutdown (grace period 1)
    --timeout: string                      # How long to wait for the deletion
    --wait[=]: bool                             # Wait until the objects are gone (default true)
    --ignore-not-found                          # Treat "not found" as success
    --interactive(-i)                           # Confirm each deletion
    --raw: string                          # Raw URI to DELETE on the server
    --dry-run[=]: string@$kubectl_dry_run          # Only show what would be deleted
    --output(-o): string@[name]                 # Output format
    (
        --filename(-f)*: path                   # File, directory or URL of the objects
        | --kustomize(-k): directory            # Kustomization directory
    )?
    --recursive(-R)                             # Process the directory of -f recursively
    resource?: [kind: string@kubectl-kinds ("/" name: string@kubectl-names)?]  # Type, or TYPE/NAME
    ...names: string@kubectl-names.name         # Names of objects of that type
]

# ------------------------------------------------------------------ deploy commands

# Manage the rollout of a deployment, daemon set or stateful set.
export extern "kubectl rollout" []

# Show the rollout history.
@example "View the rollout history of a resource" "kubectl rollout history <resource_type>/<resource_name>"
export extern "kubectl rollout history" [
    --revision: int                             # Show the details of this revision
    --selector(-l): kubectl-selector            # Label selector to filter on
    ...kubectl-flags-3
    resource?: [kind: string@$kubectl_rollout_kinds ("/" name: string@kubectl-names)?]  # Workload (TYPE/NAME or TYPE)
    ...names: string@kubectl-names.name         # Names of workloads of that type
]

# Pause a rollout.
export extern "kubectl rollout pause" [
    --selector(-l): kubectl-selector            # Label selector to filter on
    ...kubectl-flags-3
    --field-manager: string                # Name of the field manager
    resource?: [kind: string@$kubectl_rollout_kinds ("/" name: string@kubectl-names)?]  # Workload (TYPE/NAME or TYPE)
    ...names: string@kubectl-names.name         # Names of workloads of that type
]

# Restart a workload with a fresh rollout.
@example "Start a rolling restart of a resource" "kubectl rollout restart <resource_type>/<resource_name>"
export extern "kubectl rollout restart" [
    --selector(-l): kubectl-selector            # Label selector to filter on
    ...kubectl-flags-3
    --field-manager: string                # Name of the field manager
    resource?: [kind: string@$kubectl_rollout_kinds ("/" name: string@kubectl-names)?]  # Workload (TYPE/NAME or TYPE)
    ...names: string@kubectl-names.name         # Names of workloads of that type
]

# Resume a paused rollout.
export extern "kubectl rollout resume" [
    --selector(-l): kubectl-selector            # Label selector to filter on
    ...kubectl-flags-3
    --field-manager: string                # Name of the field manager
    resource?: [kind: string@$kubectl_rollout_kinds ("/" name: string@kubectl-names)?]  # Workload (TYPE/NAME or TYPE)
    ...names: string@kubectl-names.name         # Names of workloads of that type
]

# Watch the status of a rollout until it is done.
@example "Watch the rolling update status of a resource" "kubectl rollout status <resource_type>/<resource_name>"
export extern "kubectl rollout status" [
    --revision: int                             # Revision to watch
    --watch(-w)[=]: bool                        # Watch until the rollout is done (default true)
    --timeout: string                      # How long to wait
    --selector(-l): kubectl-selector            # Label selector to filter on
    --filename(-f)*: path                       # File, directory or URL of the objects
    --kustomize(-k): directory                  # Kustomization directory
    --recursive(-R)                             # Process the directory of -f recursively
    resource?: [kind: string@$kubectl_rollout_kinds ("/" name: string@kubectl-names)?]  # Workload (TYPE/NAME or TYPE)
    ...names: string@kubectl-names.name         # Names of workloads of that type
]

# Roll back to an earlier revision.
@example "Roll back a resource to the previous revision" "kubectl rollout undo <resource_type>/<resource_name>"
export extern "kubectl rollout undo" [
    --to-revision: int                          # Revision to roll back to (0: the previous one)
    --selector(-l): kubectl-selector            # Label selector to filter on
    ...kubectl-flags-3
    --dry-run[=]: string@$kubectl_dry_run          # Only show what would change
    resource?: [kind: string@$kubectl_rollout_kinds ("/" name: string@kubectl-names)?]  # Workload (TYPE/NAME or TYPE)
    ...names: string@kubectl-names.name         # Names of workloads of that type
]

# Set the number of replicas.
@example "Scale a replica set" "kubectl scale --replicas <replicas_count> rs/<replica_name>"
@example "Scale a resource identified by a file" "kubectl scale --replicas <replicas_count> -f <path_to_file_yml>"
@example "Scale a deployment based on current number of replicas" "kubectl scale --replicas <replicas_count> --current-replicas <current_replicas> deploy/<deployment_name>"
export extern "kubectl scale" [
    --replicas: int                             # New number of replicas
    --current-replicas: int                     # Only scale if this is the current number
    --resource-version: string             # Only scale if this is the current resource version
    --all                                       # Every object of the type
    --selector(-l): kubectl-selector            # Label selector to filter on
    --timeout: string                      # How long to wait for the scale
    ...kubectl-flags-3
    --dry-run[=]: string@$kubectl_dry_run          # Only show what would change
    resource?: [kind: string@$kubectl_scale_kinds ("/" name: string@kubectl-names)?]  # Workload (TYPE/NAME or TYPE)
    ...names: string@kubectl-names.name         # Names of workloads of that type
]

# Create a horizontal pod autoscaler.
@example "Auto scale a deployment with no target CPU utilization specified" "kubectl autoscale deploy <deployment_name> --min <min_replicas> --max <max_replicas>"
@example "Auto scale a deployment with target CPU utilization" "kubectl autoscale deploy <deployment_name> --max <max_replicas> --cpu-percent <target_cpu>"
export extern "kubectl autoscale" [
    --cpu: string                          # Target CPU utilization or quantity (e.g. 70%)
    --memory: string                       # Target memory utilization or quantity (e.g. 60%)
    --min: int                                  # Lowest number of pods
    --max: int                                  # Highest number of pods
    --cpu-percent: int                          # Target CPU utilization
    --name: string                         # Name of the autoscaler
    ...kubectl-flags-3
    --save-config                               # Save the configuration in an annotation
    --field-manager: string                # Name of the field manager
    --dry-run[=]: string@$kubectl_dry_run          # Only show what would be created
    resource?: [kind: string@$kubectl_scale_kinds ("/" name: string@kubectl-names)?]  # Workload (TYPE/NAME or TYPE)
    object_name?: string@kubectl-names.name     # Name of the workload
]

# ------------------------------------------------------- cluster management commands

# Approve or deny certificate signing requests.
export extern "kubectl certificate" []

# Approve a certificate signing request.
@example "Approve a certificate signing request by name" "kubectl certificate approve <csr_name>"
@example "Approve a certificate signing request defined in a manifest file" "kubectl certificate approve --filename <path_to_csr_yaml>"
@example "Force reapproval of a certificate signing request that was previously denied" "kubectl certificate approve --force <csr_name>"
export extern "kubectl certificate approve" [
    --force                                     # Approve even if already approved or denied
    --filename(-f)*: path                       # File, directory or URL of the requests
    --kustomize(-k): directory                  # Kustomization directory
    --recursive(-R)                             # Process the directory of -f recursively
    --output(-o): kubectl-output                # Output format
    ...csr: string@kubectl-csrs                 # Certificate signing requests
]

# Deny a certificate signing request.
@example "Deny a certificate signing request by name" "kubectl certificate deny <csr_name>"
@example "Deny a certificate signing request defined in a manifest file" "kubectl certificate deny --filename <path_to_csr_yaml>"
export extern "kubectl certificate deny" [
    --force                                     # Deny even if already approved or denied
    --filename(-f)*: path                       # File, directory or URL of the requests
    --kustomize(-k): directory                  # Kustomization directory
    --recursive(-R)                             # Process the directory of -f recursively
    --output(-o): kubectl-output                # Output format
    ...csr: string@kubectl-csrs                 # Certificate signing requests
]

# Show the addresses of the control plane and its services.
@example "Use a specific kubeconfig context" "kubectl cluster-info --context <context_name>"
export extern "kubectl cluster-info" []

# Dump the state of the cluster for debugging.
@example "Dump cluster state to a directory" "kubectl cluster-info dump --output-directory <path_to_directory>"
export extern "kubectl cluster-info dump" [
    --output-directory: directory               # Write files here instead of to stdout
    --namespaces: list<string@kubectl-namespaces.namespace>  # Namespaces to dump
    --all-namespaces(-A)                        # Dump every namespace
    --pod-running-timeout: string          # How long to wait for a running pod
    --output(-o): kubectl-output                # Output format
]

# Show CPU and memory use.
@example "Display resource (CPU/Memory/Storage) usage of nodes or pods" "kubectl top <pods_nodes>"
@example "Display resource (cpu/memory/storage) usage" "kubectl top <type>"
export extern "kubectl top" []

# Show CPU and memory use of pods.
@example "Get resource consumption of a specific pod" "kubectl top po <pod_name>"
@example "Get resource consumption of all pods in a namespace" "kubectl top po -n <namespace_name>"
@example "Get resource consumption of all containers in a pod" "kubectl top po --containers"
@example "Get resource consumption of all pods with the specified label" "kubectl top po -l <key_value>"
export extern "kubectl top pod(pods po)" [
    --all-namespaces(-A)                        # Across all namespaces
    --selector(-l): kubectl-pod-selector        # Label selector to filter on
    --field-selector: kubectl-field-selector    # Field selector to filter on
    --containers                                # Show each container
    --sort-by: string@[cpu memory]              # Sort by CPU or memory
    --no-headers                                # Do not print headers
    --sum                                       # Print the sum of the usage
    --show-swap                                 # Print pod swap memory usage
    --use-protocol-buffers[=]: bool             # Talk to the metrics API with protocol buffers
    pod?: string@kubectl-pods                   # Pod
]

# Show CPU and memory use of nodes.
@example "Get resource consumption of a specific node" "kubectl top no <node_name>"
export extern "kubectl top node(nodes no)" [
    --selector(-l): list<string>           # Label selector to filter on
    --sort-by: string@[cpu memory]              # Sort by CPU or memory
    --show-capacity                             # Show capacity instead of allocatable
    --show-swap                                 # Print node swap memory usage
    --no-headers                                # Do not print headers
    --use-protocol-buffers[=]: bool             # Talk to the metrics API with protocol buffers
    node?: string@kubectl-nodes                 # Node
]

# Mark nodes unschedulable.
@example "Mark a node as unschedulable" "kubectl cordon <node_name>"
@example "Mark multiple nodes as unschedulable" "kubectl cordon <node_name1> <node_name2>"
@example "Mark a node as unschedulable in a specific context" "kubectl cordon <node_name> --context <context_name>"
@example "Mark nodes matching a label selector as unschedulable" "kubectl cordon -l <label_key>=<label_value>"
@example "Simulate the changes without actually cordoning the nodes" "kubectl cordon <node_name> --dry-run=<none_server_client>"
@example "Mark node as unschedulable" "kubectl cordon <name>"
export extern "kubectl cordon" [
    --selector(-l): list<string>           # Label selector to filter on
    --dry-run[=]: string@$kubectl_dry_run          # Only show what would change
    node?: string@kubectl-nodes                 # Node to cordon
]

# Mark nodes schedulable again.
@example "Mark a node as schedulable" "kubectl uncordon <node_name>"
@example "Mark multiple nodes as schedulable" "kubectl uncordon <node_name1> <node_name2>"
@example "Mark a node as schedulable in a specific context" "kubectl uncordon <node_name> --context <context_name>"
@example "Mark nodes matching a label selector as schedulable" "kubectl uncordon -l <label_key>=<label_value>"
@example "Simulate the changes without actually uncordoning the nodes" "kubectl uncordon <node_name> --dry-run=<none_server_client>"
@example "Mark node as schedulable" "kubectl uncordon <name>"
export extern "kubectl uncordon" [
    --selector(-l): list<string>           # Label selector to filter on
    --dry-run[=]: string@$kubectl_dry_run          # Only show what would change
    node?: string@kubectl-nodes                 # Node to uncordon
]

# Evict the pods of a node and cordon it, for maintenance.
@example "Drain a node" "kubectl drain <node_name>"
@example "Drain a node, ignoring DaemonSet-managed pods" "kubectl drain <node_name> --ignore-daemonsets"
@example "Drain a node and delete pods using emptyDir volumes (local data will be lost)" "kubectl drain <node_name> --ignore-daemonsets --delete-emptydir-data"
@example "Drain a node, forcing eviction of pods not managed by a controller" "kubectl drain <node_name> --force"
@example "Drain a node with a custom grace period for pod termination" "kubectl drain <node_name> --grace-period <seconds>"
@example "Drain a node, evicting only pods that match a label selector" "kubectl drain <node_name> --pod-selector <label_key>=<label_value>"
@example "Drain a node with a timeout" "kubectl drain <node_name> --timeout <duration>"
@example "Simulate the drain operation without actually evicting pods" "kubectl drain <node_name> --dry-run=<none_server_client>"
@example "Drain node in preparation for maintenance" "kubectl drain <name>"
export extern "kubectl drain" [
    --force                                     # Also evict pods no controller manages
    --ignore-daemonsets                         # Leave pods of daemon sets alone
    --delete-emptydir-data                      # Evict pods with emptyDir volumes, losing their data
    --disable-eviction                          # Delete pods instead of evicting them
    --grace-period: int                         # Seconds the pods get to terminate (-1: their own default)
    --timeout: string                      # How long to wait before giving up
    --pod-selector: string                 # Label selector of the pods to evict
    --selector(-l): list<string>           # Label selector of the nodes
    --skip-wait-for-delete-timeout: int         # Skip pods deleted longer ago than this many seconds
    --chunk-size: int                           # Return large lists in chunks of this size
    --dry-run[=]: string@$kubectl_dry_run          # Only show what would change
    node: string@kubectl-nodes                  # Node to drain
]

# Add or remove taints of nodes.
@example "Apply taint to a node" "kubectl taint no <node_name> <label_key>=<label_value>:<effect>"
@example "Remove taint from a node" "kubectl taint no <node_name> <label_key>:<effect>-"
@example "Remove all taints from a node" "kubectl taint no <node_name> <label_key>-"
export extern "kubectl taint" [
    --all                                       # Every node
    --overwrite                                 # Replace existing taints
    --selector(-l): list<string>           # Label selector of the nodes
    --validate[=]: string@$kubectl_validate        # Schema validation
    --field-manager: string                # Name of the field manager
    --dry-run[=]: string@$kubectl_dry_run          # Only show what would change
    --output(-o): kubectl-output                # Output format
    kind: string@[node nodes no]                # The resource type (nodes)
    node: string@kubectl-nodes                  # Node to taint
    ...taints: [text ("=" text)? ":" string@$kubectl_taint_effects ("-")? | text "-"]  # Taint key[=value]:effect, or key- to remove
]

# ---------------------------------------------- troubleshooting and debugging commands

# Show the details of objects.
@example "Show details of pods in a namespace" "kubectl describe po -n <namespace>"
@example "Show details of nodes in a namespace" "kubectl describe no -n <namespace>"
@example "Show the details of a specific pod in a namespace" "kubectl describe po <pod_name> -n <namespace>"
@example "Show the details of a specific node in a namespace" "kubectl describe no <node_name> -n <namespace>"
@example "Show details of Kubernetes objects defined in a YAML manifest file" "kubectl describe -f <path_to_manifest_yaml>"
@example "Get details from resource on namespace" "kubectl describe <resource>/<name> -n <namespace>"
export extern "kubectl describe" [
    --all-namespaces(-A)                        # Across all namespaces
    --selector(-l): kubectl-selector            # Label selector to filter on
    --show-events[=]: bool                      # Show related events (default true)
    --chunk-size: int                           # Return large lists in chunks of this size
    (
        --filename(-f)*: path                   # File, directory or URL of the objects
        | --kustomize(-k): directory            # Kustomization directory
    )?
    --recursive(-R)                             # Process the directory of -f recursively
    resource?: [kind: string@kubectl-kinds ("/" name: string@kubectl-names)?]  # Type, or TYPE/NAME
    ...names: string@kubectl-names.name         # Names (or name prefixes) of objects of that type
]

# Print the logs of a container.
@example "Show logs for a single-container pod" "kubectl logs <pod_name>"
@example "Show logs for a specified container in a pod" "kubectl logs -c <container_name> <pod_name>"
@example "Show logs for all containers in a pod" "kubectl logs --all-containers=<true> <pod_name>"
@example "Stream pod logs" "kubectl logs -f <pod_name>"
@example "Show pod logs newer than a relative time like `10s`, `5m`, or `1h`" "kubectl logs --since <relative_time> <pod_name>"
@example "Show the 10 most recent logs in a pod" "kubectl logs --tail 10 <pod_name>"
@example "Show all pod logs for a given deployment" "kubectl logs deploy/<deployment_name>"
@example "Print logs from namespace" "kubectl logs -f pods/<name> -n <namespace>"
export extern "kubectl logs" [
    (
        --container(-c): string@kubectl-containers  # Container to show
        | --all-containers                          # Every container of the pods
    )?
    --all-pods                                      # Every pod of the workload
    --follow(-f)                                    # Stream the logs
    --previous(-p)                                  # Logs of the previous instance of the container
    --since: string                            # Only logs newer than a duration, such as 5m
    --since-time: string                       # Only logs after an RFC3339 time
    --tail: int                                     # Number of recent lines (-1: all)
    --timestamps                                    # Prefix each line with its time
    --prefix                                        # Prefix each line with the pod and container
    --limit-bytes: int                              # Most bytes of logs to return
    --max-log-requests: int                         # Most logs to follow at once with --selector
    --ignore-errors                                 # With --follow, keep going on errors
    --pod-running-timeout: string              # How long to wait for a running pod
    --insecure-skip-tls-verify-backend              # Do not verify the kubelet's certificate
    --selector(-l): kubectl-selector                # Label selector of the pods
    object?: [((kind: string@$kubectl_pod_kinds "/" name: string@kubectl-names) | pod: string@kubectl-pods)]  # Pod, or TYPE/NAME of a workload
    container?: string@kubectl-containers           # Container (instead of -c)
]

# Attach to a running container.
@example "Get output from a pod" "kubectl attach <pod_name>"
@example "Get output from a container in the specified pod" "kubectl attach <pod_name> -c <container_name>"
@example "Get output from the first pod of a replica set" "kubectl attach rs/<replicaset_name>"
@example "Create an interactive session with a pod" "kubectl attach <pod_name> -it"
@example "Create an interactive session with a specific container from a pod" "kubectl attach <pod_name> -c <container_name> -it"
export extern "kubectl attach" [
    --detach-keys: string                  # Override key sequence for detaching
    --container(-c): string@kubectl-containers  # Container to attach to
    --stdin(-i)                                 # Pass stdin to the container
    --tty(-t)                                   # Stdin is a TTY
    --quiet(-q)                                 # Only print the output of the session
    --pod-running-timeout: string          # How long to wait for a running pod
    object: [((kind: string@$kubectl_pod_kinds "/" name: string@kubectl-names) | pod: string@kubectl-pods)]  # Pod, or TYPE/NAME of a workload
]

# Run a command in a container.
@example "Open Bash in a pod, using the first container by default" "kubectl exec <pod_name> -it -- bash"
@example "Run command in an existing pod" "kubectl exec <pod_name> -- <ls>"
export extern "kubectl exec" [
    --container(-c): string@kubectl-containers  # Container to run in
    --stdin(-i)                                 # Pass stdin to the container
    --tty(-t)                                   # Stdin is a TTY
    --quiet(-q)                                 # Only print the output of the command
    --pod-running-timeout: string          # How long to wait for a running pod
    --filename(-f)*: path                       # File of the pod to run in
    object: [((kind: string@$kubectl_pod_kinds "/" name: string@kubectl-names) | pod: string@kubectl-pods)]  # Pod, or TYPE/NAME of a workload
    --                                          # The command follows
    ...command: string@(remote object)          # Command to run in the container
]

# Forward local ports to a pod.
@example "Forward local ports 5000 and 6000 to the pod ports 5000 and 6000" "kubectl port-forward po/<pod_name> 5000 6000"
@example "Forward a random local port to the pod port 5000" "kubectl port-forward po/<pod_name> :5000"
@example "Forward local ports 5000 and 6000 to the deployment ports 5000 and 6000" "kubectl port-forward deploy/<deployment_name> 5000 6000"
@example "Forward local port 8443 to the service port named https" "kubectl port-forward svc/<service_name> 8443:https"
@example "Forward port 8888 on all addresses to the pod port 5000" "kubectl port-forward po/<pod_name> 8888:5000 --address 0.0.0.0"
@example "Forward port 8888 on localhost and selected IP to the pod port 5000" "kubectl port-forward po/<pod_name> 8888:5000 --address localhost,<10_19_21_23>"
export extern "kubectl port-forward" [
    --address: list<string@[localhost 0.0.0.0 127.0.0.1 "::1"]>  # Local addresses to listen on
    --pod-running-timeout: string          # How long to wait for a running pod
    object: [((kind: string@$kubectl_pod_kinds "/" name: string@kubectl-names) | pod: string@kubectl-pods)]  # Pod, or TYPE/NAME of a service or workload
    ...ports: [((local: int)? ":" remote: string@kubectl-ports.port | string@kubectl-ports.port)]  # Ports: LOCAL:REMOTE, :REMOTE or PORT
]

# Run a proxy to the API server.
@example "Proxy part of the Kubernetes API while serving static files from a local directory" "kubectl proxy -w <path_to_static_dir> -P <static_prefix> --api-prefix <api_subset>"
@example "Proxy the entire Kubernetes API under a custom prefix" "kubectl proxy --api-prefix <custom_prefix>"
@example "Serve the Kubernetes API on a specific port while also serving static content" "kubectl proxy -p <port> -w <path_to_static_dir>"
@example "Run a proxy on a random local port, printing the chosen port to `stdout`" "kubectl proxy -p 0"
@example "Run the proxy on a Unix domain socket instead of a TCP port" "kubectl proxy -u <path_to_socket>"
@example "Accept connections from remote hosts by listening on all interfaces (use caution when exposing the proxy publicly)" "kubectl proxy --address 0.0.0.0 --accept-hosts '.*'"
@example "Allow only selected API paths while rejecting sensitive endpoints" "kubectl proxy --accept-paths '^/api/v1/namespaces/default/.*' --reject-paths '^/api/.*/pods/.*/exec'"
export extern "kubectl proxy" [
    --port(-p): int                                  # Port to listen on (0: any)
    --address: string@[127.0.0.1 localhost 0.0.0.0]  # Address to listen on
    --unix-socket(-u): path                          # Unix socket to listen on
    --accept-hosts: string                      # Regular expression of accepted hosts
    --accept-paths: string                      # Regular expression of accepted paths
    --reject-paths: string                      # Regular expression of rejected paths
    --reject-methods: string                    # Regular expression of rejected HTTP methods
    --api-prefix: string                        # Prefix of the API paths
    --disable-filter                                 # Accept every request (dangerous)
    --keepalive: string                         # Keep-alive period of connections
    --www(-w): directory                             # Also serve static files from this directory
    --www-prefix(-P): string                    # Prefix of the static file paths
    --append-server-path                             # Append the server's path to proxied requests
]

# Copy files to and from containers.
@example "Copy a local file or directory to a pod" "kubectl cp <path_to_local_file> <pod_name>:/<path_to_file_in_pod>"
@example "Copy a local file or directory to a pod in a specific namespace" "kubectl cp <path_to_local_file> <namespace>/<pod_name>:/<path_to_file_in_pod>"
@example "Copy a file or directory from a pod to the local machine" "kubectl cp <namespace>/<pod_name>:/<path_to_file_in_pod> <path_to_local_file>"
@example "Copy a file or directory to a specific container in a pod" "kubectl cp <path_to_local_file> <pod_name>:/<path_to_file_in_pod> -c <container_name>"
@example "Copy a file or directory to a pod without preserving ownership and permissions" "kubectl cp <path_to_local_file> <namespace>/<pod_name>:/<path_to_file_in_pod> --no-preserve"
@example "Copy a local file or directory to a pod with retries on failure" "kubectl cp <path_to_local_file> <pod_name>:/<path_to_file_in_pod> --retries <3>"
export extern "kubectl cp" [
    --container(-c): string                # Container of the pod
    --no-preserve                               # Do not keep the owner and permissions in the container
    --retries: int                              # Retries on errors (negative: forever)
    source: kubectl-cp-path                     # Local path or [namespace/]pod:path
    destination: kubectl-cp-path                # Local path or [namespace/]pod:path
]

# Inspect authorization.
export extern "kubectl auth" []

# Check whether an action is allowed.
@example "Check if the current user can perform all actions on all resources in a specific namespace" "kubectl auth can-i '*' '*' -n <namespace>"
@example "Check if the current user can perform a specific verb on a specific resource" "kubectl auth can-i <verb> <resource> -n <namespace>"
@example "Check if a specific user or service account can perform an action on a resource" "kubectl auth can-i <verb> <resource> -n <namespace> --as <user_or_sa>"
@example "List all actions the current user is allowed to perform in a namespace" "kubectl auth can-i --list -n <namespace>"
export extern "kubectl auth can-i" [
    --all-namespaces(-A)                        # In any namespace
    --list                                      # List every allowed action
    --no-headers                                # With --list, do not print headers
    --quiet(-q)                                 # Only set the exit status
    --subresource: string                  # Subresource, such as log or scale
    verb?: string@$kubectl_verbs                # Verb
    resource?: [kind: string@kubectl-kinds ("/" name: string@kubectl-names)?]  # Type, or TYPE/NAME
]

# Show the attributes of the current user.
export extern "kubectl auth whoami" [
    --output(-o): kubectl-output                # Output format
]

# Reconcile RBAC roles and bindings from a file.
export extern "kubectl auth reconcile" [
    ...kubectl-flags-3
    --remove-extra-permissions                  # Remove permissions not in the file
    --remove-extra-subjects                     # Remove subjects not in the file
    --dry-run[=]: string@$kubectl_dry_run          # Only show what would change
]

# Debug a pod or node with an ephemeral or copied container.
@example "Create an interactive debugging session in a pod and immediately attach to it" "kubectl debug <pod_name> -it --image busybox"
@example "Create a debug container with a custom image and name" "kubectl debug --image <image> -c <container_name> <pod_name>"
@example "Create an interactive debugging session on a node and immediately attach to it (the container will run in the host namespaces and the host's filesystem will be mounted at `/host`)" "kubectl debug node/<node_name> -it --image busybox"
@example "Create a copy of a pod and add a debug container to it" "kubectl debug <pod_name> -it --image <image> --copy-to <pod_copy_name>"
@example "Create a copy of a pod and change the command of a specific container" "kubectl debug <pod_name> -it --copy-to <pod_copy_name> --container <container_name> -- <command>"
@example "Create a copy of a pod and change the image of a specific container" "kubectl debug <pod_name> --copy-to <pod_copy_name> --set-image <container_name>=<image>"
@example "Create a copy of a pod and change all container images" "kubectl debug <pod_name> --copy-to <pod_copy_name> --set-image '*=<image>'"
@example "Create an ephemeral debug container and target a specific container (useful for debugging distroless containers)" "kubectl debug <pod_name> -it --image <image> --target <target_container_name>"
export extern "kubectl debug" [
    --arguments-only                               # Pass words after -- as container Args instead of Command
    --image: string                           # Image of the debug container
    --container(-c): string                   # Name of the debug container
    --target: string@kubectl-containers.container  # Container whose process namespace to share
    --profile: string@$kubectl_debug_profiles      # Security profile of the debug container
    --custom: path                                 # JSON or YAML of a partial container spec
    --copy-to: string                         # Debug a copy of the pod with this name
    --replace                                      # With --copy-to, delete the original pod
    --same-node                                    # With --copy-to, schedule the copy on the same node
    --share-processes[=]: bool                     # With --copy-to, share the process namespace (default true)
    --set-image: list<[(container: string@kubectl-containers "=" text) | ("*=" text)]>  # With --copy-to, change images (container=image)
    --env*: kubectl-pair                           # Environment variable of the debug container
    --image-pull-policy: string@[Always IfNotPresent Never]  # When to pull the image
    --keep-labels                                  # With --copy-to, keep the labels
    --keep-annotations                             # With --copy-to, keep the annotations
    --keep-liveness                                # With --copy-to, keep the liveness probes
    --keep-readiness                               # With --copy-to, keep the readiness probes
    --keep-startup                                 # With --copy-to, keep the startup probes
    --keep-init-containers[=]: bool                # With --copy-to, keep the init containers
    --stdin(-i)                                    # Keep stdin open
    --tty(-t)                                      # Allocate a TTY
    --attach[=]: bool                              # Wait for the container and attach to it
    --quiet(-q)                                    # Only print the output of the session
    --filename(-f)*: path                          # File of the pod to debug
    --output(-o): kubectl-output                   # Output format
    object: [((kind: string@$kubectl_pod_kinds "/" name: string@kubectl-names) | pod: string@kubectl-pods)]  # Pod, node/NAME, or TYPE/NAME of a workload
    --                                             # The command follows
    ...command: string@(remote object)             # Command of the debug container
]

# List events.
@example "Show events in all namespaces" "kubectl events -A"
@example "Watch events in a specific namespace" "kubectl events -w -n <namespace>"
@example "Show events for a pod in a specific namespace" "kubectl events --for <pod>/<pod_name> -n <namespace>"
@example "Show events for a resource in a specific namespace" "kubectl events --for <resource>/<resource_name> -n <namespace>"
@example "Show events for type `Warning` or `Normal`" "kubectl events --types Warning,Normal"
@example "Output events in YAML format" "kubectl events -o yaml"
export extern "kubectl events" [
    --all-namespaces(-A)                        # Across all namespaces
    --for: [kind: string@kubectl-kinds "/" name: string@kubectl-names]  # Only events about this object (TYPE/NAME)
    --types: list<string@[Normal Warning]>      # Only events of these types
    --watch(-w)                                 # Watch for new events
    --no-headers                                # Do not print headers
    --chunk-size: int                           # Return large lists in chunks of this size
    --output(-o): kubectl-output                # Output format
    --template: string                     # Template for -o go-template or jsonpath
]

# ------------------------------------------------------------------ advanced commands

# Show what applying a configuration would change.
@example "View differences between the live resource and file definition" "kubectl diff -f <path_to_filename>"
export extern "kubectl diff" [
    (
        --filename(-f)*: path                   # File, directory or URL of the configuration
        | --kustomize(-k): directory            # Kustomization directory
    )
    --recursive(-R)                             # Process the directory of -f recursively
    --selector(-l): string                 # Label selector to filter on
    --server-side                               # Use server-side apply
    --force-conflicts                           # With --server-side, take over conflicting fields
    --field-manager: string                # Name of the field manager
    --prune                                     # Include objects that would be pruned
    --prune-allowlist*: string             # Group/version/kind eligible for --prune
    --concurrency: int                          # Objects to process in parallel
    --show-managed-fields                       # Include managed fields in the diff
    --show-secrets                              # Do not mask secret values in the diff
]

# Apply a configuration to objects.
@example "Apply a configuration to a resource by file name" "kubectl apply -f <path_to_file>"
@example "Apply a configuration to a resource from `kustomization.yaml` in a directory" "kubectl apply -k <path_to_directory>"
export extern "kubectl apply" [
    (
        --filename(-f)*: path                   # File, directory or URL of the configuration
        | --kustomize(-k): directory            # Kustomization directory
    )
    --recursive(-R)                             # Process the directory of -f recursively
    --selector(-l): string                 # Label selector to filter on
    --all                                       # With --prune, every object of the namespace
    --prune                                     # Delete objects not in the configuration
    --prune-allowlist*: string             # Group/version/kind eligible for --prune
    --applyset: string                     # ApplySet parent object ([RESOURCE][.GROUP]/NAME) for pruning
    --server-side                               # Use server-side apply
    --force-conflicts                           # With --server-side, take over conflicting fields
    --field-manager: string                # Name of the field manager
    --overwrite[=]: bool                        # Overwrite differences from the last applied configuration (default true)
    --force                                     # Delete and re-create objects that can't be updated
    --grace-period: int                         # Seconds objects get to terminate with --force
    --cascade[=]: string@$kubectl_cascade          # How to delete dependents
    --wait                                      # Wait for deleted objects to be gone
    --timeout: string                      # How long to wait for deletions
    --validate[=]: string@$kubectl_validate        # Schema validation
    --openapi-patch[=]: bool                    # Use OpenAPI to compute patches
    --save-config                               # Save the configuration in an annotation
    --dry-run[=]: string@$kubectl_dry_run          # Only show what would change
    --output(-o): kubectl-output                # Output format
    --template: string                     # Template for -o go-template or jsonpath
]

# Show the last applied configuration of an object.
@example "View the latest last-applied-configuration annotations by type/name or file" "kubectl apply view-last-applied -f <path_to_file>"
export extern "kubectl apply view-last-applied" [
    --all                                       # Every object of the type
    --selector(-l): kubectl-selector            # Label selector to filter on
    --filename(-f)*: path                       # File, directory or URL of the objects
    --recursive(-R)                             # Process the directory of -f recursively
    --output(-o): string@[yaml json]            # Output format
    resource?: [kind: string@kubectl-kinds ("/" name: string@kubectl-names)?]  # Type, or TYPE/NAME
    ...names: string@kubectl-names.name         # Names of objects of that type
]

# Edit the last applied configuration of an object in $EDITOR.
@example "Edit the latest last-applied-configuration annotations of resources from the default editor" "kubectl apply edit-last-applied -f <path_to_file>"
export extern "kubectl apply edit-last-applied" [
    ...kubectl-flags-3
    --windows-line-endings                      # Use Windows line endings
    --show-managed-fields                       # Keep managedFields when printing JSON or YAML
    --allow-missing-template-keys[=]: bool      # Ignore missing fields or map keys in templates
    --template: string                          # Template for -o go-template or jsonpath
    --field-manager: string                     # Name of the field manager
    resource?: [kind: string@kubectl-kinds ("/" name: string@kubectl-names)?]  # Type, or TYPE/NAME
    object_name?: string@kubectl-names.name     # Name of the object
]

# Set the last applied configuration of objects to the contents of a file.
@example "Set the latest last-applied-configuration annotations by setting it to match the contents of a file" "kubectl apply set-last-applied -f <path_to_file>"
export extern "kubectl apply set-last-applied" [
    --filename(-f)*: path                       # File, directory or URL of the configuration
    --create-annotation                         # Create the annotation where it is missing
    --output(-o): kubectl-output                # Output format
    --show-managed-fields                       # Keep managedFields when printing JSON or YAML
    --allow-missing-template-keys[=]: bool      # Ignore missing fields or map keys in templates
    --template: string                          # Template for -o go-template or jsonpath
    --dry-run[=]: string@$kubectl_dry_run       # Only show what would change
]

# Update fields of an object with a patch.
@example "Partially patch a secret using a strategic merge JSON patch to remove the finalizer" r#'kubectl patch secrets <secret_name> -p '{"metadata":{"finalizers": []\}\}' --type merge'#
@example "Partially patch a secret using a strategic merge YAML patch to remove the finalizer" r#'kubectl patch secrets <secret_name> -p $'metadata:\n finalizers: []' --type merge'#
@example "Partially patch a pod's container using a JSON patch with positional arrays" r#'kubectl patch po <pod_name> --type 'json' -p '[{"op": "replace", "path": "/spec/containers/0/image", "value":"<new_image_value>"}]''#
@example "Update a deployment's replicas through the scale subresource using a strategic merge JSON patch" r#'kubectl patch deploy <deployment_name> --subresource 'scale' --type 'merge' -p '{"spec":{"replicas":<number_of_replicas>\}\}''#
export extern "kubectl patch" [
    (
        --patch(-p): string                # The patch (JSON or YAML)
        | --patch-file: path                    # File holding the patch
    )
    --type: string@[strategic merge json]       # Kind of patch
    --subresource: string@[status scale]        # Subresource to patch
    --local                                     # Patch local files only, not the server
    --field-manager: string                # Name of the field manager
    ...kubectl-flags-3
    --dry-run[=]: string@$kubectl_dry_run          # Only show what would change
    resource?: [kind: string@kubectl-kinds ("/" name: string@kubectl-names)?]  # Type, or TYPE/NAME
    object_name?: string@kubectl-names.name     # Name of the object
]

# Replace objects with a configuration.
@example "Replace the resource using the resource definition file" "kubectl replace -f <path_to_file_yml>"
@example "Replace the resource using the input passed into `stdin`" "kubectl replace -f -"
@example "Force replace, delete, and then re-create the resource" "kubectl replace -f <path_to_file_yml> --force"
export extern "kubectl replace" [
    (
        --filename(-f)*: path                   # File, directory or URL of the configuration
        | --kustomize(-k): directory            # Kustomization directory
    )
    --recursive(-R)                             # Process the directory of -f recursively
    --force                                     # Delete and re-create the objects
    --grace-period: int                         # Seconds objects get to terminate with --force
    --cascade[=]: string@$kubectl_cascade          # How to delete dependents
    --wait                                      # With --force, wait for deletions
    --timeout: string                      # How long to wait for deletions
    --raw: string                          # Raw URI to PUT to the server
    --subresource: string@[status scale]        # Subresource to replace
    --validate[=]: string@$kubectl_validate        # Schema validation
    --save-config                               # Save the configuration in an annotation
    --field-manager: string                # Name of the field manager
    --dry-run[=]: string@$kubectl_dry_run          # Only show what would change
    --output(-o): kubectl-output                # Output format
]

# The status a condition is waited for to have, in either case.
const KUBECTL_CONDITION_STATUSES = {options: {case_sensitive: false}, completions: {
    True: "The condition holds (default)"
    False: "The condition doesn't hold"
}}

# What `kubectl wait --for` waits for: deletion, creation, a condition or a JSONPath value.
type kubectl-wait-condition = string@[delete create]
    | ["condition=" string@[Ready Available Complete Failed Progressing Established] ("=" string@$KUBECTL_CONDITION_STATUSES)?]
    | ["jsonpath=" kubectl-jsonpath ("=" text)?]

# Wait for a condition of objects.
@example "Wait for a deployment to become available" "kubectl wait --for condition=available deployment/<deployment_name>"
@example "Wait for all pods with a certain label to be ready" "kubectl wait --for condition=ready po -l <label_key>=<label_value>"
@example "Wait for a pod to be deleted" "kubectl wait --for delete po <pod_name>"
@example "Wait for a job to complete, within 120 seconds (if the condition isn't met on time, the exit status will be unsuccessful)" "kubectl wait --for condition=complete job/<job_name> --timeout 120s"
export extern "kubectl wait" [
    --for*: kubectl-wait-condition               # Condition to wait for
    --timeout: string                      # How long to wait (default 30s)
    --all                                       # Every object of the type
    --all-namespaces(-A)                        # Across all namespaces
    --selector(-l): kubectl-selector            # Label selector to filter on
    --field-selector: kubectl-field-selector    # Field selector to filter on
    --local                                     # Read local files only
    --filename(-f)*: path                       # File, directory or URL of the objects
    --recursive(-R)                             # Process the directory of -f recursively
    --output(-o): kubectl-output                # Output format
    resource?: [kind: string@kubectl-kinds ("/" name: string@kubectl-names)?]  # Type, or TYPE/NAME
    ...names: string@kubectl-names.name         # Names of objects of that type
]

# Build a kustomization target and print the result.
@example "Build resources from a specific directory" "kubectl kustomize <path_to_directory>"
@example "Build resources from a remote URL" "kubectl kustomize <https_github_com_user_repo_path>"
@example "Build resources and save to a file" "kubectl kustomize <path_to_directory> ><output_yaml>"
@example "Build resources with load restrictor disabled" "kubectl kustomize --load-restrictor <LoadRestrictionsNone> <path_to_directory>"
export extern "kubectl kustomize" [
    --output(-o): path                          # Write to this file or directory
    --enable-helm                               # Enable the Helm chart inflator
    --helm-command: path                        # Helm binary to use
    --enable-alpha-plugins                      # Enable alpha kustomize plugins
    --load-restrictor: string@[LoadRestrictionsRootOnly LoadRestrictionsNone]  # Where files may be loaded from
    --reorder: string@[legacy none]             # How to order the output
    dir?: directory                             # Kustomization directory, or a URL
]

# ------------------------------------------------------------------ settings commands

# Add, change or remove labels of objects.
@example "Label a pod" "kubectl label po <pod_name> <key>=<value>"
@example "Update a pod label by overwriting the existing value" "kubectl label po <pod_name> <key>=<value> --overwrite"
@example "Label all pods in the namespace" "kubectl label po <key>=<value> --all"
@example "Label a pod identified by the pod definition file" "kubectl label -f <pod_definition_file> <key>=<value>"
@example "Remove the label from a pod" "kubectl label po <pod_name> <key>-"
@example "Update specified pod with the label `unhealthy` and the value `true`" "kubectl label pods <name> unhealthy=true"
export extern "kubectl label" [
    --overwrite                                 # Allow changing existing labels
    --all                                       # Every object of the type
    --all-namespaces(-A)                        # Across all namespaces
    --selector(-l): kubectl-selector            # Label selector to filter on
    --field-selector: kubectl-field-selector    # Field selector to filter on
    --list                                      # List the labels
    --local                                     # Change local files only, not the server
    --resource-version: string             # Only change if this is the current version
    ...kubectl-flags-3
    --field-manager: string                # Name of the field manager
    --dry-run[=]: string@$kubectl_dry_run          # Only show what would change
    resource: [kind: string@kubectl-kinds ("/" name: string@kubectl-names)?]  # Type, or TYPE/NAME
    ...changes: [(key: string@kubectl-labels.key ("=" text | "-")) | name: string@kubectl-names]  # Labels to set (key=value) or remove (key-), or names
]

# Add, change or remove annotations of objects.
@example "Annotate a pod" "kubectl annotate po <pod_name> <key>=<value>"
@example "Update a pod annotation by overwriting the existing value" "kubectl annotate po <pod_name> <key>=<value> --overwrite"
@example "Annotate all pods in a namespace with a specific label selector" "kubectl annotate po <key>=<value> -l <label_key>=<label_value>"
@example "List all annotations a pod has" "kubectl annotate po <pod_name> --list"
@example "Remove the annotation from a pod" "kubectl annotate po <pod_name> <key>-"
export extern "kubectl annotate" [
    --overwrite                                 # Allow changing existing annotations
    --all                                       # Every object of the type
    --all-namespaces(-A)                        # Across all namespaces
    --selector(-l): kubectl-selector            # Label selector to filter on
    --field-selector: kubectl-field-selector    # Field selector to filter on
    --list                                      # List the annotations
    --local                                     # Change local files only, not the server
    --resource-version: string             # Only change if this is the current version
    ...kubectl-flags-3
    --field-manager: string                # Name of the field manager
    --dry-run[=]: string@$kubectl_dry_run          # Only show what would change
    resource: [kind: string@kubectl-kinds ("/" name: string@kubectl-names)?]  # Type, or TYPE/NAME
    ...changes: [(text "=" text) | (text "-") | name: string@kubectl-names]  # Annotations to set (key=value) or remove (key-), or names
]

# Print a shell completion script.
@example "Print the completion script for Bash, Zsh, fish, or PowerShell" "kubectl completion <bash_zsh_fish_powershell>"
@example "Append Bash completion script to `~/.bashrc`" "kubectl completion bash >>~/.bashrc"
@example "Write Zsh completion script to a file in the `fpath`" 'kubectl completion zsh >"${fpath[1]}/_kubectl"'
@example "Persist fish completions" "kubectl completion fish >~/.config/fish/completions/kubectl.fish"
@example "Load PowerShell completions into the current shell session" "kubectl completion powershell | Out-String | Invoke-Expression"
@example "Persist PowerShell completions" "kubectl completion powershell >>$PROFILE"
export extern "kubectl completion" [
    shell: string@[bash zsh fish powershell]  # Shell to print the script for
]

# ------------------------------------------------------------------- other commands

# List the resource types the server supports.
@example "Print the supported API resources with more information" "kubectl api-resources -o wide"
@example "Print the supported API resources sorted by a column" "kubectl api-resources --sort-by <name>"
@example "Print the supported namespaced resources" "kubectl api-resources --namespaced"
@example "Print the supported non-namespaced resources" "kubectl api-resources --namespaced=false"
@example "Print the supported API resources with a specific API group" "kubectl api-resources --api-group <api_group>"
export extern "kubectl api-resources" [
    --namespaced[=]: bool                            # Only namespaced (true) or cluster-wide (false) types
    --api-group: string                         # Only types of this API group
    --verbs: list<string@$kubectl_verbs>             # Only types that support these verbs
    --categories: list<string@[all api-extensions]>  # Only types in these categories
    --cached                                         # Use the cached list
    --no-headers                                     # Do not print headers
    --sort-by: string@[name kind]                    # Sort by name or kind
    --output(-o): string@[wide name]                 # Output format
]

# List the API versions the server supports.
export extern "kubectl api-versions" []

# Change kubeconfig files.
@example "Get all clusters/contexts/users in a custom kubeconfig file" "kubectl config <get-clusters_get-contexts_get-users> --kubeconfig <path_to_kubeconfig_yaml>"
@example "Delete clusters/contexts/users" "kubectl config <delete-cluster_delete-context_delete-user> <cluster_context_user>"
export extern "kubectl config" []

# Show the merged kubeconfig settings.
export extern "kubectl config view" [
    --minify                                    # Only the current context
    --flatten                                   # Inline the referenced files
    --raw                                       # Show the credentials too
    --merge[=]: bool                            # Merge all kubeconfig files (default true)
    --output(-o): kubectl-output                # Output format
    --template: string                     # Template for -o go-template or jsonpath
]

# Print the current context.
export extern "kubectl config current-context" []

# Describe contexts.
export extern "kubectl config get-contexts" [
    --no-headers                                # Do not print headers
    --output(-o): string@[name]                 # Output format
    context?: string@kubectl-contexts           # Context to describe
]

# List the clusters.
export extern "kubectl config get-clusters" []

# List the users.
export extern "kubectl config get-users" []

# Switch the current context.
@example "Switch to another context" "kubectl config use <context_name>"
@example "Switch context of a specific cluster" "kubectl config use-context CONTEXT_NAME [options]"
@example "Set context of kubeconfig" "kubectl config use-context <context>"
export extern "kubectl config use-context(use)" [
    context: string@kubectl-contexts            # Context to switch to
]

# Rename a context.
export extern "kubectl config rename-context" [
    context: string@kubectl-contexts            # Context to rename
    new_name: string                       # New name of the context
]

# Create or change a context.
@example "Set the default namespace of the current context" "kubectl config set-context --current --namespace <namespace>"
export extern "kubectl config set-context" [
    --current                               # Change the current context
    --cluster: string@kubectl-clusters      # Cluster of the context
    --user: string@kubectl-users            # User of the context
    --namespace(-n): string@kubectl-namespaces  # Namespace of the context
    --kubeconfig: path                      # Kubeconfig file to change
    context?: string@kubectl-contexts       # Context to create or change
]

# Create or change a cluster entry.
export extern "kubectl config set-cluster" [
    --server: string                # Address of the API server
    --certificate-authority: path        # Certificate file of the certificate authority
    --embed-certs[=]: bool               # Embed the certificate in the kubeconfig
    --insecure-skip-tls-verify[=]: bool  # Do not verify the server's certificate
    --tls-server-name: string       # Server name to check the certificate against
    --proxy-url: string             # Proxy for requests to the cluster
    --kubeconfig: path                   # Kubeconfig file to change
    cluster: string@kubectl-clusters     # Cluster to create or change
]

# Create or change a user entry.
export extern "kubectl config set-credentials" [
    --token: string                # Bearer token
    --username: string             # User name for basic authentication
    --password: string             # Password for basic authentication
    --client-certificate: path          # Client certificate file
    --client-key: path                  # Client key file
    --embed-certs[=]: bool              # Embed the certificate and key in the kubeconfig
    --auth-provider: string        # Authentication provider, such as oidc
    --auth-provider-arg*: kubectl-pair  # Argument of the authentication provider (key=value)
    --exec-command: string         # Command of an exec credential plugin
    --exec-api-version: string     # API version of the exec plugin
    --exec-arg*: string            # Argument of the exec plugin
    --exec-env*: kubectl-pair           # Environment variable of the exec plugin
    --exec-interactive-mode: string@[Never IfAvailable Always]  # Stdin availability for exec credential plugin
    --exec-provide-cluster-info         # Pass cluster info to exec credential plugin
    --kubeconfig: path                  # Kubeconfig file to change
    user: string@kubectl-users          # User to create or change
]

# Set a value in the kubeconfig.
export extern "kubectl config set" [
    --set-raw-bytes[=]: bool  # Write the value as raw bytes
    --kubeconfig: path        # Kubeconfig file to change
    property: [string@[clusters contexts users current-context preferences] ("." text)*]  # Dotted property name, such as contexts.dev.namespace
    value: string        # Value to set
]

# Unset a value in the kubeconfig.
export extern "kubectl config unset" [
    --kubeconfig: path  # Kubeconfig file to change
    property: [string@[clusters contexts users current-context preferences] ("." text)*]  # Dotted property name
]

# Delete a context.
export extern "kubectl config delete-context" [
    --kubeconfig: path                # Kubeconfig file to change
    context: string@kubectl-contexts  # Context to delete
]

# Delete a cluster.
export extern "kubectl config delete-cluster" [
    --kubeconfig: path                # Kubeconfig file to change
    cluster: string@kubectl-clusters  # Cluster to delete
]

# Delete a user.
export extern "kubectl config delete-user" [
    --kubeconfig: path          # Kubeconfig file to change
    user: string@kubectl-users  # User to delete
]

# Work with kubectl plugins.
@example "Display help" "kubectl plugin -h"
export extern "kubectl plugin" []

# List the kubectl plugins on PATH.
@example "List only the executable names of available plugins without full paths" "kubectl plugin list --name-only"
export extern "kubectl plugin list" [
    --name-only  # Print only the plugin names
]

# Print the client and server versions.
@example "Print the client version only for the current context" "kubectl version --client"
@example "Output the client and server version information for the current context in JSON" "kubectl version -o json"
@example "Output the client and server version information for the current context in YAML" "kubectl version -o yaml"
export extern "kubectl version" [
    --client                                    # Only the client version
    --output(-o): string@[json yaml]            # Output format
]

# List the options every command takes.
export extern "kubectl options" []

# Commands of alpha features.
export extern "kubectl alpha" []

# Change kuberc, the preferences file.
export extern "kubectl kuberc" []

# Show the preferences of kuberc.
export extern "kubectl kuberc view" [
    --output(-o): string@[yaml json]            # Output format
    --show-managed-fields                       # Keep managedFields when printing JSON or YAML
    --allow-missing-template-keys[=]: bool      # Ignore missing fields or map keys in templates
    --template: string                          # Template for -o go-template or jsonpath
]

# Set defaults, aliases or the credential plugin policy in kuberc.
export extern "kubectl kuberc set" [
    --section: string@[defaults aliases credentialplugin]  # Section to change
    --overwrite                                 # Replace an existing entry
]

# Default options of a command.
export extern "kubectl kuberc set --section defaults" [
    --command: string                           # Command, such as get or "set env"
    --option*: kubectl-pair                     # Default of an option (flag=value)
]

# An alias of a command.
export extern "kubectl kuberc set --section aliases" [
    --name: string                              # Name of the alias
    --command: string                           # Command the alias stands for
    --prependarg*: string                       # Argument before the ones given
    --appendarg*: string                        # Argument after the ones given
    --option*: kubectl-pair                     # Default of an option (flag=value)
]

# Which exec credential plugins may run.
export extern "kubectl kuberc set --section credentialplugin" [
    --policy: string@[AllowAll DenyAll Allowlist]  # Which plugins may run
    --allowlist-entry*: kubectl-pair            # Plugin allowed with Allowlist (field=value, such as command=NAME)
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
