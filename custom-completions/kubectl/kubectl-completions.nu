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
# `kubectl run … -- …` and `kubectl debug … -- …` complete the command they run.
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
            let restarts = $status.containerStatuses? | default [] | each {|c| $c.restartCount? | default 0 } | math sum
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
        [{kind: $r.name, description: $"($r.kind)($also), ($r.api), ($scope)"}]
        ++ ($shorts | each {|s| {kind: $s, description: $"($r.name): ($r.kind)"} })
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
const kubectl_formats = [
    [value description];
    [json "JSON"] [yaml "YAML"] [name "TYPE/NAME only"] [wide "Table with extra columns (get only)"]
    [kyaml "Kubernetes YAML dialect"]
]

# Common JSONPath templates.
const kubectl_jsonpaths = [
    [value description];
    ["{.metadata.name}" "Name of the object"]
    ["{.items[*].metadata.name}" "Names of the listed objects"]
    ["{range .items[*]}{.metadata.name}{'\\n'}{end}" "One name per line"]
    ["{.status.phase}" "Phase"]
    ["{.spec.containers[*].image}" "Container images"]
    ["{.items[*].status.podIP}" "Pod IPs"]
    ["{.data}" "Data of a ConfigMap or Secret"]
    ["{.metadata.labels}" "Labels"]
]

# Common custom columns.
const kubectl_columns = [
    [value description];
    ["NAME:.metadata.name" "Name"] ["NAMESPACE:.metadata.namespace" "Namespace"]
    ["STATUS:.status.phase" "Phase"] ["NODE:.spec.nodeName" "Node"] ["IP:.status.podIP" "Pod IP"]
    ["IMAGE:.spec.containers[*].image" "Container images"] ["AGE:.metadata.creationTimestamp" "Creation time"]
]

# Common field paths (for --sort-by).
const kubectl_field_paths = [
    [value description];
    [.metadata.name "Name"] [.metadata.namespace "Namespace"] [.metadata.creationTimestamp "Creation time"]
    [.status.phase "Phase"] [.spec.nodeName "Node"] [.status.startTime "Start time"]
    [.lastTimestamp "Last time (events)"] ['.status.containerStatuses[0].restartCount' "Restarts"]
]

# Fields `--field-selector` accepts for most types.
const kubectl_selector_fields = [
    [value description];
    [metadata.name "Name"] [metadata.namespace "Namespace"] [status.phase "Pod phase"]
    [spec.nodeName "Node of a pod"] [spec.restartPolicy "Restart policy of a pod"]
    [spec.schedulerName "Scheduler of a pod"] [spec.serviceAccountName "Service account of a pod"]
    [status.podIP "Pod IP"] [type "Event or secret type"] [reason "Event reason"]
    [involvedObject.name "Object an event is about"] [involvedObject.kind "Kind of object an event is about"]
]

# Dry-run strategies.
const kubectl_dry_run = [
    [value description];
    [none "Submit the request"]
    [client "Only print the object that would be sent"]
    [server "Submit without persisting the result"]
]

# Deletion cascades.
const kubectl_cascade = [
    [value description];
    [background "Delete dependents in the background"]
    [foreground "Delete dependents before the owner"]
    [orphan "Leave dependents behind"]
]

# Schema validation modes.
const kubectl_validate = [
    [value description];
    [strict "Reject unknown or duplicate fields"] [warn "Warn about unknown or duplicate fields"]
    [ignore "No schema validation"] [true "Same as strict"] [false "Same as ignore"]
]

# Taint effects.
const kubectl_taint_effects = [
    [value description];
    [NoSchedule "Don't schedule new pods"]
    [PreferNoSchedule "Avoid scheduling new pods"]
    [NoExecute "Evict running pods too"]
]

# Verbs of `auth can-i`.
const kubectl_verbs = [
    [value description];
    [get "Read one object"] [list "List objects"] [watch "Watch objects"] [create "Create objects"]
    [update "Replace objects"] [patch "Patch objects"] [delete "Delete objects"]
    [deletecollection "Delete many objects"] [impersonate "Impersonate users or groups"]
    [use "Use (pod security policies)"] [bind "Bind roles"] [escalate "Escalate roles"] ["*" "Every verb"]
]

# Debugging profiles.
const kubectl_debug_profiles = [
    [value description];
    [legacy "Backwards-compatible defaults"] [general "Reasonable defaults"]
    [baseline "Compatible with the baseline pod security standard"]
    [restricted "Compatible with the restricted pod security standard"]
    [netadmin "Network administration privileges"] [sysadmin "System administration privileges"]
]

# An output format: a name, a JSONPath or Go template, or custom columns.
type kubectl-output = string@$kubectl_formats
    | ["jsonpath=" kubectl-jsonpath] | ["jsonpath-as-json=" kubectl-jsonpath] | ["jsonpath-file=" path]
    | ["custom-columns=" kubectl-column ("," kubectl-column)*] | ["custom-columns-file=" path]
    | ["go-template=" text] | ["go-template-file=" path]

# A JSONPath template.
type kubectl-jsonpath = string@$kubectl_jsonpaths | text

# A custom column: `HEADER:.json.path`.
type kubectl-column = string@$kubectl_columns | [text ":" text]

# A field path to sort by.
type kubectl-field-path = string@$kubectl_field_paths | text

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

# Control a Kubernetes cluster.
export extern kubectl [
    --namespace(-n): string@kubectl-namespaces  # Namespace of the request
    --context: string@kubectl-contexts          # Kubeconfig context to use
    --kubeconfig: path                          # Kubeconfig file to use
    --cluster: string@kubectl-clusters          # Kubeconfig cluster to use
    --user: string@kubectl-users                # Kubeconfig user to use
    --server(-s): string@none                   # Address and port of the API server
    --token: string@none                        # Bearer token for the API server
    --as: string@none                           # Username to impersonate
    --as-group*: string@none                    # Group to impersonate (repeatable)
    --as-uid: string@none                       # UID to impersonate
    --request-timeout: string@none              # Time to wait for one request, such as 30s (0: no limit)
    --insecure-skip-tls-verify                  # Do not verify the server's certificate
    --tls-server-name: string@none              # Server name to check the certificate against
    --certificate-authority: path               # Certificate file of the certificate authority
    --client-certificate: path                  # Client certificate file for TLS
    --client-key: path                          # Client key file for TLS
    --cache-dir: directory                      # Directory of the discovery cache
    --disable-compression                       # Do not compress responses from the server
    --match-server-version                      # Require the server version to match the client's
    --profile: string@[none cpu heap goroutine threadcreate block mutex]  # Profile to capture
    --profile-output: path                      # File to write the profile to
    --warnings-as-errors                        # Treat warnings from the server as errors
    --log-flush-frequency: string@none          # Maximum seconds between log flushes
    --vmodule: string@none                      # Per-file verbosity, pattern=N,…
    --v(-v): int                                # Log verbosity
    --help(-h)                                  # Show help
]

# ------------------------------------------------------------------- basic commands

# Create an object from a file or from stdin.
export extern "kubectl create" [
    --filename(-f)*: path                       # File, directory or URL of the manifests
    --kustomize(-k): directory                  # Kustomization directory
    --recursive(-R)                             # Process the directory of -f recursively
    --selector(-l): string@none                 # Label selector to filter on
    --edit                                      # Edit the object before creating it
    --raw: string@none                          # Raw URI to POST to the server
    --save-config                               # Save the configuration in an annotation
    --validate: string@$kubectl_validate        # Schema validation
    --windows-line-endings                      # With --edit, use Windows line endings
    --field-manager: string@none                # Name of the field manager
    --dry-run: string@$kubectl_dry_run          # Only show what would be created
    --output(-o): kubectl-output                # Output format
    --template: string@none                     # Template for -o go-template or jsonpath
    --namespace(-n): string@kubectl-namespaces  # Namespace of the request
    --context: string@kubectl-contexts          # Kubeconfig context to use
    --kubeconfig: path                          # Kubeconfig file to use
    --cluster: string@kubectl-clusters          # Kubeconfig cluster to use
    --user: string@kubectl-users                # Kubeconfig user to use
    --server(-s): string@none                   # Address and port of the API server
    --token: string@none                        # Bearer token for the API server
    --as: string@none                           # Username to impersonate
    --as-group*: string@none                    # Group to impersonate (repeatable)
    --request-timeout: string@none              # Time to wait for one request, such as 30s (0: no limit)
    --insecure-skip-tls-verify                  # Do not verify the server's certificate
    --v(-v): int                                # Log verbosity
]

# Create a deployment.
export extern "kubectl create deployment" [
    --image*: string@none                       # Image of a container (repeatable)
    --replicas(-r): int                         # Number of replicas
    --port: int                                 # Port the container exposes
    --dry-run: string@$kubectl_dry_run          # Only show what would be created
    --output(-o): kubectl-output                # Output format
    --save-config                               # Save the configuration in an annotation
    --field-manager: string@none                # Name of the field manager
    --validate: string@$kubectl_validate        # Schema validation
    --namespace(-n): string@kubectl-namespaces  # Namespace of the request
    --context: string@kubectl-contexts          # Kubeconfig context to use
    --kubeconfig: path                          # Kubeconfig file to use
    --cluster: string@kubectl-clusters          # Kubeconfig cluster to use
    --user: string@kubectl-users                # Kubeconfig user to use
    --server(-s): string@none                   # Address and port of the API server
    --token: string@none                        # Bearer token for the API server
    --as: string@none                           # Username to impersonate
    --as-group*: string@none                    # Group to impersonate (repeatable)
    --request-timeout: string@none              # Time to wait for one request, such as 30s (0: no limit)
    --insecure-skip-tls-verify                  # Do not verify the server's certificate
    --v(-v): int                                # Log verbosity
    name: string@none                           # Name of the deployment
    --                                          # Command and arguments follow
    ...command: string@command                  # Command of the container
]

# Create a namespace.
export extern "kubectl create namespace" [
    --dry-run: string@$kubectl_dry_run          # Only show what would be created
    --output(-o): kubectl-output                # Output format
    --save-config                               # Save the configuration in an annotation
    --field-manager: string@none                # Name of the field manager
    --validate: string@$kubectl_validate        # Schema validation
    --namespace(-n): string@kubectl-namespaces  # Namespace of the request
    --context: string@kubectl-contexts          # Kubeconfig context to use
    --kubeconfig: path                          # Kubeconfig file to use
    --cluster: string@kubectl-clusters          # Kubeconfig cluster to use
    --user: string@kubectl-users                # Kubeconfig user to use
    --server(-s): string@none                   # Address and port of the API server
    --token: string@none                        # Bearer token for the API server
    --as: string@none                           # Username to impersonate
    --as-group*: string@none                    # Group to impersonate (repeatable)
    --request-timeout: string@none              # Time to wait for one request, such as 30s (0: no limit)
    --insecure-skip-tls-verify                  # Do not verify the server's certificate
    --v(-v): int                                # Log verbosity
    name: string@none                           # Name of the namespace
]

# Create a config map from files, directories or literal values.
export extern "kubectl create configmap" [
    --from-file*: [(text "=")? path]            # File or directory, optionally under a key (key=path)
    --from-literal*: kubectl-pair               # Key and literal value (key=value)
    --from-env-file*: path                      # File of key=value lines
    --append-hash                               # Append a hash of the content to the name
    --dry-run: string@$kubectl_dry_run          # Only show what would be created
    --output(-o): kubectl-output                # Output format
    --save-config                               # Save the configuration in an annotation
    --field-manager: string@none                # Name of the field manager
    --validate: string@$kubectl_validate        # Schema validation
    --namespace(-n): string@kubectl-namespaces  # Namespace of the request
    --context: string@kubectl-contexts          # Kubeconfig context to use
    --kubeconfig: path                          # Kubeconfig file to use
    --cluster: string@kubectl-clusters          # Kubeconfig cluster to use
    --user: string@kubectl-users                # Kubeconfig user to use
    --server(-s): string@none                   # Address and port of the API server
    --token: string@none                        # Bearer token for the API server
    --as: string@none                           # Username to impersonate
    --as-group*: string@none                    # Group to impersonate (repeatable)
    --request-timeout: string@none              # Time to wait for one request, such as 30s (0: no limit)
    --insecure-skip-tls-verify                  # Do not verify the server's certificate
    --v(-v): int                                # Log verbosity
    name: string@none                           # Name of the config map
]

# Create a secret from files, directories or literal values.
export extern "kubectl create secret generic" [
    --from-file*: [(text "=")? path]            # File or directory, optionally under a key (key=path)
    --from-literal*: kubectl-pair               # Key and literal value (key=value)
    --from-env-file*: path                      # File of key=value lines
    --type: string@none                         # Type of the secret
    --append-hash                               # Append a hash of the content to the name
    --dry-run: string@$kubectl_dry_run          # Only show what would be created
    --output(-o): kubectl-output                # Output format
    --save-config                               # Save the configuration in an annotation
    --field-manager: string@none                # Name of the field manager
    --validate: string@$kubectl_validate        # Schema validation
    --namespace(-n): string@kubectl-namespaces  # Namespace of the request
    --context: string@kubectl-contexts          # Kubeconfig context to use
    --kubeconfig: path                          # Kubeconfig file to use
    --cluster: string@kubectl-clusters          # Kubeconfig cluster to use
    --user: string@kubectl-users                # Kubeconfig user to use
    --server(-s): string@none                   # Address and port of the API server
    --token: string@none                        # Bearer token for the API server
    --as: string@none                           # Username to impersonate
    --as-group*: string@none                    # Group to impersonate (repeatable)
    --request-timeout: string@none              # Time to wait for one request, such as 30s (0: no limit)
    --insecure-skip-tls-verify                  # Do not verify the server's certificate
    --v(-v): int                                # Log verbosity
    name: string@none                           # Name of the secret
]

