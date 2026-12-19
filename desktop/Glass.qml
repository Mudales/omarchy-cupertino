import QtQuick
import qs.Commons as Commons

// One frosted card. Hyprland blurs what is behind it (see hypr/cupertino.lua).
Rectangle {
  default property alias content: inner.data
  property int pad: 20
  width: 290
  implicitHeight: inner.childrenRect.height + pad * 2
  height: implicitHeight
  radius: 26
  color: Commons.Util.alpha(Commons.Color.background, 0.46)
  border.width: 1
  border.color: Qt.rgba(1, 1, 1, 0.28)
  Rectangle { // light caught on the top half
    anchors.fill: parent
    anchors.margins: 1
    radius: parent.radius - 1
    gradient: Gradient {
      GradientStop { position: 0; color: Qt.rgba(1, 1, 1, 0.16) }
      GradientStop { position: 0.5; color: Qt.rgba(1, 1, 1, 0.02) }
      GradientStop { position: 1; color: Qt.rgba(1, 1, 1, 0.0) }
    }
  }
  Item { id: inner; anchors.fill: parent; anchors.margins: parent.pad }
}
