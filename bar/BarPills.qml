import QtQuick
import qs.Commons as Commons
import "glyphs.js" as Glyphs

// Puts a round glass pill behind every widget on this bar. A bar entry of its
// own that takes no room: it looks up the bar it was placed in and adds one
// decoration under each widget. It also draws the symbols from glyphs.js in
// place of the icon-font glyphs, following each one's text and color, so state
// changes show as before. If Omarchy renames what it looks for, the bar keeps
// its stock look.
Item {
  id: root
  property var bar: null
  property var settings: ({})
  implicitWidth: 0
  implicitHeight: 0

  property var pills: []
  property var extras: []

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

  // Sits in an OpticalGlyph, over the Text that draws its glyph.
  Component {
    id: symbolOverlay
    Glyph {
      id: overlay
      property Item host: parent
      property var kind: null
      anchors.fill: parent
      symbol: host ? Glyphs.find(host.text) : null
      color: host ? host.color : "white"
      size: host ? host.paintedSize + 3 : 17
      visible: symbol !== null
      Binding {
        target: overlay.host ? overlay.host.children[0] : null
        property: "opacity"
        value: 0
        when: overlay.symbol !== null
      }
    }
  }

  // A button that had no icon when the bar loaded can get one later.
  Component {
    id: lateIcon
    Item {
      property var kind: null
      property Item host: parent
      Connections {
        target: host
        function onIconLabelChanged() { scan.left = 2; scan.restart() }
      }
    }
  }

  // The language code is a text button, so its slot is only as wide as two small
  // letters. Give it an icon's slot, and letters that read at a glance.
  Component {
    id: languageLabel
    Item {
      property var kind: null
      property Item host: parent
      Binding { target: host; property: "fixedWidth"; value: Commons.Style.bar.iconSlot; when: host && !host.vertical && String(host.text).length <= 3 }
      Binding { target: host; property: "fontFamily"; value: "Adwaita Sans" }
      Binding { target: host; property: "fontSize"; value: 12 }
      Binding { target: host ? host.children[0] : null; property: "font.weight"; value: Font.Bold }
    }
  }

  // The AirPods mark is already the real shape, but darkens to near black while
  // disconnected, which a glass pill swallows. Fade it instead.
  Component {
    id: podsTint
    Item {
      id: tint
      property var kind: null
      property Item host: parent
      property Item widget: null
      Binding {
        target: tint.host
        property: "color"
        value: !tint.widget ? "white" : Qt.colorEqual(tint.widget.barIconColor, tint.widget.barForeground)
          ? tint.widget.barForeground : Commons.Util.alpha(tint.widget.barForeground, 0.5)
      }
    }
  }

  function add(component, host, props) {
    for (var i = 0; i < extras.length; i++) if (extras[i] && extras[i].host === host && extras[i].kind === component) return
    var made = component.createObject(host, props || {})
    if (made) made.kind = component
    if (made) extras = extras.concat([made])
  }

  function podsWidget(item) {
    while (item && !("podsVariant" in item)) item = item.parent
    return item
  }

  function isHost(item) {
    return "activeItem" in item && "moduleName" in item && "pluginApiId" in item
  }

  function walk(item, depth) {
    if (!item || depth > 24) return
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
      if ("paintedSize" in kid && "debugBounds" in kid && kid.paintedSize > 0) add(symbolOverlay, kid)
      else if ("iconLabel" in kid && "pressScale" in kid) {
        add(lateIcon, kid)
        if (kid.parent && String(kid.parent.moduleName) === "omarchy.keyboard-layout") add(languageLabel, kid)
      }
      else if ("variant" in kid && "isMax" in kid && podsWidget(kid)) add(podsTint, kid, { widget: podsWidget(kid) })
      walk(kid, depth + 1)
    }
  }

  function decorate() {
    var top = root
    while (top.parent) top = top.parent
    root.pills = root.pills.filter(function(p) { return !!p })
    root.extras = root.extras.filter(function(p) { return !!p })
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
    var made = pills.concat(extras)
    for (var i = 0; i < made.length; i++) if (made[i] && typeof made[i].destroy === "function") made[i].destroy()
  }
}
