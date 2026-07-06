# -------------------------------------------------------------------
# Kubernetes Custom Short Commands
# -------------------------------------------------------------------

# Set your global default environment variables
export K_NS="securev2-local"
export K_CMD="bash"
export K_CTX="minikube"

# 1. Quick Apply Custom Kustomization
kapply() {
    echo "Running: kubectl apply -k ."
    kubectl apply -k .
}

# 2. Delete First Pod
kdel1() {
    local ns="${1:-$K_NS}"
    local ctx="${2:-$K_CTX}"
    
    local pod=$(kubectl --context "$ctx" -n "$ns" get pods -o jsonpath='{.items[0].metadata.name}' 2>/dev/null)
    
    if [ -z "$pod" ]; then
        echo "No pods found in namespace '$ns' (Context: $ctx)"
        return 1
    fi

    echo "Deleting pod '$pod' in namespace '$ns' (Context: $ctx)..."
    kubectl --context "$ctx" -n "$ns" delete pod "$pod"
}

# 3. Exec Into First Pod
kexec1() {
    local ns="$K_NS"
    local cmd="$K_CMD"
    local ctx="$K_CTX"

    # Handle smart positional arguments:
    # 1 arg  -> kexec1 <command>
    # 2 args -> kexec1 <namespace> <command>
    # 3 args -> kexec1 <namespace> <command> <context>
    if [ "$#" -eq 3 ]; then
        ns="$1"; cmd="$2"; ctx="$3"
    elif [ "$#" -eq 2 ]; then
        ns="$1"; cmd="$2"
    elif [ "$#" -eq 1 ]; then
        cmd="$1"
    fi

    local pod=$(kubectl --context "$ctx" -n "$ns" get pods -o jsonpath='{.items[0].metadata.name}' 2>/dev/null)
    
    if [ -z "$pod" ]; then
        echo "No pods found in namespace '$ns' (Context: $ctx)"
        return 1
    fi

    echo "Connecting to '$pod' in '$ns' via '$cmd' (Context: $ctx)..."
    kubectl --context "$ctx" -n "$ns" exec -it "$pod" -- "$cmd"
}

# 4. Stream Logs From First Pod
klogs1() {
    local ns="${1:-$K_NS}"
    local ctx="${2:-$K_CTX}"

    local pod=$(kubectl --context "$ctx" -n "$ns" get pods -o jsonpath='{.items[0].metadata.name}' 2>/dev/null)
    
    if [ -z "$pod" ]; then
        echo "No pods found in namespace '$ns' (Context: $ctx)"
        return 1
    fi

    echo "Streaming logs for '$pod' in '$ns' (Context: $ctx)..."
    kubectl --context "$ctx" --namespace "$ns" logs "$pod" -f
}
