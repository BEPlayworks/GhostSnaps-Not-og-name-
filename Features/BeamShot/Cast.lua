-- Cast: the photographer, the camera and every ghost.
local K=require(script.Parent:WaitForChild("Kit"));local C={};local V,CF,rot,rad=Vector3.new,CFrame.new,CFrame.Angles,math.rad;local pi,sin,cos=math.pi,math.sin,math.cos
local INK="241B4B";local NEON=K.NEON
local function outline(m,col,parent) local h=Instance.new("Highlight");h.Adornee=m;h.FillTransparency=1;h.OutlineColor=Color3.fromHex(col or "1B123E");h.OutlineTransparency=0;h.DepthMode=Enum.HighlightDepthMode.Occluded;h.Parent=parent or m;return h end
C.outline=outline
-- a rig is a list of rows {p=part,c=offset,s=size,arm=side}. Ghosts face +Z, body about 3.8 wide, feet at -2.05.
local function rig(name,par) local g={m=Instance.new("Model"),rows={},s=1};g.m.Name=name
    function g.add(kind,s,c,col,o,arm) table.insert(g.rows,{p=K.part(g.m,kind,s,CF(),col,o),c=c,s=s,arm=arm}) end
    g.m.Parent=par;return g end
local FACE=CF(0,0,0)
local function face(g,z,o) o=o or {};local dy=o.y or 0;local add=g.add
    for sd=-1,1,2 do local x=sd*(o.w or .72)
        add("soft",V(.62,.98,.3),CF(x,.45+dy,z)*rot(0,sd*.09,0),o.eye or INK);add("ball",V(.27,.3,.12),CF(x-.1,.7+dy,z+.15),"FFFFFF",NEON);add("ball",V(.15,.16,.1),CF(x+.12,.2+dy,z+.15),o.iris or "A595FF",NEON)
        add("soft",V(.5,.24,.16),CF(sd*1.24,-.12+dy,z-.05)*rot(0,sd*.25,0),o.blush or "FF7098")
        if o.brow then add("soft",V(.72,.17,.2),CF(x,1.13+dy,z+.03)*rot(0,sd*.09,-sd*o.brow),o.browc or INK) end
        if o.lash then for k=0,1 do add("soft",V(.09,.34,.12),CF(x+sd*(.33+k*.08),.82-k*.2+dy,z+.02)*rot(0,0,-sd*(.7+k*.35)),INK) end end
    end
    if o.grin then add("soft",V(.86,.5,.24),CF(0,-.22+dy,z+.02),INK);add("round",V(.62,.17,.18),CF(0,-.09+dy,z+.09),"FFFFFF");add("ball",V(.44,.22,.16),CF(0,-.36+dy,z+.08),"FF5F87")
    else for sd=-1,1,2 do add("soft",V(.26,.13,.16),CF(sd*.1,-.12+dy,z+.03)*rot(0,0,sd*.6),INK) end end
end
local function arms(g,sleeve,cuff,hand,big) big=big or 1;for sd=-1,1,2 do
    g.add("soft",V(.98,1.15,.98)*big,CF(0,-.35,0),sleeve,nil,sd);if cuff then g.add("cyl",V(1.12,.3,1.12)*big,CF(0,-.88*big,0),cuff,K.SHINE,sd) end
    g.add("soft",V(1.02,.95,.95)*big,CF(0,-1.32*big,0),hand,nil,sd);g.add("soft",V(.36,.55,.42)*big,CF(-sd*.45*big,-1.18*big,.18)*rot(0,0,-sd*.6),hand,nil,sd)
    for k=-1,1 do g.add("soft",V(.3,.42,.5)*big,CF(k*.29*big,-1.72*big,.06),hand,nil,sd) end end end
