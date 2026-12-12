import AppKit
let root = "AoAo/Characters/AoAo/PixelDetailed/"
func image(_ path:String) -> CGImage {
    let url = URL(fileURLWithPath:path+".png")
    return CGImageSourceCreateImageAtIndex(CGImageSourceCreateWithURL(url as CFURL,nil)!,0,nil)!
}
func canvas(_ w:Int=320,_ h:Int=320) -> CGContext {
    CGContext(data:nil,width:w,height:h,bitsPerComponent:8,bytesPerRow:w*4,space:CGColorSpaceCreateDeviceRGB(),bitmapInfo:CGImageAlphaInfo.premultipliedLast.rawValue)!
}
func save(_ c:CGContext,_ path:String) {
    let data = NSBitmapImageRep(cgImage:c.makeImage()!).representation(using:.png,properties:[:])!
    try! data.write(to:URL(fileURLWithPath:path+".png"))
}
let preview=canvas(1024,896)
for (row,key) in ["side","nap","belly","sun"].enumerated() {
    let source=image("concepts/v3/"+key)
    for i in 0..<8 {
        let tile=source.cropping(to:CGRect(x:i%4*source.width/4,y:i/4*source.height/2,width:443,height:443))!
        let t=canvas(443,443)
        t.draw(tile,in:CGRect(x:0,y:0,width:443,height:443))
        let p=t.data!.assumingMemoryBound(to:UInt8.self)
        var l=443,r=0,b=0
        for y in 0..<443 {
            for x in 0..<443 {
                let v=(y*443+x)*4
                let a=p[v+3]
                if a<90 { for j in 0...3 { p[v+j]=0 } }
                if a>190 { l=min(l,x);r=max(r,x);b=max(b,y) }
            }
        }
        let c=canvas()
        let scale=min(key=="sun" ? 0.70 : 0.73,304/Double(r-l))
        c.draw(t.makeImage()!,in:CGRect(x:160-Double(l+r)*scale/2,y:7-Double(442-b)*scale,width:443*scale,height:443*scale))
        save(c,root+key+String(i))
        preview.draw(c.makeImage()!,in:CGRect(x:i*128,y:(6-row)*128,width:128,height:128))
    }
}

