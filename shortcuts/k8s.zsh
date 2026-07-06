# -------------------------------------------------------------------
# Kubernetes Custom Short Commands
# -------------------------------------------------------------------

export K_NS="namespace"
export K_CMD="bash"
export K_CTX="minikube"

_k8s_parse_args() {
    # Sets ns, ctx, cmd in caller's scope via nameref or fallback
    # Usage: call before using $ns $ctx $cmd in each function
    ns="$K_NS"
    ctx="$K_CTX"
    cmd="$K_CMD"
    while [[ $# -gt 0 ]]; do
        case "$1" in
            --namespace|-n) ns="$2"; shift 2 ;;
            --context|-c)   ctx="$2"; shift 2 ;;
            --cmd)          cmd="$2"; shift 2 ;;
            *) echo "Unknown argument: $1"; return 1 ;;
        esac
    done
}

# 1. Quick Apply Custom Kustomization
kapply() {
    local ctx="$K_CTX"
    while [[ $# -gt 0 ]]; do
        case "$1" in
            --context|-c) ctx="$2"; shift 2 ;;
            *) echo "Unknown argument: $1"; return 1 ;;
        esac
    done
    echo "Running: kubectl --context $ctx apply -k ."
    kubectl --context "$ctx" apply -k .
}

# 2. Delete First Pod
# Usage: kdelete [--namespace <ns>] [--context <ctx>]
kdelete() {
    local ns="$K_NS" ctx="$K_CTX"
    while [[ $# -gt 0 ]]; do
        case "$1" in
            --namespace|-n) ns="$2"; shift 2 ;;
            --context|-c)   ctx="$2"; shift 2 ;;
            *) echo "Unknown argument: $1"; return 1 ;;
        esac
    done

    local pod
    pod=$(kubectl --context "$ctx" -n "$ns" get pods -o jsonpath='{.items[0].metadata.name}' 2>/dev/null)

    if [[ -z "$pod" ]]; then
        echo "No pods found in namespace '$ns' (context: $ctx)"
        return 1
    fi

    echo "Deleting pod '$pod' in namespace '$ns' (context: $ctx)..."
    kubectl --context "$ctx" -n "$ns" delete pod "$pod"
}

# 3. Exec Into First Pod
# Usage: kexec [--namespace <ns>] [--context <ctx>] [--cmd <cmd>]
kexec() {
    local ns="$K_NS" ctx="$K_CTX" cmd="$K_CMD"
    while [[ $# -gt 0 ]]; do
        case "$1" in
            --namespace|-n) ns="$2"; shift 2 ;;
            --context|-c)   ctx="$2"; shift 2 ;;
            --cmd)          cmd="$2"; shift 2 ;;
            *) echo "Unknown argument: $1"; return 1 ;;
        esac
    done

    local pod
    pod=$(kubectl --context "$ctx" -n "$ns" get pods -o jsonpath='{.items[0].metadata.name}' 2>/dev/null)

    if [[ -z "$pod" ]]; then
        echo "No pods found in namespace '$ns' (context: $ctx)"
        return 1
    fi

    echo "Connecting to '$pod' in '$ns' via '$cmd' (context: $ctx)..."
    kubectl --context "$ctx" -n "$ns" exec -it "$pod" -- "$cmd"
}

# 4. Stream Logs From First Pod
# Usage: klogs [--namespace <ns>] [--context <ctx>]
klogs() {
    local ns="$K_NS" ctx="$K_CTX"
    while [[ $# -gt 0 ]]; do
        case "$1" in
            --namespace|-n) ns="$2"; shift 2 ;;
            --context|-c)   ctx="$2"; shift 2 ;;
            *) echo "Unknown argument: $1"; return 1 ;;
        esac
    done

    local pod
    pod=$(kubectl --context "$ctx" -n "$ns" get pods -o jsonpath='{.items[0].metadata.name}' 2>/dev/null)

    if [[ -z "$pod" ]]; then
        echo "No pods found in namespace '$ns' (context: $ctx)"
        return 1
    fi

    echo "Streaming logs for '$pod' in '$ns' (context: $ctx)..."
    kubectl --context "$ctx" -n "$ns" logs "$pod" -f
}

