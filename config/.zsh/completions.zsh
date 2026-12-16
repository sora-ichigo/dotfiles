if command -v gh >/dev/null; then
  eval "$(gh completion -s zsh)"
fi

if [ -f "$HOME/google-cloud-sdk/completion.zsh.inc" ]; then
  source "$HOME/google-cloud-sdk/completion.zsh.inc"
fi

if terraform_bin=$(command -v terraform); then
  complete -o nospace -C "$terraform_bin" terraform
fi

if [ -f "$HOME/.dart-cli-completion/zsh-config.zsh" ]; then
  source "$HOME/.dart-cli-completion/zsh-config.zsh"
fi

if command -v mise >/dev/null; then
  eval "$(mise completion zsh)"
fi
