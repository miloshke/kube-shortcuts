# -------------------------------------------------------------------
# Example service config — copy this file to services.local.zsh and
# replace the entries with your own. services.local.zsh is gitignored,
# so your real project/namespace names never get committed.
#
# Adding a service requires editing ONLY this data, no code changes:
# k8s.zsh and help.zsh generate every <cmd>-<service> shortcut from it.
# -------------------------------------------------------------------

# Optional: override the devops repo path kapply reads kustomize overlays
# from, if it differs from k8s.zsh's default ($HOME/development/devops-applications).
# export K_DEVOPS_REPO="$HOME/development/projects/<your-org>/devops-applications"

# Required: service key -> namespace
typeset -gA K_SERVICES=(
  widgets   widgets-local
  billing   billing-local
)

# Optional: kapply kustomize project name, only when it differs from the
# service key (kapply-<service> applies kustomize/<project>/overlays/local)
typeset -gA K_KAPPLY_PROJECT=(
  billing   billing-service
)

# Optional: service keys to exclude from kapply-<service> / kdeldeploy-<service>
K_KAPPLY_SKIP=()
K_DEPLOY_SKIP=()

# Optional: deployment name override for kdeldeploy, only when it differs
# from the service key (deletes deployment.apps/<name>)
typeset -gA K_DEPLOY_NAME=()

# Optional: DB port-forwards — service -> "localPort:remoteServiceName"
# (kport-<service> forwards service/<remoteServiceName> to localhost:<localPort>)
typeset -gA K_KPORT=(
  widgets   5500:db-widgets
)
