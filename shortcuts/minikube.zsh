# -------------------------------------------------------------------
# Minikube Lifecycle Shortcuts
# -------------------------------------------------------------------

kmstart()  { minikube start "$@" }
kmstop()   { minikube stop "$@" }
kmstatus() { minikube status "$@" }
kdash()    { minikube dashboard "$@" }
ktunnel()  { minikube tunnel "$@" }

# Points the local docker CLI at minikube's daemon. Runs in the calling
# shell (not a subshell) so the eval actually takes effect.
kdockerenv() {
    eval "$(minikube docker-env)"
    echo "Docker CLI now points at minikube's daemon (eval \$(minikube docker-env) applied)"
}

# Enable a minikube addon
# Usage: kaddon <name>   (e.g. kaddon ingress)
kaddon() {
    local name="$1"
    if [[ -z "$name" ]]; then
        echo "Usage: kaddon <name>"
        return 1
    fi
    minikube addons enable "$name"
}

kaddon-ingress() { kaddon ingress }

alias kaddonlist='minikube addons list'
