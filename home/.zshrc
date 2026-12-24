# ~/.zshrc, managed by https://github.com/4lch4/Dotfiles.
# This file is a symlink into the repo, so edit it there. Machine-specific
# settings go in ~/.config/zsh/local.zsh, which isn't tracked.

export ZSH_CFG_DIR="$HOME/.config/zsh"

# Helpers used here and in ~/.config/zsh/*.zsh.
has() { (( $+commands[$1] )) }
is-macos() { [[ "$OSTYPE" == darwin* ]] }

# Environment first.
#region Directory Variables
CONFIG_DIR="$HOME/.config"
DEVELOPMENT_DIR="$HOME/Development"

# Loaded by the oh-my-zsh nvm plugin.
export NVM_DIR="$HOME/.nvm"

# install.sh installs Bun here on the dev profile.
export BUN_INSTALL="$HOME/.bun"
#endregion Directory Variables

#region PATH
# install.sh puts Task in ~/.local/bin on Ubuntu.
typeset -U path
[[ -d "$HOME/.local/bin" ]] && path=("$HOME/.local/bin" $path)
[[ -d "$BUN_INSTALL/bin" ]] && path=("$BUN_INSTALL/bin" $path)
# The OpenCode installer puts its binary here.
[[ -d "$HOME/.opencode/bin" ]] && path=("$HOME/.opencode/bin" $path)
#endregion PATH

#region oh-my-zsh settings (must be set before oh-my-zsh.sh is sourced)
export ZSH="$HOME/.oh-my-zsh"
ZSH_THEME="steeef"
HIST_STAMPS="yyyy-mm-dd"

# Most of these only add aliases/completions when the tool is installed.
plugins=(
  bun
  colorize
  command-not-found
  common-aliases
  docker
  docker-compose
  doctl
  dotenv
  extract
  gh
  git
  kubectl
  npm
  nvm
  rsync
  rust
  sudo
  terraform
  tmux
  urltools
  vscode
)
is-macos && plugins+=(brew)
#endregion oh-my-zsh settings

# Third-party plugins that must be on fpath before oh-my-zsh runs compinit
# (see ~/.zsh_plugins.txt).
source "${ZDOTDIR:-$HOME}/.antidote/antidote.zsh"
antidote load "${ZDOTDIR:-$HOME}/.zsh_plugins.txt"

source "$ZSH/oh-my-zsh.sh"

# fzf key bindings/completion. Newer fzf (0.48+) generates them itself; older
# Ubuntu packages ship them as files, which minimal images may have stripped.
# Skipped under `zsh -i -c ...` (e.g. `ssh host "zsh -ic ..."`): key bindings
# are useless there, and newer fzf's scripts print "can't change option: zle".
if has fzf && [[ -z "$ZSH_EXECUTION_STRING" ]]; then
  if fzf --zsh >/dev/null 2>&1; then
    source <(fzf --zsh)
  else
    for f in ~/.fzf.zsh /usr/share/doc/fzf/examples/{key-bindings,completion}.zsh; do
      [[ -f "$f" ]] && source "$f"
    done
    unset f
  fi
fi
has zoxide && eval "$(zoxide init zsh)"

# My customizations go last so nothing above overrides them.
source "$ZSH_CFG_DIR/functions.zsh"
source "$ZSH_CFG_DIR/aliases.zsh"

# Coding agents write bash-style commands such as `gh api repos/x/y/pulls?state=all`
# and `grep --include=*.md`. Without a terminal, pass a pattern that matches
# nothing through unchanged, as bash does, instead of aborting the command.
[[ -t 0 ]] || unsetopt nomatch

# Per-machine overrides.
[[ -f "$ZSH_CFG_DIR/local.zsh" ]] && source "$ZSH_CFG_DIR/local.zsh"

# Plugins that must load after everything else (see ~/.zsh_plugins.post.txt).
antidote load "${ZDOTDIR:-$HOME}/.zsh_plugins.post.txt"

# Don't let a missing optional file above make the shell start with an error code.
true

# Vercel AI Gateway key, restricted to Token Pass. The value lives in ~/.secrets, never in this repo.
if [[ -s "$HOME/.secrets/ai-gateway-token" ]]; then
  export AI_GATEWAY_API_KEY="$(tr -d '\r\n' < "$HOME/.secrets/ai-gateway-token")"
fi
