#!/bin/bash

# Connects the parts of Cupertino that live outside a shell plugin: the theme,
# the icon set, the glass rules for Hyprland and the pills in the bar.
# Safe to run again. `setup.sh --remove` takes the connections out.

set -euo pipefail
here=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
conf="$HOME/.config"
hypr="$conf/hypr/hyprland.lua"
shell_json="$conf/omarchy/shell.json"
line='pcall(dofile, os.getenv("HOME") .. "/.config/omarchy/plugins/io.github.mudales.cupertino/hypr/cupertino.lua") -- Cupertino glass'

link() { # target link
  mkdir -p "$(dirname "$2")"
  if [[ -e $2 && ! -L $2 ]]; then echo "setup: $2 exists and is not a link; leaving it" >&2; return; fi
  ln -sfn "$1" "$2"
}

edit_bar() { # jq filter
  local tmp; tmp=$(mktemp "$shell_json.XXXX")
  jq "$1" "$shell_json" >"$tmp" && mv "$tmp" "$shell_json"
}

if [[ ${1:-} == --remove ]]; then
  sed -i '/-- Cupertino glass$/d' "$hypr"
  edit_bar '.bar.layout.left |= map(select(.id != "cupertino-pills" and .cupertino != true))'
  for l in "$conf/omarchy/themes/misty-glass" "$conf/omarchy/icons/cupertino"; do [[ -L $l ]] && rm "$l"; done
  echo "Removed. Pick another theme and icon set, then: omarchy plugin disable io.github.mudales.cupertino"
  exit 0
fi

link "$here/theme" "$conf/omarchy/themes/misty-glass"
link "$here/icons/set" "$conf/omarchy/icons/cupertino"
grep -qF -- '-- Cupertino glass' "$hypr" || printf '\n%s\n' "$line" >>"$hypr"

omarchy plugin enable io.github.mudales.cupertino
[[ $(omarchy theme current) == "Misty Glass" ]] || omarchy theme set misty-glass
omarchy icons set cupertino
omarchy bar background glassy
omarchy hyprland window transparency glassy
hyprctl reload >/dev/null

# Last: the commands above make the shell write shell.json itself.
sleep 1
edit_bar '.bar.layout.left |= (map(select(.id != "cupertino-pills" and .cupertino != true)) | map(if .id == "omarchy.workspaces" then {id:"omarchy.spacer",size:7,cupertino:true}, ., {id:"omarchy.spacer",size:7,cupertino:true} else . end) + [{id:"cupertino-pills",type:"qml",source:"~/.config/omarchy/plugins/io.github.mudales.cupertino/bar/BarPills.qml"}])'
omarchy restart shell