// Ground coordinates in the stand7 drawing, origin upper left. Stance
// translates back exactly as far as the window moves. Swing lifts clear.
let standing=image(root+"stand7")
let wool=standing.cropping(to:CGRect(x:171,y:225,width:22,height:64))!
let toes=standing.cropping(to:CGRect(x:164,y:291,width:38,height:22))!
let tau=Double.pi*2
for i in 0..<24 {
    let c=canvas()
    c.translateBy(x:0,y:320); c.scaleBy(x:1,y:-1)
    let phase=Double(i)/24
    let bob=2.3*sin(2*tau*phase)
    func color(_ rgb:Int)->CGColor {
        CGColor(red:CGFloat(rgb>>16)/255,green:CGFloat((rgb>>8)&255)/255,blue:CGFloat(rgb&255)/255,alpha:1)
    }
    func leg(front:Bool,near:Bool) {
        let u=(phase+(front ? 0 : 0.22)+(near ? 0 : 0.5)).truncatingRemainder(dividingBy:1)
        let swing=max(0,(u-0.60)/0.40)
        let lift=sin(swing*Double.pi)
        let offset = u<0.60 ? 42-140*u : -42*cos(swing*Double.pi)
        let hip:Double=front ? 202 : 79
        let foot=hip+offset+(front ? 5 : -8)
        let ground=312-22*lift
        let bendX=hip+offset*0.46+(front ? -6 : -23)-lift*9
        let edge=color(0x634b41)
        let fur=color(near ? 0xd6b89f : 0xa68772)
        let stripe=color(near ? 0xab8973 : 0x876854)
        let paw=color(near ? 0xf4dfcb : 0xccb19c)
        let path=CGMutablePath()
        path.move(to:CGPoint(x:hip,y:213+bob))
        path.addQuadCurve(to:CGPoint(x:bendX,y:263-13*lift),control:CGPoint(x:hip+(front ? -8 : 16),y:241+bob))
        path.addLine(to:CGPoint(x:foot-5,y:ground-14))
        path.addLine(to:CGPoint(x:foot+8,y:ground-12))
        c.setLineCap(.round);c.setLineJoin(.round)
        func line(_ ink:CGColor,_ size:Double) {
            c.addPath(path);c.setStrokeColor(ink);c.setLineWidth(size);c.strokePath()
        }
        line(edge,32);line(fur,28)
        c.saveGState()
        c.addPath(path);c.setLineWidth(28);c.replacePathWithStrokedPath();c.clip()
        for n in 0..<4 {
            let y=238+Double(n)*14-11*lift
            c.move(to:CGPoint(x:0,y:y-10))
            c.addQuadCurve(to:CGPoint(x:320,y:y-9),control:CGPoint(x:hip,y:y+10))
            c.setStrokeColor(stripe);c.setLineWidth(6);c.strokePath()
        }
        c.saveGState()
        c.setAlpha(near ? 0.86 : 0.45)
        c.translateBy(x:hip,y:ground)
        c.concatenate(CGAffineTransform(a:1,b:0,c:offset/90,d:1,tx:offset,ty:0))
        c.scaleBy(x:1,y:-1)
        c.draw(wool,in:CGRect(x:-68,y:12,width:108,height:89))
        c.restoreGState()
        c.restoreGState()
        let oval=CGRect(x:foot-11,y:ground-22,width:36,height:21)
        c.setFillColor(paw);c.fillEllipse(in:oval)
        c.setStrokeColor(edge);c.setLineWidth(2)
        c.addArc(center:CGPoint(x:foot+11,y:ground-11),radius:10,startAngle:-1.7,endAngle:1.6,clockwise:false)
        c.strokePath()
        for j in [5,12] {
            c.move(to:CGPoint(x:foot+Double(j),y:ground-7))
            c.addLine(to:CGPoint(x:foot+Double(j)+2,y:ground-2));c.setStrokeColor(stripe);c.strokePath()
        }
        c.saveGState()
        c.translateBy(x:foot-13,y:ground)
        c.scaleBy(x:1,y:-1)
        c.setAlpha(near ? 1 : 0.65)
        c.draw(toes,in:CGRect(x:0,y:0,width:37,height:22))
        c.restoreGState()
    }
    leg(front:false,near:false);leg(front:true,near:false)
    leg(front:false,near:true);leg(front:true,near:true)
    func body(_ tail:Bool) {
        c.saveGState()
        c.translateBy(x:0,y:bob)
        if tail {
            c.translateBy(x:54,y:173);c.rotate(by:0.095*sin(tau*phase));c.translateBy(x:-54,y:-173)
            c.clip(to:CGRect(x:0,y:0,width:122,height:175))
        } else {
            c.move(to:CGPoint(x:0,y:155));c.addLine(to:CGPoint(x:122,y:131))
            c.addLine(to:CGPoint(x:122,y:0));c.addLine(to:CGPoint(x:320,y:0))
            c.addLine(to:CGPoint(x:320,y:229))
            c.addCurve(to:CGPoint(x:161,y:244),control1:CGPoint(x:230,y:214),control2:CGPoint(x:231,y:276))
            c.addLine(to:CGPoint(x:118,y:244))
            c.addCurve(to:CGPoint(x:35,y:226),control1:CGPoint(x:88,y:270),control2:CGPoint(x:45,y:265))
            c.closePath();c.clip()
        }
        c.translateBy(x:0,y:320);c.scaleBy(x:1,y:-1)
        c.draw(standing,in:CGRect(x:0,y:0,width:320,height:320))
        c.restoreGState()
    }
    body(true);body(false)
    let pix = c.data!.assumingMemoryBound(to:UInt8.self)
    for v in stride(from:0,to:320*320*4,by:4) where pix[v+3]<65 {
        for j in 0...3 { pix[v+j]=0 }
    }
    save(c,root+"stride"+String(i))
    preview.draw(c.makeImage()!,in:CGRect(x:i%8*128,y:(2-i/8)*128,width:128,height:128))
}
save(preview,"build/newposes")
