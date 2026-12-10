#!/usr/bin/env python3
"""Replace the old G14 brightness bindings without changing other shortcuts."""

from pathlib import Path
import shutil
import stat
import subprocess
from datetime import datetime

home = Path.home()
changes = {
    "brightnessctl -d amdgpu_bl1 set 5%+": "omarchy-brightness-display +5%",
    "brightnessctl -d amdgpu_bl1 set +5%": "omarchy-brightness-display +5%",
    "brightnessctl -d amdgpu_bl1 set 5%-": "omarchy-brightness-display 5%-",
}
backup_dir = home / ".local/state/folio-omarchy/backups"
updated = []

for path in (home / ".config/hypr/bindings.lua", home / ".config/hypr/user.lua"):
    if not path.is_file():
        continue
    original = path.read_text()
    revised = original
    for old, new in changes.items():
        revised = revised.replace(old, new)
    if revised == original:
        continue
    backup_dir.mkdir(parents=True, exist_ok=True)
    backup = backup_dir / f"{path.stem}-brightness-{datetime.now():%Y%m%d-%H%M%S-%f}.lua"
    shutil.copy2(path, backup)
    temp = path.with_name(path.name + ".folio-brightness.tmp")
    temp.write_text(revised)
    temp.chmod(stat.S_IMODE(path.stat().st_mode))
    temp.replace(path)
    updated.append(path)
    print(f"Atalhos de brilho atualizados: {path} (backup: {backup})")

if updated and shutil.which("hyprctl"):
    result = subprocess.run(["hyprctl", "reload"], check=False, capture_output=True, text=True)
    if result.returncode != 0:
        print("Hyprland não recarregou os atalhos; execute hyprctl reload na sessão.")
elif not updated:
    print("Atalhos antigos de brilho não encontrados; configuração preservada.")
