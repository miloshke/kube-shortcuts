# -------------------------------------------------------------------
# General Environment & Tool Shortcuts
# -------------------------------------------------------------------

# Laravel Sail shortcut (runs local sail if present, otherwise falls back to vendor/bin)
alias sail='sh $([ -f sail ] && echo sail || echo vendor/bin/sail)'

# Add Homebrew Helm 3 to your system PATH
export PATH="/opt/homebrew/opt/helm@3/bin:$PATH"
