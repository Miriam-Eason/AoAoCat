import Foundation
import ImageIO
import UniformTypeIdentifiers
let url = URL(fileURLWithPath:"docs/AoAo-motion.gif")
var frames:[(String,Double)] = []
func run(_ name:String,_ order:[Int],_ time:Double) {
    for i in order { frames.append((name+String(i),time)) }
}
frames.append(("idle",0.8))
run("stand",Array(0...7),0.07)
for _ in 0..<3 { run("stride",(0..<24).map{($0+11)%24},0.03) }
run("stand",Array((0...7).reversed()),0.07)
run("sleep",Array(0...5),0.12)
run("side",Array(0...7),0.15)
run("side",[7],0.7)
run("side",Array((0...6).reversed()),0.13)
run("nap",Array(0...7),0.14)
run("nap",[7],0.7)
run("belly",Array(0...7),0.14)
run("belly",[7],1.3)
run("belly",Array((0...6).reversed()),0.12)
run("sleep",Array((0...7).reversed()),0.12)
run("sun",Array(0...7),0.15)
run("sun",[7],1.1)
run("sun",Array((0...6).reversed()),0.15)
var x = 16.0
let dest = CGImageDestinationCreateWithURL(url as CFURL,UTType.gif.identifier as CFString,frames.count,nil)!
CGImageDestinationSetProperties(dest,[kCGImagePropertyGIFDictionary:[kCGImagePropertyGIFLoopCount:0]] as CFDictionary)
for (pose,delay) in frames {
    let file = URL(fileURLWithPath:"AoAo/Characters/AoAo/PixelDetailed/"+pose+".png")
    let img = CGImageSourceCreateImageAtIndex(CGImageSourceCreateWithURL(file as CFURL,nil)!,0,nil)!
    let c = CGContext(data:nil,width:480,height:224,bitsPerComponent:8,bytesPerRow:0,space:CGColorSpaceCreateDeviceRGB(),bitmapInfo:CGImageAlphaInfo.premultipliedLast.rawValue)!
    c.setFillColor(red:0.85,green:0.92,blue:0.96,alpha:1)
    c.fill(CGRect(x:0,y:0,width:480,height:224))
    c.interpolationQuality = .high
    if pose.hasPrefix("stride") { x += 3.5 }
    c.draw(img,in:CGRect(x:x,y:16,width:192,height:192))
    CGImageDestinationAddImage(dest,c.makeImage()!,[kCGImagePropertyGIFDictionary:[kCGImagePropertyGIFDelayTime:delay]] as CFDictionary)
}
precondition(CGImageDestinationFinalize(dest))
