// Input is local 24kHz mono signed PCM, decoded from 奥奥叫.MP4.
const fs=require('fs')
const raw=fs.readFileSync('build/voice.raw')
let s=Float64Array.from(new Int16Array(raw.buffer,raw.byteOffset,raw.byteLength/2))
// Cascaded high-pass stages suppress low frequency room rumble.
for(let i=0;i<4;i++){let v=0;s=s.map(x=>{v+=.083*(x-v);return x-v})}
for(const [name,a,b] of [['hello',.43,1.38],['answer',3.23,4.25],['chirp',5.67,6.49]]){
 const src=s.slice(Math.round(a*24000),Math.round(b*24000))
 const n=src.length, peak=Math.max(...src.map(Math.abs))
 const file=Buffer.alloc(44+2*n)
 file.write('RIFF');file.writeUInt32LE(file.length-8,4);file.write('WAVEfmt ',8)
 file.writeUInt32LE(16,16);file.writeUInt16LE(1,20);file.writeUInt16LE(1,22)
 file.writeUInt32LE(24000,24);file.writeUInt32LE(48000,28);file.writeUInt16LE(2,32)
 file.writeUInt16LE(16,34);file.write('data',36);file.writeUInt32LE(2*n,40)
 let average=0
 src.forEach((x,i)=>{
   average+=(x*x-average)*.003
   const gain=Math.min(1,average/2100)*Math.min(1,i/1100,(n-1-i)/1800)
   file.writeInt16LE(Math.round(23500*x*gain/peak),44+i*2)
 })
 fs.writeFileSync('AoAo/Characters/AoAo/PixelDetailed/'+name+'.wav',file)
}
