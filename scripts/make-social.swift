import Cocoa

// Draws the GitHub social preview (1280x640 PNG). Usage: make-social <out.png>
guard CommandLine.arguments.count == 2 else {
    print("usage: make-social <out.png>")
    exit(1)
}

let width = 1280
let height = 640
guard let rep = NSBitmapImageRep(
    bitmapDataPlanes: nil, pixelsWide: width, pixelsHigh: height,
    bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true, isPlanar: false,
    colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0
) else { exit(1) }

NSGraphicsContext.saveGraphicsState()
NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: rep)

let ink = NSColor(red: 0.10, green: 0.10, blue: 0.10, alpha: 1)
let paper = NSColor(red: 0.937, green: 0.918, blue: 0.878, alpha: 1)
let keycap = NSColor(red: 0.98, green: 0.97, blue: 0.94, alpha: 1)
let keycapBase = NSColor(red: 0.78, green: 0.75, blue: 0.69, alpha: 1)
let accent = NSColor(red: 0.93, green: 0.36, blue: 0.18, alpha: 1)
let accentBase = NSColor(red: 0.62, green: 0.20, blue: 0.08, alpha: 1)

paper.setFill()
NSRect(x: 0, y: 0, width: width, height: height).fill()

let left: CGFloat = 145
let keySize: CGFloat = 150
let gap: CGFloat = 18
let baseY: CGFloat = 157

func text(_ string: String, size: CGFloat, weight: NSFont.Weight, color: NSColor) -> NSAttributedString {
    NSAttributedString(string: string, attributes: [
        .font: NSFont.systemFont(ofSize: size, weight: weight),
        .foregroundColor: color,
    ])
}

// A pressed key sits lower on its base, so less of the base shows.
func drawKey(index: Int, face: NSColor, base: NSColor, pressed: Bool, content: (NSRect) -> Void) {
    let x = left + CGFloat(index) * (keySize + gap)
    let depth: CGFloat = pressed ? 2 : 8
    base.setFill()
    NSBezierPath(roundedRect: NSRect(x: x, y: baseY, width: keySize, height: keySize + 8), xRadius: 28, yRadius: 28).fill()

    let faceRect = NSRect(x: x, y: baseY + depth, width: keySize, height: keySize)
    let path = NSBezierPath(roundedRect: faceRect, xRadius: 28, yRadius: 28)
    face.setFill()
    path.fill()
    if !pressed {
        ink.withAlphaComponent(0.12).setStroke()
        path.lineWidth = 1.5
        path.stroke()
    }
    content(faceRect)
}

drawKey(index: 0, face: ink, base: .black, pressed: true) { face in
    let config = NSImage.SymbolConfiguration(pointSize: 34, weight: .regular)
        .applying(NSImage.SymbolConfiguration(paletteColors: [.white]))
    if let globe = NSImage(systemSymbolName: "globe", accessibilityDescription: nil)?.withSymbolConfiguration(config) {
        let size = globe.size
        globe.draw(in: NSRect(x: face.minX + 20, y: face.maxY - 20 - size.height, width: size.width, height: size.height))
    }
    text("fn", size: 38, weight: .semibold, color: .white).draw(at: NSPoint(x: face.minX + 20, y: face.minY + 18))
}

let keys = [("1", "A"), ("2", "Ї"), ("3", "Ł"), ("4", "ß"), ("5", "א")]
for (offset, key) in keys.enumerated() {
    let pressed = key.0 == "2"
    drawKey(index: offset + 1, face: pressed ? accent : keycap, base: pressed ? accentBase : keycapBase, pressed: pressed) { face in
        let foreground = pressed ? NSColor.white : ink
        let digit = text(key.0, size: 26, weight: .medium, color: foreground.withAlphaComponent(pressed ? 0.8 : 0.45))
        digit.draw(at: NSPoint(x: face.minX + 20, y: face.maxY - 18 - digit.size().height))
        let glyph = text(key.1, size: 76, weight: .semibold, color: foreground)
        glyph.draw(at: NSPoint(x: face.midX - glyph.size().width / 2, y: face.minY + 18))
    }
}

text("MacSwitch", size: 78, weight: .bold, color: ink).draw(at: NSPoint(x: left - 3, y: 405))
text("fn + number picks the layout.", size: 32, weight: .regular, color: ink.withAlphaComponent(0.6))
    .draw(at: NSPoint(x: left, y: 358))

NSGraphicsContext.restoreGraphicsState()

guard let png = rep.representation(using: .png, properties: [:]) else { exit(1) }
try png.write(to: URL(fileURLWithPath: CommandLine.arguments[1]))
