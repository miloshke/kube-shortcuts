# Roadmap

Planned improvements for local Kubernetes/minikube development. Not yet implemented unless noted.

- [x] **Managed background port-forwards** — `kportup`/`kportdown`/`kportstatus` start/stop every `K_KPORT` entry (or just one) in the background, PID/log-tracked under `K_PORT_STATE_DIR`, instead of one blocking `kport-<service>` per terminal.
- [x] **Default namespace switcher** — `kns <service|namespace>`, parallel to `ksctx`, sets the shell-local `K_NS` default so wrapper commands don't need repeated `-n`.
- [x] **Minikube lifecycle wrappers** — `kmstart`/`kmstop`/`kmstatus`, `kdash`, `ktunnel`, `kdockerenv`, generic `kaddon <name>` (any addon, e.g. `kaddon metrics-server`) + a named `kaddon-ingress` shortcut, `kaddonlist`. In `shortcuts/minikube.zsh`.
- [x] **Multi-pod support for `klogs`/`kexec`/`kdescribe`/`kdelpod`** — `--pod <n>` (index) and `--match <pattern>` (substring) pick a non-first pod; `klogs --all` tails every matching pod concurrently, prefixed by pod name.
