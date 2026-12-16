cbuffer Flight {
  float Width, Height, Time, Mode;
  float X, Bank, Dive, Wind;
  float Points, Best, Chain, Pulse;
  float Calm, Mark, Origin, Level;
  int4 Gates[16];
  float4 Paper[@PAPER];
  int4 Face[@TRI];
  float4 Box[@BOX*2];
  uint4 Strokes[2*@GLYPHS];
  uint4 Words[16];
}

float Hash(float t){return frac(sin(t*13.51)*4271.7);}
float Noise(float2 a){
  float4 b=frac(sin(dot(floor(a),float2(1,131))+float4(0,1,131,132))*3183.1);
  a=frac(a);a=a*a*(3-2*a);
  float2 c=lerp(b.xz,b.yw,a.x);
  return lerp(c.x,c.y,a.y);
}
float2 Turn(float2 q,float a){return q*cos(a)+float2(-q.y,q.x)*sin(a);}
float3 Cube(float2 q,int i){
  float3 a=float3(q,i%2)*2-1;
  return i<2?a:i<4?a.zxy:a.yzx;
}

static float2 Size=float2(Width,Height);
static float Aspect=Width/Height;
static float Lens=.91*min(1,Aspect);
static float Tilt=.032*Bank*(1-Calm);
static bool Title=Mode==0;
static float Intro=smoothstep(1.36,0,Time);
static float3 Eye=float3(X*.95-.45*Bank*(1-Calm)+.4*sin(.34*Wind)*Intro,3.46-Dive*2.18-.81*Intro,0);
static float2 Offset=float2(.005*X,.024-.064*Dive-.082*Intro);
static float Chase=4.55+.32*Dive;
static float Travel=Time<2?3.8625*Time*Time:Time*18-20.55;
float GateZ(int bar){return Chase+36*bar-20.55-Travel;}
static float Night=smoothstep(24,42,Time)-smoothstep(68,94,Time);
static float Dusk=4*Night*(1-Night);
static float2 Sun=float2(.274*cos(Time*.052),.267+.04*Night+.038*sin(Time*.131));
static float3 Ink=float3(.008,.055,.094);
static float3 Lacquer=float3(.78,.102,.054);
static float3 Gold=float3(1,.715,.26);
static float3 Fog=lerp(float3(1,.764,.562),float3(.292,.366,.61),Night)+Dusk*float3(.25,-.112,.013);
static float Age=Time-Mark;
static float Last=smoothstep(98,104,Time);
static float Orbit=smoothstep(25,32,Time)-smoothstep(34,40,Time);
static float Festival=smoothstep(52,60,Time)-smoothstep(66,72,Time);
float2 Ray(float2 xy){return Turn((xy/Size-.5)*float2(Aspect,-1)-Offset,-Tilt)/Lens;}

struct Vertex {
  float4 pos:SV_Position;
  nointerpolation float4 tint:COLOR;
  float3 at:TEXCOORD;
  float2 uv:TEXCOORD1;
};

