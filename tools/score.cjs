// Run node tools/score.cjs at the project root. Original music and synthesized cues.
const fs=require('node:fs')
const path=require('node:path')
// Keep experiments out of the imported assets. Rerendering can change orbit.wav.
const out=path.join(__dirname, '..', 'build', 'score')
fs.mkdirSync(out,{recursive:true})
fs.writeFileSync(path.join(out,'.gdignore'),'')
const R=24000, T=2*Math.PI, {sin,exp,cos,min,max,tanh}=Math
let seed=731, len,L,H
function noise(){seed=(Math.imul(1664525,seed)+1013904223)>>>0;return seed/2147483648-1}
function init(seconds){len=Math.round(seconds*R);L=new Float32Array(len);H=new Float32Array(len)}
function put(at,dur,vol,pan,fn,attack=.004){
 const start=Math.round(at*R),n=Math.round(dur*R),l=Math.sqrt(1-pan)*vol,r=Math.sqrt(1+pan)*vol
 for(let j=0;j<n;j++){
  const i=(start+j)%len,t=j/R
  const x=fn(t,j/n)*min(1,t/attack,(n-j)/(R*min(.055,dur*.22)))
  L[i]+=x*l;H[i]+=x*r
 }
}
function save(name,rms,space=0){
 for(let [d,k] of [[.129,.36],[.217,.25],[.351,.17],[.508,.12]]){
  if(!space) break
  const n=Math.round(d*R),a=L.slice(),b=H.slice()
  for(let i=0;i<len;i++){let j=(i+len-n)%len;L[i]+=k*space*b[j];H[i]+=k*space*a[j]}
 }
 let energy=0
 for(let i=0;i<len;i++) energy+=L[i]**2+H[i]**2
 const gain=rms/Math.sqrt(energy/(2*len))
 const wav=Buffer.alloc(44+4*len)
 wav.write('RIFF');wav.writeUInt32LE(wav.length-8,4);wav.write('WAVEfmt ',8)
 ;[16,131073,R,R*4,16*65536+4].forEach((x,i)=>wav.writeUInt32LE(x,16+i*4))
 wav.write('data',36);wav.writeUInt32LE(4*len,40)
 for(let i=0;i<len;i++)for(let c=0;c<2;c++)wav.writeInt16LE(Math.round(29490*tanh(gain*(c?H:L)[i])),44+i*4+c*2)
 if(process.argv.includes('--effects') && ['street','sky','orbit','cavern','asia'].includes(name))return
 fs.writeFileSync(path.join(out,name+'.wav'),wav)
 console.log(name,len/R)
}
const freq=n=>440*2**((n-69)/12)
function note(i,at,n,dur,v,pan=0){
 const w=T*freq(n)
 let low=0
 put(at,dur,v,pan,(t,u)=>{
  const x=w*t, vibr=.14*sin(t*32)*min(1,t*4)
  switch(i){
   case 'keys':return sin(x+2*exp(-6*t)*sin(x*2)) *exp(-3*t)
   case 'bass':return tanh(1.3*sin(x)+.4*sin(2*x)+.21*sin(x*3))*exp(-1.6*t)
   case 'pad':return (sin(x)+.56*sin(x*1.003)+.35*sin(x*2.001))*sin(Math.PI*u)
   case 'drive':{
    const pick=sin(x)+.82*sin(1.499*x)+.34*sin(3.01*x)+.15*noise()*exp(-100*t)
    low+=.41*(tanh(4.6*pick)-low);return low*exp(-2.85*t)
   }
   case 'lead':{
    const bend=x-w*.004*(1-exp(-32*t))+.63*sin(38*t)*min(1,t*3)
    const string=sin(bend)+.53*sin(2*bend+.41)+.27*sin(3*bend+1)+.2*sin(4*bend)+.16*sin(5*bend+.2)+.11*sin(6*bend)
    low+=.48*(tanh(string*3.85+noise()*.38*exp(-94*t))-low);return low*exp(-.54*t)
   }
   case 'bell':return (sin(x)+.48*sin(2.71*x)*exp(-2*t)+.27*sin(5.16*x)*exp(-3*t))*exp(-1.8*t)
   case 'glass':return (sin(x+.9*sin(t*3))+.72*sin(x*1.011)+.2*sin(x*3.04))*sin(Math.PI*u)**2
   case 'flute':low+=.24*(noise()-low);return (sin(x+vibr)+.16*sin(x*2+2*vibr)+.19*low)*min(1,t*17)*(1-u**3)
   case 'silk':return (sin(x+.6*exp(-20*t))+.49*sin(2.002*x)+.3*sin(3.008*x)+.14*sin(5.02*x)+noise()*.22*exp(-60*t))*exp(-4.8*t)
  }
 },i==='pad'?.12:.004)
}
function drum(at,type,v=1,pan=0){
 let f=0
 const d={kick:.34,snare:.24,hat:.08,open:.26,taiko:1.1,wood:.12,crash:1.4}[type]
 put(at,d,v,pan,(t)=>{
  const a=noise();f+=.35*(a-f)
  switch(type){
   case 'kick':return sin(T*(49*t+2.1*(1-exp(-44*t))))*exp(-12*t)
   case 'snare':return (.6*sin(T*177*t)*exp(-28*t)+a*.83)*exp(-16*t)
   case 'hat':case 'open':case 'crash':return (a-f)*exp(-5*t/d)
   case 'taiko':return (sin(T*(66*t+1.2*(1-exp(-33*t))))+.28*sin(648*t)+f*.38)*exp(-4*t)
   case 'wood':return (sin(4960*t)+.5*sin(7100*t))*exp(-42*t)
  }
 },.001)
}
if(!process.argv.includes('--cats')){
for(let z=0;z<5;z++){
 const beat=60/[112,154,68,76,99][z],bars=z===2||z===3?8:16
 init(bars*beat*4)
 for(let b=0;b<bars;b++){
  const start=b*beat*4,at=j=>start+j*beat
  const root=[[48,45,41,43,48,45,38,43],[40,36,43,38,40,36,38,47],[38,38,39,38,33,34,39,38],[36,36,32,31,36,36,39,31],[38,43,45,38,41,43,36,38]][z][b%8]
  const minor=[[45,38],[40,47],[],[],[38,45]][z].includes(root)
  if(z<2){
   for(let j=0;j<8;j++){
    const time=at(j/2+(z===0&&j%2?.045:0))
    drum(time,j===7?'open':'hat',j%2?.075:.13,.32)
    if(z===1||[0,3,4,6].includes(j))note('bass',time,root-(z?0:12)+(j===6?7:0),beat*.49,.32)
    if(z===1){
     note('drive',time,root+12,beat*(j%4===0?.85:.39),j%4===0?.28:.205,-.52)
     note('drive',time+.009,root+12.11,beat*.42,.175,.59)
    }
   }
   for(const j of (z?[0,1.5,2,2.75,3.5]:[0,1.5,2.5]))drum(at(j),'kick',.61)
   for(const j of [1,3])drum(at(j),'snare',.43)
   if(z===1 && b%4===3)for(let j of [2.75,3.25,3.5,3.75])drum(at(j),'taiko',.3)
   if(b%4===0)drum(at(0),'crash',.19,-.3)
   if(b%4===3)for(let j of [3.25,3.5,3.75])drum(at(j),'snare',.23)
   for(const n of [0,minor?3:4,7]){
    if(!z)for(const j of [0,.75,2.5])note('keys',at(j),root+12+n,beat*1.1,.16,-.28)
    else note('pad',start,root+12+n,beat*4.3,.065,.17)
   }
   const line=(z?[[64,71,76,74,71],[72,71,67,64],[67,71,74,79],[78,74,69],[76,79,83,81],[79,76,72],[74,78,81,78],[75,71,66,63]]:[[76,79,81,79],[72,76,79],[69,72,76,74],[71,74,67],[79,76,72],[76,81,84,79],[77,76,74,69],[71,74,79]])[b%8]
   line.forEach((n,j)=>{
    const t=at([0,.75,1.5,2.5,3.25][j]),d=beat*(j===line.length-1?1.16:.68)
    note(z?'lead':'keys',t,n,d,z?.285:.235,.08)
    if(b>=8)note(z?'lead':'bell',t+beat*.5,n-12,d,.115,-.36)
   })
  }else if(z===2){
   note('pad',start,root,beat*6,.28,-.2)
   note('glass',at(.3),root+19,beat*5,.12,.59)
   note('glass',at(1),root+25,beat*4,.085,-.67)
   if(b%2===0)note('bell',at(2.5),[81,0,82,0,76,0,73][b],3,.14)
   for(const j of [0,.7])note('bass',at(j),root-5,.54,.13)
  }else if(z===3){
   note('pad',start,root,beat*5,.15,.14)
   for(let j of [0,1.5,3])drum(at(j),'taiko',j===0?.64:.23)
   for(let j of [0,.5,2,2.75])note('bass',at(j),root+(j===2?7:0),.51,.28)
   note('bell',at(b%2?2.3:1.25),root+31,1.6,.076,b%2?.8:-.8)
   if(b%2)drum(at(3.5),'wood',.09,-.61)
  }else{
   const scale=[62,65,67,69,72,74,77,79]
   const phrase=[[0,2,3,5],[4,3,2],[3,4,5,7],[6,5,3],[1,2,4],[5,4,2],[0,2,3,4],[3,2,0]][b%8]
   drum(start,'taiko',.43);drum(at(2.5),'taiko',.26)
   for(let j of [1,3,3.5])drum(at(j),'wood',.12,.41)
   note('pad',start,root+12,beat*4.2,.09)
   for(let j=0;j<8;j++)note('silk',at(j*.5),root+[12,19,24,19,12,19,26,24][j],.69,.19,-.39)
   phrase.forEach((n,j)=>{
    const time=at([0,1,1.75,2.5][j])
    note('flute',time,scale[n],beat*(j===phrase.length-1?1.48:.69),.25,.19)
    if(b>=8)note('silk',time+.04,scale[n]+12,.67,.12,.52)
   })
  }
 }
 save(['street','sky','orbit','cavern','asia'][z],.16,[.29,.34,1.2,.92,.65][z])
}
init(1.25)
;[72,76,79,84,91].forEach((n,i)=>note('bell',.03+i*.081,n,.82,.55,i*.18-.36))
save('charged',.19)
init(1)
for(let j=0;j<8;j++)put(.01+j*.083,.3,.52,(j%3-1)*.55,t=>sin(T*t*(245+j*57+t*1220))*exp(-14*t)+noise()*.15*exp(-19*t))
save('milk',.17)
init(1)
for(let j=0;j<2;j++)put(.01+j*.22,.5,.39,j?.55:-.55,t=>sin(T*(1120*t-930*t*t)+1.35*sin(138*t))*exp(-5*t))
save('alien',.16)
}
// Short, single-action cues. Leave room for the next attack and the music.
init(.32)
for(let j=0;j<5;j++){
 const pitch=[275,355,404,350,285][j]
 put(.004+j*.062,.061,.45,0,t=>{
  let x=T*t*pitch
  let form=[310,315,350,750,530][j],second=[830,2240,2310,1280,1930][j]
  let y=0
  for(let k=1;k<=11;k++)y+=sin(x*k)*(.38/k+.47*exp(-(((pitch*k-form)/185)**2))+.26*exp(-(((pitch*k-second)/250)**2)))
  return y
 },.003)
}
save('oiia',.128)
init(.30)
for(let j=0;j<3;j++){
 put(.003+j*.09,.106,.55,(j-1)*.24,t=>(sin(T*t*(210-770*t))+noise()*.15)*exp(-28*t))
 note('keys',.004+j*.09,[76,79,84][j],.104,.34,(j-1)*.22)
}
save('dance',.124)
init(.39)
;[65,69,72].forEach((n,j)=>note('keys',.01+j*.081,n,.20,.52,(j-1)*.14))
save('keys',.14)
init(.39)
put(.005,.378,.65,0,(t,u)=>{
 const x=T*(814*t-612*t*t)+.84*sin(91*t)
 return (sin(x)+.32*sin(x*2)+.2*sin(x*3))*sin(Math.PI*u)
})
save('sob',.122)
init(.32)
;[50,62,57].forEach((n,j)=>note('bass',.007+j*.08,n,.14,.55,0))
save('loaf',.15)
init(.31)
for(let j=0;j<2;j++){
 let lp=0
 put(.005+j*.14,.15,.75,0,t=>{
  lp+=.37*(noise()-lp)
  return (lp*1.4+sin(T*t*(240-520*t))*.48)*exp(-15*t)
 },.009)
}
save('cough',.142)
init(.26)
put(.002,.245,.8,0,t=>sin(T*(69*t+1.7*(1-exp(-54*t))))*exp(-15*t))
put(.098,.13,.45,0,t=>noise()*exp(-39*t))
save('jam',.16)
init(.31)
let prev=0
put(.002,.299,.6,0,(t,u)=>{
 let n=noise(),v=n-prev;prev=n
 return (v*.45+n*.2+sin(1830*t)*.1)*sin(Math.PI*u)**.59
},.012)
save('hiss',.085)
init(.34)
let filtered=0
put(.003,.33,.7,0,(t,u)=>{
 filtered+=.23*(noise()-filtered)
 return (filtered+.23*sin(T*(960*t-1060*t*t)))*sin(Math.PI*u)
})
save('swoop',.112)
init(.29)
put(.001,.16,.75,0,t=>(noise()*.4+sin(T*t*(205-320*t)))*exp(-23*t))
;[1160,1730,2410].forEach(f=>put(.048,.225,.22,0,t=>sin(T*f*t)*exp(-22*t)))
save('plate',.12)

if(!process.argv.includes('--cats')){
init(2.15)
let wind=0,air=0
put(0,2.15,1,0,(t,u)=>{
 const env=sin(Math.PI*u)**2
 wind+=(noise()-wind)*(.025+.14*env)
 air+=.018*(wind-air)
 return env*((wind-air)*.72+air+sin(T*(95*t+50*t*t))*.046)
})
save('flight',.078)



}


