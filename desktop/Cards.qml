import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Hyprland
import Quickshell.Services.Mpris
import qs.Commons as Commons

// Glass cards on the widest screen's desktop, shown only while its workspace is empty.
Item {
  id: root
  property var shell: null
  property var manifest: null

  readonly property var target: {
    var best = null
    for (var i = 0; i < Quickshell.screens.length; i++) {
      var s = Quickshell.screens[i]
      if (!best || s.width * s.height > best.width * best.height) best = s
    }
    return best
  }
  readonly property var monitor: target ? Hyprland.monitorFor(target) : null
  readonly property bool empty: {
    var ws = monitor ? monitor.activeWorkspace : null
    if (!ws) return false
    var list = Hyprland.toplevels.values
    for (var i = 0; i < list.length; i++)
      if (list[i].workspace && list[i].workspace.id === ws.id) return false
    return true
  }
  readonly property var dateLocale: Qt.locale(Commons.I18n.formatLocale)
  readonly property string userName: Quickshell.env("USER") || ""

  SystemClock { id: clock; precision: SystemClock.Minutes }

  // --- music
  readonly property var player: {
    var list = Mpris.players.values, first = null
    for (var i = 0; i < list.length; i++) {
      if (!list[i].trackTitle) continue
      if (list[i].isPlaying) return list[i]
      if (!first) first = list[i]
    }
    return first
  }

  // --- system load, read only while the cards are out
  property real cpu: 0
  property real ram: 0
  property real disk: 0
  property string uptime: ""
  property var lastCpu: null
  Timer { interval: 3000; repeat: true; running: root.empty; triggeredOnStart: true; onTriggered: if (!stats.running) stats.running = true }
  Process {
    id: stats
    command: ["sh", "-c", "head -1 /proc/stat; awk '/^MemTotal|^MemAvailable/{print $2}' /proc/meminfo; df -P / | awk 'NR==2{print $5}'; cut -d. -f1 /proc/uptime"]
    stdout: StdioCollector { onStreamFinished: root.readStats(text) }
  }
  function readStats(raw) {
    var l = String(raw).trim().split("\n")
    if (l.length < 5) return
    var c = l[0].trim().split(/\s+/).slice(1, 9).map(Number)
    var idle = c[3] + c[4], total = c.reduce(function(a, b) { return a + b }, 0)
    if (lastCpu && total > lastCpu.total) cpu = 1 - (idle - lastCpu.idle) / (total - lastCpu.total)
    lastCpu = { idle: idle, total: total }
    if (Number(l[1]) > 0) ram = 1 - Number(l[2]) / Number(l[1])
    disk = (parseInt(l[3], 10) || 0) / 100
    var m = Math.floor(Number(l[4]) / 60)
    uptime = m >= 1440 ? Math.floor(m / 1440) + "d " + Math.floor(m % 1440 / 60) + "h" : m >= 60 ? Math.floor(m / 60) + "h " + m % 60 + "m" : m + "m"
  }

  // --- weather, from the same service and stored place as the bar's widget
  property var weather: null
  Timer { interval: 1800000; repeat: true; running: true; triggeredOnStart: true; onTriggered: weatherProc.running = true }
  Timer { interval: 120000; repeat: true; running: root.weather === null; onTriggered: weatherProc.running = true }
  Process {
    id: weatherProc
    command: ["bash", "-c", "p=$(omarchy-weather-location 2>/dev/null); q=$(jq -rn --arg p \"$p\" '$p|@uri'); curl -fsS --max-time 8 --max-filesize 2000 \"https://wttr.in/$q?m&format=%t|%f|%h|%C\" && printf '|%s|%s' \"$p\" \"$(omarchy-weather-icon)\""]
    stdout: StdioCollector {
      onStreamFinished: {
        var p = String(text).trim().split("|")
        if (p.length < 6 || !/^[+-]?\d+°C$/.test(p[0])) return
        function cut(s) { return String(s).trim().slice(0, 40) }
        root.weather = { temp: cut(p[0]).replace("+", "").replace("C", ""), feels: cut(p[1]).replace("+", "").replace("C", ""), humidity: cut(p[2]), sky: cut(p[3]), place: cut(p[4]).normalize("NFD").replace(/[\u0300-\u036f]/g, ""), icon: cut(p[5]) }
      }
    }
  }

  function run(args) { Quickshell.execDetached(args) }

  Commons.Translations { id: strings; directory: Qt.resolvedUrl("i18n") }

  PanelWindow {
    id: desk
    screen: root.target
    visible: root.target !== null
    color: "transparent"
    anchors { top: true; bottom: true; left: true; right: true }
    exclusionMode: ExclusionMode.Normal
    exclusiveZone: 0
    WlrLayershell.layer: WlrLayer.Bottom
    WlrLayershell.namespace: "desktop-cards"
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
    mask: Region {
      Region { item: root.empty ? leftColumn : null }
      Region { item: root.empty ? rightColumn : null }
    }

    Item {
      anchors.fill: parent
      anchors.margins: 24
      opacity: root.empty ? 1 : 0
      visible: opacity > 0
      Behavior on opacity { NumberAnimation { duration: Commons.Style.duration(root.empty ? 220 : 120); easing.type: Easing.OutCubic } }

      Column {
        id: leftColumn
        anchors.left: parent.left
        anchors.top: parent.top
        spacing: 16

        Glass {
          Column {
            width: parent.width
            spacing: 18
            Row {
              spacing: 14
              Rectangle {
                width: 60; height: 60; radius: 30
                gradient: Gradient {
                  GradientStop { position: 0; color: Commons.Color.accent }
                  GradientStop { position: 1; color: "#ffb48a" }
                }
                border.width: 2; border.color: Qt.rgba(1, 1, 1, 0.5)
                Label { anchors.centerIn: parent; text: root.userName.charAt(0).toUpperCase(); font.pixelSize: 27; font.weight: Font.DemiBold; color: "white" }
              }
              Column {
                anchors.verticalCenter: parent.verticalCenter
                spacing: 3
                Label { text: strings.t(clock.hours < 5 ? "hello.night" : clock.hours < 12 ? "hello.morning" : clock.hours < 17 ? "hello.noon" : clock.hours < 22 ? "hello.evening" : "hello.night"); font.pixelSize: 19; font.weight: Font.DemiBold }
                Label { text: root.userName + "  ·  " + strings.t("up").arg(root.uptime); font.pixelSize: 13; opacity: 0.7 }
              }
            }
            Row {
              spacing: 10
              RoundButton { primary: true; glyph: "󰌾"; label: strings.t("lock"); onClicked: root.run(["omarchy-system-lock"]) }
              RoundButton { glyph: "󰒓"; onClicked: root.run(["omarchy-menu", "toggle", "root"]) }
              RoundButton { glyph: "󰐥"; onClicked: root.run(["omarchy-menu", "toggle", "system"]) }
            }
          }
        }

        Glass {
          Column {
            id: cal
            width: parent.width
            spacing: 10
            readonly property date today: clock.date
            readonly property int firstDay: root.dateLocale.firstDayOfWeek % 7
            readonly property int lead: (new Date(today.getFullYear(), today.getMonth(), 1).getDay() - firstDay + 7) % 7
            readonly property int days: new Date(today.getFullYear(), today.getMonth() + 1, 0).getDate()
            Label { text: root.dateLocale.toString(cal.today, "MMMM yyyy"); font.pixelSize: 18; font.weight: Font.DemiBold }
            Grid {
              columns: 7
              readonly property real cell: cal.width / 7
              Repeater {
                model: 7
                Label { required property int index; width: cal.width / 7; height: 26; horizontalAlignment: Text.AlignHCenter; text: root.dateLocale.dayName((index + cal.firstDay) % 7, Locale.ShortFormat).slice(0, 2); font.pixelSize: 12; opacity: 0.55 }
              }
              Repeater {
                model: cal.lead + cal.days
                Item {
                  id: day
                  required property int index
                  readonly property int number: index - cal.lead + 1
                  readonly property bool now: number === cal.today.getDate()
                  width: cal.width / 7; height: 32
                  Rectangle { visible: day.now; anchors.centerIn: parent; width: 30; height: 30; radius: 15; color: Commons.Color.accent }
                  Label { anchors.centerIn: parent; text: day.number > 0 ? Commons.I18n.formatNumber(day.number) : ""; font.pixelSize: 14; font.weight: day.now ? Font.Bold : Font.Normal; color: day.now ? Commons.Color.background : Commons.Color.foreground }
                }
              }
            }
          }
        }
      }

      Column {
        id: rightColumn
        anchors.right: parent.right
        anchors.top: parent.top
        spacing: 16

        Glass {
          Column {
            width: parent.width
            spacing: 2
            Label { width: parent.width; horizontalAlignment: Text.AlignHCenter; text: Qt.formatTime(clock.date, "HH:mm"); font.pixelSize: 78; font.weight: Font.Bold; font.features: ({ "tnum": 1 }); color: "white" }
            Label { width: parent.width; horizontalAlignment: Text.AlignHCenter; text: root.dateLocale.toString(clock.date, "dddd, d MMMM"); font.pixelSize: 16; color: "#ffcfae" }
          }
        }

        Glass {
          Row {
            spacing: 18
            Text { anchors.verticalCenter: parent.verticalCenter; textFormat: Text.PlainText; text: root.weather && root.weather.icon ? root.weather.icon : "󰖐"; font.family: Commons.Style.font.family; font.pixelSize: 46; color: "#ffd9a0" }
            Column {
              anchors.verticalCenter: parent.verticalCenter
              spacing: 2
              Label { visible: root.weather !== null; text: root.weather ? root.weather.temp : ""; font.pixelSize: 34; font.weight: Font.DemiBold }
              Label { width: 170; text: root.weather ? root.weather.place + "  ·  " + root.weather.sky : strings.t("weather.none"); font.pixelSize: 13; opacity: 0.8 }
              Label { visible: root.weather !== null; width: 170; text: root.weather ? strings.t("feels").arg(root.weather.feels) + "  ·  " + strings.t("humidity").arg(root.weather.humidity) : ""; font.pixelSize: 12; opacity: 0.6 }
            }
          }
        }

        Glass {
          Row {
            spacing: 14
            Rectangle {
              width: 62; height: 62; radius: 16
              gradient: Gradient {
                GradientStop { position: 0; color: "#ffb0d0" }
                GradientStop { position: 1; color: "#8a6bf0" }
              }
              Text { anchors.centerIn: parent; textFormat: Text.PlainText; text: "󰎈"; font.family: Commons.Style.font.family; font.pixelSize: 30; color: "white" }
              border.width: 1; border.color: Qt.rgba(1, 1, 1, 0.45)
            }
            Column {
              anchors.verticalCenter: parent.verticalCenter
              spacing: 3
              Label { width: 126; text: root.player ? root.player.trackTitle : strings.t("music.none"); font.weight: Font.DemiBold }
              Label { width: root.player ? 126 : 174; text: root.player ? (root.player.trackArtist || root.player.identity || "") : strings.t("music.hint"); font.pixelSize: 12; opacity: 0.65 }
            }
            RoundButton { visible: root.player !== null; anchors.verticalCenter: parent.verticalCenter; glyph: root.player && root.player.isPlaying ? "󰏤" : "󰐊"; onClicked: if (root.player && root.player.canTogglePlaying) root.player.togglePlaying() }
          }
        }

        Glass {
          Column {
            id: load
            width: parent.width
            spacing: 16
            Row {
              anchors.horizontalCenter: parent.horizontalCenter
              spacing: 34
              Ring { value: root.cpu; label: strings.t("cpu"); tint: Commons.Color.accent }
              Ring { value: root.ram; label: strings.t("ram"); tint: "#ffb48a" }
            }
            Item {
              width: parent.width; height: 32
              Label { text: strings.t("disk"); font.pixelSize: 13 }
              Label { anchors.right: parent.right; text: Commons.I18n.formatNumber(Math.round(root.disk * 100)) + "%"; font.pixelSize: 13 }
              Rectangle { y: 24; width: parent.width; height: 6; radius: 3; color: Qt.rgba(1, 1, 1, 0.13)
                Rectangle { width: parent.width * root.disk; height: 6; radius: 3; color: "#c9b1ff" } }
            }
          }
        }
      }
    }
  }
}
