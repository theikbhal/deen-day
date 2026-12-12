import AppKit
let out = CommandLine.arguments[1]
try? FileManager.default.createDirectory(atPath: out, withIntermediateDirectories: true)
func png(_ s: Int) -> Data {
    let rep = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: s, pixelsHigh: s, bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true, isPlanar: false, colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)!
    NSGraphicsContext.saveGraphicsState()
    NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: rep)
    let f = CGFloat(s)
    let bg = NSBezierPath(roundedRect: NSRect(x: f*0.06, y: f*0.06, width: f*0.88, height: f*0.88), xRadius: f*0.2, yRadius: f*0.2)
    NSGradient(colors: [NSColor(red: 0.22, green: 0.52, blue: 0.96, alpha: 1), NSColor(red: 0.04, green: 0.15, blue: 0.45, alpha: 1)])!.draw(in: bg, angle: -90)
    let cres = NSImage(size: NSSize(width: f, height: f))
    cres.lockFocus()
    NSColor.white.setFill()
    NSBezierPath(ovalIn: NSRect(x: f*0.24, y: f*0.25, width: f*0.5, height: f*0.5)).fill()
    NSGraphicsContext.current?.compositingOperation = .destinationOut
    NSBezierPath(ovalIn: NSRect(x: f*0.36, y: f*0.30, width: f*0.45, height: f*0.45)).fill()
    cres.unlockFocus()
    cres.draw(in: NSRect(x: 0, y: 0, width: f, height: f))
    NSColor(red: 1, green: 0.85, blue: 0.4, alpha: 1).setFill()
    NSBezierPath(ovalIn: NSRect(x: f*0.60, y: f*0.56, width: f*0.09, height: f*0.09)).fill()
    NSGraphicsContext.restoreGraphicsState()
    return rep.representation(using: .png, properties: [:])!
}
for (name, px) in [("16x16",16),("16x16@2x",32),("32x32",32),("32x32@2x",64),("128x128",128),("128x128@2x",256),("256x256",256),("256x256@2x",512),("512x512",512),("512x512@2x",1024)] {
    try! png(px).write(to: URL(fileURLWithPath: "\(out)/icon_\(name).png"))
}
