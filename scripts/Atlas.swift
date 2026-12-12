import AppKit
let root = "AoAo/Characters/AoAo/PixelDetailed/"
func load(_ name: String) -> CGImage {
    let url = URL(fileURLWithPath: "concepts/\(name).png")
    return CGImageSourceCreateImageAtIndex(CGImageSourceCreateWithURL(url as CFURL,nil)!,0,nil)!
}
func render(_ name: String, _ size: Int, _ draw: (CGContext) -> Void) {
    let c = CGContext(data:nil,width:size,height:size,bitsPerComponent:8,bytesPerRow:0,
                      space:CGColorSpaceCreateDeviceRGB(),bitmapInfo:CGImageAlphaInfo.premultipliedLast.rawValue)!
    c.scaleBy(x:CGFloat(size)/887,y:CGFloat(size)/887)
    c.interpolationQuality = .high
    draw(c)
    let data = NSBitmapImageRep(cgImage:c.makeImage()!).representation(using:.png,properties:[:])!
    try! data.write(to:URL(fileURLWithPath:name+".png"))
}
let base = load("base"), frames = load("frames")
let rest = base.cropping(to:CGRect(x:0,y:0,width:887,height:887))!
let face = rest.cropping(to:CGRect(x:361,y:0,width:468,height:468))!
for pose in ["idle","blink","tail","happy"] {
    render(root+pose,512) { c in
        if pose == "happy" {
            c.draw(base,in:CGRect(x:-814,y:0,width:1774,height:887))
            return
        }
        c.draw(rest,in:CGRect(x:0,y:0,width:887,height:887))
        if pose == "blink" {
            c.clip(to:CGRect(x:475,y:634,width:242,height:75))
            c.draw(frames,in:CGRect(x:49,y:0,width:1774,height:887))
        }
        if pose == "tail" {
            let tip = CGRect(x:455,y:0,width:335,height:208)
            c.clip(to:tip)
            c.clear(tip)
            c.draw(frames,in:CGRect(x:-791,y:0,width:1774,height:887))
        }
    }
}
render(root+"face",96){$0.draw(face,in:CGRect(x:0,y:0,width:887,height:887))}
for points in [16,32,128,256,512] {
    for scale in [1,2] {
        let suffix = scale == 1 ? "" : "@2x"
        render("build/AoAo.iconset/icon_\(points)x\(points)\(suffix)",points*scale) { c in
            let box = CGRect(x:84,y:84,width:719,height:719)
            c.addPath(CGPath(roundedRect:box,cornerWidth:165,cornerHeight:165,transform:nil))
            c.clip()
            c.setFillColor(red:0.77,green:0.89,blue:0.96,alpha:1)
            c.fill(box)
            c.draw(face,in:CGRect(x:84,y:26,width:719,height:719))
        }
    }
}
