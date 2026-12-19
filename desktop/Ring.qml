import QtQuick
import QtQuick.Shapes
import qs.Commons as Commons

Item {
  id: ring
  property real value: 0
  property color tint: Commons.Color.accent
  property string label: ""
  width: 96; height: 118
  Shape {
    width: 96; height: 96
    preferredRendererType: Shape.CurveRenderer
    ShapePath {
      strokeWidth: 9; strokeColor: Qt.rgba(1, 1, 1, 0.13); fillColor: "transparent"
      PathAngleArc { centerX: 48; centerY: 48; radiusX: 42; radiusY: 42; startAngle: 0; sweepAngle: 360 }
    }
    ShapePath {
      strokeWidth: 9; strokeColor: ring.tint; fillColor: "transparent"; capStyle: ShapePath.RoundCap
      PathAngleArc { centerX: 48; centerY: 48; radiusX: 42; radiusY: 42; startAngle: -90; sweepAngle: 360 * Math.max(0.01, Math.min(1, ring.value)) }
    }
  }
  Label { width: 96; height: 96; horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter; text: Commons.I18n.formatNumber(Math.round(ring.value * 100)) + "%"; font.pixelSize: 18; font.weight: Font.DemiBold; color: Commons.Color.foreground }
  Label { y: 102; width: 96; horizontalAlignment: Text.AlignHCenter; text: ring.label; font.pixelSize: 12; opacity: 0.7 }
}
