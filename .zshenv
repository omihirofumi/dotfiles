typeset -U path fpath

# 非対話シェルでも Homebrew を使えるようここで設定する（brew shellenv は毎回サブプロセスを起動するため直接展開する）
if [[ -x /opt/homebrew/bin/brew ]]; then
  export HOMEBREW_PREFIX="/opt/homebrew"
  export HOMEBREW_CELLAR="/opt/homebrew/Cellar"
  export HOMEBREW_REPOSITORY="/opt/homebrew"
  fpath=("/opt/homebrew/share/zsh/site-functions" $fpath)
  path=("/opt/homebrew/bin" "/opt/homebrew/sbin" $path)
  export INFOPATH="/opt/homebrew/share/info:${INFOPATH:-}"
fi
# Linux 等で Nix daemon を非対話・非ログインシェルでも使えるようにする
if [ -r /nix/var/nix/profiles/default/etc/profile.d/nix-daemon.sh ]; then
  . /nix/var/nix/profiles/default/etc/profile.d/nix-daemon.sh
fi
# 非対話シェルにも届くよう .zshrc ではなくここで足す
path=(
  "$HOME/.local/bin"
  "$HOME/.cargo/bin"
  "$HOME/.elan/bin"
  $path
  "${XDG_DATA_HOME:-$HOME/.local/share}/mise/shims"
)
export PATH
export FZF_DEFAULT_OPTS='--layout=reverse'
