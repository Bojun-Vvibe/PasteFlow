import Cocoa

// Generate PasteFlow app icons at all required sizes
func generateIcon(size: Int, scale: Int) -> NSImage {
    let pixelSize = size * scale
    let image = NSImage(size: NSSize(width: pixelSize, height: pixelSize))

    image.lockFocus()

    let rect = NSRect(x: 0, y: 0, width: pixelSize, height: pixelSize)
    let s = CGFloat(pixelSize)

    // === Background: rounded rect with rich gradient ===
    let cornerRadius = s * 0.22
    let bgPath = NSBezierPath(roundedRect: rect, xRadius: cornerRadius, yRadius: cornerRadius)

    // Deep indigo to vibrant teal gradient
    let gradient = NSGradient(colors: [
        NSColor(red: 0.20, green: 0.10, blue: 0.55, alpha: 1.0),  // Deep indigo
        NSColor(red: 0.15, green: 0.30, blue: 0.75, alpha: 1.0),  // Royal blue
        NSColor(red: 0.10, green: 0.55, blue: 0.80, alpha: 1.0),  // Ocean blue
        NSColor(red: 0.15, green: 0.75, blue: 0.70, alpha: 1.0),  // Teal
    ])!
    gradient.draw(in: bgPath, angle: -45)

    // === Subtle inner glow ===
    let glowRect = NSRect(x: s * 0.05, y: s * 0.05, width: s * 0.9, height: s * 0.9)
    let glowRadius = s * 0.19
    let glowPath = NSBezierPath(roundedRect: glowRect, xRadius: glowRadius, yRadius: glowRadius)
    NSColor(white: 1.0, alpha: 0.06).setFill()
    glowPath.fill()

    // === Clipboard body (white, semi-transparent) ===
    let clipW = s * 0.48
    let clipH = s * 0.52
    let clipX = s * 0.26
    let clipY = s * 0.16
    let clipRect = NSRect(x: clipX, y: clipY, width: clipW, height: clipH)
    let clipPath = NSBezierPath(roundedRect: clipRect, xRadius: s * 0.04, yRadius: s * 0.04)
    NSColor(white: 1.0, alpha: 0.92).setFill()
    clipPath.fill()

    // === Clipboard clip (top tab) ===
    let tabW = s * 0.22
    let tabH = s * 0.08
    let tabX = s * 0.39
    let tabY = clipY + clipH - tabH * 0.5
    let tabRect = NSRect(x: tabX, y: tabY, width: tabW, height: tabH)
    let tabPath = NSBezierPath(roundedRect: tabRect, xRadius: s * 0.03, yRadius: s * 0.03)
    NSColor(white: 1.0, alpha: 0.95).setFill()
    tabPath.fill()
    NSColor(red: 0.15, green: 0.30, blue: 0.75, alpha: 0.5).setStroke()
    tabPath.lineWidth = s * 0.01
    tabPath.stroke()

    // === Text lines on clipboard ===
    let lineColor = NSColor(red: 0.15, green: 0.30, blue: 0.75, alpha: 0.25)
    lineColor.setFill()

    let lineH = s * 0.025
    let lineStartY = clipY + clipH - s * 0.16
    let lineX = clipX + s * 0.05
    let lineWidths: [CGFloat] = [0.34, 0.28, 0.24, 0.30]

    for (i, w) in lineWidths.enumerated() {
        let ly = lineStartY - CGFloat(i) * s * 0.06
        let lineRect = NSRect(x: lineX, y: ly, width: s * w, height: lineH)
        let linePath = NSBezierPath(roundedRect: lineRect, xRadius: lineH / 2, yRadius: lineH / 2)
        linePath.fill()
    }

    // === Flow arrow (right side, swooping curve) ===
    let arrow = NSBezierPath()
    let arrowStartX = s * 0.58
    let arrowStartY = s * 0.62

    arrow.move(to: NSPoint(x: arrowStartX, y: arrowStartY))
    arrow.curve(to: NSPoint(x: s * 0.82, y: s * 0.42),
                controlPoint1: NSPoint(x: s * 0.72, y: s * 0.65),
                controlPoint2: NSPoint(x: s * 0.83, y: s * 0.55))
    arrow.curve(to: NSPoint(x: s * 0.68, y: s * 0.24),
                controlPoint1: NSPoint(x: s * 0.81, y: s * 0.32),
                controlPoint2: NSPoint(x: s * 0.75, y: s * 0.25))

    NSColor(white: 1.0, alpha: 0.95).setStroke()
    arrow.lineWidth = s * 0.032
    arrow.lineCapStyle = .round
    arrow.lineJoinStyle = .round
    arrow.stroke()

    // Arrow head
    let arrowHead = NSBezierPath()
    arrowHead.move(to: NSPoint(x: s * 0.72, y: s * 0.28))
    arrowHead.line(to: NSPoint(x: s * 0.68, y: s * 0.24))
    arrowHead.line(to: NSPoint(x: s * 0.72, y: s * 0.20))
    NSColor(white: 1.0, alpha: 0.95).setStroke()
    arrowHead.lineWidth = s * 0.028
    arrowHead.lineCapStyle = .round
    arrowHead.lineJoinStyle = .round
    arrowHead.stroke()

    // === Small sparkle dots ===
    let dotColor = NSColor(white: 1.0, alpha: 0.7)
    dotColor.setFill()
    let dotPositions: [(CGFloat, CGFloat, CGFloat)] = [
        (0.78, 0.72, 0.018),
        (0.85, 0.58, 0.012),
        (0.72, 0.78, 0.010),
    ]
    for (dx, dy, dr) in dotPositions {
        let dotRect = NSRect(x: s * dx, y: s * dy, width: s * dr, height: s * dr)
        let dotPath = NSBezierPath(ovalIn: dotRect)
        dotPath.fill()
    }

    image.unlockFocus()
    return image
}

func savePNG(image: NSImage, path: String) {
    guard let tiffData = image.tiffRepresentation,
          let bitmap = NSBitmapImageRep(data: tiffData),
          let pngData = bitmap.representation(using: .png, properties: [:]) else {
        print("Failed to create PNG for \(path)")
        return
    }
    do {
        try pngData.write(to: URL(fileURLWithPath: path))
        print("Saved: \(path)")
    } catch {
        print("Error saving \(path): \(error)")
    }
}

// Icon sizes required by macOS
let sizes: [(size: Int, scale: Int, suffix: String)] = [
    (16, 1, "16x16"),
    (16, 2, "16x16@2x"),
    (32, 1, "32x32"),
    (32, 2, "32x32@2x"),
    (128, 1, "128x128"),
    (128, 2, "128x128@2x"),
    (256, 1, "256x256"),
    (256, 2, "256x256@2x"),
    (512, 1, "512x512"),
    (512, 2, "512x512@2x"),
]

let outputDir = CommandLine.arguments.count > 1 ? CommandLine.arguments[1] : "/tmp/PasteFlowIcons"

try? FileManager.default.createDirectory(atPath: outputDir, withIntermediateDirectories: true)

for spec in sizes {
    let image = generateIcon(size: spec.size, scale: spec.scale)
    let filename = "icon_\(spec.suffix).png"
    savePNG(image: image, path: "\(outputDir)/\(filename)")
}

print("Done! Icons saved to \(outputDir)")
