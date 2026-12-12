// Two soft, pitched trills. The player also accepts replacement recordings.
const fs = require('fs')
for (const [name, duration, pitch] of [['mew',.58,540],['trill',.36,405]]) {
  const n = Math.floor(44100 * duration)
  const wav = Buffer.alloc(44 + n*2)
  wav.write('RIFF'); wav.writeUInt32LE(wav.length-8,4); wav.write('WAVEfmt ',8)
  wav.writeUInt32LE(16,16); wav.writeUInt16LE(1,20); wav.writeUInt16LE(1,22)
  wav.writeUInt32LE(44100,24); wav.writeUInt32LE(88200,28)
  wav.writeUInt16LE(2,32); wav.writeUInt16LE(16,34); wav.write('data',36); wav.writeUInt32LE(n*2,40)
  let phase=0
  for(let i=0;i<n;i++) {
    const t=i/n, a=2*Math.PI*i/44100
    const f=pitch*(.88+.38*Math.sin(Math.PI*Math.pow(t,.68))-.21*t+.014*Math.sin(26*a))
    phase+=2*Math.PI*f/44100
    const envelope=Math.sin(Math.PI*t)**.82*(.86+.14*Math.cos(26*a))
    const tone=Math.sin(phase)+.38*Math.sin(2*phase)+.23*Math.sin(3*phase)+.11*Math.sin(4*phase)
    wav.writeInt16LE(Math.round(tone*envelope*13000),44+i*2)
  }
  fs.writeFileSync('AoAo/Characters/AoAo/PixelDetailed/'+name+'.wav',wav)
}
