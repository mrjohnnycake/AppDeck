import QtQuick
import Quickshell
import Quickshell.Io

// Maps a desktop entry id to the version of the package that owns it, using
// the same script as Omarchy's app grid. Rescanned each time AppDeck opens,
// since upgrades leave desktop entries alone.
Item {
  id: versions

  property var map: ({})
  property var pending: ({})

  function refresh() {
    if (!scan.running) scan.running = true
  }

  function of(desktopEntryId) {
    var id = String(desktopEntryId || "").trim().replace(/\.desktop$/, "")
    return id ? String(versions.map[id] || "") : ""
  }

  Process {
    id: scan
    command: [(Quickshell.env("OMARCHY_PATH") || "/usr/share/omarchy") + "/bin/omarchy-launch-versions"]
    stdout: SplitParser {
      onRead: function(line) {
        var tab = line.indexOf("\t")
        if (tab > 0) versions.pending[line.slice(0, tab)] = line.slice(tab + 1)
      }
    }
    onStarted: versions.pending = ({})
    onExited: versions.map = versions.pending
  }
}
