#!/usr/bin/env swift

import Foundation
import AppKit
import CoreGraphics

// Generate HealthSync app icon
// This creates a modern icon with a heart and sync arrows

func generateIcon(size: CGSize) -> NSImage {
    let image = NSImage(size: size)

    image.lockFocus()

    let context = NSGraphicsContext.current!.cgContext

    // Background gradient (blue to teal)
    let colorSpace = CGColorSpaceCreateDeviceRGB()
    let colors = [
        NSColor(red: 0.2, green: 0.6, blue: 1.0, alpha: 1.0).cgColor,
        NSColor(red: 0.2, green: 0.8, blue: 0.9, alpha: 1.0).cgColor
    ] as CFArray

    let gradient = CGGradient(colorsSpace: colorSpace, colors: colors, locations: [0.0, 1.0])!

    context.drawLinearGradient(
        gradient,
        start: CGPoint(x: 0, y: size.height),
        end: CGPoint(x: size.width, y: 0),
        options: []
    )

    // Add rounded corners
    let cornerRadius = size.width * 0.225 // iOS app icon corner radius
    let path = NSBezierPath(roundedRect: NSRect(origin: .zero, size: size), xRadius: cornerRadius, yRadius: cornerRadius)
    path.addClip()

    // Draw heart icon (centered, white)
    context.setFillColor(NSColor.white.cgColor)

    let heartSize = size.width * 0.4
    let heartX = (size.width - heartSize) / 2
    let heartY = size.height * 0.45

    // Draw heart shape
    let heartPath = CGMutablePath()
    let heartWidth = heartSize
    let heartHeight = heartSize * 0.9

    // Heart shape (simplified)
    heartPath.move(to: CGPoint(x: heartX + heartWidth/2, y: heartY))

    // Left curve
    heartPath.addCurve(
        to: CGPoint(x: heartX, y: heartY + heartHeight * 0.4),
        control1: CGPoint(x: heartX + heartWidth/2, y: heartY + heartHeight * 0.1),
        control2: CGPoint(x: heartX, y: heartY + heartHeight * 0.2)
    )

    // Left top curve
    heartPath.addCurve(
        to: CGPoint(x: heartX + heartWidth * 0.25, y: heartY + heartHeight * 0.7),
        control1: CGPoint(x: heartX, y: heartY + heartHeight * 0.6),
        control2: CGPoint(x: heartX + heartWidth * 0.1, y: heartY + heartHeight * 0.7)
    )

    // Top left arc
    heartPath.addArc(
        center: CGPoint(x: heartX + heartWidth * 0.25, y: heartY + heartHeight * 0.55),
        radius: heartHeight * 0.15,
        startAngle: .pi / 2,
        endAngle: -.pi / 2,
        clockwise: true
    )

    // Top center
    heartPath.addLine(to: CGPoint(x: heartX + heartWidth/2, y: heartY + heartHeight * 0.55))

    // Top right arc
    heartPath.addArc(
        center: CGPoint(x: heartX + heartWidth * 0.75, y: heartY + heartHeight * 0.55),
        radius: heartHeight * 0.15,
        startAngle: .pi,
        endAngle: 0,
        clockwise: true
    )

    // Right top curve
    heartPath.addCurve(
        to: CGPoint(x: heartX + heartWidth, y: heartY + heartHeight * 0.4),
        control1: CGPoint(x: heartX + heartWidth * 0.9, y: heartY + heartHeight * 0.7),
        control2: CGPoint(x: heartX + heartWidth, y: heartY + heartHeight * 0.6)
    )

    // Right curve
    heartPath.addCurve(
        to: CGPoint(x: heartX + heartWidth/2, y: heartY),
        control1: CGPoint(x: heartX + heartWidth, y: heartY + heartHeight * 0.2),
        control2: CGPoint(x: heartX + heartWidth/2, y: heartY + heartHeight * 0.1)
    )

    context.addPath(heartPath)
    context.fillPath()

    // Draw sync arrows (circular arrows around heart)
    context.setStrokeColor(NSColor.white.cgColor)
    context.setLineWidth(size.width * 0.035)
    context.setLineCap(.round)

    // Top right arrow
    let arrowRadius = size.width * 0.32
    let centerX = size.width / 2
    let centerY = size.height / 2

    let arrowPath1 = CGMutablePath()
    arrowPath1.addArc(
        center: CGPoint(x: centerX, y: centerY),
        radius: arrowRadius,
        startAngle: -.pi / 4,
        endAngle: .pi / 2,
        clockwise: false
    )

    context.addPath(arrowPath1)
    context.strokePath()

    // Arrow head 1
    let arrow1End = CGPoint(x: centerX, y: centerY + arrowRadius)
    let arrowHeadSize = size.width * 0.05

    let arrowHead1 = CGMutablePath()
    arrowHead1.move(to: arrow1End)
    arrowHead1.addLine(to: CGPoint(x: arrow1End.x - arrowHeadSize, y: arrow1End.y - arrowHeadSize))
    arrowHead1.move(to: arrow1End)
    arrowHead1.addLine(to: CGPoint(x: arrow1End.x + arrowHeadSize, y: arrow1End.y - arrowHeadSize))

    context.addPath(arrowHead1)
    context.strokePath()

    // Bottom left arrow
    let arrowPath2 = CGMutablePath()
    arrowPath2.addArc(
        center: CGPoint(x: centerX, y: centerY),
        radius: arrowRadius,
        startAngle: .pi * 3/4,
        endAngle: -.pi / 2,
        clockwise: false
    )

    context.addPath(arrowPath2)
    context.strokePath()

    // Arrow head 2
    let arrow2End = CGPoint(x: centerX, y: centerY - arrowRadius)

    let arrowHead2 = CGMutablePath()
    arrowHead2.move(to: arrow2End)
    arrowHead2.addLine(to: CGPoint(x: arrow2End.x - arrowHeadSize, y: arrow2End.y + arrowHeadSize))
    arrowHead2.move(to: arrow2End)
    arrowHead2.addLine(to: CGPoint(x: arrow2End.x + arrowHeadSize, y: arrow2End.y + arrowHeadSize))

    context.addPath(arrowHead2)
    context.strokePath()

    image.unlockFocus()

    return image
}

