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
| `K_DEVOPS_REPO` | `~/development/projects/b-sharpe/devops-applications` |

| Command   | Usage | Description |
|-----------|-------|-------------|
| `kapply`  | `kapply <project>` | Apply `kustomize/<project>/overlays/local` from the devops repo — works from any directory, minikube only. Run without arguments to list available projects |
| `kall`    | `kall [-n <ns>] [-c <ctx>]` | Get all resources in namespace |
| `kpods`   | `kpods [-n <ns>] [-c <ctx>]` | List pods in namespace |
| `klogs`   | `klogs [-n <ns>] [-c <ctx>]` | Stream logs of the first pod |
| `kexec`   | `kexec [-n <ns>] [-c <ctx>] [--cmd <cmd>] [-- <command> ...]` | Exec into the first pod. Everything after `--` runs non-interactively in the pod |
| `kdelpod` | `kdelpod [-n <ns>] [-c <ctx>]` | Delete the first pod |
| `kdescribe` | `kdescribe [-n <ns>] [-c <ctx>]` | Describe the first pod |
| `kport`   | `kport [-n <ns>] [-c <ctx>] <service> <local:remote>` | Port-forward a service |
| `kdeldeploy` | `kdeldeploy [-n <ns>] [-c <ctx>] <deployment>` | Delete `deployment.apps/<deployment>` |

```bash
kexec-pitaya -- curl -s localhost:8080/actuator/env/spring.cloud.aws.s3.endpoint
```

---

## Kubernetes — Namespace Shortcuts

Pattern: `<cmd>-<service>` runs the command pre-scoped to that service's namespace.

| Service    | Namespace                        |
|------------|----------------------------------|
| `cactus`   | `cactus-local`                   |
| `securev2` | `securev2-local`                 |
| `pitaya`   | `pitaya-local`                   |
| `keycloak` | `keycloak`                       |
| `beeeye`   | `beeeye-local`                   |
| `system`   | `kube-system`                    |
| `pft`      | `payment-flow-tracker-local`     |

Available prefixes: `klogs`, `kexec`, `kdelpod`, `kdescribe`, `kall`, `kpods`, `kapply` (no `kapply-system`)

`kapply-<service>` maps to the kustomize project in the devops repo, which differs from the namespace for two services: `kapply-securev2` → `secure`, `kapply-pft` → `payment-flow-tracker`.

```bash
klogs-cactus              # stream logs from cactus-local
kexec-pft --cmd sh        # exec into pft pod with sh
kall-keycloak -c staging  # all resources in keycloak on staging context
kapply-pitaya             # kubectl apply -k kustomize/pitaya/overlays/local (from anywhere)
```

---

## Kubernetes — Port-Forward Shortcuts

Pre-configured database port-forwards.

| Command          | Local port | Namespace                     | Service                       |
|------------------|-----------|-------------------------------|-------------------------------|
| `kport-cactus`   | `5556`    | `cactus-local`                | `service/db-cactus`           |
| `kport-keycloak` | `5555`    | `keycloak`                    | `service/db-keycloak`         |
| `kport-pft`      | `5557`    | `payment-flow-tracker-local`  | `service/db-payment-flow-tracker` |

All forward to PostgreSQL (`5432`) on the remote side.

---

## Kubernetes — Deployment Delete Shortcuts

Deletes `deployment.apps/<service>` (not just a pod). Not available for Keycloak.

```bash
kdeldeploy-cactus    kdeldeploy-securev2    kdeldeploy-pitaya    kdeldeploy-beeeye    kdeldeploy-pft
```
