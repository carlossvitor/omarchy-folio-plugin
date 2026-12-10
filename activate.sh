#!/usr/bin/env bash
set -euo pipefail

plugin_dir="${XDG_CONFIG_HOME:-$HOME/.config}/omarchy/plugins/carlos.folio-original"
[[ -f "$plugin_dir/manifest.json" ]] || {
    echo "Instale o plugin antes de ativá-lo." >&2
    exit 1
}

for shader in Picture Dither Numeral Plate; do
    base64 -d "$plugin_dir/$shader.frag.qsb.b64" > "$plugin_dir/$shader.frag.qsb.tmp"
    mv -- "$plugin_dir/$shader.frag.qsb.tmp" "$plugin_dir/$shader.frag.qsb"
done

omarchy plugin validate "$plugin_dir"
systemctl --user disable --now folio-bar-reconcile.timer folio-bar-resync.path 2>/dev/null || true
systemctl --user disable --now folio-omarchy.service 2>/dev/null || true
omarchy plugin disable carlos.folio-views 2>/dev/null || true
omarchy bar use omarchy.bar
omarchy plugin enable carlos.folio-original
install -Dm755 "$plugin_dir/theme-bar-hook" "${XDG_CONFIG_HOME:-$HOME/.config}/omarchy/hooks/theme-set.d/90-folio-bar"
current_theme=$(cat "$HOME/.local/state/omarchy/current/theme.name" 2>/dev/null || true)
"${XDG_CONFIG_HOME:-$HOME/.config}/omarchy/hooks/theme-set.d/90-folio-bar" "$current_theme"

echo "Folio configurado para aparecer apenas com o tema folio."
