"""Use the native renderer and game loop for frame captures. No foreground or audio output."""
from pathlib import Path
import argparse, struct, subprocess
from PIL import Image
import os

os.chdir(Path(__file__).parent)
p=argparse.ArgumentParser()
p.add_argument('times',type=float,nargs='*')
p.add_argument('-w',type=int,default=1440)
p.add_argument('-H',type=int,default=960)
p.add_argument('-r',type=int,default=60)
p.add_argument('-b',type=int,default=1)
p.add_argument('--sheet',type=int)
p.add_argument('--sim',action='store_true')
p.add_argument('--bench',action='store_true')
p.add_argument('--input',action='store_true')
p.add_argument('--audio',action='store_true')
args=p.parse_args()
frames=sorted(set(round(t*args.r) for t in (args.times or [-3,2,3.55,5,8,13.7,22,30,40,55,64,85,99,105])))
mode=3 if args.sim else 4 if args.audio else 2 if args.bench else 0
opts=[args.w,args.H,args.r,mode,args.b,*frames]
if not args.input:Path('take.bin').write_bytes(struct.pack(f'<{len(opts)}i',*opts))
log=Path('compiler.log')
log.unlink(missing_ok=True)
proc=subprocess.run([str(Path('buttons.exe' if args.input else 'CHECK.exe').absolute())],timeout=100)
if proc.returncode!=0:
    if log.exists():print(log.read_text())
    raise SystemExit(f'check failed: {proc.returncode:x}')
if args.input:print('window messages OK');quit()
if args.audio:
    import numpy as np
    samples=np.fromfile('score.pcm','<i2').reshape(-1,2).astype('f')/32768
    print('seconds',len(samples)/48000,'peak',np.max(abs(samples)),'RMS dB',20*np.log10(np.mean(samples**2)**.5),'correlation',np.corrcoef(samples.T)[0,1])
    print('8s RMS:',*[round(10*np.log10(np.mean(samples[j:j+384000]**2)),2) for j in range(0,len(samples),384000)])
    quit()
if args.sim:
    print('Hz, bot, score, frames:', *struct.iter_unpack('<4i',Path('sim.bin').read_bytes()))
    quit()
times=[v[0]/1000 for v in struct.iter_unpack('<i',Path('times.bin').read_bytes())]
s=sorted(times[2:] or times)
print(f'{len(times)} frames {args.w}x{args.H}, draw + GPU wait + copy (ms): first {times[0]}, median {s[len(s)//2]}, p95 {s[int(len(s)*.95)]}, max {s[-1]}')
if args.bench:quit()
if args.sheet:
    cols=args.sheet
    th=round(520*args.H/args.w)
    out=Image.new('RGB',(cols*520,th*((len(frames)+cols-1)//cols)))
for i,frame in enumerate(frames):
    path=Path(f'frame{10000+frame}.rgba')
    im=Image.frombytes('RGBA',(args.w,args.H),path.read_bytes()).convert('RGB')
    path.unlink()
    if args.sheet:
        out.paste(im.resize((520,th), Image.Resampling.LANCZOS),(i%cols*520,i//cols*th))
    else:
        im.save(f'f{frame}.png',compress_level=2)
if args.sheet:out.save('sheet.png')
