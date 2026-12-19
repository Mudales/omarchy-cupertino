import QtQuick
import qs.Commons as Commons

// Puts a round glass pill behind every widget on this bar. A bar entry of its
// own that takes no room: it looks up the bar it was placed in and adds one
// decoration under each widget, touching nothing else. If Omarchy renames what
// it looks for, the pills simply don't show.
Item {
  id: root
  property var bar: null
  property var settings: ({})
  implicitWidth: 0
  implicitHeight: 0

  property var pills: []

  Component {
    id: pill
    Rectangle {
      property Item host: parent
      z: -1
      anchors.centerIn: parent
      // The workspace marker fills its slot to the edge, so its pill reaches past
      // it into the spacers setup.sh puts on either side.
      readonly property real reach: parent && String(parent.moduleName) === "omarchy.workspaces" ? 6 : -1.5
      width: parent ? parent.width + reach * 2 : 0
      height: Math.min(28, parent && parent.width < 60 ? Math.max(22, width) : 28)
      radius: height / 2
      visible: parent && parent.width > 12 && parent.height > 0
      color: Commons.Util.alpha(Commons.Color.background, 0.5)
      border.width: 1
      border.color: Qt.rgba(1, 1, 1, 0.22)
      Rectangle {
        anchors.fill: parent
        anchors.margins: 1
        radius: height / 2
        gradient: Gradient {
          GradientStop { position: 0; color: Qt.rgba(1, 1, 1, 0.2) }
          GradientStop { position: 0.55; color: Qt.rgba(1, 1, 1, 0.03) }
        }
      }
    }
  }

  function isHost(item) {
    return "activeItem" in item && "moduleName" in item && "pluginApiId" in item
  }

  function walk(item, depth) {
    if (!item || depth > 14) return
    var kids = item.children
    for (var i = 0; i < kids.length; i++) {
      var kid = kids[i]
      if (isHost(kid)) {
        var have = false
        for (var p = 0; p < root.pills.length; p++) if (root.pills[p] && root.pills[p].host === kid) have = true
        if (!have && ["cupertino-pills", "omarchy.spacer"].indexOf(String(kid.moduleName)) === -1) {
          var made = pill.createObject(kid)
          if (made) root.pills = root.pills.concat([made])
        }
      }
      walk(kid, depth + 1)
    }
  }

  function decorate() {
    var top = root
    while (top.parent) top = top.parent
    root.pills = root.pills.filter(function(p) { return !!p })
    walk(top, 0)
  }

  // Widgets load one by one after the bar appears; look a few times, then stop.
  Timer { id: scan; interval: 700; repeat: true; running: true; property int left: 12; onTriggered: { root.decorate(); if (--left <= 0) stop() } }
  Connections {
    target: root.bar
    ignoreUnknownSignals: true
    function onLayoutConfigChanged() { scan.left = 4; scan.restart() }
  }
  Component.onDestruction: {
    for (var i = 0; i < pills.length; i++) if (pills[i] && typeof pills[i].destroy === "function") pills[i].destroy()
  }
}