# Create a TLS secret from a certificate and key.
export extern "kubectl create secret tls" [
    --cert: path                                # PEM certificate file
    --key: path                                 # PEM private key file
    --append-hash                               # Append a hash of the content to the name
    --dry-run: string@$kubectl_dry_run          # Only show what would be created
    --output(-o): kubectl-output                # Output format
    --save-config                               # Save the configuration in an annotation
    --field-manager: string@none                # Name of the field manager
    --validate: string@$kubectl_validate        # Schema validation
    --namespace(-n): string@kubectl-namespaces  # Namespace of the request
    --context: string@kubectl-contexts          # Kubeconfig context to use
    --kubeconfig: path                          # Kubeconfig file to use
    --cluster: string@kubectl-clusters          # Kubeconfig cluster to use
    --user: string@kubectl-users                # Kubeconfig user to use
    --server(-s): string@none                   # Address and port of the API server
    --token: string@none                        # Bearer token for the API server
    --as: string@none                           # Username to impersonate
    --as-group*: string@none                    # Group to impersonate (repeatable)
    --request-timeout: string@none              # Time to wait for one request, such as 30s (0: no limit)
    --insecure-skip-tls-verify                  # Do not verify the server's certificate
    --v(-v): int                                # Log verbosity
    name: string@none                           # Name of the secret
]

# Create a secret for a container registry.
export extern "kubectl create secret docker-registry" [
    --docker-server: string@none                # Registry server
    --docker-username: string@none              # Registry user name
    --docker-password: string@none              # Registry password
    --docker-email: string@none                 # Registry email
    --from-file*: [(text "=")? path]            # Docker config file, optionally under a key
    --append-hash                               # Append a hash of the content to the name
    --dry-run: string@$kubectl_dry_run          # Only show what would be created
    --output(-o): kubectl-output                # Output format
    --save-config                               # Save the configuration in an annotation
    --field-manager: string@none                # Name of the field manager
    --validate: string@$kubectl_validate        # Schema validation
    --namespace(-n): string@kubectl-namespaces  # Namespace of the request
    --context: string@kubectl-contexts          # Kubeconfig context to use
    --kubeconfig: path                          # Kubeconfig file to use
    --cluster: string@kubectl-clusters          # Kubeconfig cluster to use
    --user: string@kubectl-users                # Kubeconfig user to use
    --server(-s): string@none                   # Address and port of the API server
    --token: string@none                        # Bearer token for the API server
    --as: string@none                           # Username to impersonate
    --as-group*: string@none                    # Group to impersonate (repeatable)
    --request-timeout: string@none              # Time to wait for one request, such as 30s (0: no limit)
    --insecure-skip-tls-verify                  # Do not verify the server's certificate
    --v(-v): int                                # Log verbosity
    name: string@none                           # Name of the secret
]

# Create a ClusterIP service.
export extern "kubectl create service clusterip" [
    --tcp*: list<[int ":" int]>                 # Port and target port (port:targetPort)
    --clusterip: string@none                    # Cluster IP, or None for a headless service
    --dry-run: string@$kubectl_dry_run          # Only show what would be created
    --output(-o): kubectl-output                # Output format
    --save-config                               # Save the configuration in an annotation
    --field-manager: string@none                # Name of the field manager
    --validate: string@$kubectl_validate        # Schema validation
    --namespace(-n): string@kubectl-namespaces  # Namespace of the request
    --context: string@kubectl-contexts          # Kubeconfig context to use
    --kubeconfig: path                          # Kubeconfig file to use
    --cluster: string@kubectl-clusters          # Kubeconfig cluster to use
    --user: string@kubectl-users                # Kubeconfig user to use
    --server(-s): string@none                   # Address and port of the API server
    --token: string@none                        # Bearer token for the API server
    --as: string@none                           # Username to impersonate
    --as-group*: string@none                    # Group to impersonate (repeatable)
    --request-timeout: string@none              # Time to wait for one request, such as 30s (0: no limit)
    --insecure-skip-tls-verify                  # Do not verify the server's certificate
    --v(-v): int                                # Log verbosity
    name: string@none                           # Name of the service
]

# Create a NodePort service.
export extern "kubectl create service nodeport" [
    --tcp*: list<[int ":" int]>                 # Port and target port (port:targetPort)
    --node-port: int                            # Port on every node
    --dry-run: string@$kubectl_dry_run          # Only show what would be created
    --output(-o): kubectl-output                # Output format
    --save-config                               # Save the configuration in an annotation
    --field-manager: string@none                # Name of the field manager
    --validate: string@$kubectl_validate        # Schema validation
    --namespace(-n): string@kubectl-namespaces  # Namespace of the request
    --context: string@kubectl-contexts          # Kubeconfig context to use
    --kubeconfig: path                          # Kubeconfig file to use
    --cluster: string@kubectl-clusters          # Kubeconfig cluster to use
    --user: string@kubectl-users                # Kubeconfig user to use
    --server(-s): string@none                   # Address and port of the API server
    --token: string@none                        # Bearer token for the API server
    --as: string@none                           # Username to impersonate
    --as-group*: string@none                    # Group to impersonate (repeatable)
    --request-timeout: string@none              # Time to wait for one request, such as 30s (0: no limit)
    --insecure-skip-tls-verify                  # Do not verify the server's certificate
    --v(-v): int                                # Log verbosity
    name: string@none                           # Name of the service
]

# Create a LoadBalancer service.
export extern "kubectl create service loadbalancer" [
    --tcp*: list<[int ":" int]>                 # Port and target port (port:targetPort)
    --dry-run: string@$kubectl_dry_run          # Only show what would be created
    --output(-o): kubectl-output                # Output format
    --save-config                               # Save the configuration in an annotation
    --field-manager: string@none                # Name of the field manager
    --validate: string@$kubectl_validate        # Schema validation
    --namespace(-n): string@kubectl-namespaces  # Namespace of the request
    --context: string@kubectl-contexts          # Kubeconfig context to use
    --kubeconfig: path                          # Kubeconfig file to use
    --cluster: string@kubectl-clusters          # Kubeconfig cluster to use
    --user: string@kubectl-users                # Kubeconfig user to use
    --server(-s): string@none                   # Address and port of the API server
    --token: string@none                        # Bearer token for the API server
    --as: string@none                           # Username to impersonate
    --as-group*: string@none                    # Group to impersonate (repeatable)
    --request-timeout: string@none              # Time to wait for one request, such as 30s (0: no limit)
    --insecure-skip-tls-verify                  # Do not verify the server's certificate
    --v(-v): int                                # Log verbosity
    name: string@none                           # Name of the service
]

# Create an ExternalName service.
export extern "kubectl create service externalname" [
    --external-name: string@none                # DNS name the service points to
    --tcp*: list<[int ":" int]>                 # Port and target port (port:targetPort)
    --dry-run: string@$kubectl_dry_run          # Only show what would be created
    --output(-o): kubectl-output                # Output format
    --save-config                               # Save the configuration in an annotation
    --field-manager: string@none                # Name of the field manager
    --validate: string@$kubectl_validate        # Schema validation
    --namespace(-n): string@kubectl-namespaces  # Namespace of the request
    --context: string@kubectl-contexts          # Kubeconfig context to use
    --kubeconfig: path                          # Kubeconfig file to use
    --cluster: string@kubectl-clusters          # Kubeconfig cluster to use
    --user: string@kubectl-users                # Kubeconfig user to use
    --server(-s): string@none                   # Address and port of the API server
    --token: string@none                        # Bearer token for the API server
    --as: string@none                           # Username to impersonate
    --as-group*: string@none                    # Group to impersonate (repeatable)
    --request-timeout: string@none              # Time to wait for one request, such as 30s (0: no limit)
    --insecure-skip-tls-verify                  # Do not verify the server's certificate
    --v(-v): int                                # Log verbosity
    name: string@none                           # Name of the service
]

# Create a job, or run a cron job now.
export extern "kubectl create job" [
    --image: string@none                        # Image of the container
    --from: [kind: string@[cronjob cronjobs cj] "/" name: string@kubectl-names]  # Cron job to run (cronjob/NAME)
    --dry-run: string@$kubectl_dry_run          # Only show what would be created
    --output(-o): kubectl-output                # Output format
    --save-config                               # Save the configuration in an annotation
    --field-manager: string@none                # Name of the field manager
    --validate: string@$kubectl_validate        # Schema validation
    --namespace(-n): string@kubectl-namespaces  # Namespace of the request
    --context: string@kubectl-contexts          # Kubeconfig context to use
    --kubeconfig: path                          # Kubeconfig file to use
    --cluster: string@kubectl-clusters          # Kubeconfig cluster to use
    --user: string@kubectl-users                # Kubeconfig user to use
    --server(-s): string@none                   # Address and port of the API server
    --token: string@none                        # Bearer token for the API server
    --as: string@none                           # Username to impersonate
    --as-group*: string@none                    # Group to impersonate (repeatable)
    --request-timeout: string@none              # Time to wait for one request, such as 30s (0: no limit)
    --insecure-skip-tls-verify                  # Do not verify the server's certificate
    --v(-v): int                                # Log verbosity
    name: string@none                           # Name of the job
    --                                          # Command and arguments follow
    ...command: string@command                  # Command of the container
]

# Create a cron job.
export extern "kubectl create cronjob" [
    --image: string@none                        # Image of the container
    --schedule: string@none                     # Cron schedule, such as "*/5 * * * *"
    --restart: string@[OnFailure Never]         # Restart policy of the job's pods
    --dry-run: string@$kubectl_dry_run          # Only show what would be created
    --output(-o): kubectl-output                # Output format
    --save-config                               # Save the configuration in an annotation
    --field-manager: string@none                # Name of the field manager
    --validate: string@$kubectl_validate        # Schema validation
    --namespace(-n): string@kubectl-namespaces  # Namespace of the request
    --context: string@kubectl-contexts          # Kubeconfig context to use
    --kubeconfig: path                          # Kubeconfig file to use
    --cluster: string@kubectl-clusters          # Kubeconfig cluster to use
    --user: string@kubectl-users                # Kubeconfig user to use
    --server(-s): string@none                   # Address and port of the API server
    --token: string@none                        # Bearer token for the API server
    --as: string@none                           # Username to impersonate
    --as-group*: string@none                    # Group to impersonate (repeatable)
    --request-timeout: string@none              # Time to wait for one request, such as 30s (0: no limit)
    --insecure-skip-tls-verify                  # Do not verify the server's certificate
    --v(-v): int                                # Log verbosity
    name: string@none                           # Name of the cron job
    --                                          # Command and arguments follow
    ...command: string@command                  # Command of the container
]

# Create an ingress.
export extern "kubectl create ingress" [
    --rule*: string@none                        # Rule host/path=service:port[,tls[=secret]]
    --class: string@none                        # Ingress class
    --default-backend: string@none              # Default backend service:port
    --annotation*: kubectl-pair                 # Annotation (key=value)
    --dry-run: string@$kubectl_dry_run          # Only show what would be created
    --output(-o): kubectl-output                # Output format
    --save-config                               # Save the configuration in an annotation
    --field-manager: string@none                # Name of the field manager
    --validate: string@$kubectl_validate        # Schema validation
    --namespace(-n): string@kubectl-namespaces  # Namespace of the request
    --context: string@kubectl-contexts          # Kubeconfig context to use
    --kubeconfig: path                          # Kubeconfig file to use
    --cluster: string@kubectl-clusters          # Kubeconfig cluster to use
    --user: string@kubectl-users                # Kubeconfig user to use
    --server(-s): string@none                   # Address and port of the API server
    --token: string@none                        # Bearer token for the API server
    --as: string@none                           # Username to impersonate
    --as-group*: string@none                    # Group to impersonate (repeatable)
    --request-timeout: string@none              # Time to wait for one request, such as 30s (0: no limit)
    --insecure-skip-tls-verify                  # Do not verify the server's certificate
    --v(-v): int                                # Log verbosity
    name: string@none                           # Name of the ingress
]

# Create a service account.
export extern "kubectl create serviceaccount" [
    --dry-run: string@$kubectl_dry_run          # Only show what would be created
    --output(-o): kubectl-output                # Output format
    --save-config                               # Save the configuration in an annotation
    --field-manager: string@none                # Name of the field manager
    --validate: string@$kubectl_validate        # Schema validation
    --namespace(-n): string@kubectl-namespaces  # Namespace of the request
    --context: string@kubectl-contexts          # Kubeconfig context to use
    --kubeconfig: path                          # Kubeconfig file to use
    --cluster: string@kubectl-clusters          # Kubeconfig cluster to use
    --user: string@kubectl-users                # Kubeconfig user to use
    --server(-s): string@none                   # Address and port of the API server
    --token: string@none                        # Bearer token for the API server
    --as: string@none                           # Username to impersonate
    --as-group*: string@none                    # Group to impersonate (repeatable)
    --request-timeout: string@none              # Time to wait for one request, such as 30s (0: no limit)
    --insecure-skip-tls-verify                  # Do not verify the server's certificate
    --v(-v): int                                # Log verbosity
    name: string@none                           # Name of the service account
]

# Request a token for a service account.
export extern "kubectl create token" [
    --audience*: string@none                        # Audience of the token
    --duration: string@none                         # Lifetime of the token, such as 1h
    --bound-object-kind: string@[Pod Secret Node]   # Kind of object the token is bound to
    --bound-object-name: string@none                # Name of that object
    --bound-object-uid: string@none                 # UID of that object
    --output(-o): kubectl-output                    # Output format
    --namespace(-n): string@kubectl-namespaces      # Namespace of the request
    --context: string@kubectl-contexts              # Kubeconfig context to use
    --kubeconfig: path                              # Kubeconfig file to use
    --cluster: string@kubectl-clusters              # Kubeconfig cluster to use
    --user: string@kubectl-users                    # Kubeconfig user to use
    --server(-s): string@none                       # Address and port of the API server
    --token: string@none                            # Bearer token for the API server
    --as: string@none                               # Username to impersonate
    --as-group*: string@none                        # Group to impersonate (repeatable)
    --request-timeout: string@none                  # Time to wait for one request, such as 30s (0: no limit)
    --insecure-skip-tls-verify                      # Do not verify the server's certificate
    --v(-v): int                                    # Log verbosity
    serviceaccount: string@kubectl-serviceaccounts  # Service account
]

