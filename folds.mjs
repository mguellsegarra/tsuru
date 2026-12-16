// A single half of the hand-folded bird, in metres. X is mirrored along the keel.
const paper=[
  [0,.24,.04], [0,-.14,.38], [0,-.2,-.26], [.165,.025,.02], [.065,.03,-.36],
  [0,.07,-.95], [.055,.11,.23], [.036,.56,.65], [0,.63,.67], [0,.46,.91],
  [.14,.01,.34], [.16,.02,-.27], [.54,.18,.14], [1.27,.23,-.36],
  [.65,.045,-.42], [.37,.095,-.27], [.26,-.015,-.47], [.97,.14,-.39]
];
// Vertex indices and paper value. Creases are real planes, not a texture.
const triangles=[
  [0,3,4,8], [0,4,5,5], [1,2,3,1], [2,3,4,3], [2,4,5,8],
  [1,3,6,4], [0,3,6,9], [1,6,7,6], [1,7,8,3], [0,6,8,8], [6,7,8,10],
  [7,8,9,11], [1,3,10,4], [3,10,12,9], [3,11,12,6], [11,12,15,8],
  [3,4,11,6],[2,4,11,2],[3,6,10,8],
  [11,15,16,3], [12,13,15,10], [13,15,17,7], [14,15,17,4], [14,15,16,6]
];
// Half-shrine: x,y,z, half extents, material and profile (batter/curved cap).
const gate=[];
function beam(x,y,z,w,h,d,m,form=0){
  gate.push([x,y,w,h],[z,d,m,form]);
}
beam(4.13,3.35,0,.288,3.35,.295,1,1);
beam(4.13,.27,0,.5,.27,.47,0);
beam(4.13,.78,0,.354,.33,.35,0,1);
beam(4.13,1.12,0,.365,.044,.36,2,1);
beam(4.13,5.99,0,.399,.12,.42,0,1);
beam(2.53,5.22,0,2.53,.2,.18,1);
beam(2.46,5.435,0,2.46,.027,.195,2);
beam(.15,5.92,0,.15,.55,.24,1);
beam(.27,5.84,-.34,.27,.62,.075,2);
beam(.23,5.84,-.424,.23,.56,.02,0);
beam(.04,5.89,-.46,.04,.29,.01,2);
for(let i=0;i<8;i++){
  beam((i+.5)*.75,6.58,0,.375,.226,.48,1,2);
  beam((i+.5)*.8,6.965,0,.4,.17,.66,0,2);
  beam((i+.5)*.79,6.79,0,.395,.031,.655,2,2);
}
beam(3.14,4.66,0,.015,.4,.02,0);
beam(3.14,4.22,0,.205,.3,.18,3);
for(let i of [3.885,4.555])beam(3.14,i,0,.225,.04,.21,0);
beam(3.14,3.75,0,.024,.13,.025,2);
beam(2,.94,0,2,.156,.15,4);
beam(2,.37,0,2,.087,.1,4);
beam(1.88,.52,0,.09,.52,.13,4);
// A geometric monoline alphabet. One hex pair per point on a 10 x 14 grid.
const pen={
  0:'307091a3ab9d7e3e1d0b031130', 1:'04505e.1e9e', 2:'0311307091a3a5870eae',
  3:'00a0467697a9ab9d7e3e1d0b', 4:'8e800aaa', 5:'a010067697a9ab9d7e3e1d0b',
  6:'80604217090b1d3e7e9daba997763617', 7:'00a02e', 8:'2705033070a3a58727.27090b3e7eaba987',
  9:'2e4e6c97a5a391703011030517387897', '/':'900e',
  A:'0e50ae.2989', B:'007091a3957707.7798aa9c7e0e00', C:'a2703011030b1d3e7eac',
  D:'000e6e9caaa4926000', E:'a0000eae.0787', F:'a0000e.0787', H:'000e.a0ae.07a7',
  I:'505e', L:'000eae', N:'0e00aea0', O:'307091a3ab9d7e3e1d0b031130', P:'0e007091a3a4967707',
  R:'0e007091a3a4967707.57ae', S:'a1816030110315377798aa9c7e4e2e0d',
  T:'00a0.505e', U:'00091b2d4e6e8d9ba9a0', V:'005ea0', Y:'0057a0.575e'
};
const glyphs=Object.keys(pen);
const strokes=Buffer.alloc(glyphs.length*32);
for(const [g,letter] of glyphs.entries()){
  let cursor=0;
  for(const stroke of pen[letter].split('.')){
    if(stroke.length%2)throw Error(letter);
    for(let j=0;j<stroke.length-2;j+=2){
      if(cursor===16)throw Error('glyph too long: '+letter);
      const line=parseInt(stroke.slice(j,j+4),16);
      if((line>>8)===(line&255))continue;
      strokes.writeUInt16LE(line,g*32+cursor++*2);
    }
  }
}
const captions=['TSURU','ENTER TO FLY','A / D   STEER    SPACE   DIVE','** / 40','BEST  ##','PAUSED','ENTER TO RETRY','HOLD SPACE'];
const words=Buffer.alloc(captions.length*32,255);
captions.forEach((s,k)=>{
  words[k*32]=s.length;
  [...s].forEach((ch,i)=>{
    const v=ch===' '?255:ch==='*'?100+i:ch==='#'?102+i-6:glyphs.indexOf(ch);
    if(v<0)throw Error(ch);
    words[k*32+1+i]=v;
  });
});
const floats=values=>Buffer.from(new Float32Array(values.flat()).buffer);
export const models=Buffer.concat([floats(paper.map(p=>[...p,0])),
  Buffer.from(new Int32Array(triangles.flat()).buffer),floats(gate),strokes,words]);
export const cfg={PAPER:paper.length,TRI:triangles.length,BOX:gate.length/2,
  GLYPHS:glyphs.length,ISLANDS:22*512,SHRINES:14*768,FLOCK:triangles.length*163,PARTS:896};
