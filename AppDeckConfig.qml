import QtQuick
import Quickshell.Io

// AppDeck Plus settings, read from config.toml in the plugin folder: simple
// `key = value` lines with # comments. The file is not tracked by git; it is
// copied from config.example.toml the first time it is missing, and re-read
// whenever it is saved.
Item {
  id: config

  // Settings, with their defaults for a missing file or line.
  property bool runningAppsFirst: false

  readonly property string pluginDir: decodeURIComponent(
    String(Qt.resolvedUrl(".")).replace(/^file:\/\//, "").replace(/\/$/, ""))
  readonly property string path: pluginDir + "/config.toml"
  readonly property string examplePath: pluginDir + "/config.example.toml"

  function parse(text) {
    var values = ({})
    String(text || "").split("\n").forEach(function(rawLine) {
      var line = rawLine.replace(/#.*$/, "").trim()
      var eq = line.indexOf("=")
      if (eq <= 0) return
      var key = line.slice(0, eq).trim()
      var value = line.slice(eq + 1).trim().replace(/^"(.*)"$/, "$1")
      values[key] = value
    })
    return values
  }

  function bool(values, key, fallback) {
    var value = String(values[key] || "").toLowerCase()
    if (value === "true" || value === "yes" || value === "on" || value === "1") return true
    if (value === "false" || value === "no" || value === "off" || value === "0") return false
    return fallback
  }

  function apply(text) {
    var values = config.parse(text)
    config.runningAppsFirst = config.bool(values, "running_apps_first", false)
  }

  FileView {
    id: file
    path: config.path
    watchChanges: true
    printErrors: false
    onFileChanged: reload()
    onLoaded: config.apply(text())
    onLoadFailed: {
      config.apply("")
      if (!createDefault.running) createDefault.running = true
    }
  }

  // First run: start from the example so there is a file to edit.
  Process {
    id: createDefault
    command: ["cp", "-n", "--", config.examplePath, config.path]
    onExited: function(exitCode) { if (exitCode === 0) file.reload() }
  }
}
