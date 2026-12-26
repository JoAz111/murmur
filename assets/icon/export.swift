// Makes the icon files for each system from the drawings beside it. Needs a Mac.
// Run from the repository: swift assets/icon/export.swift
import AppKit

let folder = URL(fileURLWithPath: "assets/icon")
let files = FileManager.default

/// The drawing at `side` pixels. The small one was made for 16 to 24. A Mac icon keeps its margin.
func png(_ side: Int, margin: Bool) throws -> Data {
    let name = side <= 24 ? "murmur-small.svg" : "murmur.svg"
    let image = NSImage(data: try Data(contentsOf: folder.appendingPathComponent(name)))!
    let bitmap = NSBitmapImageRep(
        bitmapDataPlanes: nil, pixelsWide: side, pixelsHigh: side, bitsPerSample: 8,
        samplesPerPixel: 4, hasAlpha: true, isPlanar: false, colorSpaceName: .deviceRGB,
        bytesPerRow: 0, bitsPerPixel: 0)!
    NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: bitmap)
    let whole = Double(side)
    let size = margin ? whole : whole * 1024 / 824
    let at = (whole - size) / 2
    image.draw(in: NSRect(x: at, y: at, width: size, height: size))
    NSGraphicsContext.current?.flushGraphics()
    return bitmap.representation(using: .png, properties: [:])!
}

func bytes<T: FixedWidthInteger>(_ n: T) -> Data { withUnsafeBytes(of: n.littleEndian) { Data($0) } }

// Mac
let set = files.temporaryDirectory.appendingPathComponent("murmur-\(UUID()).iconset")
try files.createDirectory(at: set, withIntermediateDirectories: true)
for side in [16, 32, 128, 256, 512] {
    try png(side, margin: true).write(to: set.appendingPathComponent("icon_\(side)x\(side).png"))
    try png(side * 2, margin: true)
        .write(to: set.appendingPathComponent("icon_\(side)x\(side)@2x.png"))
}
let tool = try Process.run(
    URL(fileURLWithPath: "/usr/bin/iconutil"),
    arguments: ["-c", "icns", set.path, "-o", folder.appendingPathComponent("murmur.icns").path])
tool.waitUntilExit()
precondition(tool.terminationStatus == 0, "iconutil failed")

// Windows: a list of sizes, then a PNG for each.
let sides = [16, 20, 24, 32, 40, 48, 64, 256]
let images = try sides.map { try png($0, margin: false) }
var ico = bytes(UInt16(0)) + bytes(UInt16(1)) + bytes(UInt16(sides.count))
var offset = 6 + 16 * sides.count
for (side, image) in zip(sides, images) {
    ico += Data([UInt8(side % 256), UInt8(side % 256), 0, 0])
    ico += bytes(UInt16(1)) + bytes(UInt16(32)) + bytes(UInt32(image.count)) + bytes(UInt32(offset))
    offset += image.count
}
images.forEach { ico += $0 }
try ico.write(to: folder.appendingPathComponent("murmur.ico"))

// Linux: the usual icon theme sizes, beside the SVG.
let linux = folder.appendingPathComponent("linux")
try files.createDirectory(at: linux, withIntermediateDirectories: true)
for side in [16, 24, 32, 48, 64, 128, 256, 512] {
    try png(side, margin: false).write(to: linux.appendingPathComponent("\(side).png"))
}