// Each quad has a second, vertically mirrored copy. The depth buffer
// resolves real and reflected geometry together before we displace water.
Vertex v(uint id:SV_VertexID){
  Vertex o=(Vertex)0;
  if(id<3){
    o.pos=float4(float2(id&2,(id<<1)&2)*2-1,.99999,1);
    return o;
  }
  int i=(id-3)/12,k=(id-3)%6;
  float reflection=(id-3)%12<6?1:-1;
  int corner=k<3?k:k==3?2:k==4?1:3;
  float2 q=float2(corner%2,corner/2);
  float3 pt=0,color=Ink;
  float kind=1;
  if(i<@ISLANDS){
    int n=i/512;
    int j=i%512;
    float side=n%2?1:-1;
    float tile=floor(Travel/30)+n/2-1;
    float seed=tile*3+side;
    float a=Hash(seed),b=Hash(seed+7.2),c=Hash(seed+.9);
    float radius=6+9*c;
    float tall=2+32*a*a;
    bool temple=b<.126;
    if(temple)tall=3+6*c;
    float3 base=float3(side*(14+radius+20*b),0,30*tile-Travel+13*b);
    if(j<448){
      bool tree=j>=256;
      int index=tree?(j-256)/6:j%32;
      float u=(index+(tree?0:q.x))*.19634954;
      float f=tree?(3+index%6)*.125:((j/32+q.y)*.125);
      float rough=.1*sin(7*u+seed)+.12*cos(3*u+seed)+.06*sin(11*u+f*3)+.05*cos(29*f+u*5);
      float r=radius*(1-f*f*.9)*(1+rough);
      pt=float3(r*cos(u)+f*tall*(c-.5)*.46,f*tall*(1+rough*.25),r*sin(u));
      color=float3(.075,.166,.184)*(.74+.46*f);
      kind=2;
      if(tree){
        int m=(j-256)%6;
        float h=1.3+Hash(index*53+seed)*5;
        pt.x+=(q.x-.5)*h*(.48-.055*m)*(1-.96*q.y)+.03*m;
        pt.y+=h*(.13*m+.37*q.y-.2);
        color=Ink*(.6+.5*f);
        kind=1;
      }
    }else{
      if(!temple)return o;
      j-=448;
      int floorNum=j/12;
      float3 box=Cube(q,j%6);
      float w=2.35-.21*floorNum;
      bool roof=j%12>=6;
      pt=box*float3(w,.84,w);
      if(roof){
        pt=box*float3(w+1,.5,w+1);
        pt.xz*=1-.27*box.y;
        pt.y+=1.2;
      }
      if(floorNum==5)pt=box*float3(.12,1.7,.12);
      pt.y+=floorNum*2.1+tall;
      pt.x+=tall*(c-.5)*.46;
      if(!roof && floorNum!=5)kind=6;
    }
    pt+=base;
  }else if((i-=@ISLANDS)<@SHRINES){
    int n=i/768;
    int j=i%768;
    bool outer=n>=5;
    int bar=(int)(Time*.5)+n;
    if(outer){
      bar=(int)Time+n-5;
      if(bar<80 || bar>97)return o;
    }
    int gate=outer?0:Gates[min(bar,63)/4][bar%4];
    bool low=gate>16;
    float z=outer?Chase+(bar-Time)*18:GateZ(bar);
    if(gate==99 || z<0 || (Title && n!=1))return o;
    float side=j%2?1:-1;
    int index=j/12;
    if(index<@BOX){
      float4 a=Box[2*index],b=Box[2*index+1];
      if(b.z==4 && (low || outer))return o;
      float3 cube=Cube(q,(j/2)%6);
      pt=float3(a.xy,b.x)+float3(a.zw,b.y)*cube;
      if(b.w==1)pt.x-=.049*pt.y;
      if(b.w==2)pt.y+=.00245*pt.x*pt.x*pt.x;
      pt.x*=side;
      color=b.z==0?Ink:b.z==2?Gold:Lacquer;
      if(b.z==3){color=float3(1,.69,.29);kind=3;}
    }else{
      j-=12*@BOX;
      float u=(j/8+q.x)/24;
      float f=(j%8+q.y)*.125;
      if(j>=192){
        if(j>=220 || low)return o;
        int t=(j-192)/4;
        float b=j%4+q.y;
        float x=(t-3)*.77;
        pt=float3(x+q.x*.095+.07*sin(3*b),4.35+.042*x*x-.099*b,.022*b*sin(Wind*6+t));
        color=float3(1,.96,.72);
        kind=3;
      }else if(!low){
        float t=2*u-1;
        pt=float3(t*3.8,4.34+.6*t*t+f*.056,0);
        color=Gold*.67;
      }else{
        float x=(u-.5)*7.48;
        pt=float3(x,5.05-f*(3.58+.068*cos(6*x+5*Wind)),f*f*(.32+.21*sin(x*5+Wind*6)));
        kind=4;
        color=Lacquer;
      }
    }
    o.uv=pt.xy;
    if(outer){
      pt*=float3(3.9,3,3);
      if(kind==1)color*=.66;
    }else{
      float lift=smoothstep(Chase,1,z);
      if(low)pt.y+=lift*4.6;
      else if(pt.y<1.6)pt.y-=lift*1.6;
      if(Pulse<0 && z<Chase)pt.x+=sign(pt.x)*lift*5;
    }
    pt+=float3(gate-(low?32:0),0,z);
  }else if((i-=@SHRINES)<@FLOCK){
    int n=i/@TRI;
    int part=i%@TRI;
    int4 tri=Face[part];
    bool trail=n>160;
    int j=trail?13:tri[k%3];
    float side=trail?(n==161?-1:1):(k<3?-1:1);
    if(trail)n=0;
    float r=Hash(n);
    float flap=sin(Wind*(4+r*3)+n*7);
    pt=Paper[j].xyz;
    o.uv=pt.xz;
    float fold=n==0?Dive:0;
    if(j>=12){
      pt.x-=.16;
      pt.xy=Turn(pt.xy,(.31*flap+.076)*(1-fold)-.22*fold);
      pt.xz=Turn(pt.xz,-.87*fold);
      pt.x+=.16;
    }
    pt.x*=side;
    color=float3(.43+.061*tri.w,.014+.00185*tri.w*tri.w,.038+.00049*tri.w*tri.w);
    kind=5;
    if(!n){
      if(j==9)pt.x+=.175;
      pt.xy=Turn(pt.xy,-Bank*.5+.043*flap);
      pt.xz=Turn(pt.xz,-.95*Intro-Bank*.22);
      pt+=float3(X-1.05*Intro,2.15+.085*flap-1.74*Dive-.47*Intro,Chase);
      if(tri.w==11 || Points==40)color=Gold*tri.w*.116;
      if(trail){
        if(Title)return o;
        float t=(part+q.y)/@TRI*(1-Intro);
        pt+=float3((q.x-.5)*.047*(1-t)+t*(.086*cos(t*9-Wind*7)-.94*Bank),t*(.158*sin(t*8-Wind*7+side)-.26),-2.28*t);
        color=Chain>=8?Gold:Lacquer;
        kind=3;
      }
    }else if(n<=8){
      bool lost=n>Chain;
      if(lost && (n>Level || Age>1))return o;
      int pair=(n-1)/2;
      float signX=n%2?1:-1;
      float leave=lost?Age*Age*9:0;
      float emerge=lost || n!=Chain?1:smoothstep(0,.57,Age);
      pt.xy=Turn(pt.xy,-Bank*.45);
      pt=pt*.29*emerge+float3(X-Bank*(.16*pair+.28)+signX*((1.92+.66*pair)*emerge+leave),1.72+.113*flap+.24*pair+leave-Dive,5.17+.43*pair);
      color=float3(1,.915,.723)*(.51+.056*tri.w);
    }else{
      float e=n*.4+.43*Wind;
      float h=Hash(n*5);
      float a=Wind*.59+n*.103;
      float2 arc=float2(cos(a),sin(a));
      float z=33+21*r;
      float3 route=float3(35*sin(e*.15)+r*14,9+6*sin(e*.33)+h*5,60+31*cos(e*.15));
      route=lerp(route,Eye+z*float3(Sun+arc*(.14+.08*r),1),Orbit);
      route=lerp(route,float3(7*arc.x,1+11*r+arc.y*2,17+7*arc.y),Last);
      pt.xz=Turn(pt.xz,.93-Last*arc.y);
      pt.xy=lerp(pt.xy,Turn(pt.xy,a),Orbit);
      pt=route+pt*(.32+.08*Last);
      color=lerp(Ink,Gold,Last);
      kind=1;
    }
  }else{
    i-=@FLOCK;
    float a=Hash(i+4),b=Hash(i*5),c=Hash(i*3);
    float z=frac(a-Travel/92)*92;
    pt=float3((b-.5)*39+sin(Wind+i),.15+(6+Night*17)*c*c+.13*sin(i+Wind*3),z);
    float s=(.042+.039*Night)*smoothstep(.15,3,z);
    color=Gold;
    kind=3;
    if(i>=96 && i<348){
      float glow=Festival*smoothstep(3,15,z);
      s+=.43*glow;
      pt.y+=Festival*(Time*.43-24);
      pt.x+=Festival*6*sign(b-.5);
      pt.y=max(.32,pt.y);
      kind=7;
      o.uv=q-.5;
      pt.xy+=Turn(o.uv*float2(.8,1.15),.17*sin(Wind+i))*s;
    }else if(i<96){
      if(Age>1 || Title || Calm>0)return o;
      pt=float3(X+sin(i)*(.74+Age*6),1.7+(c-.25)*(.6+Age*6),Chase+Age*(b-.66)*8);
      pt.xy+=Turn((q-.5)*float2(1,.47),i+Wind*4)*.084*(1-Age);
      if(Pulse<0)color=Lacquer;
    }else{
      pt.xy+=Turn((q-.5)*float2(1,.6),i+Wind*2)*s;
    }
  }
  pt.y=max(0,pt.y);
  o.at=pt;
  o.tint=float4(color,reflection*kind);
  pt.y*=reflection;
  pt-=Eye;
  o.pos=float4((Turn(pt.xy*Lens,Tilt)+pt.z*Offset)*float2(2/Aspect,2),pt.z*.99996-.17,pt.z);
  return o;
}

