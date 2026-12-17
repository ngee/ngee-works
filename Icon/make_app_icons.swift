import AppKit

// Draws one icon per app in the style of the ngee Works tiles. The pictures are drawn here:
// Apple does not allow its SF Symbols to be used inside app icons.
// Run: swift Icon/make_app_icons.swift <output folder>

let out = URL(fileURLWithPath: CommandLine.arguments[1])

func stroke(_ path: NSBezierPath, _ width: CGFloat) {
    path.lineWidth = width; path.lineCapStyle = .round; path.lineJoinStyle = .round; path.stroke()
}
func line(_ points: [(CGFloat, CGFloat)]) -> NSBezierPath {
    let p = NSBezierPath()
    p.move(to: NSPoint(x: points[0].0, y: points[0].1))
    for q in points.dropFirst() { p.line(to: NSPoint(x: q.0, y: q.1)) }
    return p
}
func box(_ x: CGFloat, _ y: CGFloat, _ w: CGFloat, _ h: CGFloat, _ r: CGFloat) -> NSBezierPath {
    NSBezierPath(roundedRect: NSRect(x: x, y: y, width: w, height: h), xRadius: r, yRadius: r)
}

let apps: [(String, (CGFloat, CGFloat, CGFloat), () -> Void)] = [
    ("SnapMark", (0.42, 0.30, 0.86), {
        for (cx, cy, dx, dy) in [(292.0, 732.0, 1.0, -1.0), (732, 732, -1, -1), (292, 292, 1, 1), (732, 292, -1, 1)] {
            let p = NSBezierPath()
            p.move(to: NSPoint(x: cx, y: cy + dy * 110))
            p.appendArc(from: NSPoint(x: cx, y: cy), to: NSPoint(x: cx + dx * 110, y: cy), radius: 50)
            p.line(to: NSPoint(x: cx + dx * 110, y: cy))
            stroke(p, 44)
        }
        let camera = box(352, 388, 320, 222, 44)
        camera.append(box(442, 590, 140, 56, 22))
        camera.fill()
        NSColor(srgbRed: 0.45, green: 0.33, blue: 0.86, alpha: 1).setFill()
        NSBezierPath(ovalIn: NSRect(x: 447, y: 431, width: 130, height: 130)).fill()
        NSColor.white.setFill()
        NSBezierPath(ovalIn: NSRect(x: 479, y: 463, width: 66, height: 66)).fill()
    }),
    ("CrapNuke", (0.83, 0.20, 0.24), {
        stroke(line([(312, 682), (712, 682)]), 46)
        stroke(line([(432, 690), (432, 748), (592, 748), (592, 690)]), 42)
        stroke(line([(350, 674), (378, 282), (646, 282), (674, 674)]), 46)
        for x in [442.0, 512, 582] { stroke(line([(x, 362), (x, 592)]), 36) }
    }),
    ("Gantty", (0.05, 0.56, 0.62), {
        box(318, 352, 108, 270, 26).fill()
        box(458, 352, 108, 386, 26).fill()
        box(598, 352, 108, 200, 26).fill()
        stroke(line([(290, 296), (734, 296)]), 44)
    }),
    ("NoTypo", (0.20, 0.55, 0.23), {
        let text = NSAttributedString(string: "Abc", attributes: [
            .font: NSFont.systemFont(ofSize: 350, weight: .semibold), .foregroundColor: NSColor.white])
        let size = text.size()
        text.draw(at: NSPoint(x: 512 - size.width / 2, y: 512 - size.height / 2))
    }),
    ("yPlayr", (0.86, 0.27, 0.55), {
        let p = line([(396, 312), (728, 512), (396, 712)])
        p.close(); p.fill(); stroke(p, 76)
    }),
]

for (name, (r, g, b), glyph) in apps {
    let image = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: 1024, pixelsHigh: 1024, bitsPerSample: 8,
                                 samplesPerPixel: 4, hasAlpha: true, isPlanar: false,
                                 colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)!
    NSGraphicsContext.saveGraphicsState()
    NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: image)
    let tile = box(100, 100, 824, 824, 186)
    let base = NSColor(srgbRed: r, green: g, blue: b, alpha: 1)
    NSGradient(starting: base, ending: base.blended(withFraction: 0.18, of: .white)!)!.draw(in: tile, angle: 90)
    NSColor.white.setFill(); NSColor.white.setStroke()
    glyph()
    NSGraphicsContext.restoreGraphicsState()
    try image.representation(using: .png, properties: [:])!.write(to: out.appendingPathComponent("\(name).png"))
}
