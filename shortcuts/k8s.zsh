# -------------------------------------------------------------------
# Kubernetes Custom Short Commands
# -------------------------------------------------------------------

export K_NS="namespace"
export K_CMD="bash"
export K_CTX="minikube"
export K_DEVOPS_REPO="$HOME/development/projects/b-sharpe/devops-applications"

# 0. Get / Set active kube context
alias kgctx='kubectl config get-contexts'
ksctx() {
    if [[ -z "$1" ]]; then
        echo "Usage: ksctx <context-name>"
        return 1
    fi
    kubectl config use-context "$1"
}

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

# 1. Apply a project's local kustomize overlay from the devops repo
# Works from any directory; minikube context only.
# Usage: kapply <project>   (e.g. kapply pitaya → kustomize/pitaya/overlays/local)
kapply() {
    local project="$1"
    if [[ -z "$project" ]]; then
        echo "Usage: kapply <project>"
        echo "Available projects:"
        for d in "$K_DEVOPS_REPO"/kustomize/*/overlays/local(N/); do
            echo "  ${d:h:h:t}"
        done
        return 1
    fi

    local overlay="$K_DEVOPS_REPO/kustomize/$project/overlays/local"
    if [[ ! -d "$overlay" ]]; then
        echo "No local overlay for '$project': $overlay"
        return 1
    fi

    echo "Running: kubectl --context minikube apply -k kustomize/$project/overlays/local"
    kubectl --context minikube apply -k "$overlay"
}

# 2. Delete First Pod
# Usage: kdelpod [--namespace <ns>] [--context <ctx>]
kdelpod() {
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
# Usage: kexec [--namespace <ns>] [--context <ctx>] [--cmd <cmd>] [-- <command> [args...]]
# Without --: opens an interactive shell ($K_CMD).
# With --: runs the given command non-interactively and prints its output, e.g.
#   kexec-pitaya -- curl -s localhost:8080/actuator/env/spring.cloud.aws.s3.endpoint
kexec() {
    local ns="$K_NS" ctx="$K_CTX" cmd="$K_CMD"
    local -a run
    while [[ $# -gt 0 ]]; do
        case "$1" in
            --namespace|-n) ns="$2"; shift 2 ;;
            --context|-c)   ctx="$2"; shift 2 ;;
            --cmd)          cmd="$2"; shift 2 ;;
            --)             shift; run=("$@"); break ;;
            *) echo "Unknown argument: $1"; return 1 ;;
        esac
    done

    local pod
    pod=$(kubectl --context "$ctx" -n "$ns" get pods -o jsonpath='{.items[0].metadata.name}' 2>/dev/null)

    if [[ -z "$pod" ]]; then
        echo "No pods found in namespace '$ns' (context: $ctx)"
        return 1
    fi

    if (( ${#run[@]} > 0 )); then
        kubectl --context "$ctx" -n "$ns" exec "$pod" -- "${run[@]}"
        return $?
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

# 4b. Describe First Pod
# Usage: kdescribe [--namespace <ns>] [--context <ctx>]
kdescribe() {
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

    echo "Describing '$pod' in '$ns' (context: $ctx)..."
    kubectl --context "$ctx" -n "$ns" describe pod "$pod"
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

kapply-cactus()   { kapply cactus }
kapply-securev2() { kapply secure }
kapply-pitaya()   { kapply pitaya }
kapply-keycloak() { kapply keycloak }
kapply-beeeye()   { kapply beeeye }
kapply-pft()      { kapply payment-flow-tracker }
kapply-um()       { kapply user-management }

klogs-cactus()    { klogs    --namespace cactus-local               "$@" }
klogs-securev2()  { klogs    --namespace securev2-local             "$@" }
klogs-pitaya()    { klogs    --namespace pitaya-local               "$@" }
klogs-keycloak()  { klogs    --namespace keycloak                   "$@" }
klogs-beeeye()    { klogs    --namespace beeeye-local               "$@" }
klogs-system()      { klogs    --namespace kube-system                "$@" }
klogs-pft()       { klogs    --namespace payment-flow-tracker-local "$@" }
klogs-um()        { klogs    --namespace user-management-local      "$@" }

kexec-cactus()    { kexec    --namespace cactus-local               "$@" }
kexec-securev2()  { kexec    --namespace securev2-local             "$@" }
kexec-pitaya()    { kexec    --namespace pitaya-local               "$@" }
kexec-keycloak()  { kexec    --namespace keycloak                   "$@" }
kexec-beeeye()    { kexec    --namespace beeeye-local               "$@" }
kexec-system()      { kexec    --namespace kube-system                "$@" }
kexec-pft()       { kexec    --namespace payment-flow-tracker-local "$@" }
kexec-um()        { kexec    --namespace user-management-local      "$@" }

kdelpod-cactus()   { kdelpod --namespace cactus-local               "$@" }
kdelpod-securev2() { kdelpod --namespace securev2-local             "$@" }
kdelpod-pitaya()   { kdelpod --namespace pitaya-local               "$@" }
kdelpod-keycloak() { kdelpod --namespace keycloak                   "$@" }
kdelpod-beeeye()   { kdelpod --namespace beeeye-local               "$@" }
kdelpod-system()     { kdelpod --namespace kube-system                "$@" }
kdelpod-pft()      { kdelpod --namespace payment-flow-tracker-local "$@" }
kdelpod-um()       { kdelpod --namespace user-management-local      "$@" }

kdescribe-cactus()    { kdescribe --namespace cactus-local               "$@" }
kdescribe-securev2()  { kdescribe --namespace securev2-local             "$@" }
kdescribe-pitaya()    { kdescribe --namespace pitaya-local               "$@" }
kdescribe-keycloak()  { kdescribe --namespace keycloak                   "$@" }
kdescribe-beeeye()    { kdescribe --namespace beeeye-local               "$@" }
kdescribe-system()      { kdescribe --namespace kube-system                "$@" }
kdescribe-pft()       { kdescribe --namespace payment-flow-tracker-local "$@" }
kdescribe-um()        { kdescribe --namespace user-management-local      "$@" }

kall-cactus()    { kall   --namespace cactus-local               "$@" }
kall-securev2()  { kall   --namespace securev2-local             "$@" }
kall-pitaya()    { kall   --namespace pitaya-local               "$@" }
kall-keycloak()  { kall   --namespace keycloak                   "$@" }
kall-beeeye()    { kall   --namespace beeeye-local               "$@" }
kall-system()      { kall   --namespace kube-system                "$@" }
kall-pft()       { kall   --namespace payment-flow-tracker-local "$@" }
kall-um()        { kall   --namespace user-management-local      "$@" }

kpods-cactus()    { kpods --namespace cactus-local               "$@" }
kpods-securev2()  { kpods --namespace securev2-local             "$@" }
kpods-pitaya()    { kpods --namespace pitaya-local               "$@" }
kpods-keycloak()  { kpods --namespace keycloak                   "$@" }
kpods-beeeye()    { kpods --namespace beeeye-local               "$@" }
kpods-system()      { kpods --namespace kube-system                "$@" }
kpods-pft()       { kpods --namespace payment-flow-tracker-local "$@" }
kpods-um()        { kpods --namespace user-management-local      "$@" }

# 7. Port-Forward a Service
# Usage: kport [-n <ns>] [-c <ctx>] <service> <local_port:remote_port>
kport() {
    local ns="$K_NS" ctx="$K_CTX"
    while [[ $# -gt 0 ]]; do
        case "$1" in
            --namespace|-n) ns="$2"; shift 2 ;;
            --context|-c)   ctx="$2"; shift 2 ;;
            *) break ;;
        esac
    done

    local service="$1" ports="$2"
    if [[ -z "$service" || -z "$ports" ]]; then
        echo "Usage: kport [-n <namespace>] [-c <context>] <service> <local_port:remote_port>"
        return 1
    fi

    echo "Port-forwarding service/$service ($ports) in '$ns' (context: $ctx)..."
    kubectl --context "$ctx" -n "$ns" port-forward "service/$service" "$ports"
}

# -------------------------------------------------------------------
# Port-forward shortcuts — hardcoded service + port per DB
# -------------------------------------------------------------------

kport-cactus()    { kubectl -n cactus-local                  port-forward service/db-cactus                5556:5432 "$@" }
kport-keycloak()  { kubectl -n keycloak                      port-forward service/db-keycloak              5555:5432 "$@" }
kport-pft()       { kubectl -n payment-flow-tracker-local    port-forward service/db-payment-flow-tracker  5557:5432 "$@" }
kport-um()        { kubectl -n user-management-local         port-forward service/db-user-management       5558:5432 "$@" }

# 8. Delete Deployment (deployment.apps/<name>) — app services only, not Keycloak
# Usage: kdeldeploy [--namespace <ns>] [--context <ctx>] <deployment>
kdeldeploy() {
    local ns="$K_NS" ctx="$K_CTX"
    while [[ $# -gt 0 ]]; do
        case "$1" in
            --namespace|-n) ns="$2"; shift 2 ;;
            --context|-c)   ctx="$2"; shift 2 ;;
            *) break ;;
        esac
    done

    local deployment="$1"
    if [[ -z "$deployment" ]]; then
        echo "Usage: kdeldeploy [-n <namespace>] [-c <context>] <deployment>"
        return 1
    fi

    echo "Deleting deployment.apps/$deployment in '$ns' (context: $ctx)..."
    kubectl --context "$ctx" -n "$ns" delete "deployment.apps/$deployment"
}

# -------------------------------------------------------------------
# Deployment-delete shortcuts — app services only, not Keycloak
# -------------------------------------------------------------------

kdeldeploy-cactus()   { kdeldeploy --namespace cactus-local               "$@" cactus }
kdeldeploy-securev2() { kdeldeploy --namespace securev2-local             "$@" securev2 }
kdeldeploy-pitaya()   { kdeldeploy --namespace pitaya-local               "$@" pitaya }
kdeldeploy-beeeye()   { kdeldeploy --namespace beeeye-local               "$@" beeeye }
kdeldeploy-pft()      { kdeldeploy --namespace payment-flow-tracker-local "$@" payment-flow-tracker }
kdeldeploy-um()       { kdeldeploy --namespace user-management-local      "$@" user-management }
