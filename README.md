# Shell Shortcuts

Modular zsh configuration for Kubernetes and general CLI productivity. All files in `shortcuts/` are auto-sourced by `.zshrc`.

## Setup

```bash
ln -sf ~/.zsh/.zshrc ~/.zshrc
source ~/.zshrc
```

Run `khelp` at any time to print this reference in your terminal.

---

## General

| Command | Description |
|---------|-------------|
| `sail`  | Run Laravel Sail — uses local `./sail` if present, otherwise `vendor/bin/sail` |

---

## Kubernetes — Context

| Command | Usage | Description |
|---------|-------|-------------|
| `kgctx` | `kgctx` | List all available kube contexts |
| `ksctx` | `ksctx <context>` | Switch active kube context |

---

## Kubernetes — Core Commands

All commands accept `[-n <namespace>]` and `[-c <context>]` to override the defaults.

| Default var | Value |
|-------------|-------|
| `K_NS`  | `namespace` |
| `K_CTX` | `minikube`  |
| `K_CMD` | `bash`      |

| Command   | Usage | Description |
|-----------|-------|-------------|
| `kapply`  | `kapply [-c <ctx>]` | Apply kustomization in current directory |
| `kall`    | `kall [-n <ns>] [-c <ctx>]` | Get all resources in namespace |
| `kpods`   | `kpods [-n <ns>] [-c <ctx>]` | List pods in namespace |
| `klogs`   | `klogs [-n <ns>] [-c <ctx>]` | Stream logs of the first pod |
| `kexec`   | `kexec [-n <ns>] [-c <ctx>] [--cmd <cmd>]` | Exec into the first pod |
| `kdelete` | `kdelete [-n <ns>] [-c <ctx>]` | Delete the first pod |
| `kport`   | `kport [-n <ns>] [-c <ctx>] <service> <local:remote>` | Port-forward a service |

---

## Kubernetes — Namespace Shortcuts

Pattern: `<cmd>-<service>` runs the command pre-scoped to that service's namespace.

| Service    | Namespace                        |
|------------|----------------------------------|
| `cactus`   | `cactus-local`                   |
| `securev2` | `securev2-local`                 |
| `pitaya`   | `pitaya-local`                   |
| `keycloak` | `keycloak-local`                 |
| `beeeye`   | `beeeye-local`                   |
| `system`   | `kube-system`                    |
| `pft`      | `payment-flow-tracker-local`     |

Available prefixes: `klogs`, `kexec`, `kdelete`, `kall`, `kpods`

```bash
klogs-cactus              # stream logs from cactus-local
kexec-pft --cmd sh        # exec into pft pod with sh
kall-keycloak -c staging  # all resources in keycloak-local on staging context
```

---

## Kubernetes — Port-Forward Shortcuts

Pre-configured database port-forwards.

| Command          | Local port | Namespace                     | Service                       |
|------------------|-----------|-------------------------------|-------------------------------|
| `kport-cactus`   | `5556`    | `cactus-local`                | `service/db-cactus`           |
| `kport-keycloak` | `5555`    | `keycloak-local`              | `service/db-keycloak`         |
| `kport-pft`      | `5557`    | `payment-flow-tracker-flow`   | `service/db-payment-flow-tracker` |

All forward to PostgreSQL (`5432`) on the remote side.
