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

    # ── General ──────────────────────────────────────────────────────
    echo ""
    echo "${CYAN}${BOLD}General / Environment${RESET}"
    echo "  ${GREEN}sail${RESET}                             ${DIM}Run Laravel Sail (local ./sail or vendor/bin/sail)${RESET}"

    # ── Kubernetes core commands ──────────────────────────────────────
    echo ""
    echo "${CYAN}${BOLD}Kubernetes — Context${RESET}"
    echo "  ${GREEN}kgctx${RESET}                            List all available kube contexts"
    echo "  ${GREEN}ksctx${RESET}   ${DIM}<context-name>${RESET}           Switch active kube context"

    echo ""
    echo "${CYAN}${BOLD}Kubernetes — Core Commands${RESET}"
    echo "  ${DIM}All accept ${RESET}${YELLOW}[-n <namespace>] [-c <context>]${RESET}${DIM} to override defaults${RESET}"
    echo "  ${DIM}Defaults:  namespace=${RESET}${YELLOW}${K_NS}${RESET}  ${DIM}context=${RESET}${YELLOW}${K_CTX}${RESET}  ${DIM}cmd=${RESET}${YELLOW}${K_CMD}${RESET}"
    echo ""
    echo "  ${GREEN}kapply${RESET}  ${DIM}[-c <ctx>]${RESET}               Apply kustomization in current directory"
    echo "  ${GREEN}kall${RESET}    ${DIM}[-n <ns>] [-c <ctx>]${RESET}     Get all resources in namespace"
    echo "  ${GREEN}kpods${RESET}   ${DIM}[-n <ns>] [-c <ctx>]${RESET}     List pods in namespace"
    echo "  ${GREEN}klogs${RESET}   ${DIM}[-n <ns>] [-c <ctx>]${RESET}     Stream logs of the first pod in namespace"
    echo "  ${GREEN}kexec${RESET}   ${DIM}[-n <ns>] [-c <ctx>] [--cmd]${RESET}  Exec into the first pod in namespace"
    echo "  ${GREEN}kdelete${RESET} ${DIM}[-n <ns>] [-c <ctx>]${RESET}     Delete the first pod in namespace"
    echo "  ${GREEN}kport${RESET}   ${DIM}[-n <ns>] [-c <ctx>] <svc> <local:remote>${RESET}  Port-forward a service"

    # ── Port-forward shortcuts ────────────────────────────────────────
    echo ""
    echo "${CYAN}${BOLD}Kubernetes — Port-Forward Shortcuts${RESET}"
    printf "  ${GREEN}%-18s${RESET}  ${DIM}%-12s  %-42s  %s${RESET}\n" "COMMAND" "LOCAL PORT" "NAMESPACE" "SERVICE"
    printf "  ${YELLOW}%-18s${RESET}  %-12s  ${DIM}%-42s  %s${RESET}\n" "kport-cactus"   "5556 → 5432" "cactus-local"                 "service/db-cactus"
    printf "  ${YELLOW}%-18s${RESET}  %-12s  ${DIM}%-42s  %s${RESET}\n" "kport-keycloak" "5555 → 5432" "keycloak-local"               "service/db-keycloak"
    printf "  ${YELLOW}%-18s${RESET}  %-12s  ${DIM}%-42s  %s${RESET}\n" "kport-pft"      "5557 → 5432" "payment-flow-tracker-flow"    "service/db-payment-flow-tracker"

    # ── Namespace shortcuts ───────────────────────────────────────────
    echo ""
    echo "${CYAN}${BOLD}Kubernetes — Namespace Shortcuts${RESET}"
    echo "  ${DIM}Pattern: ${RESET}${YELLOW}<cmd>-<service>${RESET}${DIM} → runs <cmd> scoped to the service namespace${RESET}"
    echo ""

    local services=("cactus" "securev2" "pitaya" "keycloak" "beeeye" "system" "pft")
    local namespaces=("cactus-local" "securev2-local" "pitaya-local" "keycloak-local" "beeeye-local" "kube-system" "payment-flow-tracker-local")
    local cmds=("klogs" "kexec" "kdelete" "kall" "kpods")

    printf "  ${GREEN}%-14s${RESET}  %s\n" "SERVICE" "NAMESPACE"
    for i in "${!services[@]}"; do
        printf "  ${YELLOW}%-14s${RESET}  ${DIM}%s${RESET}\n" "${services[$i]}" "${namespaces[$i]}"
    done

    echo ""
    echo "  ${DIM}Available prefixes for each service:${RESET} ${GREEN}klogs  kexec  kdelete  kall  kpods${RESET}"
    echo "  ${DIM}Example:${RESET}  ${YELLOW}klogs-cactus${RESET}  ${DIM}→ stream logs from cactus-local namespace${RESET}"
    echo "  ${DIM}Example:${RESET}  ${YELLOW}kexec-pft --cmd sh${RESET}  ${DIM}→ exec into pft pod with sh${RESET}"

    echo ""
}
