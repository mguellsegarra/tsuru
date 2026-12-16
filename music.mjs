// "Returning water". 120 BPM, sixteen columns per bar. Bit 7 is a ghost note.
export const song=Buffer.alloc(60*16*8);
const chords={
  d:[38,53,57,64], b:[34,53,57,62], f:[41,53,57,60], c:[36,52,55,62],
  g:[31,50,57,58], a:[33,52,55,60], A:[33,52,55,61], D:[38,50,57,65],
  B:[34,50,53,60], F:[41,48,55,57], G:[43,50,53,58], s:[33,52,57,62]
};
const harmony='ddbc dfbc gbdc gbsA' // sunlight
             +' dBga dcfg gbdA gs dgbs' // eclipse
             +' Fcdg bfdc gbfc dbsA Dd' // moon to dawn
             +' ddbc gbds'; // shore
const bars=harmony.replaceAll(' ','');
if(bars.length!==60)throw Error('bars: '+bars.length);
const line=[
  [0,81,6,79,8,77,14,74], [4,72,6,74,10,69], [0,65,4,69,6,72,12,74],
  [2,72,7,67,10,69,14,72], [0,74,4,77,7,79,10,81], [6,84,8,81,12,77],
  [0,74,8,72,11,69,14,67], [2,64,6,67,9,69,14,72]
];
const night=[
  [0,69,3,74,7,76,10,77,14,72], [0,69,6,65,12,69,14,72],
  [1,67,4,69,7,70,11,74], [0,76,4,72,10,69,12,67],
  [0,65,4,69,6,72,8,76,14,77], [2,76,6,72,9,67],
  [0,74,3,69,6,67,9,65,12,62], [2,64,6,67,9,69,14,73]
];
for(let b=0;b<60;b++){
  const [root,...ch]=chords[bars[b]];
  function note(i,v,n){song[960*v+16*b+i]=n;}
  function phrase(v,seq){for(let i=0;i<seq.length;i+=2)note(seq[i],v,seq[i+1]);}
  const rise=b>=34 && b<=49;
  const dark=b>=18 && b<30;
  const chorus=rise || dark || b>=4&&b<14;
  const quiet=b>=50 || b===15 || b===31;
  const fill=[13,17,25,29,33,41,45,48].includes(b);
  const pattern=rise?(b-34)%8:b%8;
  ch.forEach((n,i)=>note(0,i+1,n));
  if(chorus)phrase(0,dark?[0,root,6,root,10,root+12,14,root]:
                           rise?[0,root,3,root+12,6,root,8,root,11,root+12,14,root]:
                                [0,root,7,root+12,10,root]);
  else note(0,0,root+128);
  const pluck=[root+24,ch[1]+12,ch[2]+12,ch[0]+12,ch[1]+12,ch[2]+12,ch[0]+12,ch[1]+12];
  for(let i=0;i<8;i++){
    if(chorus || i%3===0 || (b%2 && i===5))note(i*2,4,pluck[i]+(i%3?128:0));
  }
  if(chorus || b<4)phrase(5,dark?night[(b-18)%8]:line[pattern]);
  if(!chorus && b>=14)phrase(5,[[0,69,9,76],[4,74,13,69],[2,65,8,69,14,72],[0,76,6,74]][b%4]);
  if(rise || b===16 || b===32 || b%4===3){
    phrase(6,[3,ch[1]+24,7,ch[0]+24,13,ch[2]+12,15,ch[1]+12]);
  }
  if(b===49 || b===50)phrase(6,[0,86,2,81,4,77,6,74,8,69,12,65]);
  for(let i=0;i<16;i++){
    let drums=0;
    if(!quiet && (i===0 || (rise?i%4===0:dark?[6,11,14].includes(i):chorus&&i===6)))drums|=1;
    if(chorus && (dark?i===8:rise?i%8===4:i===8))drums|=2;
    if(chorus && !(i%2))drums|=i%4?4:8;
    if(dark && i%4===3)drums|=8;
    if(fill && i>=10 && (i%2===0 || i===15))drums|=i<14?16:18;
    if((b===16 || b===32 || b===49) && !i)drums=32;
    note(i,7,drums);
  }
}
