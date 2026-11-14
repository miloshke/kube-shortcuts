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
    echo "  ${GREEN}sail${RESET}                                          ${DIM}Run Laravel Sail (local ./sail or vendor/bin/sail)${RESET}"

    # ── Kubernetes context ──────────────────────────────────────────
    echo ""
    echo "${CYAN}${BOLD}Kubernetes — Context${RESET}"
    echo "  ${GREEN}kgctx${RESET}                                         ${DIM}List all available kube contexts${RESET}"
    echo "  ${GREEN}ksctx${RESET} ${YELLOW}<context-name>${RESET}                          ${DIM}Switch active kube context${RESET}"

    # ── Kubernetes core commands ────────────────────────────────────
    echo ""
    echo "${CYAN}${BOLD}Kubernetes — Core Commands${RESET}"
    echo "  ${DIM}Defaults:  namespace=${RESET}${YELLOW}${K_NS}${RESET}  ${DIM}context=${RESET}${YELLOW}${K_CTX}${RESET}  ${DIM}cmd=${RESET}${YELLOW}${K_CMD}${RESET}"
    echo ""
    echo "  ${GREEN}kapply${RESET} ${YELLOW}<project>${RESET}                               ${DIM}Apply kustomize/<project>/overlays/local from devops repo (minikube only; no args lists projects)${RESET}"
    echo "  ${GREEN}kall${RESET} ${YELLOW}[-n <ns>] [-c <ctx>]${RESET}                     ${DIM}Get all resources in namespace${RESET}"
    echo "  ${GREEN}kpods${RESET} ${YELLOW}[-n <ns>] [-c <ctx>]${RESET}                    ${DIM}List pods in namespace${RESET}"
    echo "  ${GREEN}klogs${RESET} ${YELLOW}[-n <ns>] [-c <ctx>]${RESET}                    ${DIM}Stream logs of the first pod in namespace${RESET}"
    echo "  ${GREEN}kexec${RESET} ${YELLOW}[-n <ns>] [-c <ctx>] [--cmd <cmd>] [-- <command> ...]${RESET}"
    echo "        ${DIM}Exec into the first pod (interactive shell by default; everything after -- runs non-interactively)${RESET}"
    echo "  ${GREEN}kdelpod${RESET} ${YELLOW}[-n <ns>] [-c <ctx>]${RESET}                  ${DIM}Delete the first pod in namespace (it gets recreated by its Deployment)${RESET}"
    echo "  ${GREEN}kdescribe${RESET} ${YELLOW}[-n <ns>] [-c <ctx>]${RESET}                ${DIM}Describe the first pod in namespace${RESET}"
    echo "  ${GREEN}kport${RESET} ${YELLOW}[-n <ns>] [-c <ctx>] <service> <local:remote>${RESET}  ${DIM}Port-forward a service${RESET}"
    echo "  ${GREEN}kdeldeploy${RESET} ${YELLOW}[-n <ns>] [-c <ctx>] <deployment>${RESET}       ${DIM}Delete deployment.apps/<deployment>${RESET}"

    # ── kapply shortcuts ─────────────────────────────────────────────
    echo ""
    echo "${CYAN}${BOLD}Kubernetes — kapply Shortcuts${RESET} ${DIM}(minikube only, no args)${RESET}"
    echo "  ${GREEN}kapply-cactus${RESET}                                 ${DIM}→ kapply cactus${RESET}"
    echo "  ${GREEN}kapply-securev2${RESET}                               ${DIM}→ kapply secure${RESET}"
    echo "  ${GREEN}kapply-pitaya${RESET}                                 ${DIM}→ kapply pitaya${RESET}"
    echo "  ${GREEN}kapply-keycloak${RESET}                               ${DIM}→ kapply keycloak${RESET}"
    echo "  ${GREEN}kapply-beeeye${RESET}                                 ${DIM}→ kapply beeeye${RESET}"
    echo "  ${GREEN}kapply-pft${RESET}                                    ${DIM}→ kapply payment-flow-tracker${RESET}"
    echo "  ${GREEN}kapply-um${RESET}                                     ${DIM}→ kapply user-management${RESET}"

    # ── Namespace-scoped shortcuts ───────────────────────────────────
    echo ""
    echo "${CYAN}${BOLD}Kubernetes — Namespace-Scoped Shortcuts${RESET}"
    echo "  ${DIM}Pattern: ${RESET}${YELLOW}<cmd>-<service> [-c <ctx>]${RESET}${DIM} → runs <cmd> pre-scoped to the service namespace${RESET}"

    echo ""
    echo "  ${DIM}Namespaces:${RESET}"
    echo "    ${YELLOW}cactus${RESET}     ${DIM}cactus-local${RESET}"
    echo "    ${YELLOW}securev2${RESET}   ${DIM}securev2-local${RESET}"
    echo "    ${YELLOW}pitaya${RESET}     ${DIM}pitaya-local${RESET}"
    echo "    ${YELLOW}keycloak${RESET}   ${DIM}keycloak${RESET}"
    echo "    ${YELLOW}beeeye${RESET}     ${DIM}beeeye-local${RESET}"
    echo "    ${YELLOW}system${RESET}     ${DIM}kube-system${RESET}"
    echo "    ${YELLOW}pft${RESET}        ${DIM}payment-flow-tracker-local${RESET}"
    echo "    ${YELLOW}um${RESET}         ${DIM}user-management-local${RESET}"

    echo ""
    echo "  ${DIM}klogs${RESET}      klogs-cactus  klogs-securev2  klogs-pitaya  klogs-keycloak  klogs-beeeye  klogs-system  klogs-pft  klogs-um"
    echo "  ${DIM}kexec${RESET}      kexec-cactus  kexec-securev2  kexec-pitaya  kexec-keycloak  kexec-beeeye  kexec-system  kexec-pft  kexec-um   ${DIM}[--cmd <cmd>] [-- <command> ...]${RESET}"
    echo "  ${DIM}kdelpod${RESET}    kdelpod-cactus  kdelpod-securev2  kdelpod-pitaya  kdelpod-keycloak  kdelpod-beeeye  kdelpod-system  kdelpod-pft  kdelpod-um"
    echo "  ${DIM}kdescribe${RESET}  kdescribe-cactus  kdescribe-securev2  kdescribe-pitaya  kdescribe-keycloak  kdescribe-beeeye  kdescribe-system  kdescribe-pft  kdescribe-um"
    echo "  ${DIM}kall${RESET}       kall-cactus  kall-securev2  kall-pitaya  kall-keycloak  kall-beeeye  kall-system  kall-pft  kall-um"
    echo "  ${DIM}kpods${RESET}      kpods-cactus  kpods-securev2  kpods-pitaya  kpods-keycloak  kpods-beeeye  kpods-system  kpods-pft  kpods-um"

    echo ""
    echo "  ${DIM}Example:${RESET}  ${YELLOW}klogs-cactus${RESET}  ${DIM}→ stream logs from cactus-local namespace${RESET}"
    echo "  ${DIM}Example:${RESET}  ${YELLOW}kexec-pft --cmd sh${RESET}  ${DIM}→ exec into pft pod with sh${RESET}"
    echo "  ${DIM}Example:${RESET}  ${YELLOW}kexec-pitaya -- curl -s localhost:8080/actuator/health${RESET}  ${DIM}→ run a command in the pod${RESET}"
    echo "  ${DIM}Example:${RESET}  ${YELLOW}kdescribe-cactus${RESET}  ${DIM}→ describe the first pod in cactus-local namespace${RESET}"
    echo "  ${DIM}Example:${RESET}  ${YELLOW}kall-keycloak -c staging${RESET}  ${DIM}→ all resources in keycloak on staging context${RESET}"

    # ── Port-forward shortcuts ────────────────────────────────────────
    echo ""
    echo "${CYAN}${BOLD}Kubernetes — Port-Forward Shortcuts${RESET} ${DIM}(no args; all forward to PostgreSQL 5432)${RESET}"
    printf "  ${GREEN}%-16s${RESET}  ${DIM}%-12s  %-28s  %s${RESET}\n" "COMMAND" "LOCAL PORT" "NAMESPACE" "SERVICE"
    printf "  ${YELLOW}%-16s${RESET}  %-12s  ${DIM}%-28s  %s${RESET}\n" "kport-cactus"   "5556 → 5432" "cactus-local"               "service/db-cactus"
    printf "  ${YELLOW}%-16s${RESET}  %-12s  ${DIM}%-28s  %s${RESET}\n" "kport-keycloak" "5555 → 5432" "keycloak"                   "service/db-keycloak"
    printf "  ${YELLOW}%-16s${RESET}  %-12s  ${DIM}%-28s  %s${RESET}\n" "kport-pft"      "5557 → 5432" "payment-flow-tracker-local" "service/db-payment-flow-tracker"
    printf "  ${YELLOW}%-16s${RESET}  %-12s  ${DIM}%-28s  %s${RESET}\n" "kport-um"       "5558 → 5432" "user-management-local"      "service/db-user-management"

    # ── Deployment-delete shortcuts ───────────────────────────────────
    echo ""
    echo "${CYAN}${BOLD}Kubernetes — Deployment Delete Shortcuts${RESET} ${DIM}(no args; not available for Keycloak)${RESET}"
    echo "  ${GREEN}kdeldeploy-cactus${RESET}      ${DIM}→ kubectl delete deployment.apps/cactus in cactus-local${RESET}"
    echo "  ${GREEN}kdeldeploy-securev2${RESET}    ${DIM}→ kubectl delete deployment.apps/securev2 in securev2-local${RESET}"
    echo "  ${GREEN}kdeldeploy-pitaya${RESET}      ${DIM}→ kubectl delete deployment.apps/pitaya in pitaya-local${RESET}"
    echo "  ${GREEN}kdeldeploy-beeeye${RESET}      ${DIM}→ kubectl delete deployment.apps/beeeye in beeeye-local${RESET}"
    echo "  ${GREEN}kdeldeploy-pft${RESET}         ${DIM}→ kubectl delete deployment.apps/payment-flow-tracker in payment-flow-tracker-local${RESET}"
    echo "  ${GREEN}kdeldeploy-um${RESET}          ${DIM}→ kubectl delete deployment.apps/user-management in user-management-local${RESET}"

    echo ""
}
