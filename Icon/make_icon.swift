// Draws the app icon: swift Icon/make_icon.swift <output.iconset>
import AppKit

func render(_ pixels: Int) -> Data {
    let rep = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: pixels, pixelsHigh: pixels, bitsPerSample: 8,
                               samplesPerPixel: 4, hasAlpha: true, isPlanar: false, colorSpaceName: .deviceRGB,
                               bytesPerRow: 0, bitsPerPixel: 0)!
    NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: rep)
    NSGraphicsContext.current!.cgContext.scaleBy(x: CGFloat(pixels) / 1024, y: CGFloat(pixels) / 1024)
    func box(_ rect: NSRect, _ radius: CGFloat, _ color: NSColor) {
        color.setFill()
        NSBezierPath(roundedRect: rect, xRadius: radius, yRadius: radius).fill()
    }
    box(NSRect(x: 100, y: 100, width: 824, height: 824), 186, NSColor(srgbRed: 0.10, green: 0.11, blue: 0.17, alpha: 1))
    // Four coloured tiles, one of them lifted: a selector.
    box(NSRect(x: 232, y: 532, width: 260, height: 260), 60, NSColor(srgbRed: 0.42, green: 0.30, blue: 0.86, alpha: 1))
    box(NSRect(x: 532, y: 532, width: 260, height: 260), 60, NSColor(srgbRed: 0.83, green: 0.20, blue: 0.24, alpha: 1))
    box(NSRect(x: 232, y: 232, width: 260, height: 260), 60, NSColor(srgbRed: 0.05, green: 0.56, blue: 0.62, alpha: 1))
    box(NSRect(x: 532, y: 232, width: 260, height: 260), 60, .white)
    return rep.representation(using: .png, properties: [:])!
}

let folder = URL(fileURLWithPath: CommandLine.arguments[1])
try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
for points in [16, 32, 128, 256, 512] {
    try render(points).write(to: folder.appendingPathComponent("icon_\(points)x\(points).png"))
    try render(points * 2).write(to: folder.appendingPathComponent("icon_\(points)x\(points)@2x.png"))
}
