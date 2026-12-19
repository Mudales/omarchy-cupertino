.pragma library

// Round, macOS-like symbols for the bar, drawn on a 24x24 grid and keyed by the
// icon-font code point each one stands in for. f: filled, s: stroked (2 wide,
// round ends), df/ds: the same at low opacity, for the "off" part of a symbol.
// A code point that isn't here keeps the glyph Omarchy draws.

function circle(x, y, r) {
  return "M" + (x - r) + " " + y + "a" + r + " " + r + " 0 1 0 " + (2 * r) + " 0a" + r + " " + r + " 0 1 0 " + (-2 * r) + " 0Z"
}
function box(x, y, w, h, r) {
  return "M" + (x + r) + " " + y + "h" + (w - 2 * r) + "a" + r + " " + r + " 0 0 1 " + r + " " + r + "v" + (h - 2 * r)
    + "a" + r + " " + r + " 0 0 1 " + (-r) + " " + r + "h" + (2 * r - w) + "a" + r + " " + r + " 0 0 1 " + (-r) + " " + (-r)
    + "v" + (2 * r - h) + "a" + r + " " + r + " 0 0 1 " + r + " " + (-r) + "Z"
}

var slash = "M4 4L20 20"
var rune = "M7 7.5L17 16.5L12 21V3L17 7.5L7 16.5"
var speaker = "M2.5 10.2Q2.5 9 3.7 9H6.8L10.8 5.4Q12 4.4 12 6V18Q12 19.6 10.8 18.6L6.8 15H3.7Q2.5 15 2.5 13.8Z"
var wave1 = "M15.2 9.2A4.4 4.4 0 0 1 15.2 14.8"
var wave2 = "M18 6.2A8.4 8.4 0 0 1 18 17.8"
var arcs = ["M8.9 15.4A4.6 4.6 0 0 1 15.1 15.4", "M5.6 11.9A9.3 9.3 0 0 1 18.4 11.9", "M2.4 8.4A14 14 0 0 1 21.6 8.4"]
var dot = circle(12, 18.9, 1.7)
var mic = box(8.7, 2, 6.6, 12, 3.3)
var stand = "M5 11.2A7 7 0 0 0 19 11.2M12 18.2V21.5M8.5 21.5H15.5"
var cloud = "M7 19.5A4.8 4.8 0 0 1 6.5 10A6.2 6.2 0 0 1 18.2 9.4A5.1 5.1 0 0 1 17.4 19.5Z"
var highCloud = "M7 14.5A4.2 4.2 0 0 1 6.6 6.2A5.7 5.7 0 0 1 17.6 5.6A4.5 4.5 0 0 1 17.2 14.5Z"
var lowCloud = "M6.4 21A4 4 0 0 1 6 13A5.2 5.2 0 0 1 15.8 12.5A4.3 4.3 0 0 1 15.4 21Z"
var moon = "M20.5 14.6A8.8 8.8 0 1 1 9.8 3.4A7.2 7.2 0 0 0 20.5 14.6Z"
var smallMoon = "M22.5 9.6A5.4 5.4 0 1 1 15.6 2.4A4.6 4.6 0 0 0 22.5 9.6Z"
var smallSun = "M16 1.6V2.4M10.6 4L11.1 4.5M21.4 4L20.9 4.5M22.6 9.2H23M12.4 8A4 4 0 1 1 19.2 11.6"
var bell = "M12 2.5A6.2 6.2 0 0 1 18.2 8.7C18.2 13 19.4 14.4 20.2 15.6Q21 17.3 19.4 17.3H4.6Q3 17.3 3.8 15.6C4.6 14.4 5.8 13 5.8 8.7A6.2 6.2 0 0 1 12 2.5Z"

function wifi(level) {
  return { f: level > 0 ? dot : "", df: level > 0 ? "" : dot,
    s: arcs.slice(0, Math.max(0, level - 1)).join(""), ds: arcs.slice(Math.max(0, level - 1)).join("") }
}
function battery(step, charging) {
  var w = Math.max(1.6, 13.4 * step / 10)
  var cell = box(3.8, 9.3, w, 5.4, Math.min(1.4, w / 2))
  var g = { s: "M4.5 6.5H16.5A3 3 0 0 1 19.5 9.5V14.5A3 3 0 0 1 16.5 17.5H4.5A3 3 0 0 1 1.5 14.5V9.5A3 3 0 0 1 4.5 6.5ZM22.5 11V13" }
  if (charging) { g.df = cell; g.f = "M11.6 7.6L6.6 12.8H10L9 16.6L14.2 11.3H10.8Z" } else g.f = cell
  return g
}