local function mitts(g,col) for sd=-1,1,2 do g.add("soft",V(.82,1.05,.8),CF(0,-.45,0),col,nil,sd);g.add("soft",V(.3,.45,.36),CF(-sd*.32,-.3,.25)*rot(0,0,-sd*.7),col,nil,sd) end end
local function gemrow(g,x,y,z,s,col) g.add("gem",V(s,s*.7,s),CF(x,y,z)*rot(pi/2,0,0),col,{Reflectance=.18}) end
local function crown(g,y,w,gold,velvet,gems) g.add("dome",V(w*.86,w*.5,w*.8),CF(0,y+.12,-.05),velvet);g.add("crown",V(w*1.16,w*.62,w*1.04),CF(0,y+.22,-.05),gold,{Reflectance=.14});g.add("rope",V(w*1.04,.5,w*.94),CF(0,y-w*.24,-.05),"FFF6D8")
    for i=0,5 do local u=(i+.5)/6*2*pi;g.add("ball",V(.36,.36,.36),CF(cos(u)*w*.55,y+.26+w*.31,-.05+sin(u)*w*.5),gems[i%#gems+1],{Reflectance=.1}) end
    for i=-1,1 do local a=pi/2+i*.62;gemrow(g,cos(a)*w*.47,y-.02,-.05+sin(a)*w*.44,.42,gems[(i+1)%#gems+1]) end end
local function fur(g,y,rx,rz,n,spots) for i=1,n do local u=i/n*2*pi;g.add("ball",V(.78,.66,.78),CF(cos(u)*rx,y+.06*sin(u*3),sin(u)*rz),"FFFFFF");if spots and i%2==0 then g.add("ball",V(.18,.26,.16),CF(cos(u)*(rx+.33),y,sin(u)*(rz+.33)),INK) end end end
local function lens(g,x,y,z,s) local r=rot(pi/2,0,0);g.add("cyl",V(1,.35,1)*s,CF(x,y,z)*r,"FFC93D",{Reflectance=.14});g.add("cyl",V(.78,.4,.78)*s,CF(x,y,z+.04)*r,INK);g.add("cyl",V(.58,.42,.58)*s,CF(x,y,z+.07)*r,"25ECD5",NEON);g.add("ball",V(.18,.18,.1)*s,CF(x-.13*s,y+.13*s,z+.3*s),"FFFFFF",NEON) end

local hero={}
function hero.E01(g) local add=g.add -- Golden Ghost King
    add("ghost",V(3.95,4.1,3.2),CF(0,-.02,0),"FFD23C");add("coat",V(4.3,2.05,3.55),CF(0,-1.02,0),"5B2BD6")
    add("round",V(1.02,1.7,.3),CF(0,-1.0,1.72),"7E4BFF");for sd=-1,1,2 do add("round",V(.17,1.78,.36),CF(sd*.58,-1.0,1.74),"FFC93D",K.SHINE);for k=0,2 do add("round",V(.95,.13,.2),CF(sd*1.15,-.52-k*.46,1.72)*rot(0,0,sd*.38),"FFC93D",K.SHINE) end end
    for k=0,2 do gemrow(g,0,-.5-k*.5,1.9,.44,"2EE6FF") end
    add("coat",V(4.46,.3,3.72),CF(0,-1.98,0),"FFC93D",K.SHINE);for sd=-1,1,2 do add("soft",V(1.1,.5,1.5),CF(sd*.95,-2.12,.95),"FFB52E") end
    for i=-3,3 do local a=pi/2+i*.36;add("ball",V(.74,.6,.64),CF(cos(a)*2.0,-.13-.1*math.abs(i%2),sin(a)*1.62),"FFFFFF") end
    face(g,1.52,{y=.5,brow=-.16,browc="B36A00",iris="FFB52E"})
    for sd=-1,1,2 do add("soft",V(.72,.27,.3),CF(sd*.36,.2,1.66)*rot(0,0,sd*.16),"FFFFFF");add("soft",V(.42,.22,.26),CF(sd*.8,.31,1.6)*rot(0,0,sd*.85),"FFFFFF")
        add("dome",V(1.5,.85,1.6),CF(sd*2.02,-.2,0)*rot(0,0,-sd*.35),"FFC93D",{Reflectance=.12});for k=-1,1 do add("cone",V(.3,.62,.3),CF(sd*2.2+sd*.1,.28,k*.42)*rot(0,0,-sd*.5),k==0 and "FFE98A" or "8A4DFF") end end
    add("round",V(4.3,3.6,.3),CF(0,-.35,-1.85)*rot(.12,0,0),"D42B4F");add("round",V(4.6,.42,.46),CF(0,-2.0,-2.05),"FFFFFF")
    arms(g,"5B2BD6","FFC93D","FFFFFF",1.06);crown(g,2.35,2.9,"FFC21F","D42B4F",{"2EE6FF","FF4F8E","6BFF7A"}) end
function hero.G09(g) local add=g.add -- Ice Queen
    add("ghost",V(3.7,4.1,3.1),CF(0,-.02,0),"8FD0FF");add("coat",V(4.3,1.75,3.6),CF(0,-1.22,0),"3F7BFF");for i=1,14 do local u=i/14*2*pi;add("crystal",V(.62,1.1+.3*(i%2),.5),CF(cos(u)*2.1,-1.72,sin(u)*1.78)*rot(pi,0,0),i%2==0 and "D9F6FF" or "86DBFF",{Reflectance=.1}) end
    fur(g,-.28,1.86,1.5,14);add("round",V(.9,1.3,.3),CF(0,-1.05,1.75),"D9F6FF");for k=0,1 do gemrow(g,0,-.8-k*.55,1.95,.5,"FFFFFF") end
    face(g,1.46,{y=.5,lash=true,iris="5DE0FF",blush="FF9CC0"});for sd=-1,1,2 do for k=0,3 do add("puff",V(.9,.9,.9)*(1-.12*k),CF(sd*(1.75+.12*k),.75-k*.62,-.35+.1*k),"EAF9FF") end end
    add("puff",V(3.6,1.6,3),CF(0,1.72,-.35),"EAF9FF");for i=-3,3 do add("crystal",V(.6,1.9-.28*math.abs(i),.5),CF(i*.46,2.6-.1*math.abs(i),.35)*rot(0,.5,-i*.17),i%2==0 and "5DE0FF" or "FFFFFF",{Reflectance=.15}) end;gemrow(g,0,2.05,1.0,.62,"FF5FA8")
    add("round",V(4.4,3.4,.26),CF(0,-.4,-1.85)*rot(.12,0,0),"BFEFFF");arms(g,"3F7BFF","FFFFFF","EAF9FF",.94)
    g.add("cyl",V(.24,3.6,.24),CF(0,-1.3,.5)*rot(1.4,0,0),"FFFFFF",nil,1);g.add("spark",V(1.5,1.5,.4),CF(0,-1.0,2.4),"5DE0FF",NEON,1) end
function hero.G21(g) local add=g.add -- Sugar Queen
    add("ghost",V(3.7,4.1,3.1),CF(0,-.02,0),"FF8CC4");add("cup",V(4.5,1.9,4.0),CF(0,-1.2,0)*rot(pi,0,0),"C92C86");add("coat",V(4.05,.5,3.45),CF(0,-.32,0),"FFF1D6")
    for i=1,16 do local u=i/16*2*pi;add("ball",V(.8,.62,.8),CF(cos(u)*2.05,-1.98,sin(u)*1.8),i%2==0 and "FFF1D6" or "FFB3DA") end;for i=1,12 do local u=i/12*2*pi;add("ball",V(.62,.5,.62),CF(cos(u)*1.88,-.42,sin(u)*1.55),"FFFFFF") end
    for i=1,14 do local u=i*2.4;add("soft",V(.15,.38,.13),CF(cos(u)*2.0,-1.1+.5*sin(i*1.9),sin(u)*1.74)*rot(0,-u+pi/2,i),({"FFE265","56E6F5","FFFFFF","A595FF"})[i%4+1]) end
    face(g,1.46,{y=.5,lash=true,iris="FF9AD0",blush="FF4F8E"});lens(g,0,-1.0,1.95,.95)
    for sd=-1,1,2 do for k=0,3 do add("ball",V(1.05,.8,1.05)*(1-.12*k),CF(sd*(1.8+.1*k),.7-k*.55,-.3),k%2==0 and "FFF1D6" or "FF5FA8") end;add("swirl",V(1.3,1.1,1.3),CF(sd*1.15,2.0,-.2)*rot(0,0,-sd*.25),"FFF1D6") end
    add("swirl",V(2.9,2.3,2.7),CF(0,2.35,-.25),"FF5FA8");add("ball",V(.62,.62,.62),CF(0,3.5,-.25),"FF2F4F",{Reflectance=.15});add("crown",V(2.5,1.0,2.3),CF(0,2.0,.12),"FFC93D",{Reflectance=.14});for i=-1,1 do gemrow(g,i*.7,1.86,1.22-.16*math.abs(i),.44,i==0 and "56E6F5" or "A02CFF") end
    arms(g,"C92C86","FFF1D6","FFB3DA",.94);g.add("cyl",V(.2,3.2,.2),CF(0,-1.3,.6)*rot(1.4,0,0),"FFFFFF",nil,1);g.add("cyl",V(1.6,.4,1.6),CF(0,-1.0,2.3)*rot(pi/2,0,0),"FF5FA8",nil,1);g.add("ring",V(1.1,.25,1.1),CF(0,-1.0,2.5)*rot(pi/2,0,0),"FFFFFF",nil,1) end

local small={G01={"F3F9FF","C7E8FF"},G02={"8FE8A6","5BBE78"},G04={"FF9A3D","E8742A"},G05={"8A55D8","6B35B8"},G07={"9FE4FF","5DC8FF"},G13={"E39BFF","B565F2"},G14={"70F5E6","3FD6D6"},G16={"4A3590","2F2068"},G19={"FF8CC4","F2619F"},G22={"FFFFFF","A9D8FF"},G24={"FFD23C","FFB02E"}}
local extra={}
function extra.G01(a) a("tuft",V(1.1,1,1),CF(.1,2.2,0),"F3F9FF") end
function extra.G02(a) a("puff",V(3.2,1.3,2.8),CF(0,1.75,-.1),"4FBF5E");a("leaf",V(.9,1.5,.3),CF(.4,2.8,0)*rot(0,.3,-.6),"8DF05A");a("leaf",V(.8,1.3,.3),CF(-.4,2.7,0)*rot(0,-.3,.6),"67D541");for i=0,2 do a("ball",V(.4,.4,.4),CF(-1+i,2.0+.2*(i%2),1.0),"FF7AB8") end end
function extra.G04(a) a("pumpkin",V(4.0,1.9,3.5),CF(0,1.55,-.05),"FF7A24");a("cyl",V(.5,.9,.5),CF(.1,2.7,0)*rot(0,0,-.2),"5A8F35");a("leaf",V(.8,1.3,.25),CF(.9,2.5,0)*rot(.3,0,-1.2),"67D541") end
function extra.G05(a) for s=-1,1,2 do a("cone",V(1.1,1.5,.8),CF(s*1.15,2.2,0)*rot(0,0,-s*.25),"8A55D8");a("cone",V(.6,.9,.4),CF(s*1.13,2.05,.3)*rot(0,0,-s*.25),"FF9AD0");for k=0,2 do a("cone",V(.9,2.3-.4*k,.2),CF(s*(2.3+.5*k),.5-.35*k,-1.0)*rot(0,0,-s*(.7+.45*k)),"5A2AA8") end end end
function extra.G07(a) for i=-2,2 do a("crystal",V(.7,1.7-.3*math.abs(i),.6),CF(i*.6,2.2-.1*math.abs(i),0)*rot(0,i,-i*.25),i%2==0 and "E6FAFF" or "4FB0FF",K.SHINE) end end
function extra.G13(a) for i=0,5 do local u=i/6*2*pi;a("crystal",V(.6,1.5,.6),CF(cos(u)*1.1,2.1+.3*(i%2),sin(u)*.8)*rot(sin(u)*.4,0,-cos(u)*.45),i%2==0 and "FF8CF0" or "9A5BFF",K.SHINE) end end
function extra.G14(a) a("rope",V(3.0,.22,3.0),CF(0,2.75,0)*rot(.25,0,.15),"FFE98A",NEON);a("gem",V(1.1,1,1.1),CF(0,2.4,.1),"FF8CF0",K.SHINE) end
function extra.G16(a) for s=-1,1,2 do a("cone",V(.8,1.7,.8),CF(s*1.2,2.3,0)*rot(0,0,-s*.4),"FF5FA8") end;for i=1,5 do a("spark",V(.5,.5,.2),CF(-1.5+i*.55,-1+.4*(i%3),1.62),"FFE98A",NEON) end end
function extra.G19(a) for i=1,12 do local u=i*2.4;a("soft",V(.18,.45,.16),CF(cos(u)*1.2,1.7+.35*(i%3)/2,sin(u)*.95)*rot(i,0,i*2),({"FFE265","56E6F5","FFFFFF","A66BFF"})[i%4+1]) end;a("swirl",V(2.2,1.5,2),CF(0,2.3,0),"FFF1D6") end
function extra.G22(a) a("cloud",V(4.2,1.7,3),CF(0,1.95,0),"FFFFFF");a("star",V(.9,.9,.3),CF(1.1,2.2,1.4)*rot(0,.2,.2),"FFD84A",NEON) end
function extra.G24(a) for i=-2,2 do a("cone",V(.6,1.7-.25*math.abs(i),.6),CF(i*.6,2.4,0)*rot(0,0,-i*.2),"FFF0A0",K.SHINE) end;a("burst",V(3.4,3.4,.3),CF(0,1.2,-1.8),"FFF0A0",NEON) end
function C.ghost(id,scale,par,name) local g=rig(name or id,par)
    if hero[id] then hero[id](g);g.hero=true else local c=small[id];g.add("ghost",V(3.8,4.1,3.2),CF(0,-.02,0),c[1]);g.add("ghost",V(3.95,1.2,3.35),CF(0,-1.5,0),c[2]);face(g,1.5,{y=.35,eye=id=="G16" and "AEEDFF" or nil});mitts(g,c[1]);extra[id](g.add) end
    for _,r in ipairs(g.rows) do r.p.CastShadow=r.s.X*r.s.Y>2 end
    return g end
function C.pose(g,cf,scale,armL,armR,stretch) stretch=stretch or 1;armL=armL or .1;armR=armR or .1
    if g.k~=scale then g.k=scale;for _,r in ipairs(g.rows) do r.p.Size=r.s*scale end end
    local ps,cs={},{};local sq=V(scale/math.sqrt(stretch),scale*stretch,scale/math.sqrt(stretch));local w=g.hero and 2.05 or 1.8
    for i,r in ipairs(g.rows) do local c=r.c;if r.arm then local a=r.arm<0 and armL or armR;c=CF(r.arm*w,-.4+.25*a,.1)*rot(-.25-.25*a,0,r.arm*(rad(26)+a*2.05))*c end;ps[i]=r.p;cs[i]=cf*(CF(c.Position*sq)*c.Rotation) end
    workspace:BulkMoveTo(ps,cs,Enum.BulkMoveMode.FireCFrameChanged) end

-- photographer -----------------------------------------------------------
function C.person(par) local m=Instance.new("Model");m.Name="Photographer";m.Parent=par;local J={torso={},head={},la={},ra={},ll={},rl={}}
    local function a(j,kind,s,c,col,o) local p=K.part(m,kind,s,CF(),col,o);p.CastShadow=s.X*s.Y>.4;table.insert(J[j],{p=p,c=c});return p end
    a("torso","round",V(2.15,2.15,1.25),CF(0,1.05,0),"2FC4B2");a("torso","round",V(2.2,.42,1.3),CF(0,.12,0),"FFFFFF");a("torso","round",V(2.19,.3,1.29),CF(0,1.0,0),"FFFFFF");a("torso","round",V(2.19,.3,1.29),CF(0,1.45,0),"FFC93D")
    a("torso","donut",V(1.6,1.3,1.35),CF(0,2.1,.05),"26A595");a("torso","soft",V(1.75,1.7,.85),CF(0,1.15,.95),"FF6B4A");a("torso","soft",V(1.4,.75,.5),CF(0,.8,1.4),"E0492F");a("torso","round",V(1.8,.4,.9),CF(0,1.75,.97),"FFB84D");a("torso","cyl",V(.55,2.0,.55),CF(0,2.2,1.0)*rot(0,0,pi/2),"8A5BFF")
    for s=-1,1,2 do a("torso","round",V(.3,2.0,.2),CF(s*.68,1.15,-.62),"C23F2A");a("torso","ball",V(.2,.2,.14),CF(s*.68,.7,-.74),"FFE98A") end;a("torso","round",V(.26,2.5,.16),CF(0,1.1,-.67)*rot(0,0,.72),INK)
    a("head","soft",V(1.75,1.55,1.6),CF(0,0,0),"FFD0A3");a("head","hair",V(2.75,2.55,2.7),CF(0,.42,.12),"5B2FE0");for s=-1,1,2 do a("head","soft",V(.3,.46,.14),CF(s*.36,-.02,-.79),INK);a("head","ball",V(.12,.14,.06),CF(s*.36-.05,.1,-.87),"FFFFFF",NEON);a("head","soft",V(.32,.16,.1),CF(s*.6,-.28,-.75),"FF9A8A");a("head","cyl",V(.62,.3,.62),CF(s*.98,.05,.05)*rot(0,0,pi/2),"FFC93D") end
    a("head","soft",V(.34,.17,.1),CF(0,-.36,-.79),INK);a("head","round",V(.24,.08,.08),CF(0,-.32,-.83),"FFFFFF");a("head","rope",V(2.05,1.4,1.6),CF(0,.1,.05)*rot(pi/2,0,0),"FFC93D")
    for _,j in ipairs({"la","ra"}) do a(j,"round",V(1.02,1.5,1.05),CF(0,-.5,0),"2FC4B2");a(j,"round",V(1.08,.28,1.1),CF(0,-1.18,0),"FFFFFF");a(j,"soft",V(.82,.8,.85),CF(0,-1.62,0),"FFD0A3") end
    for _,j in ipairs({"ll","rl"}) do local p=a(j,"Block",V(.98,1.35,1.02),CF(0,-.7,0),"343A7A");for _,f in ipairs({"Front","Back","Left","Right"}) do K.tex(p,"plaid",Enum.NormalId[f],1) end;a(j,"round",V(1.06,.5,1.12),CF(0,-1.45,0),"FF6B4A");a(j,"soft",V(1.12,.55,1.6),CF(0,-1.72,-.2),"FF6B4A");a(j,"round",V(1.18,.22,1.68),CF(0,-1.9,-.2),"FFFFFF") end
    outline(m,"1B123E")
    return function(c,la,ra,leg,tilt) local b=c*CF(0,2,0)*rot(tilt or 0,0,0);local W={torso=b,head=b*CF(0,2.9,0),la=b*CF(-1.55,1.8,0)*la,ra=b*CF(1.55,1.8,0)*ra,ll=c*CF(-.55,2,0)*rot(leg,0,0),rl=c*CF(.55,2,0)*rot(-leg,0,0)};local ps,cs={},{}
        for k,w in pairs(W) do for _,r in ipairs(J[k]) do table.insert(ps,r.p);table.insert(cs,w*r.c) end end;workspace:BulkMoveTo(ps,cs,Enum.BulkMoveMode.FireCFrameChanged) end end
-- the ghost camera ---------------------------------------------------------
function C.camera(par) local m=Instance.new("Model");m.Name="GhostCamera";m.Parent=par;local R={};local function a(kind,s,c,col,o) local p=K.part(m,kind,s,CF(),col,o);p.CastShadow=s.X>1;table.insert(R,{p=p,c=c,s=s}) end;local F=rot(pi/2,0,0)
    a("round",V(3.6,2.3,1.4),CF(0,0,0),"6C35F0");a("round",V(3.7,.72,1.5),CF(0,.88,0),"FFF7E8");a("round",V(3.7,.34,1.5),CF(0,-1.02,0),"4A1FC0");a("round",V(3.66,.14,1.48),CF(0,.48,0),"FFC93D",K.SHINE)
    a("round",V(1.5,.8,1.25),CF(0,1.5,0),"4A1FC0");a("round",V(1.12,.44,.2),CF(0,1.55,-.62),"FFF6C2",NEON);a("cyl",V(.72,.36,.72),CF(1.2,1.38,0),"FF4F5E");a("cyl",V(.85,.3,.85),CF(-1.25,1.35,0),"FFC93D",K.SHINE);a("gear",V(.7,.7,.25),CF(-1.25,1.52,0)*F,"FFE98A")
    for s=-1,1,2 do a("cone",V(.7,.95,.5),CF(s*.5,2.2,0)*rot(0,0,-s*.2),"4A1FC0");a("cone",V(.36,.55,.3),CF(s*.5,2.12,-.16)*rot(0,0,-s*.2),"FF9AD0");a("round",V(.35,1.5,1.2),CF(s*1.82,-.1,0),"2A1748") end
    a("cyl",V(2.1,.5,2.1),CF(0,-.12,-.8)*F,"FFF7E8");a("cyl",V(1.9,.9,1.9),CF(0,-.12,-1.0)*F,"2A1748");a("ring",V(2.05,.42,2.05),CF(0,-.12,-1.42)*F,"FFC93D",K.SHINE);a("ring",V(1.45,.3,1.45),CF(0,-.12,-1.46)*F,"25ECD5",NEON)
    a("cyl",V(1.0,.2,1.0),CF(0,-.12,-1.44)*F,"3966ED");a("ball",V(.55,.55,.25),CF(0,-.12,-1.55),"FFE98A",NEON);a("ball",V(.28,.28,.12),CF(-.3,.2,-1.62),"FFFFFF",NEON);a("ball",V(.3,.3,.16),CF(1.35,.9,-.74),"25ECD5",NEON);a("star",V(.62,.62,.2),CF(-1.4,-.55,-.72),"FFC93D",K.SHINE)
    a("round",V(1.9,1.15,.12),CF(0,.05,.72),"BFF7FF",NEON);a("round",V(2.15,1.4,.1),CF(0,.05,.69),"2A1748")
    outline(m,"1B123E");local cur
    return function(cf,s) if s~=cur then cur=s;for _,q in ipairs(R) do q.p.Size=q.s*s end end;local ps,cs={},{};for i,q in ipairs(R) do ps[i]=q.p;cs[i]=cf*(CF(q.c.Position*s)*q.c.Rotation) end;workspace:BulkMoveTo(ps,cs,Enum.BulkMoveMode.FireCFrameChanged) end end
return C