# Create a role binding for a role or cluster role.
export extern "kubectl create rolebinding" [
    (
        --role: string@kubectl-roles                  # Role to bind
        | --clusterrole: string@kubectl-clusterroles  # Cluster role to bind
    )
    --user*: string@none                              # User to bind the role to
    --group*: string@none                             # Group to bind the role to
    --serviceaccount*: [namespace: string@kubectl-namespaces ":" string@kubectl-serviceaccounts.serviceaccount]  # Service account (namespace:name)
    --dry-run: string@$kubectl_dry_run                # Only show what would be created
    --output(-o): kubectl-output                      # Output format
    --save-config                                     # Save the configuration in an annotation
    --field-manager: string@none                      # Name of the field manager
    --validate: string@$kubectl_validate              # Schema validation
    --namespace(-n): string@kubectl-namespaces        # Namespace of the request
    --context: string@kubectl-contexts                # Kubeconfig context to use
    --kubeconfig: path                                # Kubeconfig file to use
    --cluster: string@kubectl-clusters                # Kubeconfig cluster to use
    --user: string@kubectl-users                      # Kubeconfig user to use
    --server(-s): string@none                         # Address and port of the API server
    --token: string@none                              # Bearer token for the API server
    --as: string@none                                 # Username to impersonate
    --as-group*: string@none                          # Group to impersonate (repeatable)
    --request-timeout: string@none                    # Time to wait for one request, such as 30s (0: no limit)
    --insecure-skip-tls-verify                        # Do not verify the server's certificate
    --v(-v): int                                      # Log verbosity
    name: string@none                                 # Name of the role binding
]

# Create a cluster role binding.
export extern "kubectl create clusterrolebinding" [
    --clusterrole: string@kubectl-clusterroles  # Cluster role to bind
    --user*: string@none                        # User to bind the role to
    --group*: string@none                       # Group to bind the role to
    --serviceaccount*: [namespace: string@kubectl-namespaces ":" string@kubectl-serviceaccounts.serviceaccount]  # Service account (namespace:name)
    --dry-run: string@$kubectl_dry_run          # Only show what would be created
    --output(-o): kubectl-output                # Output format
    --save-config                               # Save the configuration in an annotation
    --field-manager: string@none                # Name of the field manager
    --validate: string@$kubectl_validate        # Schema validation
    --namespace(-n): string@kubectl-namespaces  # Namespace of the request
    --context: string@kubectl-contexts          # Kubeconfig context to use
    --kubeconfig: path                          # Kubeconfig file to use
    --cluster: string@kubectl-clusters          # Kubeconfig cluster to use
    --user: string@kubectl-users                # Kubeconfig user to use
    --server(-s): string@none                   # Address and port of the API server
    --token: string@none                        # Bearer token for the API server
    --as: string@none                           # Username to impersonate
    --as-group*: string@none                    # Group to impersonate (repeatable)
    --request-timeout: string@none              # Time to wait for one request, such as 30s (0: no limit)
    --insecure-skip-tls-verify                  # Do not verify the server's certificate
    --v(-v): int                                # Log verbosity
    name: string@none                           # Name of the cluster role binding
]

# Expose a pod, service or workload as a new service.
export extern "kubectl expose" [
    --port: int                                     # Port the service serves on
    --target-port: string@none                      # Port or port name of the pods
    --protocol: string@[TCP UDP SCTP]               # Protocol of the port
    --type: string@[ClusterIP NodePort LoadBalancer ExternalName]  # Type of the service
    --name: string@none                             # Name of the new service
    --selector: string@none                         # Pod selector of the service
    --labels(-l): string@none                       # Labels of the service
    --external-ip: string@none                      # External IP of the service
    --load-balancer-ip: string@none                 # IP of the load balancer
    --cluster-ip: string@none                       # Cluster IP, or None for a headless service
    --session-affinity: string@[None ClientIP]      # Session affinity
    --override-type: string@[json merge strategic]  # Patch method of --overrides
    --overrides: string@none                        # Inline JSON patch of the generated object
    --filename(-f)*: path                           # File, directory or URL of the object to expose
    --kustomize(-k): directory                      # Kustomization directory
    --recursive(-R)                                 # Process the directory of -f recursively
    --dry-run: string@$kubectl_dry_run              # Only show what would be created
    --output(-o): kubectl-output                    # Output format
    --save-config                                   # Save the configuration in an annotation
    --field-manager: string@none                    # Name of the field manager
    --namespace(-n): string@kubectl-namespaces      # Namespace of the request
    --context: string@kubectl-contexts              # Kubeconfig context to use
    --kubeconfig: path                              # Kubeconfig file to use
    --cluster: string@kubectl-clusters              # Kubeconfig cluster to use
    --user: string@kubectl-users                    # Kubeconfig user to use
    --server(-s): string@none                       # Address and port of the API server
    --token: string@none                            # Bearer token for the API server
    --as: string@none                               # Username to impersonate
    --as-group*: string@none                        # Group to impersonate (repeatable)
    --request-timeout: string@none                  # Time to wait for one request, such as 30s (0: no limit)
    --insecure-skip-tls-verify                      # Do not verify the server's certificate
    --v(-v): int                                    # Log verbosity
    resource?: [kind: string@$kubectl_expose_kinds ("/" name: string@kubectl-names)?]  # Object to expose (TYPE/NAME or TYPE)
    object_name?: string@kubectl-names.name         # Name of the object
]

# Run an image in a new pod.
export extern "kubectl run" [
    --image: string@none                            # Image to run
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
    --overrides: string@none                        # Inline JSON override of the generated object
    --override-type: string@[json merge strategic]  # Patch method of --overrides
    --pod-running-timeout: string@none              # How long to wait for the pod to run
    --dry-run: string@$kubectl_dry_run              # Only show what would be created
    --output(-o): kubectl-output                    # Output format
    --save-config                                   # Save the configuration in an annotation
    --field-manager: string@none                    # Name of the field manager
    --namespace(-n): string@kubectl-namespaces      # Namespace of the request
    --context: string@kubectl-contexts              # Kubeconfig context to use
    --kubeconfig: path                              # Kubeconfig file to use
    --cluster: string@kubectl-clusters              # Kubeconfig cluster to use
    --user: string@kubectl-users                    # Kubeconfig user to use
    --server(-s): string@none                       # Address and port of the API server
    --token: string@none                            # Bearer token for the API server
    --as: string@none                               # Username to impersonate
    --as-group*: string@none                        # Group to impersonate (repeatable)
    --request-timeout: string@none                  # Time to wait for one request, such as 30s (0: no limit)
    --insecure-skip-tls-verify                      # Do not verify the server's certificate
    --v(-v): int                                    # Log verbosity
    name: string@none                               # Name of the pod
    --                                              # Command or arguments follow
    ...command: string@command                      # Command (with --command) or arguments of the container
]

# Set an image of a pod template.
export extern "kubectl set image" [
    --all                                       # Every object of the type
    --selector(-l): kubectl-selector            # Label selector to filter on
    --filename(-f)*: path                       # File, directory or URL of the objects
    --kustomize(-k): directory                  # Kustomization directory
    --recursive(-R)                             # Process the directory of -f recursively
    --local                                     # Change local files only, not the server
    --dry-run: string@$kubectl_dry_run          # Only show what would change
    --output(-o): kubectl-output                # Output format
    --field-manager: string@none                # Name of the field manager
    --namespace(-n): string@kubectl-namespaces  # Namespace of the request
    --context: string@kubectl-contexts          # Kubeconfig context to use
    --kubeconfig: path                          # Kubeconfig file to use
    --cluster: string@kubectl-clusters          # Kubeconfig cluster to use
    --user: string@kubectl-users                # Kubeconfig user to use
    --server(-s): string@none                   # Address and port of the API server
    --token: string@none                        # Bearer token for the API server
    --as: string@none                           # Username to impersonate
    --as-group*: string@none                    # Group to impersonate (repeatable)
    --request-timeout: string@none              # Time to wait for one request, such as 30s (0: no limit)
    --insecure-skip-tls-verify                  # Do not verify the server's certificate
    --v(-v): int                                # Log verbosity
    resource: [kind: string@kubectl-kinds ("/" name: string@kubectl-names)?]  # Object to change (TYPE/NAME or TYPE)
    ...images: [(container: string@kubectl-object-containers "=" text) | name: string@kubectl-names]  # New images (container=image)
]

# Set environment variables of a pod template.
export extern "kubectl set env" [
    --env(-e)*: kubectl-pair                    # Variable to set (NAME=value)
    --from: [kind: string@[configmap cm secret] "/" name: string@kubectl-names]  # Config map or secret to read variables from
    --prefix: string@none                       # Prefix of the variables read with --from
    --keys*: string@none                        # Keys of --from to read
    --containers(-c): string@kubectl-object-containers.container  # Containers to change (wildcards allowed)
    --list                                      # List the variables
    --resolve                                   # With --list, show the values of secrets and config maps
    --overwrite                                 # Allow changing existing variables
    --all                                       # Every object of the type
    --selector(-l): kubectl-selector            # Label selector to filter on
    --filename(-f)*: path                       # File, directory or URL of the objects
    --recursive(-R)                             # Process the directory of -f recursively
    --local                                     # Change local files only, not the server
    --dry-run: string@$kubectl_dry_run          # Only show what would change
    --output(-o): kubectl-output                # Output format
    --namespace(-n): string@kubectl-namespaces  # Namespace of the request
    --context: string@kubectl-contexts          # Kubeconfig context to use
    --kubeconfig: path                          # Kubeconfig file to use
    --cluster: string@kubectl-clusters          # Kubeconfig cluster to use
    --user: string@kubectl-users                # Kubeconfig user to use
    --server(-s): string@none                   # Address and port of the API server
    --token: string@none                        # Bearer token for the API server
    --as: string@none                           # Username to impersonate
    --as-group*: string@none                    # Group to impersonate (repeatable)
    --request-timeout: string@none              # Time to wait for one request, such as 30s (0: no limit)
    --insecure-skip-tls-verify                  # Do not verify the server's certificate
    --v(-v): int                                # Log verbosity
    resource: [kind: string@kubectl-kinds ("/" name: string@kubectl-names)?]  # Object to change (TYPE/NAME or TYPE)
    ...vars: [(text "=" text) | (text "-") | name: string@kubectl-names]  # Variables to set (NAME=value) or remove (NAME-)
]

# Explain the fields of a resource type.
export extern "kubectl explain" [
    --recursive                                       # Print the fields of the fields
    --api-version: string@none                        # API version (group/version) of the type
    --output: string@[plaintext plaintext-openapiv2]  # Output format
    --namespace(-n): string@kubectl-namespaces        # Namespace of the request
    --context: string@kubectl-contexts                # Kubeconfig context to use
    --kubeconfig: path                                # Kubeconfig file to use
    --cluster: string@kubectl-clusters                # Kubeconfig cluster to use
    --user: string@kubectl-users                      # Kubeconfig user to use
    --server(-s): string@none                         # Address and port of the API server
    --token: string@none                              # Bearer token for the API server
    --as: string@none                                 # Username to impersonate
    --as-group*: string@none                          # Group to impersonate (repeatable)
    --request-timeout: string@none                    # Time to wait for one request, such as 30s (0: no limit)
    --insecure-skip-tls-verify                        # Do not verify the server's certificate
    --v(-v): int                                      # Log verbosity
    field: [kind: string@kubectl-kinds ("." text)*]   # Type, or a field path such as pods.spec.containers
]

# Display objects.
export extern "kubectl get" [
    --output(-o): kubectl-output                          # Output format
    --template: string@none                               # Template for -o go-template or jsonpath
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
    --sort-by: kubectl-field-path                         # Sort by a JSONPath field
    --no-headers                                          # Do not print headers
    --ignore-not-found                                    # Treat "not found" as success
    --chunk-size: int                                     # Return large lists in chunks of this size
    --server-print[=]: bool                               # Let the server print the table columns
    --raw: string@none                                    # Raw URI to GET from the server
    --subresource: string@[status scale]                  # Subresource to fetch
    (
        --filename(-f)*: path                             # File, directory or URL of the objects
        | --kustomize(-k): directory                      # Kustomization directory
    )?
    --recursive(-R)                                       # Process the directory of -f recursively
    --namespace(-n): string@kubectl-namespaces            # Namespace of the request
    --context: string@kubectl-contexts                    # Kubeconfig context to use
    --kubeconfig: path                                    # Kubeconfig file to use
    --cluster: string@kubectl-clusters                    # Kubeconfig cluster to use
    --user: string@kubectl-users                          # Kubeconfig user to use
    --server(-s): string@none                             # Address and port of the API server
    --token: string@none                                  # Bearer token for the API server
    --as: string@none                                     # Username to impersonate
    --as-group*: string@none                              # Group to impersonate (repeatable)
    --request-timeout: string@none                        # Time to wait for one request, such as 30s (0: no limit)
    --insecure-skip-tls-verify                            # Do not verify the server's certificate
    --v(-v): int                                          # Log verbosity
    resource?: [kind: string@kubectl-kinds ("/" name: string@kubectl-names)?]  # Type (pods,svc), or TYPE/NAME
    ...names: string@kubectl-names.name                   # Names of objects of that type
]

# Edit an object on the server in $EDITOR.
export extern "kubectl edit" [
    --output(-o): kubectl-output                # Output format
    --output-patch                              # Print the patch of the edit
    --save-config                               # Save the configuration in an annotation
    --validate: string@$kubectl_validate        # Schema validation
    --windows-line-endings                      # Use Windows line endings
    --subresource: string@[status]              # Subresource to edit
    --field-manager: string@none                # Name of the field manager
    --filename(-f)*: path                       # File, directory or URL of the objects
    --kustomize(-k): directory                  # Kustomization directory
    --recursive(-R)                             # Process the directory of -f recursively
    --namespace(-n): string@kubectl-namespaces  # Namespace of the request
    --context: string@kubectl-contexts          # Kubeconfig context to use
    --kubeconfig: path                          # Kubeconfig file to use
    --cluster: string@kubectl-clusters          # Kubeconfig cluster to use
    --user: string@kubectl-users                # Kubeconfig user to use
    --server(-s): string@none                   # Address and port of the API server
    --token: string@none                        # Bearer token for the API server
    --as: string@none                           # Username to impersonate
    --as-group*: string@none                    # Group to impersonate (repeatable)
    --request-timeout: string@none              # Time to wait for one request, such as 30s (0: no limit)
    --insecure-skip-tls-verify                  # Do not verify the server's certificate
    --v(-v): int                                # Log verbosity
    resource?: [kind: string@kubectl-kinds ("/" name: string@kubectl-names)?]  # Type, or TYPE/NAME
    ...names: string@kubectl-names.name         # Names of objects of that type
]

