######## core env ########
_zsh_cache_dir="${XDG_CACHE_HOME:-$HOME/.cache}/zsh"
_zsh_zcompdump="${_zsh_cache_dir}/zcompdump-${ZSH_VERSION}"
[[ -d "$_zsh_cache_dir" ]] || mkdir -p "$_zsh_cache_dir" 2>/dev/null

_zsh_write_cache() {
  local target="$1" tmp
  shift
  tmp=$(mktemp "${target}.XXXXXXXX") || return 1
  if "$@" >| "$tmp" && mv -f -- "$tmp" "$target"; then
    return 0
  fi
  rm -f -- "$tmp"
  return 1
}

_zsh_cache_source() {
  local cache="${_zsh_cache_dir}/${1}.zsh" bin
  bin=$(whence -p "$2") || return 1
  shift 2
  if [[ ! -s "$cache" || "$bin" -nt "$cache" ]]; then
    if ! _zsh_write_cache "$cache" "$@" 2>/dev/null; then
      local script
      script=$("$@") || return 1
      eval "$script"
      return
    fi
  fi
  source "$cache"
}

if [[ -d /usr/share/locale/ja_JP.UTF-8 || -d /usr/lib/locale/ja_JP.utf8 || -d /usr/lib/locale/ja_JP.UTF-8 ]]; then
  export LANG=ja_JP.UTF-8
  export LC_ALL=ja_JP.UTF-8
elif [[ -s "${_zsh_cache_dir}/locale.zsh" ]]; then
  source "${_zsh_cache_dir}/locale.zsh"
else
  if locale -a 2>/dev/null | grep -qiE '^ja_JP\.utf-?8$'; then
    _zsh_write_cache "${_zsh_cache_dir}/locale.zsh" printf '%s\n' 'export LANG=ja_JP.UTF-8' 'export LC_ALL=ja_JP.UTF-8' 2>/dev/null
    export LANG=ja_JP.UTF-8
    export LC_ALL=ja_JP.UTF-8
  else
    _zsh_write_cache "${_zsh_cache_dir}/locale.zsh" printf '%s\n' 'export LANG=C.UTF-8' 'export LC_ALL=C.UTF-8' 2>/dev/null
    export LANG=C.UTF-8
    export LC_ALL=C.UTF-8
  fi
fi

export ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE="fg=#808080"
export ZSH_AUTOSUGGEST_STRATEGY=(history completion)

export TESTCONTAINERS_DOCKER_SOCKET_OVERRIDE=/var/run/docker.sock
export EDITOR=hx
if [ -S "${HOME}/.colima/default/docker.sock" ]; then
  export DOCKER_HOST="unix://${HOME}/.colima/default/docker.sock"
fi
export MISE_EXPERIMENTAL=1
export GROK_TERMINAL_THEME=1
export GROK_THEME=terminal

HISTSIZE=100000
SAVEHIST=100000
HISTFILE="${ZDOTDIR:-$HOME}/.zsh_history"
setopt EXTENDED_HISTORY
setopt HIST_IGNORE_DUPS
setopt HIST_IGNORE_SPACE
setopt SHARE_HISTORY
setopt INTERACTIVE_COMMENTS

alias g="git"
alias lgit="lazygit"
alias lg="lazygit"
alias prompt="prompt-note"
alias cat="bat"
alias ls="eza -l"
alias la="eza -la"
alias ll="eza -la"
alias 'agy!'="agy --dangerously-skip-permissions"

######## prompt / helpers ########
# ログインシェルでは後から /etc/zprofile の path_helper が /usr/bin を先頭に戻すため、優先順を復元する
typeset -U path fpath
path=(
  "$HOME/.local/bin"
  "$HOME/.cargo/bin"
  "$HOME/.elan/bin"
  ${HOMEBREW_PREFIX:+"$HOMEBREW_PREFIX/bin"}
  ${HOMEBREW_PREFIX:+"$HOMEBREW_PREFIX/sbin"}
  $path
)
if [ -d "$HOME/.rd/bin" ]; then
  path=("$HOME/.rd/bin" $path)
fi

# opam (OCaml)
if command -v opam >/dev/null 2>&1; then
  eval "$(opam env --shell=zsh)"
fi

# mise
if command -v mise >/dev/null 2>&1; then
  eval "$(mise activate zsh)"
fi

# oh-my-posh
if command -v oh-my-posh >/dev/null 2>&1; then
  eval "$(oh-my-posh init zsh --config "$HOME/.config/negligible.omp.json")"
fi

_zsh_cache_source ww ww ww init zsh

