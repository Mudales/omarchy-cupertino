import QtQuick
import qs.Commons as Commons

Rectangle {
  id: button
  property string glyph: ""
  property string label: ""
  property bool primary: false
  signal clicked()
  readonly property color ink: primary ? Commons.Color.background : Commons.Color.foreground
  width: label ? row.width + 32 : 40; height: 40; radius: 20
  color: primary ? Commons.Color.accent : Qt.rgba(1, 1, 1, area.containsMouse ? 0.24 : 0.13)
  opacity: primary && area.containsMouse ? 0.88 : 1
  scale: area.pressed ? 0.96 : 1
  Row {
    id: row
    anchors.centerIn: parent
    spacing: 8
    Text { anchors.verticalCenter: parent.verticalCenter; textFormat: Text.PlainText; text: button.glyph; font.family: Commons.Style.font.family; font.pixelSize: 17; color: button.ink }
    Label { visible: button.label !== ""; anchors.verticalCenter: parent.verticalCenter; text: button.label; font.weight: Font.DemiBold; color: button.ink }
  }
  MouseArea { id: area; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: button.clicked() }
}