func saveIcon(image: NSImage, path: String, pixelSize: CGSize) {
    // Create a bitmap rep with exact pixel dimensions
    guard let bitmapRep = NSBitmapImageRep(
        bitmapDataPlanes: nil,
        pixelsWide: Int(pixelSize.width),
        pixelsHigh: Int(pixelSize.height),
        bitsPerSample: 8,
        samplesPerPixel: 4,
        hasAlpha: true,
        isPlanar: false,
        colorSpaceName: .deviceRGB,
        bytesPerRow: 0,
        bitsPerPixel: 0
    ) else {
        print("Failed to create bitmap rep")
        return
    }

    // Draw into the bitmap context
    NSGraphicsContext.saveGraphicsState()
    NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: bitmapRep)

    // Draw the image at the exact pixel size
    image.draw(in: NSRect(origin: .zero, size: pixelSize))

    NSGraphicsContext.restoreGraphicsState()

    // Save as PNG
    guard let pngData = bitmapRep.representation(using: .png, properties: [:]) else {
        print("Failed to create PNG data")
        return
    }

    do {
        try pngData.write(to: URL(fileURLWithPath: path))
        print("✅ Saved: \(path) (\(Int(pixelSize.width))x\(Int(pixelSize.height)))")
    } catch {
        print("❌ Error saving \(path): \(error)")
    }
}

// iOS App Icon Sizes (final pixel dimensions)
let iconSizes: [(pixels: CGFloat, name: String)] = [
    // iPhone
    (120, "Icon-60@2x.png"),   // 120x120 (60pt @2x)
    (180, "Icon-60@3x.png"),   // 180x180 (60pt @3x)

    // iPad
    (76, "Icon-76.png"),       // 76x76 (76pt @1x)
    (152, "Icon-76@2x.png"),   // 152x152 (76pt @2x)
    (167, "Icon-83.5@2x.png"), // 167x167 (83.5pt @2x)

    // App Store
    (1024, "Icon-1024.png"),   // 1024x1024

    // Spotlight & Settings
    (80, "Icon-40@2x.png"),    // 80x80 (40pt @2x)
    (120, "Icon-40@3x.png"),   // 120x120 (40pt @3x)
    (58, "Icon-29@2x.png"),    // 58x58 (29pt @2x)
    (87, "Icon-29@3x.png"),    // 87x87 (29pt @3x)

    // Notification
    (40, "Icon-20@2x.png"),    // 40x40 (20pt @2x)
    (60, "Icon-20@3x.png"),    // 60x60 (20pt @3x)

    // iPad specific
    (20, "Icon-20@1x.png"),    // 20x20 (20pt @1x)
    (40, "Icon-40@1x.png"),    // 40x40 (40pt @1x)
    (29, "Icon-29@1x.png"),    // 29x29 (29pt @1x)
]

// Output directory
let outputDir = "/Users/lucashanson/Documents/Github/health-tracking-app/HealthSync/HealthSync/Assets.xcassets/AppIcon.appiconset"

// Create output directory if needed
try? FileManager.default.createDirectory(atPath: outputDir, withIntermediateDirectories: true)

print("🎨 Generating HealthSync App Icons...")
print("")

// Generate all icon sizes
for (pixels, filename) in iconSizes {
    let iconSize = CGSize(width: pixels, height: pixels)
    let icon = generateIcon(size: iconSize)
    let path = "\(outputDir)/\(filename)"
    saveIcon(image: icon, path: path, pixelSize: iconSize)
}

print("")
print("✅ All icons generated successfully!")
print("📁 Location: \(outputDir)")
print("")
print("Next steps:")
print("1. Open Xcode project")
print("2. Select Assets.xcassets > AppIcon")
print("3. Icons should now appear")
print("4. Build and run the app")
