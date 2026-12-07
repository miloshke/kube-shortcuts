# -------------------------------------------------------------------
# Kubernetes Custom Short Commands
# -------------------------------------------------------------------

export K_NS="namespace"
export K_CMD="bash"
export K_CTX="minikube"
export K_DEVOPS_REPO="$HOME/development/projects/b-sharpe/devops-applications"
export K_PORT_STATE_DIR="$HOME/.cache/zsh-k8s-shortcuts/ports"

# Service config: real data in services/local.zsh (gitignored), falling
# back to the demo data in services/example.zsh if it isn't set up yet.
# Lives in its own subdirectory (not shortcuts/*.zsh) so .zshrc's glob loop
# doesn't source it a second time independently of this file.
if [[ -f "${0:h}/services/local.zsh" ]]; then
    source "${0:h}/services/local.zsh"
else
    echo "[zsh-shortcuts] No shortcuts/services/local.zsh found — using demo services from services/example.zsh. Copy it to services/local.zsh and edit it."
    source "${0:h}/services/example.zsh"
fi

# 0. Get / Set active kube context
alias kgctx='kubectl config get-contexts'
ksctx() {
    if [[ -z "$1" ]]; then
        echo "Usage: ksctx <context-name>"
        return 1
    fi
    kubectl config use-context "$1"
}