# prpr: S moves this shell into the review workspace instead of starting a child shell
_zsh_cache_source prpr prpr prpr init zsh

######## fzf ########
_zsh_cache_source fzf fzf fzf --zsh

######## key bindings ########
# ctrl + M for ghostty
bindkey '\e[109;5u' accept-line

# emacs keybinds
bindkey -e

autoload -Uz edit-command-line
zle -N edit-command-line
bindkey '^X^E' edit-command-line
bindkey '^X^F' fzf-file-widget

######## kubectl ########
if whence -p kubectl >/dev/null 2>&1; then
  alias k="kubectl"
  alias kg="kubectl get"
  alias kgp="kubectl get pods"
  alias kgpa="kubectl get pods -A"
  alias kgpw="kubectl get pods -w"
  alias kgs="kubectl get svc"
  alias kgd="kubectl get deploy"
  alias kgn="kubectl get nodes"
  alias kga="kubectl get all"
  alias kd="kubectl describe"
  alias kdp="kubectl describe pod"
  alias kl="kubectl logs"
  alias klf="kubectl logs -f"
  alias ke="kubectl exec -it"
  alias kaf="kubectl apply -f"
  alias kdel="kubectl delete"
  alias kdelf="kubectl delete -f"
  alias kctx="kubectx"
  # kubens 相当。現在のコンテキストの既定 namespace を切り替える
  kns() { kubectl config set-context --current --namespace="$1"; }
fi

_zsh_load_completions() {
  _zsh_cache_source jj-completion jj env COMPLETE=zsh jj
  _zsh_cache_source ww-completion ww ww completion zsh
  _zsh_cache_source kubectl-completion kubectl kubectl completion zsh
}

######## zinit ########
_zinit_path=""
for _zinit_zsh in \
  "${HOMEBREW_PREFIX:-/opt/homebrew}/opt/zinit/zinit.zsh" \
  "${XDG_DATA_HOME:-$HOME/.local/share}/zinit/zinit.git/zinit.zsh"; do
  if [ -f "$_zinit_zsh" ]; then
    _zinit_path="$_zinit_zsh"
    break
  fi