# Delete objects by file, type and name, or selector.
export extern "kubectl delete" [
    --all                                       # Every object of the type in the namespace
    --all-namespaces(-A)                        # Across all namespaces
    --selector(-l): kubectl-selector            # Label selector to filter on
    --field-selector: kubectl-field-selector    # Field selector to filter on
    --cascade: string@$kubectl_cascade          # How to delete dependents
    --force                                     # Delete at once, without waiting for confirmation of termination
    --grace-period: int                         # Seconds the objects get to terminate (-1: their own default)
    --now                                       # Ask for immediate shutdown (grace period 1)
    --timeout: string@none                      # How long to wait for the deletion
    --wait[=]: bool                             # Wait until the objects are gone (default true)
    --ignore-not-found                          # Treat "not found" as success
    --interactive(-i)                           # Confirm each deletion
    --raw: string@none                          # Raw URI to DELETE on the server
    --dry-run: string@$kubectl_dry_run          # Only show what would be deleted
    --output(-o): string@[name]                 # Output format
    (
        --filename(-f)*: path                   # File, directory or URL of the objects
        | --kustomize(-k): directory            # Kustomization directory
    )?
    --recursive(-R)                             # Process the directory of -f recursively
    --namespace(-n): string@kubectl-namespaces  # Namespace of the request
    --context: string@kubectl-contexts          # Kubeconfig context to use
    --kubeconfig: path                          # Kubeconfig file to use
    --cluster: string@kubectl-clusters          # Kubeconfig cluster to use
    --user: string@kubectl-users                # Kubeconfig user to use
    --server(-s): string@none                   # Address and port of the API server
    --token: string@none                        # Bearer token for the API server
    --as: string@none                           # Username to impersonate
    --as-group*: string@none                    # Group to impersonate (repeatable)
    --request-timeout: string@none              # Time to wait for one request, such as 30s (0: no limit)
    --insecure-skip-tls-verify                  # Do not verify the server's certificate
    --v(-v): int                                # Log verbosity
    resource?: [kind: string@kubectl-kinds ("/" name: string@kubectl-names)?]  # Type, or TYPE/NAME
    ...names: string@kubectl-names.name         # Names of objects of that type
]

# ------------------------------------------------------------------ deploy commands

# Manage the rollout of a deployment, daemon set or stateful set.
export extern "kubectl rollout" [
    --namespace(-n): string@kubectl-namespaces  # Namespace of the request
    --context: string@kubectl-contexts          # Kubeconfig context to use
    --kubeconfig: path                          # Kubeconfig file to use
    --cluster: string@kubectl-clusters          # Kubeconfig cluster to use
    --user: string@kubectl-users                # Kubeconfig user to use
    --server(-s): string@none                   # Address and port of the API server
    --token: string@none                        # Bearer token for the API server
    --as: string@none                           # Username to impersonate
    --as-group*: string@none                    # Group to impersonate (repeatable)
    --request-timeout: string@none              # Time to wait for one request, such as 30s (0: no limit)
    --insecure-skip-tls-verify                  # Do not verify the server's certificate
    --v(-v): int                                # Log verbosity
]

# Show the rollout history.
export extern "kubectl rollout history" [
    --revision: int                             # Show the details of this revision
    --selector(-l): kubectl-selector            # Label selector to filter on
    --filename(-f)*: path                       # File, directory or URL of the objects
    --kustomize(-k): directory                  # Kustomization directory
    --recursive(-R)                             # Process the directory of -f recursively
    --output(-o): kubectl-output                # Output format
    --namespace(-n): string@kubectl-namespaces  # Namespace of the request
    --context: string@kubectl-contexts          # Kubeconfig context to use
    --kubeconfig: path                          # Kubeconfig file to use
    --cluster: string@kubectl-clusters          # Kubeconfig cluster to use
    --user: string@kubectl-users                # Kubeconfig user to use
    --server(-s): string@none                   # Address and port of the API server
    --token: string@none                        # Bearer token for the API server
    --as: string@none                           # Username to impersonate
    --as-group*: string@none                    # Group to impersonate (repeatable)
    --request-timeout: string@none              # Time to wait for one request, such as 30s (0: no limit)
    --insecure-skip-tls-verify                  # Do not verify the server's certificate
    --v(-v): int                                # Log verbosity
    resource?: [kind: string@$kubectl_rollout_kinds ("/" name: string@kubectl-names)?]  # Workload (TYPE/NAME or TYPE)
    ...names: string@kubectl-names.name         # Names of workloads of that type
]

# Pause a rollout.
export extern "kubectl rollout pause" [
    --selector(-l): kubectl-selector            # Label selector to filter on
    --filename(-f)*: path                       # File, directory or URL of the objects
    --kustomize(-k): directory                  # Kustomization directory
    --recursive(-R)                             # Process the directory of -f recursively
    --field-manager: string@none                # Name of the field manager
    --output(-o): kubectl-output                # Output format
    --namespace(-n): string@kubectl-namespaces  # Namespace of the request
    --context: string@kubectl-contexts          # Kubeconfig context to use
    --kubeconfig: path                          # Kubeconfig file to use
    --cluster: string@kubectl-clusters          # Kubeconfig cluster to use
    --user: string@kubectl-users                # Kubeconfig user to use
    --server(-s): string@none                   # Address and port of the API server
    --token: string@none                        # Bearer token for the API server
    --as: string@none                           # Username to impersonate
    --as-group*: string@none                    # Group to impersonate (repeatable)
    --request-timeout: string@none              # Time to wait for one request, such as 30s (0: no limit)
    --insecure-skip-tls-verify                  # Do not verify the server's certificate
    --v(-v): int                                # Log verbosity
    resource?: [kind: string@$kubectl_rollout_kinds ("/" name: string@kubectl-names)?]  # Workload (TYPE/NAME or TYPE)
    ...names: string@kubectl-names.name         # Names of workloads of that type
]

# Restart a workload with a fresh rollout.
export extern "kubectl rollout restart" [
    --selector(-l): kubectl-selector            # Label selector to filter on
    --filename(-f)*: path                       # File, directory or URL of the objects
    --kustomize(-k): directory                  # Kustomization directory
    --recursive(-R)                             # Process the directory of -f recursively
    --field-manager: string@none                # Name of the field manager
    --output(-o): kubectl-output                # Output format
    --namespace(-n): string@kubectl-namespaces  # Namespace of the request
    --context: string@kubectl-contexts          # Kubeconfig context to use
    --kubeconfig: path                          # Kubeconfig file to use
    --cluster: string@kubectl-clusters          # Kubeconfig cluster to use
    --user: string@kubectl-users                # Kubeconfig user to use
    --server(-s): string@none                   # Address and port of the API server
    --token: string@none                        # Bearer token for the API server
    --as: string@none                           # Username to impersonate
    --as-group*: string@none                    # Group to impersonate (repeatable)
    --request-timeout: string@none              # Time to wait for one request, such as 30s (0: no limit)
    --insecure-skip-tls-verify                  # Do not verify the server's certificate
    --v(-v): int                                # Log verbosity
    resource?: [kind: string@$kubectl_rollout_kinds ("/" name: string@kubectl-names)?]  # Workload (TYPE/NAME or TYPE)
    ...names: string@kubectl-names.name         # Names of workloads of that type
]

# Resume a paused rollout.
export extern "kubectl rollout resume" [
    --selector(-l): kubectl-selector            # Label selector to filter on
    --filename(-f)*: path                       # File, directory or URL of the objects
    --kustomize(-k): directory                  # Kustomization directory
    --recursive(-R)                             # Process the directory of -f recursively
    --field-manager: string@none                # Name of the field manager
    --output(-o): kubectl-output                # Output format
    --namespace(-n): string@kubectl-namespaces  # Namespace of the request
    --context: string@kubectl-contexts          # Kubeconfig context to use
    --kubeconfig: path                          # Kubeconfig file to use
    --cluster: string@kubectl-clusters          # Kubeconfig cluster to use
    --user: string@kubectl-users                # Kubeconfig user to use
    --server(-s): string@none                   # Address and port of the API server
    --token: string@none                        # Bearer token for the API server
    --as: string@none                           # Username to impersonate
    --as-group*: string@none                    # Group to impersonate (repeatable)
    --request-timeout: string@none              # Time to wait for one request, such as 30s (0: no limit)
    --insecure-skip-tls-verify                  # Do not verify the server's certificate
    --v(-v): int                                # Log verbosity
    resource?: [kind: string@$kubectl_rollout_kinds ("/" name: string@kubectl-names)?]  # Workload (TYPE/NAME or TYPE)
    ...names: string@kubectl-names.name         # Names of workloads of that type
]

# Watch the status of a rollout until it is done.
export extern "kubectl rollout status" [
    --revision: int                             # Revision to watch
    --watch(-w)[=]: bool                        # Watch until the rollout is done (default true)
    --timeout: string@none                      # How long to wait
    --selector(-l): kubectl-selector            # Label selector to filter on
    --filename(-f)*: path                       # File, directory or URL of the objects
    --kustomize(-k): directory                  # Kustomization directory
    --recursive(-R)                             # Process the directory of -f recursively
    --namespace(-n): string@kubectl-namespaces  # Namespace of the request
    --context: string@kubectl-contexts          # Kubeconfig context to use
    --kubeconfig: path                          # Kubeconfig file to use
    --cluster: string@kubectl-clusters          # Kubeconfig cluster to use
    --user: string@kubectl-users                # Kubeconfig user to use
    --server(-s): string@none                   # Address and port of the API server
    --token: string@none                        # Bearer token for the API server
    --as: string@none                           # Username to impersonate
    --as-group*: string@none                    # Group to impersonate (repeatable)
    --request-timeout: string@none              # Time to wait for one request, such as 30s (0: no limit)
    --insecure-skip-tls-verify                  # Do not verify the server's certificate
    --v(-v): int                                # Log verbosity
    resource?: [kind: string@$kubectl_rollout_kinds ("/" name: string@kubectl-names)?]  # Workload (TYPE/NAME or TYPE)
    ...names: string@kubectl-names.name         # Names of workloads of that type
]

# Roll back to an earlier revision.
export extern "kubectl rollout undo" [
    --to-revision: int                          # Revision to roll back to (0: the previous one)
    --selector(-l): kubectl-selector            # Label selector to filter on
    --filename(-f)*: path                       # File, directory or URL of the objects
    --kustomize(-k): directory                  # Kustomization directory
    --recursive(-R)                             # Process the directory of -f recursively
    --dry-run: string@$kubectl_dry_run          # Only show what would change
    --output(-o): kubectl-output                # Output format
    --namespace(-n): string@kubectl-namespaces  # Namespace of the request
    --context: string@kubectl-contexts          # Kubeconfig context to use
    --kubeconfig: path                          # Kubeconfig file to use
    --cluster: string@kubectl-clusters          # Kubeconfig cluster to use
    --user: string@kubectl-users                # Kubeconfig user to use
    --server(-s): string@none                   # Address and port of the API server
    --token: string@none                        # Bearer token for the API server
    --as: string@none                           # Username to impersonate
    --as-group*: string@none                    # Group to impersonate (repeatable)
    --request-timeout: string@none              # Time to wait for one request, such as 30s (0: no limit)
    --insecure-skip-tls-verify                  # Do not verify the server's certificate
    --v(-v): int                                # Log verbosity
    resource?: [kind: string@$kubectl_rollout_kinds ("/" name: string@kubectl-names)?]  # Workload (TYPE/NAME or TYPE)
    ...names: string@kubectl-names.name         # Names of workloads of that type
]

# Set the number of replicas.
export extern "kubectl scale" [
    --replicas: int                             # New number of replicas
    --current-replicas: int                     # Only scale if this is the current number
    --resource-version: string@none             # Only scale if this is the current resource version
    --all                                       # Every object of the type
    --selector(-l): kubectl-selector            # Label selector to filter on
    --timeout: string@none                      # How long to wait for the scale
    --filename(-f)*: path                       # File, directory or URL of the objects
    --kustomize(-k): directory                  # Kustomization directory
    --recursive(-R)                             # Process the directory of -f recursively
    --dry-run: string@$kubectl_dry_run          # Only show what would change
    --output(-o): kubectl-output                # Output format
    --namespace(-n): string@kubectl-namespaces  # Namespace of the request
    --context: string@kubectl-contexts          # Kubeconfig context to use
    --kubeconfig: path                          # Kubeconfig file to use
    --cluster: string@kubectl-clusters          # Kubeconfig cluster to use
    --user: string@kubectl-users                # Kubeconfig user to use
    --server(-s): string@none                   # Address and port of the API server
    --token: string@none                        # Bearer token for the API server
    --as: string@none                           # Username to impersonate
    --as-group*: string@none                    # Group to impersonate (repeatable)
    --request-timeout: string@none              # Time to wait for one request, such as 30s (0: no limit)
    --insecure-skip-tls-verify                  # Do not verify the server's certificate
    --v(-v): int                                # Log verbosity
    resource?: [kind: string@$kubectl_scale_kinds ("/" name: string@kubectl-names)?]  # Workload (TYPE/NAME or TYPE)
    ...names: string@kubectl-names.name         # Names of workloads of that type
]

