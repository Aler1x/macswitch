import Cocoa

// Draws the app icon (1024x1024 PNG): a keycap on an orange tile. Usage: make-icon <out.png>
guard CommandLine.arguments.count == 2 else {
    print("usage: make-icon <out.png>")
    exit(1)
}

let canvas: CGFloat = 1024
guard let rep = NSBitmapImageRep(
    bitmapDataPlanes: nil, pixelsWide: 1024, pixelsHigh: 1024,
    bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true, isPlanar: false,
    colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0
) else { exit(1) }

NSGraphicsContext.saveGraphicsState()
NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: rep)

let ink = NSColor(red: 0.10, green: 0.10, blue: 0.10, alpha: 1)
let body = NSBezierPath(roundedRect: NSRect(x: 100, y: 100, width: 824, height: 824), xRadius: 185, yRadius: 185)

NSGraphicsContext.saveGraphicsState()
let shadow = NSShadow()
shadow.shadowOffset = NSSize(width: 0, height: -12)
shadow.shadowBlurRadius = 24
shadow.shadowColor = NSColor.black.withAlphaComponent(0.3)
shadow.set()
NSColor.black.setFill()
body.fill()
NSGraphicsContext.restoreGraphicsState()

NSGradient(
    starting: NSColor(red: 0.96, green: 0.43, blue: 0.24, alpha: 1),
    ending: NSColor(red: 0.88, green: 0.30, blue: 0.12, alpha: 1)
)?.draw(in: body, angle: -90)

// Keycap: a darker base with the lighter face sitting on top of it.
let keyX: CGFloat = 272
let keySize: CGFloat = 480
let depth: CGFloat = 28
let baseY: CGFloat = 258
NSColor(red: 0.62, green: 0.20, blue: 0.08, alpha: 1).setFill()
NSBezierPath(roundedRect: NSRect(x: keyX, y: baseY, width: keySize, height: keySize + depth), xRadius: 100, yRadius: 100).fill()

let face = NSRect(x: keyX, y: baseY + depth, width: keySize, height: keySize)
let facePath = NSBezierPath(roundedRect: face, xRadius: 100, yRadius: 100)
NSColor(red: 0.98, green: 0.97, blue: 0.94, alpha: 1).setFill()
facePath.fill()

let symbolConfig = NSImage.SymbolConfiguration(pointSize: 220, weight: .medium)
    .applying(NSImage.SymbolConfiguration(paletteColors: [ink]))
if let globe = NSImage(systemSymbolName: "globe", accessibilityDescription: nil)?.withSymbolConfiguration(symbolConfig) {
    let size = globe.size
    globe.draw(in: NSRect(x: face.midX - size.width / 2, y: face.minY + 200, width: size.width, height: size.height))
}

let label = NSAttributedString(string: "fn", attributes: [
    .font: NSFont.systemFont(ofSize: 120, weight: .heavy),
    .foregroundColor: ink,
])
let labelSize = label.size()
label.draw(at: NSPoint(x: face.midX - labelSize.width / 2, y: face.minY + 30))

NSGraphicsContext.restoreGraphicsState()

guard let png = rep.representation(using: .png, properties: [:]) else { exit(1) }
try png.write(to: URL(fileURLWithPath: CommandLine.arguments[1]))