# 0b. Get / Set default namespace for this shell session
# Usage: kns <service|namespace>   (e.g. kns pft → K_NS=payment-flow-tracker-local)
kns() {
    if [[ -z "$1" ]]; then
        echo "Usage: kns <service|namespace>"
        echo "Current default namespace: $K_NS"
        return 1
    fi

    if [[ -n "${K_SERVICES[$1]}" ]]; then
        export K_NS="${K_SERVICES[$1]}"
        echo "Default namespace set to '$K_NS' (service: $1)"
    else
        export K_NS="$1"
        echo "Default namespace set to '$K_NS'"
    fi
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

# Picks a pod name out of <ctx>/<ns>, optionally filtered by a substring
# match, at the given index (0 = first). Echoes the name or returns 1
# with an error on stderr (no pods / index out of range).
# Usage: _k8s_pick_pod <ctx> <ns> <idx> <match>
_k8s_pick_pod() {
    local ctx="$1" ns="$2" idx="${3:-0}" match="$4"
    local -a pods
    pods=(${(f)"$(kubectl --context "$ctx" -n "$ns" get pods -o jsonpath='{range .items[*]}{.metadata.name}{"\n"}{end}' 2>/dev/null)"})

    if [[ -n "$match" ]]; then
        pods=(${(M)pods:#*$match*})
    fi

    if (( ${#pods[@]} == 0 )); then
        echo "No pods found in namespace '$ns' (context: $ctx)${match:+ matching '$match'}" >&2
        return 1
    fi

    if (( idx < 0 || idx >= ${#pods[@]} )); then
        echo "Pod index $idx out of range (found ${#pods[@]} pod(s) in '$ns'${match:+ matching '$match'})" >&2
        return 1
    fi

    echo "${pods[$((idx + 1))]}"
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
# Usage: kdelpod [--namespace <ns>] [--context <ctx>] [--pod <n>] [--match <pattern>]
kdelpod() {
    local ns="$K_NS" ctx="$K_CTX" podidx=0 podmatch=""
    while [[ $# -gt 0 ]]; do
        case "$1" in
            --namespace|-n) ns="$2"; shift 2 ;;
            --context|-c)   ctx="$2"; shift 2 ;;
            --pod)          podidx="$2"; shift 2 ;;
            --match)        podmatch="$2"; shift 2 ;;
            *) echo "Unknown argument: $1"; return 1 ;;
        esac
    done

    local pod
    pod=$(_k8s_pick_pod "$ctx" "$ns" "$podidx" "$podmatch") || return 1

    echo "Deleting pod '$pod' in namespace '$ns' (context: $ctx)..."
    kubectl --context "$ctx" -n "$ns" delete pod "$pod"
}

# 3. Exec Into First Pod
# Usage: kexec [--namespace <ns>] [--context <ctx>] [--cmd <cmd>] [--pod <n>] [--match <pattern>] [-- <command> [args...]]
# Without --: opens an interactive shell ($K_CMD).
# With --: runs the given command non-interactively and prints its output, e.g.
#   kexec-pitaya -- curl -s localhost:8080/actuator/env/spring.cloud.aws.s3.endpoint
# --pod/--match pick a non-first pod when a service has more than one replica.
kexec() {
    local ns="$K_NS" ctx="$K_CTX" cmd="$K_CMD" podidx=0 podmatch=""
    local -a run
    while [[ $# -gt 0 ]]; do
        case "$1" in
            --namespace|-n) ns="$2"; shift 2 ;;
            --context|-c)   ctx="$2"; shift 2 ;;
            --cmd)          cmd="$2"; shift 2 ;;
            --pod)          podidx="$2"; shift 2 ;;
            --match)        podmatch="$2"; shift 2 ;;
            --)             shift; run=("$@"); break ;;
            *) echo "Unknown argument: $1"; return 1 ;;
        esac
    done

    local pod
    pod=$(_k8s_pick_pod "$ctx" "$ns" "$podidx" "$podmatch") || return 1

    if (( ${#run[@]} > 0 )); then
        kubectl --context "$ctx" -n "$ns" exec "$pod" -- "${run[@]}"
        return $?
    fi

    echo "Connecting to '$pod' in '$ns' via '$cmd' (context: $ctx)..."
    kubectl --context "$ctx" -n "$ns" exec -it "$pod" -- "$cmd"
}

# 4. Stream Logs From First Pod
# Usage: klogs [--namespace <ns>] [--context <ctx>] [--pod <n>] [--match <pattern>] [--all]
# --pod/--match pick a non-first pod; --all tails every matching pod at once,
# each line prefixed with its pod name (best-effort: Ctrl-C stops all tailers
# via the trap below, but no further process-group management is done).
klogs() {
    local ns="$K_NS" ctx="$K_CTX" podidx=0 podmatch="" all=false
    while [[ $# -gt 0 ]]; do
        case "$1" in
            --namespace|-n) ns="$2"; shift 2 ;;
            --context|-c)   ctx="$2"; shift 2 ;;
            --pod)          podidx="$2"; shift 2 ;;
            --match)        podmatch="$2"; shift 2 ;;
            --all)          all=true; shift ;;
            *) echo "Unknown argument: $1"; return 1 ;;
        esac
    done

    if $all; then
        local -a pods
        pods=(${(f)"$(kubectl --context "$ctx" -n "$ns" get pods -o jsonpath='{range .items[*]}{.metadata.name}{"\n"}{end}' 2>/dev/null)"})
        [[ -n "$podmatch" ]] && pods=(${(M)pods:#*$podmatch*})

        if (( ${#pods[@]} == 0 )); then
            echo "No pods found in namespace '$ns' (context: $ctx)${podmatch:+ matching '$podmatch'}"
            return 1
        fi

        echo "Streaming logs for ${#pods[@]} pod(s) in '$ns' (context: $ctx)..."
        local -a pids
        local p
        for p in "${pods[@]}"; do
            kubectl --context "$ctx" -n "$ns" logs "$p" -f 2>&1 | sed "s/^/[$p] /" &
            pids+=($!)
        done
        trap 'kill $pids 2>/dev/null' INT TERM
        wait
        return
    fi

    local pod
    pod=$(_k8s_pick_pod "$ctx" "$ns" "$podidx" "$podmatch") || return 1

    echo "Streaming logs for '$pod' in '$ns' (context: $ctx)..."
    kubectl --context "$ctx" -n "$ns" logs "$pod" -f
}

# 4b. Describe First Pod
# Usage: kdescribe [--namespace <ns>] [--context <ctx>] [--pod <n>] [--match <pattern>]
kdescribe() {
    local ns="$K_NS" ctx="$K_CTX" podidx=0 podmatch=""
    while [[ $# -gt 0 ]]; do
        case "$1" in
            --namespace|-n) ns="$2"; shift 2 ;;
            --context|-c)   ctx="$2"; shift 2 ;;
            --pod)          podidx="$2"; shift 2 ;;
            --match)        podmatch="$2"; shift 2 ;;
            *) echo "Unknown argument: $1"; return 1 ;;
        esac
    done

    local pod
    pod=$(_k8s_pick_pod "$ctx" "$ns" "$podidx" "$podmatch") || return 1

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

# 7b. Managed background port-forwards, driven by K_KPORT
# Usage: kportup [service] | kportdown [service] | kportstatus
_k8s_port_is_running() {
    # Usage: _k8s_port_is_running <service>  — 0 (true) if its tracked pid is alive
    local pidfile="$K_PORT_STATE_DIR/$1.pid"
    [[ -f "$pidfile" ]] && kill -0 "$(<$pidfile)" 2>/dev/null
}

kportup() {
    local svc="$1"
    local -a svcs
    if [[ -n "$svc" ]]; then
        if [[ -z "${K_KPORT[$svc]}" ]]; then
            echo "No K_KPORT entry for '$svc'"
            return 1
        fi
        svcs=("$svc")
    else
        svcs=(${(ok)K_KPORT})
    fi

    mkdir -p "$K_PORT_STATE_DIR"

    local s ns localport remotesvc
    for s in "${svcs[@]}"; do
        if _k8s_port_is_running "$s"; then
            echo "kport-$s already running (pid $(<$K_PORT_STATE_DIR/$s.pid))"
            continue
        fi

        ns="${K_SERVICES[$s]}"
        localport="${K_KPORT[$s]%%:*}"
        remotesvc="${K_KPORT[$s]#*:}"

        echo "Starting kport-$s: service/$remotesvc in '$ns' → localhost:$localport"
        kubectl -n "$ns" port-forward "service/$remotesvc" "$localport:5432" \
            > "$K_PORT_STATE_DIR/$s.log" 2>&1 &
        echo $! > "$K_PORT_STATE_DIR/$s.pid"
    done
}

kportdown() {
    local svc="$1"
    local -a svcs
    if [[ -n "$svc" ]]; then
        svcs=("$svc")
    else
        svcs=(${(ok)K_KPORT})
    fi

    local s pidfile pid
    for s in "${svcs[@]}"; do
        pidfile="$K_PORT_STATE_DIR/$s.pid"
        if [[ ! -f "$pidfile" ]]; then
            echo "kport-$s is not running"
            continue
        fi
        pid="$(<$pidfile)"
        if kill "$pid" 2>/dev/null; then
            echo "Stopped kport-$s (pid $pid)"
        else
            echo "kport-$s was not running (stale pidfile)"
        fi
        rm -f "$pidfile"
    done
}

kportstatus() {
    local s
    for s in ${(ok)K_KPORT}; do
        if _k8s_port_is_running "$s"; then
            echo "  kport-$s   running  (pid $(<$K_PORT_STATE_DIR/$s.pid), localhost:${K_KPORT[$s]%%:*})"
        else
            echo "  kport-$s   stopped"
        fi
    done
}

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
# Generate every <cmd>-<service> shortcut from the K_SERVICES config
# (services.local.zsh / services.example.zsh, sourced above).
# -------------------------------------------------------------------

for _k8s_svc in ${(ok)K_SERVICES}; do
    _k8s_ns="${K_SERVICES[$_k8s_svc]}"

    eval "klogs-${_k8s_svc}()     { klogs     --namespace '$_k8s_ns' \"\$@\" }"
    eval "kexec-${_k8s_svc}()     { kexec     --namespace '$_k8s_ns' \"\$@\" }"
    eval "kdelpod-${_k8s_svc}()   { kdelpod   --namespace '$_k8s_ns' \"\$@\" }"
    eval "kdescribe-${_k8s_svc}() { kdescribe --namespace '$_k8s_ns' \"\$@\" }"
    eval "kall-${_k8s_svc}()      { kall      --namespace '$_k8s_ns' \"\$@\" }"
    eval "kpods-${_k8s_svc}()     { kpods     --namespace '$_k8s_ns' \"\$@\" }"

    if [[ -z "${K_KAPPLY_SKIP[(r)$_k8s_svc]}" ]]; then
        _k8s_project="${K_KAPPLY_PROJECT[$_k8s_svc]:-$_k8s_svc}"
        eval "kapply-${_k8s_svc}() { kapply '$_k8s_project' }"
    fi

    if [[ -z "${K_DEPLOY_SKIP[(r)$_k8s_svc]}" ]]; then
        _k8s_deploy="${K_DEPLOY_NAME[$_k8s_svc]:-$_k8s_svc}"
        eval "kdeldeploy-${_k8s_svc}() { kdeldeploy --namespace '$_k8s_ns' \"\$@\" '$_k8s_deploy' }"
    fi

    if [[ -n "${K_KPORT[$_k8s_svc]}" ]]; then
        _k8s_localport="${K_KPORT[$_k8s_svc]%%:*}"
        _k8s_remotesvc="${K_KPORT[$_k8s_svc]#*:}"
        eval "kport-${_k8s_svc}() { kubectl -n '$_k8s_ns' port-forward 'service/$_k8s_remotesvc' '$_k8s_localport:5432' \"\$@\" }"
    fi
done
unset _k8s_svc _k8s_ns _k8s_project _k8s_deploy _k8s_localport _k8s_remotesvc
