from pathlib import Path
import json
import os
import shutil
import subprocess
import tempfile
import time


STOCK_ID = "omarchy.notifications"
FOLIO_ID = "carlos.folio-notifications"
MANAGED = ".folio-managed"
THEME_WATCH = '''  property bool folioTheme: false
  FileView {
    path: (Quickshell.env("XDG_STATE_HOME") || (Quickshell.env("HOME") + "/.local/state")) + "/omarchy/current/theme.name"
    watchChanges: true
    printErrors: false
    onFileChanged: reload()
    onLoaded: service.folioTheme = text().trim() === "folio"
    onLoadFailed: service.folioTheme = false
  }

'''
REPLAY_ENTRY = '''
    function showHistoryEntry(key: string): string {
      if (!service.folioTheme || !/^[A-Za-z0-9_-]{1,120}$/.test(key)) return "none"
      var entry = service.currentHistory().find(function(row) { return row.key === key })
      if (!entry) return "none"
      if (service.liveCount() >= service.maxLiveNotifications) return "full"
      service.restoreRows([entry], true)
      return "ok"
    }
'''


def run(*args):
    return subprocess.check_output(args, text=True).strip()


def plugins():
    return json.loads(run("omarchy", "plugin", "list", "--json"))


def patched_service(text):
    shell_property = "  property var shell: null\n"
    top_anchor = "        anchors.top: parent.top\n        anchors.topMargin: surface.margins.top\n"
    deck_mask = "      mask: Region { item: surface.showingNotifications ? deck : null }\n"
    if any(text.count(marker) != 1 for marker in (shell_property, top_anchor, deck_mask)):
        raise ValueError("a versão instalada do painel de notificações tem outro layout")
    code = text.replace(shell_property, shell_property + "\n" + THEME_WATCH).replace(
        top_anchor,
        "        anchors.top: service.folioTheme ? undefined : parent.top\n"
        "        anchors.bottom: service.folioTheme ? parent.bottom : undefined\n"
        "        anchors.topMargin: surface.margins.top\n"
        "        anchors.bottomMargin: Math.ceil(60 * Math.min(1, surface.screen.height / 1440))\n"
        "                              + Math.max(8, Number(Style.gapsOut) || 0)\n",
    )
    # An item-backed Region follows the deck itself, not movement of clipper.
    # The bottom anchor moves clipper whenever the stack changes height.
    code = code.replace(
        deck_mask,
        """      mask: Region {
        item: !service.folioTheme && surface.showingNotifications ? deck : null
        x: Math.floor(clipper.x + deck.x)
        y: Math.floor(clipper.y + deck.y)
        width: service.folioTheme && surface.showingNotifications && deck.width > 0
          ? Math.ceil(clipper.x + deck.x + deck.width) - x : 0
        height: service.folioTheme && surface.showingNotifications && deck.height > 0
          ? Math.ceil(clipper.y + deck.y + deck.height) - y : 0
      }
""",
    )
    ipc_target = '    target: "notifications"\n'
    if code.count(ipc_target) == 1 and all(name in code for name in (
        "function currentHistory(", "function restoreRows(", "function liveCount(", "maxLiveNotifications"
    )):
        code = code.replace(ipc_target, ipc_target + REPLAY_ENTRY)
    return code


def install_clone():
    home = Path.home()
    config = Path(os.environ.get("XDG_CONFIG_HOME") or home / ".config") / "omarchy"
    source = Path(os.environ.get("OMARCHY_PATH") or "/usr/share/omarchy") / "shell/plugins/notifications"
    target = config / "plugins" / FOLIO_ID
    current = plugins()
    if any(p.get("enabled") and p.get("clonedFrom") == STOCK_ID and p["id"] != FOLIO_ID for p in current):
        raise ValueError("já existe outra cópia ativa do painel de notificações")
    if target.is_symlink() or (target.exists() and not (target / MANAGED).is_file()):
        raise ValueError(f"a pasta {target} já existe e não é gerenciada pelo Folio")

    manifest = json.loads((source / "manifest.json").read_text())
    entry = manifest.get("entryPoints", {}).get("service")
    if manifest.get("id") != STOCK_ID or entry != "Service.qml":
        raise ValueError("o manifesto do painel de notificações mudou")
    code = patched_service((source / entry).read_text())
    manifest.update(id=FOLIO_ID, name="Notificações do Omarchy com posição Folio")
    manifest.setdefault("omarchy", {})["clonedFrom"] = STOCK_ID

    # Prepare and validate the replacement before moving the previous copy.
    with tempfile.TemporaryDirectory(prefix="folio-notices-", dir=config) as temporary:
        stage = Path(temporary) / "clone"
        previous = Path(temporary) / "previous"
        shutil.copytree(source, stage)
        (stage / entry).write_text(code)
        (stage / "manifest.json").write_text(json.dumps(manifest, ensure_ascii=False, indent=2) + "\n")
        (stage / MANAGED).touch()
        subprocess.run(["omarchy", "plugin", "validate", str(stage)], check=True, stdout=subprocess.DEVNULL)
        if target.exists():
            target.rename(previous)
        try:
            stage.rename(target)
            run("omarchy-shell", "shell", "rescanPlugins")
            for _ in range(40):
                if any(p["id"] == FOLIO_ID for p in plugins()):
                    break
                time.sleep(0.1)
            else:
                raise ValueError("o Omarchy não encontrou a cópia das notificações")
            run("omarchy", "plugin", "enable", FOLIO_ID)
        except BaseException:
            if target.exists():
                target.rename(stage)
            if previous.exists():
                previous.rename(target)
            subprocess.run(["omarchy-shell", "shell", "rescanPlugins"], stdout=subprocess.DEVNULL)
            if any(p["id"] == STOCK_ID and p.get("enabled") for p in current):
                subprocess.run(["omarchy", "plugin", "enable", STOCK_ID], stdout=subprocess.DEVNULL)
            raise


if __name__ == "__main__":
    try:
        install_clone()
    except (OSError, ValueError, subprocess.SubprocessError) as error:
        raise SystemExit(f"Avisos no canto inferior não configurados: {error}") from None