# 5. Get All Resources in Namespace
# Usage: kall [--namespace <ns>] [--context <ctx>]
kall() {
    local ns="$K_NS" ctx="$K_CTX"
    while [[ $# -gt 0 ]]; do
        case "$1" in
            --namespace|-n) ns="$2"; shift 2 ;;
            --context|-c)   ctx="$2"; shift 2 ;;
            *) echo "Unknown argument: $1"; return 1 ;;
        esac
    done
    kubectl --context "$ctx" -n "$ns" get all
}

# 6. Get Pods in Namespace
# Usage: kpods [--namespace <ns>] [--context <ctx>]
kpods() {
    local ns="$K_NS" ctx="$K_CTX"
    while [[ $# -gt 0 ]]; do
        case "$1" in
            --namespace|-n) ns="$2"; shift 2 ;;
            --context|-c)   ctx="$2"; shift 2 ;;
            *) echo "Unknown argument: $1"; return 1 ;;
        esac
    done
    kubectl --context "$ctx" -n "$ns" get pods
}

# -------------------------------------------------------------------
# Namespace-scoped aliases (default namespace pre-set)
# All accept [--context <ctx>] to override the default minikube context
# -------------------------------------------------------------------

klogs-cactus()    { klogs    --namespace cactus-local               "$@" }
klogs-securev2()  { klogs    --namespace securev2-local             "$@" }
klogs-pitaya()    { klogs    --namespace pitaya-local               "$@" }
klogs-keycloak()  { klogs    --namespace keycloak-local             "$@" }
klogs-beeeye()    { klogs    --namespace beeeye-local               "$@" }
klogs-system()      { klogs    --namespace kube-system                "$@" }
klogs-pft()       { klogs    --namespace payment-flow-tracker-local "$@" }

kexec-cactus()    { kexec    --namespace cactus-local               "$@" }
kexec-securev2()  { kexec    --namespace securev2-local             "$@" }
kexec-pitaya()    { kexec    --namespace pitaya-local               "$@" }
kexec-keycloak()  { kexec    --namespace keycloak-local             "$@" }
kexec-beeeye()    { kexec    --namespace beeeye-local               "$@" }
kexec-system()      { kexec    --namespace kube-system                "$@" }
kexec-pft()       { kexec    --namespace payment-flow-tracker-local "$@" }

kdelete-cactus()   { kdelete --namespace cactus-local               "$@" }
kdelete-securev2() { kdelete --namespace securev2-local             "$@" }
kdelete-pitaya()   { kdelete --namespace pitaya-local               "$@" }
kdelete-keycloak() { kdelete --namespace keycloak-local             "$@" }
kdelete-beeeye()   { kdelete --namespace beeeye-local               "$@" }
kdelete-system()     { kdelete --namespace kube-system                "$@" }
kdelete-pft()      { kdelete --namespace payment-flow-tracker-local "$@" }

kall-cactus()    { kall   --namespace cactus-local               "$@" }
kall-securev2()  { kall   --namespace securev2-local             "$@" }
kall-pitaya()    { kall   --namespace pitaya-local               "$@" }
kall-keycloak()  { kall   --namespace keycloak-local             "$@" }
kall-beeeye()    { kall   --namespace beeeye-local               "$@" }
kall-system()      { kall   --namespace kube-system                "$@" }
kall-pft()       { kall   --namespace payment-flow-tracker-local "$@" }

kpods-cactus()    { kpods --namespace cactus-local               "$@" }
kpods-securev2()  { kpods --namespace securev2-local             "$@" }
kpods-pitaya()    { kpods --namespace pitaya-local               "$@" }
kpods-keycloak()  { kpods --namespace keycloak-local             "$@" }
kpods-beeeye()    { kpods --namespace beeeye-local               "$@" }
kpods-system()      { kpods --namespace kube-system                "$@" }
kpods-pft()       { kpods --namespace payment-flow-tracker-local "$@" }