# Create a horizontal pod autoscaler.
export extern "kubectl autoscale" [
    --min: int                                  # Lowest number of pods
    --max: int                                  # Highest number of pods
    --cpu-percent: int                          # Target CPU utilization
    --name: string@none                         # Name of the autoscaler
    --filename(-f)*: path                       # File, directory or URL of the objects
    --kustomize(-k): directory                  # Kustomization directory
    --recursive(-R)                             # Process the directory of -f recursively
    --save-config                               # Save the configuration in an annotation
    --field-manager: string@none                # Name of the field manager
    --dry-run: string@$kubectl_dry_run          # Only show what would be created
    --output(-o): kubectl-output                # Output format
    --namespace(-n): string@kubectl-namespaces  # Namespace of the request
    --context: string@kubectl-contexts          # Kubeconfig context to use
    --kubeconfig: path                          # Kubeconfig file to use
    --cluster: string@kubectl-clusters          # Kubeconfig cluster to use
    --user: string@kubectl-users                # Kubeconfig user to use
    --server(-s): string@none                   # Address and port of the API server
    --token: string@none                        # Bearer token for the API server
    --as: string@none                           # Username to impersonate
    --as-group*: string@none                    # Group to impersonate (repeatable)
    --request-timeout: string@none              # Time to wait for one request, such as 30s (0: no limit)
    --insecure-skip-tls-verify                  # Do not verify the server's certificate
    --v(-v): int                                # Log verbosity
    resource?: [kind: string@$kubectl_scale_kinds ("/" name: string@kubectl-names)?]  # Workload (TYPE/NAME or TYPE)
    object_name?: string@kubectl-names.name     # Name of the workload
]

# ------------------------------------------------------- cluster management commands

# Approve a certificate signing request.
export extern "kubectl certificate approve" [
    --force                                     # Approve even if already approved or denied
    --filename(-f)*: path                       # File, directory or URL of the requests
    --kustomize(-k): directory                  # Kustomization directory
    --recursive(-R)                             # Process the directory of -f recursively
    --output(-o): kubectl-output                # Output format
    --namespace(-n): string@kubectl-namespaces  # Namespace of the request
    --context: string@kubectl-contexts          # Kubeconfig context to use
    --kubeconfig: path                          # Kubeconfig file to use
    --cluster: string@kubectl-clusters          # Kubeconfig cluster to use
    --user: string@kubectl-users                # Kubeconfig user to use
    --server(-s): string@none                   # Address and port of the API server
    --token: string@none                        # Bearer token for the API server
    --as: string@none                           # Username to impersonate
    --as-group*: string@none                    # Group to impersonate (repeatable)
    --request-timeout: string@none              # Time to wait for one request, such as 30s (0: no limit)
    --insecure-skip-tls-verify                  # Do not verify the server's certificate
    --v(-v): int                                # Log verbosity
    ...csr: string@kubectl-csrs                 # Certificate signing requests
]

# Deny a certificate signing request.
export extern "kubectl certificate deny" [
    --force                                     # Deny even if already approved or denied
    --filename(-f)*: path                       # File, directory or URL of the requests
    --kustomize(-k): directory                  # Kustomization directory
    --recursive(-R)                             # Process the directory of -f recursively
    --output(-o): kubectl-output                # Output format
    --namespace(-n): string@kubectl-namespaces  # Namespace of the request
    --context: string@kubectl-contexts          # Kubeconfig context to use
    --kubeconfig: path                          # Kubeconfig file to use
    --cluster: string@kubectl-clusters          # Kubeconfig cluster to use
    --user: string@kubectl-users                # Kubeconfig user to use
    --server(-s): string@none                   # Address and port of the API server
    --token: string@none                        # Bearer token for the API server
    --as: string@none                           # Username to impersonate
    --as-group*: string@none                    # Group to impersonate (repeatable)
    --request-timeout: string@none              # Time to wait for one request, such as 30s (0: no limit)
    --insecure-skip-tls-verify                  # Do not verify the server's certificate
    --v(-v): int                                # Log verbosity
    ...csr: string@kubectl-csrs                 # Certificate signing requests
]

# Show the addresses of the control plane and its services.
export extern "kubectl cluster-info" [
    --namespace(-n): string@kubectl-namespaces  # Namespace of the request
    --context: string@kubectl-contexts          # Kubeconfig context to use
    --kubeconfig: path                          # Kubeconfig file to use
    --cluster: string@kubectl-clusters          # Kubeconfig cluster to use
    --user: string@kubectl-users                # Kubeconfig user to use
    --server(-s): string@none                   # Address and port of the API server
    --token: string@none                        # Bearer token for the API server
    --as: string@none                           # Username to impersonate
    --as-group*: string@none                    # Group to impersonate (repeatable)
    --request-timeout: string@none              # Time to wait for one request, such as 30s (0: no limit)
    --insecure-skip-tls-verify                  # Do not verify the server's certificate
    --v(-v): int                                # Log verbosity
]

# Dump the state of the cluster for debugging.
export extern "kubectl cluster-info dump" [
    --output-directory: directory               # Write files here instead of to stdout
    --namespaces: list<string@kubectl-namespaces.namespace>  # Namespaces to dump
    --all-namespaces(-A)                        # Dump every namespace
    --pod-running-timeout: string@none          # How long to wait for a running pod
    --output(-o): kubectl-output                # Output format
    --namespace(-n): string@kubectl-namespaces  # Namespace of the request
    --context: string@kubectl-contexts          # Kubeconfig context to use
    --kubeconfig: path                          # Kubeconfig file to use
    --cluster: string@kubectl-clusters          # Kubeconfig cluster to use
    --user: string@kubectl-users                # Kubeconfig user to use
    --server(-s): string@none                   # Address and port of the API server
    --token: string@none                        # Bearer token for the API server
    --as: string@none                           # Username to impersonate
    --as-group*: string@none                    # Group to impersonate (repeatable)
    --request-timeout: string@none              # Time to wait for one request, such as 30s (0: no limit)
    --insecure-skip-tls-verify                  # Do not verify the server's certificate
    --v(-v): int                                # Log verbosity
]

# Show CPU and memory use of pods.
@alias [pods po]
export extern "kubectl top pod" [
    --all-namespaces(-A)                        # Across all namespaces
    --selector(-l): kubectl-pod-selector        # Label selector to filter on
    --field-selector: kubectl-field-selector    # Field selector to filter on
    --containers                                # Show each container
    --sort-by: string@[cpu memory]              # Sort by CPU or memory
    --no-headers                                # Do not print headers
    --sum                                       # Print the sum of the usage
    --use-protocol-buffers[=]: bool             # Talk to the metrics API with protocol buffers
    --namespace(-n): string@kubectl-namespaces  # Namespace of the request
    --context: string@kubectl-contexts          # Kubeconfig context to use
    --kubeconfig: path                          # Kubeconfig file to use
    --cluster: string@kubectl-clusters          # Kubeconfig cluster to use
    --user: string@kubectl-users                # Kubeconfig user to use
    --server(-s): string@none                   # Address and port of the API server
    --token: string@none                        # Bearer token for the API server
    --as: string@none                           # Username to impersonate
    --as-group*: string@none                    # Group to impersonate (repeatable)
    --request-timeout: string@none              # Time to wait for one request, such as 30s (0: no limit)
    --insecure-skip-tls-verify                  # Do not verify the server's certificate
    --v(-v): int                                # Log verbosity
    pod?: string@kubectl-pods                   # Pod
]

# Show CPU and memory use of nodes.
@alias [nodes no]
export extern "kubectl top node" [
    --selector(-l): list<string@none>           # Label selector to filter on
    --sort-by: string@[cpu memory]              # Sort by CPU or memory
    --show-capacity                             # Show capacity instead of allocatable
    --no-headers                                # Do not print headers
    --use-protocol-buffers[=]: bool             # Talk to the metrics API with protocol buffers
    --namespace(-n): string@kubectl-namespaces  # Namespace of the request
    --context: string@kubectl-contexts          # Kubeconfig context to use
    --kubeconfig: path                          # Kubeconfig file to use
    --cluster: string@kubectl-clusters          # Kubeconfig cluster to use
    --user: string@kubectl-users                # Kubeconfig user to use
    --server(-s): string@none                   # Address and port of the API server
    --token: string@none                        # Bearer token for the API server
    --as: string@none                           # Username to impersonate
    --as-group*: string@none                    # Group to impersonate (repeatable)
    --request-timeout: string@none              # Time to wait for one request, such as 30s (0: no limit)
    --insecure-skip-tls-verify                  # Do not verify the server's certificate
    --v(-v): int                                # Log verbosity
    node?: string@kubectl-nodes                 # Node
]

# Mark nodes unschedulable.
export extern "kubectl cordon" [
    --selector(-l): list<string@none>           # Label selector to filter on
    --dry-run: string@$kubectl_dry_run          # Only show what would change
    --namespace(-n): string@kubectl-namespaces  # Namespace of the request
    --context: string@kubectl-contexts          # Kubeconfig context to use
    --kubeconfig: path                          # Kubeconfig file to use
    --cluster: string@kubectl-clusters          # Kubeconfig cluster to use
    --user: string@kubectl-users                # Kubeconfig user to use
    --server(-s): string@none                   # Address and port of the API server
    --token: string@none                        # Bearer token for the API server
    --as: string@none                           # Username to impersonate
    --as-group*: string@none                    # Group to impersonate (repeatable)
    --request-timeout: string@none              # Time to wait for one request, such as 30s (0: no limit)
    --insecure-skip-tls-verify                  # Do not verify the server's certificate
    --v(-v): int                                # Log verbosity
    node?: string@kubectl-nodes                 # Node to cordon
]

# Mark nodes schedulable again.
export extern "kubectl uncordon" [
    --selector(-l): list<string@none>           # Label selector to filter on
    --dry-run: string@$kubectl_dry_run          # Only show what would change
    --namespace(-n): string@kubectl-namespaces  # Namespace of the request
    --context: string@kubectl-contexts          # Kubeconfig context to use
    --kubeconfig: path                          # Kubeconfig file to use
    --cluster: string@kubectl-clusters          # Kubeconfig cluster to use
    --user: string@kubectl-users                # Kubeconfig user to use
    --server(-s): string@none                   # Address and port of the API server
    --token: string@none                        # Bearer token for the API server
    --as: string@none                           # Username to impersonate
    --as-group*: string@none                    # Group to impersonate (repeatable)
    --request-timeout: string@none              # Time to wait for one request, such as 30s (0: no limit)
    --insecure-skip-tls-verify                  # Do not verify the server's certificate
    --v(-v): int                                # Log verbosity
    node?: string@kubectl-nodes                 # Node to uncordon
]

# Evict the pods of a node and cordon it, for maintenance.
export extern "kubectl drain" [
    --force                                     # Also evict pods no controller manages
    --ignore-daemonsets                         # Leave pods of daemon sets alone
    --delete-emptydir-data                      # Evict pods with emptyDir volumes, losing their data
    --disable-eviction                          # Delete pods instead of evicting them
    --grace-period: int                         # Seconds the pods get to terminate (-1: their own default)
    --timeout: string@none                      # How long to wait before giving up
    --pod-selector: string@none                 # Label selector of the pods to evict
    --selector(-l): list<string@none>           # Label selector of the nodes
    --skip-wait-for-delete-timeout: int         # Skip pods deleted longer ago than this many seconds
    --chunk-size: int                           # Return large lists in chunks of this size
    --dry-run: string@$kubectl_dry_run          # Only show what would change
    --namespace(-n): string@kubectl-namespaces  # Namespace of the request
    --context: string@kubectl-contexts          # Kubeconfig context to use
    --kubeconfig: path                          # Kubeconfig file to use
    --cluster: string@kubectl-clusters          # Kubeconfig cluster to use
    --user: string@kubectl-users                # Kubeconfig user to use
    --server(-s): string@none                   # Address and port of the API server
    --token: string@none                        # Bearer token for the API server
    --as: string@none                           # Username to impersonate
    --as-group*: string@none                    # Group to impersonate (repeatable)
    --request-timeout: string@none              # Time to wait for one request, such as 30s (0: no limit)
    --insecure-skip-tls-verify                  # Do not verify the server's certificate
    --v(-v): int                                # Log verbosity
    node: string@kubectl-nodes                  # Node to drain
]

# Add or remove taints of nodes.
export extern "kubectl taint" [
    --all                                       # Every node
    --overwrite                                 # Replace existing taints
    --selector(-l): list<string@none>           # Label selector of the nodes
    --validate: string@$kubectl_validate        # Schema validation
    --field-manager: string@none                # Name of the field manager
    --dry-run: string@$kubectl_dry_run          # Only show what would change
    --output(-o): kubectl-output                # Output format
    --namespace(-n): string@kubectl-namespaces  # Namespace of the request
    --context: string@kubectl-contexts          # Kubeconfig context to use
    --kubeconfig: path                          # Kubeconfig file to use
    --cluster: string@kubectl-clusters          # Kubeconfig cluster to use
    --user: string@kubectl-users                # Kubeconfig user to use
    --server(-s): string@none                   # Address and port of the API server
    --token: string@none                        # Bearer token for the API server
    --as: string@none                           # Username to impersonate
    --as-group*: string@none                    # Group to impersonate (repeatable)
    --request-timeout: string@none              # Time to wait for one request, such as 30s (0: no limit)
    --insecure-skip-tls-verify                  # Do not verify the server's certificate
    --v(-v): int                                # Log verbosity
    kind: string@[node nodes no]                # The resource type (nodes)
    node: string@kubectl-nodes                  # Node to taint
    ...taints: [text ("=" text)? ":" string@$kubectl_taint_effects ("-")? | text "-"]  # Taint key[=value]:effect, or key- to remove
]

# ---------------------------------------------- troubleshooting and debugging commands

# Show the details of objects.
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
    --namespace(-n): string@kubectl-namespaces  # Namespace of the request
    --context: string@kubectl-contexts          # Kubeconfig context to use
    --kubeconfig: path                          # Kubeconfig file to use
    --cluster: string@kubectl-clusters          # Kubeconfig cluster to use
    --user: string@kubectl-users                # Kubeconfig user to use
    --server(-s): string@none                   # Address and port of the API server
    --token: string@none                        # Bearer token for the API server
    --as: string@none                           # Username to impersonate
    --as-group*: string@none                    # Group to impersonate (repeatable)
    --request-timeout: string@none              # Time to wait for one request, such as 30s (0: no limit)
    --insecure-skip-tls-verify                  # Do not verify the server's certificate
    --v(-v): int                                # Log verbosity
    resource?: [kind: string@kubectl-kinds ("/" name: string@kubectl-names)?]  # Type, or TYPE/NAME
    ...names: string@kubectl-names.name         # Names (or name prefixes) of objects of that type
]

