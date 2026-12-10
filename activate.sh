#!/usr/bin/env bash
set -euo pipefail

config_dir="${XDG_CONFIG_HOME:-$HOME/.config}/omarchy"
legacy_dir="$HOME/.config/omarchy"
legacy_state="$HOME/.local/state/folio-omarchy"
plugin_dir="$config_dir/plugins/carlos.folio-original"
[[ -f "$plugin_dir/manifest.json" ]] || {
    echo "Instale o plugin antes de ativá-lo." >&2
    exit 1
}

if [[ -n "${FOLIO_CITY:-}" ]]; then
    who="$plugin_dir/who.json"
    [[ -e "$who" ]] || printf '{}\n' > "$who"
    jq --arg city "$FOLIO_CITY" '
        if ((.place // "") == "" and (.city // "") == "") then .city = $city else . end
    ' "$who" > "$who.tmp"
    mv -- "$who.tmp" "$who"
fi

for shader in Picture Dither Numeral Plate Ring; do
    base64 -d "$plugin_dir/$shader.frag.qsb.b64" > "$plugin_dir/$shader.frag.qsb.tmp"
    mv -- "$plugin_dir/$shader.frag.qsb.tmp" "$plugin_dir/$shader.frag.qsb"
done

font="$plugin_dir/DepartureMono-Regular.otf"
base64 -d "$font.gz.b64" | gzip -d > "$font.tmp"
mv -- "$font.tmp" "$font"

for style in Regular Italic; do
    font="$plugin_dir/Newsreader-$style.ttf"
    base64 -d "$font.xz.b64" | xz -d > "$font.tmp"
    mv -- "$font.tmp" "$font"
done

omarchy plugin validate "$plugin_dir"
systemctl --user disable --now folio-bar-reconcile.timer folio-bar-resync.path 2>/dev/null || true
systemctl --user stop folio-bar-reconcile.service folio-bar-resync.service folio-omarchy.service 2>/dev/null || true
systemctl --user disable folio-omarchy.service 2>/dev/null || true

# The old start.sh also starts Glyph Shot and Shiftray. Keep that startup
# script intact while preventing its theme-bar.sh call from selecting the
# empty bar or starting the separate Folio shell again.
backup=""
ensure_backup() {
    if [[ -z "$backup" ]]; then
        mkdir -p -- "$legacy_state"
        backup=$(mktemp -d "$legacy_state/legacy-bar.XXXXXXXX")
    fi
}

backup_legacy() {
    ensure_backup
    mv -- "$1" "$backup/$2"
}

legacy_script="$legacy_dir/folio/theme-bar.sh"
if [[ -f "$legacy_script" || -L "$legacy_script" ]]; then
    inactive_script=$'#!/usr/bin/env bash\n# Retired by the native Folio plugin.\nexit 0'
    if ! cmp -s -- "$legacy_script" <(printf '%s\n' "$inactive_script"); then
        ensure_backup
        cp -a -- "$legacy_script" "$backup/theme-bar.sh"
        shim=$(mktemp "${legacy_script}.XXXXXXXX")
        printf '%s\n' "$inactive_script" > "$shim"
        chmod 0755 "$shim"
        mv -Tf -- "$shim" "$legacy_script"
    fi
fi

for trigger in theme-set post-boot; do
    hook="$legacy_dir/hooks/$trigger.d/folio-bar"
    if [[ -e "$hook" || -L "$hook" ]]; then
        backup_legacy "$hook" "$trigger-folio-bar"
    fi
done

omarchy plugin disable carlos.folio-views 2>/dev/null || true
omarchy bar use omarchy.bar
empty_bar="$legacy_dir/plugins/folio.empty-bar"
if [[ -e "$empty_bar" || -L "$empty_bar" ]]; then
    backup_legacy "$empty_bar" folio.empty-bar
    omarchy-shell shell rescanPlugins >/dev/null
fi
if [[ -e "$legacy_state/bar-was-visible" ]]; then
    omarchy toggle bar off
    backup_legacy "$legacy_state/bar-was-visible" bar-was-visible
fi
omarchy plugin enable carlos.folio-original
install -Dm755 "$plugin_dir/theme-bar-hook" "$config_dir/hooks/theme-set.d/90-folio-bar"
current_theme=$(cat "$HOME/.local/state/omarchy/current/theme.name" 2>/dev/null || true)
"$config_dir/hooks/theme-set.d/90-folio-bar" "$current_theme"

echo "Folio configurado para aparecer apenas com o tema folio."
if [[ -n "$backup" ]]; then
    echo "Backup da integração antiga: $backup"
fi

if python3 "$plugin_dir/place-notifications.py"; then
    echo "Notificações configuradas para aparecer no canto inferior direito com o tema folio."
fi

python3 "$plugin_dir/fix-brightness-bindings.py"
