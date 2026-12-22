----------------------------------------
-- OscPianoEP example
----------------------------------------


SynthDef("resonDWG", {busout=0,freqC= 440*0.25, amp=0.5, gate=1,pos=1-1/7,c1=0.3,c3=1,mistune = 3,mp=0.55,gc=10,wfreq=18000,release=0.2,ingain=1,level=1},function()
	local N = 12 
	local inp = Mix(In.ar(busout,2))*ingain 
	inp = LPF.ar(inp,wfreq)
	pos = SinOsc.kr(0.1,0.45,0.5)
	local resons = TA():gseries(N,1,math.pow(2,1/12))
	local son = resons:Doi(function(v,i) 
		local freq = freqC*v*SinOsc.kr(0.1,linearmap(1,#resons,-math.pi,math.pi,i),0.001,1-0.001/2)
		return DWGPlucked2.ar(freqC*v, amp, gate,
		(linearmap(1,#resons,0,1,i)+pos):mod(1),
		c1,c3,inp,release,1 + mistune/1000,mp,gc/1000)*0.01 
	end)
	
	local pan = SinOsc.kr(0.2,0,1,1)
	son = son:Doi(function(v,i) 
	return PanAz.ar(2,v,
	(linearmap(1,#resons ,-1,1,i) + LFSaw.kr(0.1)))
	end)
	son = son:sum()*0.3
	Out.ar(busout, son*level);
end):store()

local N=12 --6
local freqs = TA{1,1.594,2.136,2.296,2.653,2.918,3.156,3.501,3.6,3.652,4.06,4.152}
local sub_freqs = freqs(1,N)

SynthDef("help_oteypiano", { out=0, freq=440, amp=0.5, t_gate=0,gate=1, release=0.1, rmin = 0.35,rmax =  2,rampl =  4,rampr = 8, rcore=1, lmin =  0.07,lmax =  1.4;lampl =  -4;lampr =  4, rho=1, e=1, zb=2, zh=0, mh=1.6, k=0.1, alpha=1, p=1.2, pos=0.142, loss = 1,detunes = 6,pan=0,fattack=600,attack=0.03,decay=5, frequ = 192,klf = Ref(sub_freqs),kla=Ref(TA():series(N,1,-0.00)),klr=Ref(TA():gseries(N,0.2,0.91)),decayf=0.14},function()
	--Resample(4)
	local e2 = EnvGen.ar(Env.adsr(attack, decay,0.5, 0.05))--,gatemo,nil,nil,nil,2);
	local i = Decay.ar(Trig1.ar(t_gate,SampleDur.ir()), 0.01, LPF.ar(ClipNoise.ar(amp*0.29*1),fattack));
	local signal = Klank.ar(
		-- specs (partials, amplitudes, ringtimes)
		Ref{klf, kla, klr},	
		i*e2,
		frequ,			
		0,	
		decayf 
	)
	signal=LeakDC.ar(signal)

	local env = EnvGen.kr{Env.adsr(0,0,1,0.1),gate,doneAction=2}
	local son = OteyPianoStrings.ar(freq, amp,t_gate, rmin,rmax,rampl,rampr, rcore, lmin,lmax,lampl,lampr, rho, e, zb, zh, mh, k, alpha, p, pos, loss,detunes*0.0001,2)*env + signal*0.5
	Out.ar(out, Pan2.ar(son *0.5,LinLin.kr(freq,midi2freq(21),midi2freq(80),-0.75,0.75)));
end):store();

SynthDef("soundboard", { busin=0, busout=0},function()
	local input=In.ar(busin,2); 
	local son = OteySoundBoard.ar(input,20,20,0.9)
	ReplaceOut.ar(busout,son)
end):store();

SynthDef("soundboard2", { busin=0, busout=0, size=1.14, bypass=0},function()
	local input=In.ar(busin,2); 
	--local son = OteySoundBoard.ar(input,20,20,0.9)
	--local coefs = TA{199, 211, 223, 227, 229, 233, 239, 241 } *size
	local coefs = TA{37,87,181,271,359,593,688,721}*size
	local son = DWGSoundBoard.ar(input,20,20,0.9,unpack(coefs:asSimpleTable()));
	ReplaceOut.ar(busout,Select.ar(bypass,{son,input}))
end):store();

SynthDef("dwgreverb", { busin=0, busout=0,predelay=0.1,c1=4,c3=4,len=1200,mix = 1},function()
	local source=Mix(In.ar(busin,2)); 
	source = DelayC.ar(source,0.5,predelay)
	source = DWGReverbC1C3_16.ar(source,len,c1,c3,mix)	
	ReplaceOut.ar(busout,source)
end):store();

-- cheap early reflections simulation
SynthDef("early",{busout=0,fac=5,mix=1,lat=0,ff=6000,bypass=0},function()
	local sin = In.ar(busout,2)
	local sm = Mix(sin)*0.5 
	local z = {2,3,5,7,11,13,17}*fac*(1-lat)
	z = z:Do(function(v) return DelayC.ar(sm, 0.2,v/1000)*z[1]/v end) 
	z = Mix(z)
	local z2 = {2,3,5,7,11,13,17}*fac*(1+lat)
	z2 = z2:Do(function(v) return DelayC.ar(sm, 0.2,v/1000)*z2[1]/v end) 
	z2 = Mix(z2)
	local effect = LPF.ar({z,z2},ff)*mix + sin
	ReplaceOut.ar(busout,Select.ar(bypass,{effect,sin}) )
end):store()

Sync()

Effects={FX("dwgreverb",db2amp(-3),nil,{c1=2.5,c3=10,predelay=0.1})}

local scale = modes.dorian + 1 -- C# dorian mode

local melody = LOOP{
PS{
	dur = 1/3,
	escale = scale,
	degree = LS{5-7, 2, 5, 5, 2, 5-7, 3, 7+1, 7+5, 7+5, 7+1, 3} + 7*5,
	amp = LOOP{1,0.8,0.7, 0.9,0.7,0.6}*1,
	t_gate = 1,
},PS{
	dur = LS{8,2,5+1/3,1/3,1/3,2,6},
	escale = scale,
	degree = LS{REST,8,6,8,8,8,6} + 7*4,
	amp = noisefStream{0.2,0.4},
	t_gate = 1,
}}

local ostinato = LOOP{PS{
	dur = 4,
	note = LS{REST},
	t_gate = 1,
	pianopedal = true
},
PS{
	dur = LS{1/3}:rep(3*24),
	escale = scale,
	amp = noisefStream{0.05,0.1},
	degree = LOOP{5,8,10} + 7*4,
	t_gate = 1,
	pianopedal = true
}}

sinte = OscPianoEP{inst="help_oteypiano",sends={db2amp(-9)},channel={level=db2amp(-7)}}
sinte:Bind(ParS{ostinato, melody})
-- get first degree note from scale to set resonDWG
local freC = midi2freq(getNote(1+7*3,scale))
sinte.inserts = {{"soundboard"},{"early",{mix=0.6,lat=0.1,ff=15000,fac=8.87}},{"resonDWG",{freqC=freC*0.5,level=0.35}}} 

theMetro:tempo(140)
theMetro:start()