# Print the logs of a container.
export extern "kubectl logs" [
    (
        --container(-c): string@kubectl-containers  # Container to show
        | --all-containers                          # Every container of the pods
    )?
    --all-pods                                      # Every pod of the workload
    --follow(-f)                                    # Stream the logs
    --previous(-p)                                  # Logs of the previous instance of the container
    --since: string@none                            # Only logs newer than a duration, such as 5m
    --since-time: string@none                       # Only logs after an RFC3339 time
    --tail: int                                     # Number of recent lines (-1: all)
    --timestamps                                    # Prefix each line with its time
    --prefix                                        # Prefix each line with the pod and container
    --limit-bytes: int                              # Most bytes of logs to return
    --max-log-requests: int                         # Most logs to follow at once with --selector
    --ignore-errors                                 # With --follow, keep going on errors
    --pod-running-timeout: string@none              # How long to wait for a running pod
    --insecure-skip-tls-verify-backend              # Do not verify the kubelet's certificate
    --selector(-l): kubectl-selector                # Label selector of the pods
    --namespace(-n): string@kubectl-namespaces      # Namespace of the request
    --context: string@kubectl-contexts              # Kubeconfig context to use
    --kubeconfig: path                              # Kubeconfig file to use
    --cluster: string@kubectl-clusters              # Kubeconfig cluster to use
    --user: string@kubectl-users                    # Kubeconfig user to use
    --server(-s): string@none                       # Address and port of the API server
    --token: string@none                            # Bearer token for the API server
    --as: string@none                               # Username to impersonate
    --as-group*: string@none                        # Group to impersonate (repeatable)
    --request-timeout: string@none                  # Time to wait for one request, such as 30s (0: no limit)
    --insecure-skip-tls-verify                      # Do not verify the server's certificate
    --v(-v): int                                    # Log verbosity
    object?: [((kind: string@$kubectl_pod_kinds "/" name: string@kubectl-names) | pod: string@kubectl-pods)]  # Pod, or TYPE/NAME of a workload
    container?: string@kubectl-containers           # Container (instead of -c)
]

# Attach to a running container.
export extern "kubectl attach" [
    --container(-c): string@kubectl-containers  # Container to attach to
    --stdin(-i)                                 # Pass stdin to the container
    --tty(-t)                                   # Stdin is a TTY
    --quiet(-q)                                 # Only print the output of the session
    --pod-running-timeout: string@none          # How long to wait for a running pod
    --namespace(-n): string@kubectl-namespaces  # Namespace of the request
    --context: string@kubectl-contexts          # Kubeconfig context to use
    --kubeconfig: path                          # Kubeconfig file to use
    --cluster: string@kubectl-clusters          # Kubeconfig cluster to use
    --user: string@kubectl-users                # Kubeconfig user to use
    --server(-s): string@none                   # Address and port of the API server
    --token: string@none                        # Bearer token for the API server
    --as: string@none                           # Username to impersonate
    --as-group*: string@none                    # Group to impersonate (repeatable)
    --request-timeout: string@none              # Time to wait for one request, such as 30s (0: no limit)
    --insecure-skip-tls-verify                  # Do not verify the server's certificate
    --v(-v): int                                # Log verbosity
    object: [((kind: string@$kubectl_pod_kinds "/" name: string@kubectl-names) | pod: string@kubectl-pods)]  # Pod, or TYPE/NAME of a workload
]

# Run a command in a container.
export extern "kubectl exec" [
    --container(-c): string@kubectl-containers  # Container to run in
    --stdin(-i)                                 # Pass stdin to the container
    --tty(-t)                                   # Stdin is a TTY
    --quiet(-q)                                 # Only print the output of the command
    --pod-running-timeout: string@none          # How long to wait for a running pod
    --filename(-f)*: path                       # File of the pod to run in
    --namespace(-n): string@kubectl-namespaces  # Namespace of the request
    --context: string@kubectl-contexts          # Kubeconfig context to use
    --kubeconfig: path                          # Kubeconfig file to use
    --cluster: string@kubectl-clusters          # Kubeconfig cluster to use
    --user: string@kubectl-users                # Kubeconfig user to use
    --server(-s): string@none                   # Address and port of the API server
    --token: string@none                        # Bearer token for the API server
    --as: string@none                           # Username to impersonate
    --as-group*: string@none                    # Group to impersonate (repeatable)
    --request-timeout: string@none              # Time to wait for one request, such as 30s (0: no limit)
    --insecure-skip-tls-verify                  # Do not verify the server's certificate
    --v(-v): int                                # Log verbosity
    object: [((kind: string@$kubectl_pod_kinds "/" name: string@kubectl-names) | pod: string@kubectl-pods)]  # Pod, or TYPE/NAME of a workload
    --                                          # The command follows
    ...command: string@command                  # Command to run in the container
]

# Forward local ports to a pod.
export extern "kubectl port-forward" [
    --address: list<string@[localhost 0.0.0.0 127.0.0.1 "::1"]>  # Local addresses to listen on
    --pod-running-timeout: string@none          # How long to wait for a running pod
    --namespace(-n): string@kubectl-namespaces  # Namespace of the request
    --context: string@kubectl-contexts          # Kubeconfig context to use
    --kubeconfig: path                          # Kubeconfig file to use
    --cluster: string@kubectl-clusters          # Kubeconfig cluster to use
    --user: string@kubectl-users                # Kubeconfig user to use
    --server(-s): string@none                   # Address and port of the API server
    --token: string@none                        # Bearer token for the API server
    --as: string@none                           # Username to impersonate
    --as-group*: string@none                    # Group to impersonate (repeatable)
    --request-timeout: string@none              # Time to wait for one request, such as 30s (0: no limit)
    --insecure-skip-tls-verify                  # Do not verify the server's certificate
    --v(-v): int                                # Log verbosity
    object: [((kind: string@$kubectl_pod_kinds "/" name: string@kubectl-names) | pod: string@kubectl-pods)]  # Pod, or TYPE/NAME of a service or workload
    ...ports: [((local: int)? ":" remote: string@kubectl-ports.port | string@kubectl-ports.port)]  # Ports: LOCAL:REMOTE, :REMOTE or PORT
]

# Run a proxy to the API server.
export extern "kubectl proxy" [
    --port(-p): int                                  # Port to listen on (0: any)
    --address: string@[127.0.0.1 localhost 0.0.0.0]  # Address to listen on
    --unix-socket(-u): path                          # Unix socket to listen on
    --accept-hosts: string@none                      # Regular expression of accepted hosts
    --accept-paths: string@none                      # Regular expression of accepted paths
    --reject-paths: string@none                      # Regular expression of rejected paths
    --reject-methods: string@none                    # Regular expression of rejected HTTP methods
    --api-prefix: string@none                        # Prefix of the API paths
    --disable-filter                                 # Accept every request (dangerous)
    --keepalive: string@none                         # Keep-alive period of connections
    --www(-w): directory                             # Also serve static files from this directory
    --www-prefix(-P): string@none                    # Prefix of the static file paths
    --append-server-path                             # Append the server's path to proxied requests
    --namespace(-n): string@kubectl-namespaces       # Namespace of the request
    --context: string@kubectl-contexts               # Kubeconfig context to use
    --kubeconfig: path                               # Kubeconfig file to use
    --cluster: string@kubectl-clusters               # Kubeconfig cluster to use
    --user: string@kubectl-users                     # Kubeconfig user to use
    --server(-s): string@none                        # Address and port of the API server
    --token: string@none                             # Bearer token for the API server
    --as: string@none                                # Username to impersonate
    --as-group*: string@none                         # Group to impersonate (repeatable)
    --request-timeout: string@none                   # Time to wait for one request, such as 30s (0: no limit)
    --insecure-skip-tls-verify                       # Do not verify the server's certificate
    --v(-v): int                                     # Log verbosity
]

# Copy files to and from containers.
export extern "kubectl cp" [
    --container(-c): string@none                # Container of the pod
    --no-preserve                               # Do not keep the owner and permissions in the container
    --retries: int                              # Retries on errors (negative: forever)
    --namespace(-n): string@kubectl-namespaces  # Namespace of the request
    --context: string@kubectl-contexts          # Kubeconfig context to use
    --kubeconfig: path                          # Kubeconfig file to use
    --cluster: string@kubectl-clusters          # Kubeconfig cluster to use
    --user: string@kubectl-users                # Kubeconfig user to use
    --server(-s): string@none                   # Address and port of the API server
    --token: string@none                        # Bearer token for the API server
    --as: string@none                           # Username to impersonate
    --as-group*: string@none                    # Group to impersonate (repeatable)
    --request-timeout: string@none              # Time to wait for one request, such as 30s (0: no limit)
    --insecure-skip-tls-verify                  # Do not verify the server's certificate
    --v(-v): int                                # Log verbosity
    source: kubectl-cp-path                     # Local path or [namespace/]pod:path
    destination: kubectl-cp-path                # Local path or [namespace/]pod:path
]

# Check whether an action is allowed.
export extern "kubectl auth can-i" [
    --all-namespaces(-A)                        # In any namespace
    --list                                      # List every allowed action
    --no-headers                                # With --list, do not print headers
    --quiet(-q)                                 # Only set the exit status
    --subresource: string@none                  # Subresource, such as log or scale
    --namespace(-n): string@kubectl-namespaces  # Namespace of the request
    --context: string@kubectl-contexts          # Kubeconfig context to use
    --kubeconfig: path                          # Kubeconfig file to use
    --cluster: string@kubectl-clusters          # Kubeconfig cluster to use
    --user: string@kubectl-users                # Kubeconfig user to use
    --server(-s): string@none                   # Address and port of the API server
    --token: string@none                        # Bearer token for the API server
    --as: string@none                           # Username to impersonate
    --as-group*: string@none                    # Group to impersonate (repeatable)
    --request-timeout: string@none              # Time to wait for one request, such as 30s (0: no limit)
    --insecure-skip-tls-verify                  # Do not verify the server's certificate
    --v(-v): int                                # Log verbosity
    verb?: string@$kubectl_verbs                # Verb
    resource?: [kind: string@kubectl-kinds ("/" name: string@kubectl-names)?]  # Type, or TYPE/NAME
]

# Show the attributes of the current user.
export extern "kubectl auth whoami" [
    --output(-o): kubectl-output                # Output format
    --namespace(-n): string@kubectl-namespaces  # Namespace of the request
    --context: string@kubectl-contexts          # Kubeconfig context to use
    --kubeconfig: path                          # Kubeconfig file to use
    --cluster: string@kubectl-clusters          # Kubeconfig cluster to use
    --user: string@kubectl-users                # Kubeconfig user to use
    --server(-s): string@none                   # Address and port of the API server
    --token: string@none                        # Bearer token for the API server
    --as: string@none                           # Username to impersonate
    --as-group*: string@none                    # Group to impersonate (repeatable)
    --request-timeout: string@none              # Time to wait for one request, such as 30s (0: no limit)
    --insecure-skip-tls-verify                  # Do not verify the server's certificate
    --v(-v): int                                # Log verbosity
]

# Reconcile RBAC roles and bindings from a file.
export extern "kubectl auth reconcile" [
    --filename(-f)*: path                       # File, directory or URL of the objects
    --kustomize(-k): directory                  # Kustomization directory
    --recursive(-R)                             # Process the directory of -f recursively
    --remove-extra-permissions                  # Remove permissions not in the file
    --remove-extra-subjects                     # Remove subjects not in the file
    --dry-run: string@$kubectl_dry_run          # Only show what would change
    --output(-o): kubectl-output                # Output format
    --namespace(-n): string@kubectl-namespaces  # Namespace of the request
    --context: string@kubectl-contexts          # Kubeconfig context to use
    --kubeconfig: path                          # Kubeconfig file to use
    --cluster: string@kubectl-clusters          # Kubeconfig cluster to use
    --user: string@kubectl-users                # Kubeconfig user to use
    --server(-s): string@none                   # Address and port of the API server
    --token: string@none                        # Bearer token for the API server
    --as: string@none                           # Username to impersonate
    --as-group*: string@none                    # Group to impersonate (repeatable)
    --request-timeout: string@none              # Time to wait for one request, such as 30s (0: no limit)
    --insecure-skip-tls-verify                  # Do not verify the server's certificate
    --v(-v): int                                # Log verbosity
]

# Debug a pod or node with an ephemeral or copied container.
export extern "kubectl debug" [
    --image: string@none                           # Image of the debug container
    --container(-c): string@none                   # Name of the debug container
    --target: string@kubectl-containers.container  # Container whose process namespace to share
    --profile: string@$kubectl_debug_profiles      # Security profile of the debug container
    --custom: path                                 # JSON or YAML of a partial container spec
    --copy-to: string@none                         # Debug a copy of the pod with this name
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
    --namespace(-n): string@kubectl-namespaces     # Namespace of the request
    --context: string@kubectl-contexts             # Kubeconfig context to use
    --kubeconfig: path                             # Kubeconfig file to use
    --cluster: string@kubectl-clusters             # Kubeconfig cluster to use
    --user: string@kubectl-users                   # Kubeconfig user to use
    --server(-s): string@none                      # Address and port of the API server
    --token: string@none                           # Bearer token for the API server
    --as: string@none                              # Username to impersonate
    --as-group*: string@none                       # Group to impersonate (repeatable)
    --request-timeout: string@none                 # Time to wait for one request, such as 30s (0: no limit)
    --insecure-skip-tls-verify                     # Do not verify the server's certificate
    --v(-v): int                                   # Log verbosity
    object: [((kind: string@$kubectl_pod_kinds "/" name: string@kubectl-names) | pod: string@kubectl-pods)]  # Pod, node/NAME, or TYPE/NAME of a workload
    --                                             # The command follows
    ...command: string@command                     # Command of the debug container
]