float3 Sky(float2 r){
  float dist=length(r-Sun);
  float3 zenith=lerp(float3(.08,.384,.48),float3(.009,.017,.085),Night);
  float3 c=lerp(Fog,zenith,smoothstep(.04,.625,r.y));
  float2 s=r*float2(4,32)+float2(.035*Wind,0);
  float m=Noise(s)+.5*Noise(2.1*s)+.25*Noise(4*s)+.125*Noise(s*8);
  float3 light=lerp(float3(1,.78,.45),float3(.47,.76,1),Night);
  c+=light*exp(-dist*5)*.54;
  c+=.28*light*smoothstep(1,1.45,m);
  c+=Night*.66*smoothstep(.951,1,Noise(r*188));
  float3 disk=lerp(float3(1,1,.81),float3(.93,1,1),Night);
  c=lerp(c,disk,smoothstep(.117,.115,dist));
  float eclipse=length(r-Sun-float2((Time-34)*.034,0));
  c=lerp(c,zenith,smoothstep(.111,.109,eclipse)*smoothstep(.12,.116,dist));
  c+=light*exp(-abs(dist-.116)*109)*.19;
  c=lerp(c,Fog,.36*smoothstep(1.14,1.47,m));
  [unroll]for(int i=0;i<4;i++){
    float x=r.x*(3+i)+Eye.x*(.004+.005*i)+i*47;
    float h=.008+(.25-.048*i)*pow(Noise(float2(x,2)),2);
    h+=.084*Noise(float2(x*2.6,3))+.035*Noise(float2(x*7,4))+.024*Noise(float2(x*21,5));
    float3 rock=lerp(Ink,Fog*float3(.57,.98,1.33),saturate(.79-.18*i+.46*exp(-r.y*16)));
    rock+=light*.52*exp(-dist*5);
    c=lerp(c,rock,smoothstep(h+.001,h-.001,r.y));
  }
  return c;
}
float4 p(Vertex v):SV_Target{
  float2 r=Ray(v.pos.xy);
  float3 w=v.at;
  float k=abs(v.tint.w);
  float3 farSky=0;
  [branch]if(k==0 || w.z>87)farSky=Sky(float2(r.x,abs(r.y)));
  if(k==0)return float4(farSky,r.y>0?1:0);
  float3 color=v.tint.rgb;
  float3 normal=normalize(cross(ddy(w),ddx(w)))*sign(v.tint.w);
  if(k==2)color*=.82+.38*normal.x+.28*Noise(w.xy*float2(2,.4));
  if(k==1)color*=.74+.22*normal.x+.17*normal.y;
  if(k==6 && frac(w.y/2.1)<.55 && frac((w.x+w.z)*1.4)<.55)color=Gold*(.56+.38*Night);
  if(k==7){
    float2 l=v.uv;
    clip(.53-abs(l.x)-l.y*l.y*.5);
    color=lerp(float3(1,.214,.027),float3(1,1,.61),saturate(1.15-1.59*length(l+float2(0,.22))));
    color*=abs(l.y)>.443?.39:.94+.06*cos(l.y*62);
  }
  if(k==4){
    float u=abs(frac(v.uv.x/2.43+.5)-.5);
    color*=.73+.25*sin(w.x*5+Wind*6);
    if(u>.49 || abs(v.uv.y-1.77)<.03)color=Gold;
    if(u<.292 && abs(v.uv.y-2.22-u*2)<.155){color=float3(1,.93,.73);k=3;}
  }
  if(k<3 || k==4)color*=1-.42*Night;
  if(k==5){
    float u=v.uv.x-v.uv.y*.5;
    if(abs(u-1.1)<.026 || u>1.38)color=Gold;
    color+=float3(.19,.22,.04)*max(Pulse,0);
  }
  float3 mist=Fog*float3(.78,.99,1.22)+Gold*.48*exp(-5*length(r-Sun));
  float haze=(1-exp(-max(0,w.z-9)*.009))*(.71+.45*exp(-w.y*.22));
  color=lerp(color,mist,haze);
  color=lerp(color,farSky,smoothstep(87,138,w.z));
  return float4(color,v.tint.w>0?1:0);
}
Texture2D Screen;
uint Char(int row,int i){
  return Words[row*2+i/16][(i/4)%4]>>(8*(i%4))&255;
}
// One analytic stroke at a time, evaluated only inside the current letter.
float Type(int row,float2 t,float h,float spacing,float weight){
  float px=h*min(Width,Height)/14;
  float2 q=t/px;
  int n=Char(row,0);
  q+=float2(n*spacing*.5,7);
  if(q.y< -3 || q.y>17 || q.x<0 || q.x>=n*spacing)return -12;
  int index=(int)(q.x/spacing);
  q.x+=5-(index+.5)*spacing;
  uint letter=Char(row,index+1);
  if(letter==255)return -12;
  if(letter>=100){
    int value=(int)(letter>=102?Best:Points);
    letter=letter%2?value%10:value/10;
  }
  float d=100;
  [loop]for(int i=0;i<16;i++){
    uint a=Strokes[letter*2+i/8][(i/2)%4]>>(16*(i%2))&65535;
    if(!a)break;
    float4 l=(a>>uint4(12,8,4,0))&15;
    float2 b=l.zw-l.xy,e=q-l.xy;
    d=min(d,length(e-b*saturate(dot(e,b)/dot(b,b))));
  }
  return (weight-d)*px;
}
float4 f(float4 pos:SV_Position):SV_Target{
  float2 xy=pos.xy,r=Ray(xy);
  float4 col=Screen.Load(int3(xy,0));
  float3 c=col.rgb;
  if(col.a<.5){
    float d=Eye.y/max(.01,-r.y);
    float2 w=float2(Eye.x+r.x*d,d);
    float2 q=float2(w.x+.23*Wind,(w.y+Travel)*2-.28*Wind);
    float a=Noise(q*.61)+.5*Noise(q*1.86)+.25*Noise(q*4)-.875;
    float2 ripple=float2(a*.24,a)*Height*min(.099,.015-r.y*.17);
    float4 ref=Screen.Load(int3(clamp(xy+ripple,0,Size-1),0));
    if(ref.w<.5)c=ref.rgb;
    c=lerp(c,float3(.019,.18,.212)*(1-.76*Night),.105-r.y*.78);
    float2 e=float2(r.x,-r.y)-Sun;
    c+=exp(-12*abs(e.x))*smoothstep(.25,.5,a)*Gold;
    float tail=Chase-d;
    float wake=abs(abs(w.x-X+Bank*tail*.52)-.17-tail*.44+a*.25);
    c+=Dive*saturate(tail*6)*exp(-15*wake)*.50;
  }
  int next=(int)(Time*.5)+1;
  int gate=Gates[next/4][next%4];
  float z=GateZ(next);
  float2 l=abs(Eye.xy+z*r-float2(Title?0:gate>16?gate-32:gate,0))-float2(3.14,4.22);
  c+=float3(.94,.47,.17)*(.084+.185*Night)/(.24+dot(l,l));
  float2 uv=xy/Size-.5;
  c=lerp(dot(c,float3(.22,.69,.09)),c,1.16);
  c*=1-.54*dot(uv,uv);
  c+=min(0,Pulse)*(1-Calm)*dot(uv,uv)*float3(-.82,.7,.84);
  bool active=Mode==1;
  bool top=uv.y<0;
  int word=Title?0:Mode==3?5:3;
  float y=.137,h=.092,space=24,weight=.53;
  float3 shade=float3(1,.989,.89);
  if(active){
    word=3;y=.062;h=.023;space=15;weight=.8;
    if(!top && Time>12 && Time<14 && Dive<.5){word=7;y=.86;}
    shade+=min(Pulse,0)*float3(0,.7,.7);
    h+=.004*abs(Pulse);
    c*=.47+.53*smoothstep(-.5,-.34,uv.y);
  }else{
    c*=.24+.76*smoothstep(.04,.295,.5-abs(uv.y));
    if(!top){
      bool bottom=uv.y>.393;
      word=bottom?(Mode==2?4:2):(Mode==2?6:1);
      y=bottom?.927:.853;
      h=bottom?.017:.026;
      weight=bottom?.88:.82;
      space=bottom?17:19;
      if(bottom)shade=float3(1,.789,.49);
    }
  }
  float edge=Type(word,xy-Size*float2(.5,y),h,space,weight);
  c=lerp(c*(1-.65*smoothstep(-2.5,0,edge)),shade,saturate(edge+.5));
  if(Title){
    float2 s=(xy-Size*float2(.5,.115))/min(Width,Height)-float2(.42,0);
    s.x=abs(s.x);
    if(max(s.x,abs(s.y))<.024)
      c=(s.y>1.55*s.x-.008 && s.y<.014-1.55*s.x) || abs(s.y+.7*s.x-.004)<.0026?shade:Lacquer;
  }
  c+=.029*(frac(52.98*frac(dot(xy,float2(.06711,.00584))))-.5);
  return float4(c,1);
}
