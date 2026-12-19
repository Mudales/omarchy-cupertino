#!/bin/bash

# Install this desktop style on a fresh Omarchy machine: the plugin, then
# setup.sh, which connects its theme, icons, glass rules and bar pills.
#
#   git clone https://github.com/Mudales/omarchy-cupertino
#   ./omarchy-cupertino/bootstrap.sh
#
# The clone you run this from is just the installer; the live copy goes to
# ~/.config/omarchy/plugins/. Override the source with
# CUPERTINO_URL in the environment.

set -euo pipefail

PLUGINS_DIR="$HOME/.config/omarchy/plugins"
CUPERTINO_ID="io.github.mudales.cupertino"
CUPERTINO_URL="${CUPERTINO_URL:-https://github.com/Mudales/omarchy-cupertino}"

script_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)

# A fork installs itself, not the upstream it was forked from.
if origin=$(git -C "$script_dir" remote get-url origin 2>/dev/null) && [[ -n $origin ]]; then
  CUPERTINO_URL="$origin"
fi

command -v omarchy >/dev/null 2>&1 ||
  { echo "bootstrap: omarchy is not on PATH — this needs Omarchy 4.x" >&2; exit 1; }

install_plugin() {
  local id="$1" url="$2"

  if [[ -d "$PLUGINS_DIR/$id" ]]; then
    # Bash reads a script as it runs it, so never let a pull rewrite the file
    # currently executing.
    if [[ "$script_dir" == "$PLUGINS_DIR/$id" ]]; then
      echo "==> $id is the checkout running this script; leaving it alone"
    else
      echo "==> $id already installed; updating"
      omarchy plugin update "$id" --yes || echo "    (update skipped)"
    fi
  else
    echo "==> adding $id from $url"
    omarchy plugin add "$url" --enable --yes
  fi

  # `add --enable` already wrote the shell.json entry; this covers a checkout
  # that was dropped in by hand, and is a no-op when it is already enabled.
  omarchy plugin enable "$id" >/dev/null 2>&1 || true
}

install_plugin "$CUPERTINO_ID" "$CUPERTINO_URL"

echo "==> connecting the theme, icons, glass and bar pills"
"$PLUGINS_DIR/$CUPERTINO_ID/setup.sh"

cat <<'DONE'

Done.

  omarchy-shell lock preview                 check the lock screen safely
  ~/.config/omarchy/shell.json               radius / chrome settings, hot-reloaded
  omarchy plugin update                      pull later changes

DONE
