import QtQuick
import QtQuick.Shapes

// One symbol from glyphs.js, in a single color.
Item {
  id: root
  property var symbol: null
  property color color: "white"
  property real size: 17

  component Layer: Shape {
    property string fill: ""
    property string line: ""
    width: 24
    height: 24
    transformOrigin: Item.TopLeft
    scale: root.size / 24
    x: (root.width - root.size) / 2
    y: (root.height - root.size) / 2
    preferredRendererType: Shape.CurveRenderer
    ShapePath { fillColor: root.color; strokeWidth: -1; fillRule: ShapePath.WindingFill; PathSvg { path: fill } }
    ShapePath {
      fillColor: "transparent"
      strokeColor: line ? root.color : "transparent"
      strokeWidth: 2
      capStyle: ShapePath.RoundCap
      joinStyle: ShapePath.RoundJoin
      PathSvg { path: line }
    }
  }
  Layer { opacity: 0.4; fill: root.symbol && root.symbol.df || ""; line: root.symbol && root.symbol.ds || "" }
  Layer { fill: root.symbol && root.symbol.f || ""; line: root.symbol && root.symbol.s || "" }
}
