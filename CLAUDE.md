# ~/.zsh — Custom Shell Shortcuts

## Purpose
Modular zsh configuration for personal CLI productivity. All files in `shortcuts/` are auto-sourced by `~/.zshrc` via a glob loop.

## Structure

```
~/.zsh/
  shortcuts/
    env.zsh      # General aliases and PATH exports (sail, helm)
    k8s.zsh      # Kubernetes helper functions and namespace shortcuts
    help.zsh     # zhelp command — lists all aliases with descriptions
```

## Conventions

- **Kubernetes functions** are prefixed with `k` (e.g. `kapply`, `klogs`, `kexec`).
- **Namespace shortcuts** follow the pattern `<cmd>-<service>` (e.g. `klogs-cactus`).
- Default k8s values are controlled by exported vars at the top of `k8s.zsh`:
  - `K_NS` — default namespace (`namespace`)
  - `K_CTX` — default context (`minikube`)
  - `K_CMD` — default exec command (`bash`)
  - `K_DEVOPS_REPO` — devops repo path (`~/development/projects/b-sharpe/devops-applications`)
- All k8s functions accept `[-n <namespace>] [-c <context>]` to override defaults, except `kapply` which is minikube-only and takes a kustomize project name.
- `kexec` runs everything after `--` non-interactively in the pod (e.g. `kexec-pitaya -- curl -s localhost:8080/actuator/health`).

## Known Namespaces / Services

| Service    | Namespace                    |
|------------|------------------------------|
| cactus     | cactus-local                 |
| securev2   | securev2-local               |
| pitaya     | pitaya-local                 |
| keycloak   | keycloak                     |
| beeeye     | beeeye-local                 |
| system     | kube-system                  |
| pft        | payment-flow-tracker-local   |
| um         | user-management-local        |

## Adding New Shortcuts

1. Add aliases/functions to an existing file in `shortcuts/`, or create a new `<topic>.zsh` file — it will be sourced automatically.
2. Add an entry to the appropriate section inside the `zhelp()` function in `help.zsh`.
3. Follow the existing flag-parsing pattern (`while [[ $# -gt 0 ]]; do case "$1" in ...`) for consistent UX.

## Key Commands

| Command   | Description                                      |
|-----------|--------------------------------------------------|
| `khelp`   | Print all custom aliases and functions (this!)   |
| `sail`    | Laravel Sail shortcut (local or vendor/bin)      |
| `kapply`  | Apply `kustomize/<project>/overlays/local` from the devops repo (works from anywhere; `kapply-securev2` → `secure`, `kapply-pft` → `payment-flow-tracker`, `kapply-um` → `user-management`) |
| `kall`    | Get all resources in a namespace                 |
| `kpods`   | List pods in a namespace                         |
| `klogs`   | Stream logs of the first pod                     |
| `kexec`   | Exec into the first pod                          |
| `kdelpod` | Delete the first pod                             |
| `kdescribe` | Describe the first pod                         |
| `kport`   | Port-forward a service (`<svc> <local:remote>`)  |
| `kdeldeploy` | Delete `deployment.apps/<deployment>` (app services only, not Keycloak; `kdeldeploy-cactus`, `kdeldeploy-securev2`, `kdeldeploy-pitaya`, `kdeldeploy-beeeye`, `kdeldeploy-pft`, `kdeldeploy-um`) |
| `kport-cactus`   | Forward db-cactus → localhost:5556        |
| `kport-keycloak` | Forward db-keycloak → localhost:5555      |
| `kport-pft`      | Forward db-payment-flow-tracker → localhost:5557 |
| `kport-um`       | Forward db-user-management → localhost:5558      |
