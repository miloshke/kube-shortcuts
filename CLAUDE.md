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
- All k8s functions accept `[-n <namespace>] [-c <context>]` to override defaults.

## Known Namespaces / Services

| Service    | Namespace                    |
|------------|------------------------------|
| cactus     | cactus-local                 |
| securev2   | securev2-local               |
| pitaya     | pitaya-local                 |
| keycloak   | keycloak-local               |
| beeeye     | beeeye-local                 |
| system     | kube-system                  |
| pft        | payment-flow-tracker-local (klogs/kexec/kdelete/kall/kpods) |
| pft        | payment-flow-tracker-flow (kport-pft — different namespace!) |

## Adding New Shortcuts

1. Add aliases/functions to an existing file in `shortcuts/`, or create a new `<topic>.zsh` file — it will be sourced automatically.
2. Add an entry to the appropriate section inside the `zhelp()` function in `help.zsh`.
3. Follow the existing flag-parsing pattern (`while [[ $# -gt 0 ]]; do case "$1" in ...`) for consistent UX.

## Key Commands

| Command   | Description                                      |
|-----------|--------------------------------------------------|
| `khelp`   | Print all custom aliases and functions (this!)   |
| `sail`    | Laravel Sail shortcut (local or vendor/bin)      |
| `kapply`  | Apply kustomization in current directory         |
| `kall`    | Get all resources in a namespace                 |
| `kpods`   | List pods in a namespace                         |
| `klogs`   | Stream logs of the first pod                     |
| `kexec`   | Exec into the first pod                          |
| `kdelete` | Delete the first pod                             |
| `kport`   | Port-forward a service (`<svc> <local:remote>`)  |
| `kport-cactus`   | Forward db-cactus → localhost:5556        |
| `kport-keycloak` | Forward db-keycloak → localhost:5555      |
| `kport-pft`      | Forward db-payment-flow-tracker → localhost:5557 |
