import AppKit

// Keep the icon centres aligned with layout.py, whose origin is the top left.
let art = "AoAo/Characters/AoAo/PixelDetailed/"
for scale in [1,2] {
    let rect = CGRect(x:0,y:0,width:600,height:360)
    let bitmap = NSBitmapImageRep(bitmapDataPlanes:nil,pixelsWide:600*scale,pixelsHigh:360*scale,
        bitsPerSample:8,samplesPerPixel:4,hasAlpha:true,isPlanar:false,colorSpaceName:.deviceRGB,
        bytesPerRow:0,bitsPerPixel:0)!
    bitmap.size = rect.size
    NSGraphicsContext.saveGraphicsState()
    NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep:bitmap)
    func rgb(_ hex:Int) -> NSColor {
        NSColor(srgbRed:CGFloat(hex>>16)/255,green:CGFloat((hex>>8)&255)/255,
                blue:CGFloat(hex&255)/255,alpha:1)
    }
    NSGradient(starting:rgb(0xfff9ef),ending:rgb(0xe0f1fa))!.draw(in:rect,angle:90)
    let hill = NSBezierPath()
    hill.move(to:.zero)
    hill.line(to:CGPoint(x:0,y:68))
    hill.curve(to:CGPoint(x:600,y:72),controlPoint1:CGPoint(x:190,y:-10),controlPoint2:CGPoint(x:420,y:96))
    hill.line(to:CGPoint(x:600,y:0))
    rgb(0xf5e8d4).setFill()
    hill.fill()
    let arrow = NSBezierPath()
    arrow.move(to:NSPoint(x:258,y:215))
    arrow.line(to:NSPoint(x:341,y:215))
    arrow.move(to:NSPoint(x:323,y:233))
    arrow.line(to:NSPoint(x:341,y:215))
    arrow.line(to:NSPoint(x:323,y:197))
    arrow.lineWidth = 6
    arrow.lineJoinStyle = .round
    arrow.lineCapStyle = .round
    rgb(0x668699).setStroke()
    arrow.stroke()
    NSGraphicsContext.current!.imageInterpolation = .high
    let cat = NSImage(contentsOfFile:art+"nap7.png")!
    cat.draw(in:NSRect(x:242,y:49,width:116,height:116))
    NSGraphicsContext.restoreGraphicsState()
    let suffix = scale == 2 ? "@2x" : ""
    try bitmap.representation(using:.png,properties:[:])!.write(to:URL(fileURLWithPath:"build/installer\(suffix).png"))
}
