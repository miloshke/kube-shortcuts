# Shell Shortcuts

Modular zsh configuration for Kubernetes and general CLI productivity. All files in `shortcuts/` are auto-sourced by `.zshrc`.

## Setup

```bash
ln -sf ~/.zsh/.zshrc ~/.zshrc
cp shortcuts/services/example.zsh shortcuts/services/local.zsh   # then edit with your own services
source ~/.zshrc
```

Run `khelp` at any time to print this reference, generated from your own `services/local.zsh`, in your terminal.

---

## Kubernetes — Context

| Command | Usage | Description |
|---------|-------|-------------|
| `kgctx` | `kgctx` | List all available kube contexts |
| `ksctx` | `ksctx <context>` | Switch active kube context |
| `kns`   | `kns <service\|namespace>` | Set the default namespace (`K_NS`) for this shell session — accepts a `K_SERVICES` key or a literal namespace. No args: show the current default |
| `kaddproject` | `kaddproject` | Guided setup for a new service — prompts for alias, namespace, and optional overrides, appends them to `services/local.zsh`, then reloads the shell so every `<cmd>-<service>` shortcut is generated |

---

## Kubernetes — Core Commands

All commands accept `[-n <namespace>]` and `[-c <context>]` to override the defaults.

| Default var | Value |
|-------------|-------|
| `K_NS`  | `namespace` |
| `K_CTX` | `minikube`  |
| `K_CMD` | `bash`      |
| `K_DEVOPS_REPO` | `~/development/devops-applications` (override in `services/local.zsh`) |
| `K_PORT_STATE_DIR` | `~/.cache/zsh-k8s-shortcuts/ports` (pidfiles/logs for `kportup`/`kportdown`) |

| Command   | Usage | Description |
|-----------|-------|-------------|
| `kapply`  | `kapply <project>` | Apply `kustomize/<project>/overlays/local` from the devops repo — works from any directory, minikube only. Run without arguments to list available projects |
| `kall`    | `kall [-n <ns>] [-c <ctx>]` | Get all resources in namespace |
| `kpods`   | `kpods [-n <ns>] [-c <ctx>]` | List pods in namespace |
| `klogs`   | `klogs [-n <ns>] [-c <ctx>] [--pod <n|name>] [--match <pattern>] [--all]` | Stream logs of a pod (first by default). `--pod`/`--match` pick a non-first pod; `--all` tails every matching pod concurrently, each line prefixed with its pod name |
| `kexec`   | `kexec [-n <ns>] [-c <ctx>] [--cmd <cmd>] [--pod <n|name>] [--match <pattern>] [-- <command> ...]` | Exec into a pod (first by default; `--pod`/`--match` pick another). Everything after `--` runs non-interactively in the pod |
| `kdelpod` | `kdelpod [-n <ns>] [-c <ctx>] [--pod <n|name>] [--match <pattern>]` | Delete a pod (first by default; `--pod`/`--match` pick another) |
| `kdescribe` | `kdescribe [-n <ns>] [-c <ctx>] [--pod <n|name>] [--match <pattern>]` | Describe a pod (first by default; `--pod`/`--match` pick another) |
| `kport`   | `kport [-n <ns>] [-c <ctx>] <service> <local:remote>` | Port-forward a service (blocks the terminal) |
| `kportup` / `kportdown` | `kportup [service]` / `kportdown [service]` | Start/stop managed background port-forwards from `K_KPORT` (no args: all configured). PIDs and logs are tracked under `$K_PORT_STATE_DIR` |
| `kportstatus` | `kportstatus` | Show which managed port-forwards are currently running |
| `kdeldeploy` | `kdeldeploy [-n <ns>] [-c <ctx>] <deployment>` | Delete `deployment.apps/<deployment>` |

```bash
kexec-widgets -- curl -s localhost:8080/actuator/env/spring.cloud.aws.s3.endpoint
kexec-widgets --match canary -- curl -s localhost:8080/health   # exec into the pod matching "canary"
klogs-widgets --all                                              # tail every widgets pod at once
kportup && kportstatus                                           # start all configured DB forwards in the background
```

---

## Adding a service

Services aren't hardcoded in this repo — they live in `shortcuts/services/local.zsh`, which is gitignored so your real project/namespace names never get committed. `shortcuts/services/example.zsh` documents the schema and is used as a fallback (with demo services) if you haven't created your own file yet.

Easiest way: run `kaddproject` and answer its prompts (alias, namespace, and optional overrides) — it appends the entry to `services/local.zsh` for you and reloads the shell. Or edit the file directly:

```zsh
# shortcuts/services/local.zsh
typeset -gA K_SERVICES=(
  widgets   widgets-local
)

# Optional overrides — see services/example.zsh for the full schema:
# K_KAPPLY_PROJECT (kustomize project name, if different from the key)
# K_KAPPLY_SKIP / K_DEPLOY_SKIP (service keys to exclude from kapply-/kdeldeploy-)
# K_DEPLOY_NAME (deployment.apps/<name> override)
# K_KPORT (DB port-forward: "localPort:remoteServiceName")
```

Add a row to `K_SERVICES` and every shortcut below is generated automatically — no code changes needed.

---

## Kubernetes — Namespace Shortcuts

Pattern: `<cmd>-<service>` runs the command pre-scoped to that service's namespace, for every service defined in `K_SERVICES`.

Available prefixes: `klogs`, `kexec`, `kdelpod`, `kdescribe`, `kall`, `kpods`, `kapply` (unless the service is in `K_KAPPLY_SKIP`).

`kapply-<service>` maps to the kustomize project in the devops repo, using `K_KAPPLY_PROJECT[<service>]` if set, otherwise the service key itself.

```bash
klogs-widgets              # stream logs from widgets-local
kexec-billing --cmd sh     # exec into billing pod with sh
kall-widgets -c staging    # all resources in widgets namespace on staging context
kapply-widgets             # kubectl apply -k kustomize/widgets/overlays/local (from anywhere)
```

Run `khelp` to see the live list and namespace mapping for your own `services/local.zsh`.

---

## Kubernetes — Port-Forward Shortcuts

`kport-<service>` is generated for every service key present in `K_KPORT` (`"localPort:remoteServiceName"`), forwarding to PostgreSQL (`5432`) on the remote side. Run `khelp` for the live table.

---

## Kubernetes — Deployment Delete Shortcuts

`kdeldeploy-<service>` is generated for every service not listed in `K_DEPLOY_SKIP`, deleting `deployment.apps/<name>` (service key, or `K_DEPLOY_NAME[<service>]` if overridden). Run `khelp` for the live list.

---

## Minikube

| Command | Description |
|---------|-------------|
| `kmstart` / `kmstop` / `kmstatus` | `minikube start` / `stop` / `status` |
| `kdash` | Open the minikube dashboard |
| `ktunnel` | `minikube tunnel` (for `LoadBalancer` services) |
| `kdockerenv` | Point the local `docker` CLI at minikube's daemon (`eval $(minikube docker-env)`, applied in the calling shell) |
| `kaddon <name>` | Enable a minikube addon |
| `kaddon-ingress` | → `kaddon ingress` |
| `kaddonlist` | `minikube addons list` |

---

## General

| Command | Description |
|---------|-------------|
| `sail`  | Run Laravel Sail — uses local `./sail` if present, otherwise `vendor/bin/sail` |

---

## License

[MIT](LICENSE)
