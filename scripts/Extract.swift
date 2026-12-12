import AppKit
import AVFoundation
for f in ["奥奥叫"] {
let a = AVURLAsset(url:URL(fileURLWithPath:"MotionAssets/"+f+".MP4"))
let duration=try await a.load(.duration).seconds
print(f,duration)
let tr=try await a.loadTracks(withMediaType:.audio)[0]
let reader=try AVAssetReader(asset:a)
let out=AVAssetReaderTrackOutput(track:tr,outputSettings:[AVFormatIDKey:kAudioFormatLinearPCM,AVLinearPCMBitDepthKey:16,AVLinearPCMIsFloatKey:false,AVNumberOfChannelsKey:1,AVSampleRateKey:24000])
reader.add(out)
reader.startReading()
var data=Data()
while let s=out.copyNextSampleBuffer(),let b=CMSampleBufferGetDataBuffer(s) {
 var chunk=Data(count:CMBlockBufferGetDataLength(b))
 let size=chunk.count
 chunk.withUnsafeMutableBytes{_ = CMBlockBufferCopyDataBytes(b,atOffset:0,dataLength:size,destination:$0.baseAddress!)}
 data.append(chunk)
}
print(data.count,reader.error as Any)
try data.write(to:URL(fileURLWithPath:"build/voice.raw"))
}
