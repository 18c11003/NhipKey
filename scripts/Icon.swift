// Copyright (C) 2026 18c11003 and NhipKey contributors
// SPDX-License-Identifier: GPL-3.0-only

import AppKit

func render(_ size: Int, menu: Bool = false) -> NSBitmapImageRep {
    let bitmap = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: size, pixelsHigh: size,
        bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true, isPlanar: false,
        colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)!
    NSGraphicsContext.saveGraphicsState()
    defer { NSGraphicsContext.restoreGraphicsState() }
    NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: bitmap)
    let scale = CGFloat(size) / (menu ? 760 : 1024)
    NSGraphicsContext.current!.cgContext.scaleBy(x: scale, y: scale)
    if menu {
        NSGraphicsContext.current!.cgContext.translateBy(x: -132, y: -132)
    } else {
        let bg = NSBezierPath(roundedRect: NSRect(x: 65, y: 65, width: 894, height: 894),
                              xRadius: 210, yRadius: 210)
        NSGradient(starting: NSColor(srgbRed: 0.06, green: 0.37, blue: 0.34, alpha: 1),
                   ending: NSColor(srgbRed: 0.02, green: 0.18, blue: 0.19, alpha: 1))!
            .draw(in: bg, angle: -80)
    }
    (menu ? NSColor.black : .white).setStroke()
    let mark = NSBezierPath()
    mark.lineWidth = 112
    mark.lineCapStyle = .round
    mark.move(to: NSPoint(x: 308, y: 310))
    mark.line(to: NSPoint(x: 308, y: 705))
    mark.move(to: NSPoint(x: 308, y: 501))
    mark.curve(to: NSPoint(x: 716, y: 501), controlPoint1: NSPoint(x: 308, y: 790),
               controlPoint2: NSPoint(x: 716, y: 790))
    mark.line(to: NSPoint(x: 716, y: 470))
    mark.stroke()
    (menu ? NSColor.black : NSColor(srgbRed: 1, green: 0.53, blue: 0.33, alpha: 1)).setFill()
    NSBezierPath(ovalIn: NSRect(x: 653, y: 227, width: 126, height: 126)).fill()
    return bitmap
}

let folder = URL(fileURLWithPath: CommandLine.arguments[1], isDirectory: true)
// ICNS uses a four-byte type and a big-endian length including the header.
func block(_ type: String, _ data: Data) -> Data {
    var length = UInt32(data.count + 8).bigEndian
    return Data(type.utf8) + Data(bytes: &length, count: 4) + data
}
var images = Data()
for (type, size) in [("icp4",16), ("icp5",32), ("ic11",32), ("ic12",64), ("ic07",128),
                      ("ic08",256), ("ic13",256), ("ic09",512), ("ic14",512), ("ic10",1024)] {
    images += block(type, render(size).representation(using: .png, properties: [:])!)
}
try block("icns", images).write(to: folder.appendingPathComponent("NhipKey.icns"))
let menu = render(36, menu: true)
menu.size = NSSize(width: 18, height: 18)
try menu.tiffRepresentation!.write(to: folder.appendingPathComponent("Menu.tiff"))
