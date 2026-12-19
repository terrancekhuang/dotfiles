export XDG_CONFIG_HOME="${XDG_CONFIG_HOME:-$HOME/.config}"
export XDG_DATA_HOME="${XDG_DATA_HOME:-$HOME/.local/share}"
export XDG_STATE_HOME="${XDG_STATE_HOME:-$HOME/.local/state}"
export XDG_CACHE_HOME="${XDG_CACHE_HOME:-$HOME/.cache}"
export ZDOTDIR="$XDG_CONFIG_HOME/zsh"

typeset -U path
path=("$HOME/.local/bin" $path)

# SSH sessions: pull the live Hyprland/Wayland env that uwsm exports to systemd --user
if [[ -n $SSH_CONNECTION && -z $WAYLAND_DISPLAY ]]; then
  eval "$(systemctl --user show-environment 2>/dev/null | grep -E '^(WAYLAND_DISPLAY|DISPLAY|HYPRLAND_INSTANCE_SIGNATURE|XDG_SESSION_TYPE)=' | sed 's/^/export /')"
fi