# List events.
export extern "kubectl events" [
    --all-namespaces(-A)                        # Across all namespaces
    --for: [kind: string@kubectl-kinds "/" name: string@kubectl-names]  # Only events about this object (TYPE/NAME)
    --types: list<string@[Normal Warning]>      # Only events of these types
    --watch(-w)                                 # Watch for new events
    --no-headers                                # Do not print headers
    --chunk-size: int                           # Return large lists in chunks of this size
    --output(-o): kubectl-output                # Output format
    --template: string@none                     # Template for -o go-template or jsonpath
    --namespace(-n): string@kubectl-namespaces  # Namespace of the request
    --context: string@kubectl-contexts          # Kubeconfig context to use
    --kubeconfig: path                          # Kubeconfig file to use
    --cluster: string@kubectl-clusters          # Kubeconfig cluster to use
    --user: string@kubectl-users                # Kubeconfig user to use
    --server(-s): string@none                   # Address and port of the API server
    --token: string@none                        # Bearer token for the API server
    --as: string@none                           # Username to impersonate
    --as-group*: string@none                    # Group to impersonate (repeatable)
    --request-timeout: string@none              # Time to wait for one request, such as 30s (0: no limit)
    --insecure-skip-tls-verify                  # Do not verify the server's certificate
    --v(-v): int                                # Log verbosity
]

# ------------------------------------------------------------------ advanced commands

# Show what applying a configuration would change.
export extern "kubectl diff" [
    (
        --filename(-f)*: path                   # File, directory or URL of the configuration
        | --kustomize(-k): directory            # Kustomization directory
    )
    --recursive(-R)                             # Process the directory of -f recursively
    --selector(-l): string@none                 # Label selector to filter on
    --server-side                               # Use server-side apply
    --force-conflicts                           # With --server-side, take over conflicting fields
    --field-manager: string@none                # Name of the field manager
    --prune                                     # Include objects that would be pruned
    --prune-allowlist*: string@none             # Group/version/kind eligible for --prune
    --concurrency: int                          # Objects to process in parallel
    --show-managed-fields                       # Include managed fields in the diff
    --namespace(-n): string@kubectl-namespaces  # Namespace of the request
    --context: string@kubectl-contexts          # Kubeconfig context to use
    --kubeconfig: path                          # Kubeconfig file to use
    --cluster: string@kubectl-clusters          # Kubeconfig cluster to use
    --user: string@kubectl-users                # Kubeconfig user to use
    --server(-s): string@none                   # Address and port of the API server
    --token: string@none                        # Bearer token for the API server
    --as: string@none                           # Username to impersonate
    --as-group*: string@none                    # Group to impersonate (repeatable)
    --request-timeout: string@none              # Time to wait for one request, such as 30s (0: no limit)
    --insecure-skip-tls-verify                  # Do not verify the server's certificate
    --v(-v): int                                # Log verbosity
]

# Apply a configuration to objects.
export extern "kubectl apply" [
    (
        --filename(-f)*: path                   # File, directory or URL of the configuration
        | --kustomize(-k): directory            # Kustomization directory
    )
    --recursive(-R)                             # Process the directory of -f recursively
    --selector(-l): string@none                 # Label selector to filter on
    --all                                       # With --prune, every object of the namespace
    --prune                                     # Delete objects not in the configuration
    --prune-allowlist*: string@none             # Group/version/kind eligible for --prune
    --server-side                               # Use server-side apply
    --force-conflicts                           # With --server-side, take over conflicting fields
    --field-manager: string@none                # Name of the field manager
    --overwrite[=]: bool                        # Overwrite differences from the last applied configuration (default true)
    --force                                     # Delete and re-create objects that can't be updated
    --grace-period: int                         # Seconds objects get to terminate with --force
    --cascade: string@$kubectl_cascade          # How to delete dependents
    --wait                                      # Wait for deleted objects to be gone
    --timeout: string@none                      # How long to wait for deletions
    --validate: string@$kubectl_validate        # Schema validation
    --openapi-patch[=]: bool                    # Use OpenAPI to compute patches
    --save-config                               # Save the configuration in an annotation
    --dry-run: string@$kubectl_dry_run          # Only show what would change
    --output(-o): kubectl-output                # Output format
    --template: string@none                     # Template for -o go-template or jsonpath
    --namespace(-n): string@kubectl-namespaces  # Namespace of the request
    --context: string@kubectl-contexts          # Kubeconfig context to use
    --kubeconfig: path                          # Kubeconfig file to use
    --cluster: string@kubectl-clusters          # Kubeconfig cluster to use
    --user: string@kubectl-users                # Kubeconfig user to use
    --server(-s): string@none                   # Address and port of the API server
    --token: string@none                        # Bearer token for the API server
    --as: string@none                           # Username to impersonate
    --as-group*: string@none                    # Group to impersonate (repeatable)
    --request-timeout: string@none              # Time to wait for one request, such as 30s (0: no limit)
    --insecure-skip-tls-verify                  # Do not verify the server's certificate
    --v(-v): int                                # Log verbosity
]

# Show the last applied configuration of an object.
export extern "kubectl apply view-last-applied" [
    --all                                       # Every object of the type
    --selector(-l): kubectl-selector            # Label selector to filter on
    --filename(-f)*: path                       # File, directory or URL of the objects
    --recursive(-R)                             # Process the directory of -f recursively
    --output(-o): string@[yaml json]            # Output format
    --namespace(-n): string@kubectl-namespaces  # Namespace of the request
    --context: string@kubectl-contexts          # Kubeconfig context to use
    --kubeconfig: path                          # Kubeconfig file to use
    --cluster: string@kubectl-clusters          # Kubeconfig cluster to use
    --user: string@kubectl-users                # Kubeconfig user to use
    --server(-s): string@none                   # Address and port of the API server
    --token: string@none                        # Bearer token for the API server
    --as: string@none                           # Username to impersonate
    --as-group*: string@none                    # Group to impersonate (repeatable)
    --request-timeout: string@none              # Time to wait for one request, such as 30s (0: no limit)
    --insecure-skip-tls-verify                  # Do not verify the server's certificate
    --v(-v): int                                # Log verbosity
    resource?: [kind: string@kubectl-kinds ("/" name: string@kubectl-names)?]  # Type, or TYPE/NAME
    ...names: string@kubectl-names.name         # Names of objects of that type
]

# Update fields of an object with a patch.
export extern "kubectl patch" [
    (
        --patch(-p): string@none                # The patch (JSON or YAML)
        | --patch-file: path                    # File holding the patch
    )
    --type: string@[strategic merge json]       # Kind of patch
    --subresource: string@[status scale]        # Subresource to patch
    --local                                     # Patch local files only, not the server
    --field-manager: string@none                # Name of the field manager
    --filename(-f)*: path                       # File, directory or URL of the objects
    --kustomize(-k): directory                  # Kustomization directory
    --recursive(-R)                             # Process the directory of -f recursively
    --dry-run: string@$kubectl_dry_run          # Only show what would change
    --output(-o): kubectl-output                # Output format
    --namespace(-n): string@kubectl-namespaces  # Namespace of the request
    --context: string@kubectl-contexts          # Kubeconfig context to use
    --kubeconfig: path                          # Kubeconfig file to use
    --cluster: string@kubectl-clusters          # Kubeconfig cluster to use
    --user: string@kubectl-users                # Kubeconfig user to use
    --server(-s): string@none                   # Address and port of the API server
    --token: string@none                        # Bearer token for the API server
    --as: string@none                           # Username to impersonate
    --as-group*: string@none                    # Group to impersonate (repeatable)
    --request-timeout: string@none              # Time to wait for one request, such as 30s (0: no limit)
    --insecure-skip-tls-verify                  # Do not verify the server's certificate
    --v(-v): int                                # Log verbosity
    resource?: [kind: string@kubectl-kinds ("/" name: string@kubectl-names)?]  # Type, or TYPE/NAME
    object_name?: string@kubectl-names.name     # Name of the object
]

# Replace objects with a configuration.
export extern "kubectl replace" [
    (
        --filename(-f)*: path                   # File, directory or URL of the configuration
        | --kustomize(-k): directory            # Kustomization directory
    )
    --recursive(-R)                             # Process the directory of -f recursively
    --force                                     # Delete and re-create the objects
    --grace-period: int                         # Seconds objects get to terminate with --force
    --cascade: string@$kubectl_cascade          # How to delete dependents
    --wait                                      # With --force, wait for deletions
    --timeout: string@none                      # How long to wait for deletions
    --raw: string@none                          # Raw URI to PUT to the server
    --subresource: string@[status scale]        # Subresource to replace
    --validate: string@$kubectl_validate        # Schema validation
    --save-config                               # Save the configuration in an annotation
    --field-manager: string@none                # Name of the field manager
    --dry-run: string@$kubectl_dry_run          # Only show what would change
    --output(-o): kubectl-output                # Output format
    --namespace(-n): string@kubectl-namespaces  # Namespace of the request
    --context: string@kubectl-contexts          # Kubeconfig context to use
    --kubeconfig: path                          # Kubeconfig file to use
    --cluster: string@kubectl-clusters          # Kubeconfig cluster to use
    --user: string@kubectl-users                # Kubeconfig user to use
    --server(-s): string@none                   # Address and port of the API server
    --token: string@none                        # Bearer token for the API server
    --as: string@none                           # Username to impersonate
    --as-group*: string@none                    # Group to impersonate (repeatable)
    --request-timeout: string@none              # Time to wait for one request, such as 30s (0: no limit)
    --insecure-skip-tls-verify                  # Do not verify the server's certificate
    --v(-v): int                                # Log verbosity
]

# Wait for a condition of objects.
# What `kubectl wait --for` waits for: deletion, creation, a condition or a JSONPath value.
type kubectl-wait-condition = string@[delete create]
    | ["condition=" string@[Ready Available Complete Failed Progressing Established] ("=" string@["true" "false" True False])?]
    | ["jsonpath=" kubectl-jsonpath ("=" text)?]

export extern "kubectl wait" [
    --for: kubectl-wait-condition               # Condition to wait for
    --timeout: string@none                      # How long to wait (default 30s)
    --all                                       # Every object of the type
    --all-namespaces(-A)                        # Across all namespaces
    --selector(-l): kubectl-selector            # Label selector to filter on
    --field-selector: kubectl-field-selector    # Field selector to filter on
    --local                                     # Read local files only
    --filename(-f)*: path                       # File, directory or URL of the objects
    --recursive(-R)                             # Process the directory of -f recursively
    --output(-o): kubectl-output                # Output format
    --namespace(-n): string@kubectl-namespaces  # Namespace of the request
    --context: string@kubectl-contexts          # Kubeconfig context to use
    --kubeconfig: path                          # Kubeconfig file to use
    --cluster: string@kubectl-clusters          # Kubeconfig cluster to use
    --user: string@kubectl-users                # Kubeconfig user to use
    --server(-s): string@none                   # Address and port of the API server
    --token: string@none                        # Bearer token for the API server
    --as: string@none                           # Username to impersonate
    --as-group*: string@none                    # Group to impersonate (repeatable)
    --request-timeout: string@none              # Time to wait for one request, such as 30s (0: no limit)
    --insecure-skip-tls-verify                  # Do not verify the server's certificate
    --v(-v): int                                # Log verbosity
    resource?: [kind: string@kubectl-kinds ("/" name: string@kubectl-names)?]  # Type, or TYPE/NAME
    ...names: string@kubectl-names.name         # Names of objects of that type
]

# Build a kustomization target and print the result.
export extern "kubectl kustomize" [
    --output(-o): path                          # Write to this file or directory
    --enable-helm                               # Enable the Helm chart inflator
    --helm-command: path                        # Helm binary to use
    --enable-alpha-plugins                      # Enable alpha kustomize plugins
    --load-restrictor: string@[LoadRestrictionsRootOnly LoadRestrictionsNone]  # Where files may be loaded from
    --reorder: string@[legacy none]             # How to order the output
    --namespace(-n): string@kubectl-namespaces  # Namespace of the request
    --context: string@kubectl-contexts          # Kubeconfig context to use
    --kubeconfig: path                          # Kubeconfig file to use
    --cluster: string@kubectl-clusters          # Kubeconfig cluster to use
    --user: string@kubectl-users                # Kubeconfig user to use
    --server(-s): string@none                   # Address and port of the API server
    --token: string@none                        # Bearer token for the API server
    --as: string@none                           # Username to impersonate
    --as-group*: string@none                    # Group to impersonate (repeatable)
    --request-timeout: string@none              # Time to wait for one request, such as 30s (0: no limit)
    --insecure-skip-tls-verify                  # Do not verify the server's certificate
    --v(-v): int                                # Log verbosity
    dir?: directory                             # Kustomization directory, or a URL
]

# ------------------------------------------------------------------ settings commands

# Add, change or remove labels of objects.
export extern "kubectl label" [
    --overwrite                                 # Allow changing existing labels
    --all                                       # Every object of the type
    --all-namespaces(-A)                        # Across all namespaces
    --selector(-l): kubectl-selector            # Label selector to filter on
    --field-selector: kubectl-field-selector    # Field selector to filter on
    --list                                      # List the labels
    --local                                     # Change local files only, not the server
    --resource-version: string@none             # Only change if this is the current version
    --filename(-f)*: path                       # File, directory or URL of the objects
    --kustomize(-k): directory                  # Kustomization directory
    --recursive(-R)                             # Process the directory of -f recursively
    --field-manager: string@none                # Name of the field manager
    --dry-run: string@$kubectl_dry_run          # Only show what would change
    --output(-o): kubectl-output                # Output format
    --namespace(-n): string@kubectl-namespaces  # Namespace of the request
    --context: string@kubectl-contexts          # Kubeconfig context to use
    --kubeconfig: path                          # Kubeconfig file to use
    --cluster: string@kubectl-clusters          # Kubeconfig cluster to use
    --user: string@kubectl-users                # Kubeconfig user to use
    --server(-s): string@none                   # Address and port of the API server
    --token: string@none                        # Bearer token for the API server
    --as: string@none                           # Username to impersonate
    --as-group*: string@none                    # Group to impersonate (repeatable)
    --request-timeout: string@none              # Time to wait for one request, such as 30s (0: no limit)
    --insecure-skip-tls-verify                  # Do not verify the server's certificate
    --v(-v): int                                # Log verbosity
    resource: [kind: string@kubectl-kinds ("/" name: string@kubectl-names)?]  # Type, or TYPE/NAME
    ...changes: [(key: string@kubectl-labels.key ("=" text | "-")) | name: string@kubectl-names]  # Labels to set (key=value) or remove (key-), or names
]