var map = {
  0xf053: { s: "M14.8 5L8 12L14.8 19" },
  0xf054: { s: "M9.2 5L16 12L9.2 19" },

  0xf00af: { s: rune },
  0xf00b1: { s: rune, f: circle(3.6, 12, 1.6) + circle(20.4, 12, 1.6) },
  0xf00b2: { ds: rune, s: slash },

  0xf092f: wifi(0), 0xf091f: wifi(1), 0xf0922: wifi(2), 0xf0925: wifi(3), 0xf0928: wifi(4),
  0xf0929: { f: dot, ds: arcs.join("") },
  0xf092e: { df: dot, ds: arcs.join(""), s: slash },

  0xf028: { f: speaker, s: wave1 + wave2 },
  0xf027: { f: speaker, s: wave1, ds: wave2 },
  0xf026: { f: speaker, ds: wave1 + wave2 },
  0xeee8: { f: speaker, s: "M16 9.4L21.2 14.6M21.2 9.4L16 14.6" },
  0xf02cb: { s: "M3.5 15.5V12A8.5 8.5 0 0 1 20.5 12V15.5", f: box(2.5, 13.2, 5, 7.8, 2.2) + box(16.5, 13.2, 5, 7.8, 2.2) },
  0xf036c: { f: mic, s: stand },
  0xf036d: { df: mic, ds: stand, s: slash },
  0xed03: { f: mic, s: stand },
  0xefc6: { df: mic, ds: stand, s: slash },

  // Agents: sparkles
  0xf16a3: { f: "M9.8 4.2Q11 12 18.6 13.4Q11 14.8 9.8 22.6Q8.6 14.8 1 13.4Q8.6 12 9.8 4.2ZM18.8 1.2Q19.4 5 23 5.6Q19.4 6.2 18.8 10Q18.2 6.2 14.6 5.6Q18.2 5 18.8 1.2Z" },
  0xf01e7: { s: circle(12, 12, 9.3) + "M2.7 12H21.3M12 2.7A4.4 9.3 0 0 0 12 21.3A4.4 9.3 0 0 0 12 2.7" },

  0xe30d: { f: circle(12, 12, 4.6), s: "M12 2V3.6M12 20.4V22M2 12H3.6M20.4 12H22M4.9 4.9L6 6M18 18L19.1 19.1M4.9 19.1L6 18M18 6L19.1 4.9" },
  0xe32b: { f: moon },
  0xe302: { f: lowCloud, s: smallSun },
  0xe32e: { f: lowCloud + smallMoon },
  0xe33d: { f: cloud },
  0xe308: { f: highCloud, s: "M8 18.2L7 21.4M12.5 18.2L11.5 21.4M17 18.2L16 21.4" },
  0xe333: { f: highCloud, s: "M8 18.2L7 21.4M12.5 18.2L11.5 21.4M17 18.2L16 21.4" },
  0xe318: { f: highCloud, s: "M8 18.2L7 21.4M12.5 18.2L11.5 21.4M17 18.2L16 21.4" },
  0xe30a: { f: highCloud + circle(7, 19, 1.4) + circle(12, 21, 1.4) + circle(17, 19, 1.4) },
  0xe327: { f: highCloud + circle(7, 19, 1.4) + circle(12, 21, 1.4) + circle(17, 19, 1.4) },
  0xe31a: { f: highCloud + circle(7, 19, 1.4) + circle(12, 21, 1.4) + circle(17, 19, 1.4) },
  0xe3ad: { f: highCloud + circle(12, 20, 1.4), s: "M7.6 18.2L6.8 21M17 18.2L16.2 21" },
  0xe31d: { f: highCloud + "M13.4 15.4L8.6 20H11.6L10.6 23.6L15.6 18.6H12.4Z" },

  0xf009b: { df: bell, ds: "M10.4 20.8H13.6", s: slash },
  0xf050e: { f: moon },
  0xf09c: { f: box(4, 10.5, 16, 11, 3), s: "M8 10V7A4 4 0 0 1 15.6 5.4" },
  0xf07f5: { f: "M12 2L19.6 4.8Q20.4 5.1 20.4 6V11.5C20.4 16.8 16.6 20.4 12 22C7.4 20.4 3.6 16.8 3.6 11.5V6Q3.6 5.1 4.4 4.8Z" },
  0xf088c: { s: circle(12, 12, 9.3) + "M12 6.8V12L15.4 14.2" },
  0xf08b9: { s: "M5 4H19A2.5 2.5 0 0 1 21.5 6.5V14A2.5 2.5 0 0 1 19 16.5H5A2.5 2.5 0 0 1 2.5 14V6.5A2.5 2.5 0 0 1 5 4ZM8.5 20.5H15.5" },
  0xf0ec2: { s: circle(12, 12, 9.3), f: circle(12, 12, 5) },
  0xef59: { f: "M3.5 9H17V14.5A5 5 0 0 1 12 19.5H8.5A5 5 0 0 1 3.5 14.5Z", s: "M17 10.5H18.2A3 3 0 0 1 18.2 16.5H16.6M7.5 3V5.5M12.5 3V5.5" },
  0xf021: { s: "M20.5 12A8.5 8.5 0 1 1 17.6 5.6M18 2V6.2H13.8" }
}
var drain = [0xf007a, 0xf007b, 0xf007c, 0xf007d, 0xf007e, 0xf007f, 0xf0080, 0xf0081, 0xf0082, 0xf0079]
var charge = [0xf089c, 0xf0086, 0xf0087, 0xf0088, 0xf089d, 0xf0089, 0xf089e, 0xf008a, 0xf008b, 0xf0085]
for (var i = 0; i < 10; i++) { map[drain[i]] = battery(i + 1, false); map[charge[i]] = battery(i + 1, true) }

function find(text) { return text ? map[String(text).codePointAt(0)] || null : null }
