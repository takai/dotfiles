# mise provides sheldon, so it has to be found and activated first.
typeset -U path PATH
path+=("$HOME/.local/bin")

eval "$(mise activate zsh)"
eval "$(sheldon source)"