# Add, change or remove annotations of objects.
export extern "kubectl annotate" [
    --overwrite                                 # Allow changing existing annotations
    --all                                       # Every object of the type
    --all-namespaces(-A)                        # Across all namespaces
    --selector(-l): kubectl-selector            # Label selector to filter on
    --field-selector: kubectl-field-selector    # Field selector to filter on
    --list                                      # List the annotations
    --local                                     # Change local files only, not the server
    --resource-version: string@none             # Only change if this is the current version
    --filename(-f)*: path                       # File, directory or URL of the objects
    --kustomize(-k): directory                  # Kustomization directory
    --recursive(-R)                             # Process the directory of -f recursively
    --field-manager: string@none                # Name of the field manager
    --dry-run: string@$kubectl_dry_run          # Only show what would change
    --output(-o): kubectl-output                # Output format
    --namespace(-n): string@kubectl-namespaces  # Namespace of the request
    --context: string@kubectl-contexts          # Kubeconfig context to use
    --kubeconfig: path                          # Kubeconfig file to use
    --cluster: string@kubectl-clusters          # Kubeconfig cluster to use
    --user: string@kubectl-users                # Kubeconfig user to use
    --server(-s): string@none                   # Address and port of the API server
    --token: string@none                        # Bearer token for the API server
    --as: string@none                           # Username to impersonate
    --as-group*: string@none                    # Group to impersonate (repeatable)
    --request-timeout: string@none              # Time to wait for one request, such as 30s (0: no limit)
    --insecure-skip-tls-verify                  # Do not verify the server's certificate
    --v(-v): int                                # Log verbosity
    resource: [kind: string@kubectl-kinds ("/" name: string@kubectl-names)?]  # Type, or TYPE/NAME
    ...changes: [(text "=" text) | (text "-") | name: string@kubectl-names]  # Annotations to set (key=value) or remove (key-), or names
]

# Print a shell completion script.
export extern "kubectl completion" [
    shell: string@[bash zsh fish powershell]  # Shell to print the script for
]

# ------------------------------------------------------------------- other commands

# List the resource types the server supports.
export extern "kubectl api-resources" [
    --namespaced[=]: bool                            # Only namespaced (true) or cluster-wide (false) types
    --api-group: string@none                         # Only types of this API group
    --verbs: list<string@$kubectl_verbs>             # Only types that support these verbs
    --categories: list<string@[all api-extensions]>  # Only types in these categories
    --cached                                         # Use the cached list
    --no-headers                                     # Do not print headers
    --sort-by: string@[name kind]                    # Sort by name or kind
    --output(-o): string@[wide name]                 # Output format
    --namespace(-n): string@kubectl-namespaces       # Namespace of the request
    --context: string@kubectl-contexts               # Kubeconfig context to use
    --kubeconfig: path                               # Kubeconfig file to use
    --cluster: string@kubectl-clusters               # Kubeconfig cluster to use
    --user: string@kubectl-users                     # Kubeconfig user to use
    --server(-s): string@none                        # Address and port of the API server
    --token: string@none                             # Bearer token for the API server
    --as: string@none                                # Username to impersonate
    --as-group*: string@none                         # Group to impersonate (repeatable)
    --request-timeout: string@none                   # Time to wait for one request, such as 30s (0: no limit)
    --insecure-skip-tls-verify                       # Do not verify the server's certificate
    --v(-v): int                                     # Log verbosity
]

# List the API versions the server supports.
export extern "kubectl api-versions" [
    --namespace(-n): string@kubectl-namespaces  # Namespace of the request
    --context: string@kubectl-contexts          # Kubeconfig context to use
    --kubeconfig: path                          # Kubeconfig file to use
    --cluster: string@kubectl-clusters          # Kubeconfig cluster to use
    --user: string@kubectl-users                # Kubeconfig user to use
    --server(-s): string@none                   # Address and port of the API server
    --token: string@none                        # Bearer token for the API server
    --as: string@none                           # Username to impersonate
    --as-group*: string@none                    # Group to impersonate (repeatable)
    --request-timeout: string@none              # Time to wait for one request, such as 30s (0: no limit)
    --insecure-skip-tls-verify                  # Do not verify the server's certificate
    --v(-v): int                                # Log verbosity
]

# Show the merged kubeconfig settings.
export extern "kubectl config view" [
    --minify                                    # Only the current context
    --flatten                                   # Inline the referenced files
    --raw                                       # Show the credentials too
    --merge[=]: bool                            # Merge all kubeconfig files (default true)
    --output(-o): kubectl-output                # Output format
    --template: string@none                     # Template for -o go-template or jsonpath
    --namespace(-n): string@kubectl-namespaces  # Namespace of the request
    --context: string@kubectl-contexts          # Kubeconfig context to use
    --kubeconfig: path                          # Kubeconfig file to use
    --cluster: string@kubectl-clusters          # Kubeconfig cluster to use
    --user: string@kubectl-users                # Kubeconfig user to use
    --server(-s): string@none                   # Address and port of the API server
    --token: string@none                        # Bearer token for the API server
    --as: string@none                           # Username to impersonate
    --as-group*: string@none                    # Group to impersonate (repeatable)
    --request-timeout: string@none              # Time to wait for one request, such as 30s (0: no limit)
    --insecure-skip-tls-verify                  # Do not verify the server's certificate
    --v(-v): int                                # Log verbosity
]

# Print the current context.
export extern "kubectl config current-context" [
    --namespace(-n): string@kubectl-namespaces  # Namespace of the request
    --context: string@kubectl-contexts          # Kubeconfig context to use
    --kubeconfig: path                          # Kubeconfig file to use
    --cluster: string@kubectl-clusters          # Kubeconfig cluster to use
    --user: string@kubectl-users                # Kubeconfig user to use
    --server(-s): string@none                   # Address and port of the API server
    --token: string@none                        # Bearer token for the API server
    --as: string@none                           # Username to impersonate
    --as-group*: string@none                    # Group to impersonate (repeatable)
    --request-timeout: string@none              # Time to wait for one request, such as 30s (0: no limit)
    --insecure-skip-tls-verify                  # Do not verify the server's certificate
    --v(-v): int                                # Log verbosity
]

# Describe contexts.
export extern "kubectl config get-contexts" [
    --no-headers                                # Do not print headers
    --output(-o): string@[name]                 # Output format
    --namespace(-n): string@kubectl-namespaces  # Namespace of the request
    --context: string@kubectl-contexts          # Kubeconfig context to use
    --kubeconfig: path                          # Kubeconfig file to use
    --cluster: string@kubectl-clusters          # Kubeconfig cluster to use
    --user: string@kubectl-users                # Kubeconfig user to use
    --server(-s): string@none                   # Address and port of the API server
    --token: string@none                        # Bearer token for the API server
    --as: string@none                           # Username to impersonate
    --as-group*: string@none                    # Group to impersonate (repeatable)
    --request-timeout: string@none              # Time to wait for one request, such as 30s (0: no limit)
    --insecure-skip-tls-verify                  # Do not verify the server's certificate
    --v(-v): int                                # Log verbosity
    context?: string@kubectl-contexts           # Context to describe
]

# List the clusters.
export extern "kubectl config get-clusters" [
    --namespace(-n): string@kubectl-namespaces  # Namespace of the request
    --context: string@kubectl-contexts          # Kubeconfig context to use
    --kubeconfig: path                          # Kubeconfig file to use
    --cluster: string@kubectl-clusters          # Kubeconfig cluster to use
    --user: string@kubectl-users                # Kubeconfig user to use
    --server(-s): string@none                   # Address and port of the API server
    --token: string@none                        # Bearer token for the API server
    --as: string@none                           # Username to impersonate
    --as-group*: string@none                    # Group to impersonate (repeatable)
    --request-timeout: string@none              # Time to wait for one request, such as 30s (0: no limit)
    --insecure-skip-tls-verify                  # Do not verify the server's certificate
    --v(-v): int                                # Log verbosity
]

# List the users.
export extern "kubectl config get-users" [
    --namespace(-n): string@kubectl-namespaces  # Namespace of the request
    --context: string@kubectl-contexts          # Kubeconfig context to use
    --kubeconfig: path                          # Kubeconfig file to use
    --cluster: string@kubectl-clusters          # Kubeconfig cluster to use
    --user: string@kubectl-users                # Kubeconfig user to use
    --server(-s): string@none                   # Address and port of the API server
    --token: string@none                        # Bearer token for the API server
    --as: string@none                           # Username to impersonate
    --as-group*: string@none                    # Group to impersonate (repeatable)
    --request-timeout: string@none              # Time to wait for one request, such as 30s (0: no limit)
    --insecure-skip-tls-verify                  # Do not verify the server's certificate
    --v(-v): int                                # Log verbosity
]

# Switch the current context.
@alias [use]
export extern "kubectl config use-context" [
    --namespace(-n): string@kubectl-namespaces  # Namespace of the request
    --context: string@kubectl-contexts          # Kubeconfig context to use
    --kubeconfig: path                          # Kubeconfig file to use
    --cluster: string@kubectl-clusters          # Kubeconfig cluster to use
    --user: string@kubectl-users                # Kubeconfig user to use
    --server(-s): string@none                   # Address and port of the API server
    --token: string@none                        # Bearer token for the API server
    --as: string@none                           # Username to impersonate
    --as-group*: string@none                    # Group to impersonate (repeatable)
    --request-timeout: string@none              # Time to wait for one request, such as 30s (0: no limit)
    --insecure-skip-tls-verify                  # Do not verify the server's certificate
    --v(-v): int                                # Log verbosity
    context: string@kubectl-contexts            # Context to switch to
]

# Rename a context.
export extern "kubectl config rename-context" [
    --namespace(-n): string@kubectl-namespaces  # Namespace of the request
    --context: string@kubectl-contexts          # Kubeconfig context to use
    --kubeconfig: path                          # Kubeconfig file to use
    --cluster: string@kubectl-clusters          # Kubeconfig cluster to use
    --user: string@kubectl-users                # Kubeconfig user to use
    --server(-s): string@none                   # Address and port of the API server
    --token: string@none                        # Bearer token for the API server
    --as: string@none                           # Username to impersonate
    --as-group*: string@none                    # Group to impersonate (repeatable)
    --request-timeout: string@none              # Time to wait for one request, such as 30s (0: no limit)
    --insecure-skip-tls-verify                  # Do not verify the server's certificate
    --v(-v): int                                # Log verbosity
    context: string@kubectl-contexts            # Context to rename
    new_name: string@none                       # New name of the context
]

# Create or change a context.
export extern "kubectl config set-context" [
    --current                               # Change the current context
    --cluster: string@kubectl-clusters      # Cluster of the context
    --user: string@kubectl-users            # User of the context
    --namespace: string@kubectl-namespaces  # Namespace of the context
    --kubeconfig: path                      # Kubeconfig file to change
    context?: string@kubectl-contexts       # Context to create or change
]

# Create or change a cluster entry.
export extern "kubectl config set-cluster" [
    --server: string@none                # Address of the API server
    --certificate-authority: path        # Certificate file of the certificate authority
    --embed-certs[=]: bool               # Embed the certificate in the kubeconfig
    --insecure-skip-tls-verify[=]: bool  # Do not verify the server's certificate
    --tls-server-name: string@none       # Server name to check the certificate against
    --proxy-url: string@none             # Proxy for requests to the cluster
    --kubeconfig: path                   # Kubeconfig file to change
    cluster: string@kubectl-clusters     # Cluster to create or change
]

# Create or change a user entry.
export extern "kubectl config set-credentials" [
    --token: string@none                # Bearer token
    --username: string@none             # User name for basic authentication
    --password: string@none             # Password for basic authentication
    --client-certificate: path          # Client certificate file
    --client-key: path                  # Client key file
    --embed-certs[=]: bool              # Embed the certificate and key in the kubeconfig
    --auth-provider: string@none        # Authentication provider, such as oidc
    --auth-provider-arg*: kubectl-pair  # Argument of the authentication provider (key=value)
    --exec-command: string@none         # Command of an exec credential plugin
    --exec-api-version: string@none     # API version of the exec plugin
    --exec-arg*: string@none            # Argument of the exec plugin
    --exec-env*: kubectl-pair           # Environment variable of the exec plugin
    --kubeconfig: path                  # Kubeconfig file to change
    user: string@kubectl-users          # User to create or change
]

# Set a value in the kubeconfig.
export extern "kubectl config set" [
    --set-raw-bytes[=]: bool  # Write the value as raw bytes
    --kubeconfig: path        # Kubeconfig file to change
    property: [string@[clusters contexts users current-context preferences] ("." text)*]  # Dotted property name, such as contexts.dev.namespace
    value: string@none        # Value to set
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

# List the kubectl plugins on PATH.
export extern "kubectl plugin list" [
    --name-only  # Print only the plugin names
]

# Print the client and server versions.
export extern "kubectl version" [
    --client                                    # Only the client version
    --output(-o): string@[json yaml]            # Output format
    --namespace(-n): string@kubectl-namespaces  # Namespace of the request
    --context: string@kubectl-contexts          # Kubeconfig context to use
    --kubeconfig: path                          # Kubeconfig file to use
    --cluster: string@kubectl-clusters          # Kubeconfig cluster to use
    --user: string@kubectl-users                # Kubeconfig user to use
    --server(-s): string@none                   # Address and port of the API server
    --token: string@none                        # Bearer token for the API server
    --as: string@none                           # Username to impersonate
    --as-group*: string@none                    # Group to impersonate (repeatable)
    --request-timeout: string@none              # Time to wait for one request, such as 30s (0: no limit)
    --insecure-skip-tls-verify                  # Do not verify the server's certificate
    --v(-v): int                                # Log verbosity
]
