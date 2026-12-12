import AppKit
let root = "AoAo/Characters/AoAo/PixelDetailed/"
func context(_ w:Int,_ h:Int) -> CGContext {
    CGContext(data:nil,width:w,height:h,bitsPerComponent:8,bytesPerRow:4*w,
              space:CGColorSpaceCreateDeviceRGB(),bitmapInfo:CGImageAlphaInfo.premultipliedLast.rawValue)!
}
func source(_ name:String) -> CGImage {
    let url = URL(fileURLWithPath:"concepts/v2/"+name+".png")
    return CGImageSourceCreateImageAtIndex(CGImageSourceCreateWithURL(url as CFURL,nil)!,0,nil)!
}
func save(_ c:CGContext,_ name:String) {
    let data = NSBitmapImageRep(cgImage:c.makeImage()!).representation(using:.png,properties:[:])!
    try! data.write(to:URL(fileURLWithPath:name+".png"))
}
let bed = context(768,256)
bed.draw(source("bed"),in:CGRect(x:0,y:0,width:768,height:256))
save(bed,root+"bed")
let preview = context(8*128,6*128)
for (row,key) in ["walk","pet","sleep","rise","wash","stand"].enumerated() {
    let sheet = source(key)
    for i in 0..<8 {
        let tile = sheet.cropping(to:CGRect(x:i%4*sheet.width/4,y:i/4*sheet.height/2,width:sheet.width/4,height:sheet.height/2))!
        let w = tile.width, h = tile.height
        let scan = context(w,h)
        scan.draw(tile,in:CGRect(x:0,y:0,width:w,height:h))
        let p = scan.data!.assumingMemoryBound(to:UInt8.self)
        var x0=w, y0=h, x1=0, y1=0
        for y in 0..<h {
            for x in 0..<w where p[(y*w+x)*4+3]>160 {
                x0=min(x0,x); y0=min(y0,y); x1=max(x1,x); y1=max(y1,y)
            }
        }
        let width = Double(x1-x0+1), height = Double(y1-y0+1)
        precondition(width>180 && height>140)
        let factor:Double
        switch key {
        case "walk": factor = 247/height
        case "stand": factor = min(310/width,Double([305,300,290,275,250,234,240,247][i])/height)
        case "rise": factor = [0.96,0.96,0.96,0.97,0.98,0.98,0.97,0.96][i]*320/width
        case "sleep": factor = min(0.96*320/width,0.96*320/415)
        default: factor = 305/height
        }
        let c = context(320,320)
        let center = (Double(x0)+width/2)
        let left = 160-center*factor
        let bottom = 7-Double(h-1-y1)*factor
        c.interpolationQuality = .high
        c.draw(tile,in:CGRect(x:left,y:bottom,width:Double(w)*factor,height:Double(h)*factor))
        save(c,root+key+String(i))
        preview.draw(c.makeImage()!,in:CGRect(x:i*128,y:(5-row)*128,width:128,height:128))
    }
}
save(preview,"build/atlas")