done
if [ -n "$_zinit_path" ]; then
  typeset -gA ZINIT
  ZINIT[ZCOMPDUMP_PATH]="$_zsh_zcompdump"
  source "$_zinit_path"
  autoload -Uz _zinit
  (( $+_comps )) && _comps[zinit]=_zinit

  _zsh_compinit() {
    setopt localoptions extendedglob
    if [[ -n "${ZINIT[ZCOMPDUMP_PATH]}"(#qNmh-24) ]]; then
      ZINIT[COMPINIT_OPTS]="-C"
    else
      ZINIT[COMPINIT_OPTS]=""
    fi
    zicompinit
    zicdreplay
    _zsh_load_completions
    unfunction _zsh_compinit
  }

  zinit ice wait"0a" lucid blockf
  zinit light zsh-users/zsh-completions

  zinit ice wait"0a" lucid as"command"
  zinit light mrowa44/emojify

  zinit ice wait"0a" lucid as"command" pick"bin/git-fuzzy"
  zinit light bigH/git-fuzzy

  # fzf-tab は compinit の直後、かつウィジェットをラップするプラグインより前に読み込む必要がある
  zinit ice wait"0b" lucid atinit"_zsh_compinit"
  zinit light Aloxaf/fzf-tab

  zinit ice wait"0c" lucid
  zinit light zsh-users/zsh-syntax-highlighting

  zinit ice wait"0c" lucid
  zinit light zsh-users/zsh-history-substring-search

  # Turbo 読み込み時は初回 precmd が発火済みのため、明示的に開始する
  zinit ice wait"0c" lucid atload"_zsh_autosuggest_start"
  zinit light zsh-users/zsh-autosuggestions
else
  autoload -Uz compinit
  compinit -C -d "$_zsh_zcompdump"
  _zsh_load_completions
fi
unset _zinit_zsh _zinit_path

######## functions ########

# fzf x ghq
function ghq-dup () {
  local repo src base_dir repo_name

  # 元リポジトリを選択（agentコピーは除外）
  repo=$(ghq list | grep -v -e '-agent[0-9]' | fzf --reverse --prompt="Dup repo: ")
  [ -z "$repo" ] && return

  src=$(ghq list --full-path --exact "$repo")
  base_dir=$(dirname "$src")
  repo_name=$(basename "$src")

  for suffix in agent1 agent2; do
    local dst="${base_dir}/${repo_name}-${suffix}"
    if [ -d "$dst" ]; then
      echo "already exists: $dst"
    else
      echo "cloning -> $dst"
      git clone "$src" "$dst"
    fi
  done
}

function _fzf_src_candidates () {
  local root dir
  local -A repos

  printf '%s\t%s\n' "$HOME/ghq/hobby" hobby
  for root in ${(f)"$(ghq root --all)"}; do
    for dir in $root/*(-/N) $root/*/*(-/N) $root/*/*/*(-/N); do
      (( ${+repos[${dir:h}]} || ${+repos[${dir:h:h}]} )) && continue
      [[ -e $dir/.git || -e $dir/.jj ]] || continue
      repos[$dir]=1
      printf '%s\t%s\n' "$dir" "${dir#$root/}"
    done
  done
}

function fzf-src () {
  local selected

  selected=$(_fzf_src_candidates | awk -F '\t' '
    $2 ~ /-agent[0-9]+$/ { printf "%s\t\033[33m[agent] %s\033[0m\n", $1, $2; next }
                         { print }
  ' | fzf --reverse --ansi --delimiter='\t' --with-nth=2 --prompt="repo: ")

  if [ -n "$selected" ]; then
    BUFFER="cd ${(q)${selected%%$'\t'*}}"
    zle accept-line
  fi
  zle clear-screen
}
zle -N fzf-src
bindkey '^g' fzf-src

# fzf x Development
function fzf-dev () {
  local selected_dir
  selected_dir=$(find "$HOME/Development" -type d -mindepth 1 -maxdepth 3 \
    -not -path "*/.*" \
    -not -path "*/node_modules*" \
    -not -path "*/target*" \
    -not -path "*/build*" | \
    sed "s|$HOME/||" | \
    fzf --reverse --preview "ls -la ~/{}"
  )
  if [ -n "$selected_dir" ]; then
    BUFFER="cd ~/$selected_dir"
    zle accept-line
  fi
  zle clear-screen
}
zle -N fzf-dev
bindkey '^j' fzf-dev

# pr [-a] => gh dash
function pr() {
  if [ "$1" = "-a" ]; then
    (cd "$HOME" && gh dash)
  else
    gh dash "$@"
  fi
}

# fzf x favorite directories (~/.config/favdirs)
function fzf-favdir () {
  local config_file
  config_file="$HOME/.config/favdirs"

  if [ ! -f "$config_file" ]; then
    echo "~/.config/favdirs が見つかりません" >&2
    return 1
  fi

  local selected_dir
  selected_dir=$(cat "$config_file" | fzf --reverse --prompt="Favorite dirs > ")

  if [ -n "$selected_dir" ]; then
    BUFFER="cd $selected_dir"
    zle accept-line
  fi
  zle clear-screen
}
zle -N fzf-favdir
bindkey '^]' fzf-favdir

function fzf-tmux-session () {
  tmux has-session -t main   2>/dev/null || tmux new -s main   -d
  tmux has-session -t agent1 2>/dev/null || tmux new -s agent1 -d
  tmux has-session -t agent2 2>/dev/null || tmux new -s agent2 -d
  local session
  if [ -z "$TMUX" ]; then
    session=$(tmux ls | fzf --layout=reverse | cut -d: -f1)
    [ -n "$session" ] && BUFFER="tmux attach -t $session"
  else
    session=$(tmux ls | fzf --layout=reverse | cut -d: -f1)
    [ -n "$session" ] && BUFFER="tmux switch -t $session"
  fi
  zle accept-line
}
zle -N fzf-tmux-session
bindkey '^t' fzf-tmux-session

# Allow Ctrl-z to toggle between suspend and resume
function Resume {
  fg
  zle push-input
  BUFFER=""
  zle accept-line
}
zle -N Resume
bindkey "^Z" Resume

# TUI を zle ウィジェット内で直接起こすと描画が崩れるため、コマンドとして実行させる
function launch-yazi () {
  BUFFER="yazi"
  zle accept-line
}
zle -N launch-yazi
bindkey '^y' launch-yazi

# zinit の compdef スタブ登録後に読み込み、zicdreplay で z の補完を有効にする
_zsh_cache_source zoxide zoxide zoxide init zsh

# mise activate より後に hook すること。chpwd で direnv の export を勝たせるため。
_zsh_cache_source direnv direnv direnv hook zsh

unset _zsh_zcompdump

# Per-machine or untracked local overrides.
if [ -f "$HOME/.zshrc_local" ]; then
  source "$HOME/.zshrc_local"
fi
