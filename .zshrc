alias sail='sh $([ -f sail ] && echo sail || echo vendor/bin/sail)'
export PATH="/opt/homebrew/opt/helm@3/bin:$PATH"

# Load all modular scripts dynamically
if [ -d "$HOME/.zsh/shortcuts" ]; then
    for file in "$HOME/.zsh/shortcuts"/*.zsh; do
        source "$file"
    done
fi
