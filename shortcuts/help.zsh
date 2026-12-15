# -------------------------------------------------------------------
# Shell Help — list all custom aliases and functions with descriptions
# -------------------------------------------------------------------

khelp() {
    local BOLD='\033[1m'
    local CYAN='\033[0;36m'
    local GREEN='\033[0;32m'
    local YELLOW='\033[0;33m'
    local DIM='\033[2m'
    local RESET='\033[0m'

    echo ""
    echo "${BOLD}=== Custom Shell Commands & Aliases ===${RESET}"

    # ── Kubernetes context ──────────────────────────────────────────
    echo ""
    echo "${CYAN}${BOLD}Kubernetes — Context${RESET}"
    echo "  ${GREEN}kgctx${RESET}                                         ${DIM}List all available kube contexts${RESET}"
    echo "  ${GREEN}ksctx${RESET} ${YELLOW}<context-name>${RESET}                          ${DIM}Switch active kube context${RESET}"
    echo "  ${GREEN}kns${RESET} ${YELLOW}<service|namespace>${RESET}                     ${DIM}Set the default namespace for this shell (no args: show current)${RESET}"
    echo "  ${GREEN}kaddproject${RESET}                                   ${DIM}Guided setup for a new service — prompts for alias/namespace/overrides, appends to services/local.zsh, reloads${RESET}"

    # ── Kubernetes core commands ────────────────────────────────────
    echo ""
    echo "${CYAN}${BOLD}Kubernetes — Core Commands${RESET}"
    echo "  ${DIM}Defaults:  namespace=${RESET}${YELLOW}${K_NS}${RESET}  ${DIM}context=${RESET}${YELLOW}${K_CTX}${RESET}  ${DIM}cmd=${RESET}${YELLOW}${K_CMD}${RESET}"
    echo ""
    echo "  ${GREEN}kapply${RESET} ${YELLOW}<project>${RESET}                               ${DIM}Apply kustomize/<project>/overlays/local from devops repo (minikube only; no args lists projects)${RESET}"
    echo "  ${GREEN}kall${RESET} ${YELLOW}[-n <ns>] [-c <ctx>]${RESET}                     ${DIM}Get all resources in namespace${RESET}"
    echo "  ${GREEN}kpods${RESET} ${YELLOW}[-n <ns>] [-c <ctx>]${RESET}                    ${DIM}List pods in namespace${RESET}"
    echo "  ${GREEN}klogs${RESET} ${YELLOW}[-n <ns>] [-c <ctx>] [--pod <n|name>] [--match <pattern>] [--all]${RESET}"
    echo "        ${DIM}Stream logs of a pod (first by default; --all tails every matching pod, prefixed)${RESET}"
    echo "  ${GREEN}kexec${RESET} ${YELLOW}[-n <ns>] [-c <ctx>] [--cmd <cmd>] [--pod <n|name>] [--match <pattern>] [-- <command> ...]${RESET}"
    echo "        ${DIM}Exec into a pod (first by default; interactive shell unless -- runs a command non-interactively)${RESET}"
    echo "  ${GREEN}kdelpod${RESET} ${YELLOW}[-n <ns>] [-c <ctx>] [--pod <n|name>] [--match <pattern>]${RESET}        ${DIM}Delete a pod (first by default; it gets recreated by its Deployment)${RESET}"
    echo "  ${GREEN}kdescribe${RESET} ${YELLOW}[-n <ns>] [-c <ctx>] [--pod <n|name>] [--match <pattern>]${RESET}      ${DIM}Describe a pod (first by default)${RESET}"
    echo "  ${GREEN}kport${RESET} ${YELLOW}[-n <ns>] [-c <ctx>] <service> <local:remote>${RESET}  ${DIM}Port-forward a service (foreground)${RESET}"
    echo "  ${GREEN}kportup${RESET}/${GREEN}kportdown${RESET} ${YELLOW}[service]${RESET}                      ${DIM}Start/stop managed background port-forwards from K_KPORT (no args: all)${RESET}"
    echo "  ${GREEN}kportstatus${RESET}                                   ${DIM}Show which managed port-forwards are running${RESET}"
    echo "  ${GREEN}kdeldeploy${RESET} ${YELLOW}[-n <ns>] [-c <ctx>] <deployment>${RESET}       ${DIM}Delete deployment.apps/<deployment>${RESET}"

    # ── kapply shortcuts ─────────────────────────────────────────────
    echo ""
    echo "${CYAN}${BOLD}Kubernetes — kapply Shortcuts${RESET} ${DIM}(minikube only, no args)${RESET}"
    for _khelp_svc in ${(ok)K_SERVICES}; do
        if [[ -z "${K_KAPPLY_SKIP[(r)$_khelp_svc]}" ]]; then
            echo "  ${GREEN}kapply-${_khelp_svc}${RESET}  ${DIM}→ kapply ${K_KAPPLY_PROJECT[$_khelp_svc]:-$_khelp_svc}${RESET}"
        fi
    done

    # ── Namespace-scoped shortcuts ───────────────────────────────────
    echo ""
    echo "${CYAN}${BOLD}Kubernetes — Namespace-Scoped Shortcuts${RESET}"
    echo "  ${DIM}Pattern: ${RESET}${YELLOW}<cmd>-<service> [-c <ctx>]${RESET}${DIM} → runs <cmd> pre-scoped to the service namespace${RESET}"
    echo "  ${DIM}Services are defined in shortcuts/services/local.zsh (see shortcuts/services/example.zsh for the schema)${RESET}"

    echo ""
    echo "  ${DIM}Namespaces:${RESET}"
    for _khelp_svc in ${(ok)K_SERVICES}; do
        printf "    ${YELLOW}%-10s${RESET}  ${DIM}%s${RESET}\n" "$_khelp_svc" "${K_SERVICES[$_khelp_svc]}"
    done

    echo ""
    for _khelp_cmd in klogs kexec kdelpod kdescribe kall kpods; do
        printf "  ${DIM}%-10s${RESET} " "$_khelp_cmd"
        for _khelp_svc in ${(ok)K_SERVICES}; do
            printf "%s-%s  " "$_khelp_cmd" "$_khelp_svc"
        done
        echo ""
    done

    echo ""
    echo "  ${DIM}Example:${RESET}  ${YELLOW}klogs-<service>${RESET}  ${DIM}→ stream logs from that service's namespace${RESET}"
    echo "  ${DIM}Example:${RESET}  ${YELLOW}kexec-<service> --cmd sh${RESET}  ${DIM}→ exec into that service's pod with sh${RESET}"
    echo "  ${DIM}Example:${RESET}  ${YELLOW}kexec-<service> -- curl -s localhost:8080/actuator/health${RESET}  ${DIM}→ run a command in the pod${RESET}"
    echo "  ${DIM}Example:${RESET}  ${YELLOW}kdescribe-<service>${RESET}  ${DIM}→ describe the first pod in that service's namespace${RESET}"
    echo "  ${DIM}Example:${RESET}  ${YELLOW}kall-<service> -c staging${RESET}  ${DIM}→ all resources in that service's namespace on staging context${RESET}"

    # ── Port-forward shortcuts ────────────────────────────────────────
    echo ""
    echo "${CYAN}${BOLD}Kubernetes — Port-Forward Shortcuts${RESET} ${DIM}(no args; all forward to PostgreSQL 5432)${RESET}"
    printf "  ${GREEN}%-16s${RESET}  ${DIM}%-12s  %-28s  %s${RESET}\n" "COMMAND" "LOCAL PORT" "NAMESPACE" "SERVICE"
    for _khelp_svc in ${(ok)K_SERVICES}; do
        if [[ -n "${K_KPORT[$_khelp_svc]}" ]]; then
            printf "  ${YELLOW}%-16s${RESET}  %-12s  ${DIM}%-28s  %s${RESET}\n" \
                "kport-${_khelp_svc}" \
                "${K_KPORT[$_khelp_svc]%%:*} → 5432" \
                "${K_SERVICES[$_khelp_svc]}" \
                "service/${K_KPORT[$_khelp_svc]#*:}"
        fi
    done

    # ── Deployment-delete shortcuts ───────────────────────────────────
    echo ""
    echo "${CYAN}${BOLD}Kubernetes — Deployment Delete Shortcuts${RESET} ${DIM}(no args)${RESET}"
    for _khelp_svc in ${(ok)K_SERVICES}; do
        if [[ -z "${K_DEPLOY_SKIP[(r)$_khelp_svc]}" ]]; then
            echo "  ${GREEN}kdeldeploy-${_khelp_svc}${RESET}  ${DIM}→ kubectl delete deployment.apps/${K_DEPLOY_NAME[$_khelp_svc]:-$_khelp_svc} in ${K_SERVICES[$_khelp_svc]}${RESET}"
        fi
    done

    # ── Minikube lifecycle ───────────────────────────────────────────
    echo ""
    echo "${CYAN}${BOLD}Minikube${RESET}"
    echo "  ${GREEN}kmstart${RESET} / ${GREEN}kmstop${RESET} / ${GREEN}kmstatus${RESET}                   ${DIM}minikube start / stop / status${RESET}"
    echo "  ${GREEN}kdash${RESET}                                         ${DIM}Open the minikube dashboard${RESET}"
    echo "  ${GREEN}ktunnel${RESET}                                       ${DIM}minikube tunnel (LoadBalancer services)${RESET}"
    echo "  ${GREEN}kdockerenv${RESET}                                    ${DIM}Point the local docker CLI at minikube's daemon${RESET}"
    echo "  ${GREEN}kaddon${RESET} ${YELLOW}<name>${RESET}                                  ${DIM}Enable a minikube addon${RESET}"
    echo "  ${GREEN}kaddon-ingress${RESET}                                ${DIM}→ kaddon ingress${RESET}"
    echo "  ${GREEN}kaddonlist${RESET}                                    ${DIM}List available/enabled addons${RESET}"

    # ── General ──────────────────────────────────────────────────────
    echo ""
    echo "${CYAN}${BOLD}General / Environment${RESET}"
    echo "  ${GREEN}sail${RESET}                                          ${DIM}Run Laravel Sail (local ./sail or vendor/bin/sail)${RESET}"

    echo ""
    unset _khelp_svc _khelp_cmd
}
