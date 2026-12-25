-- Beam Shot: a light-beam camera cinematic. Everything is posed from one clock, so it can be scrubbed.
local Players=game:GetService("Players");local Run=game:GetService("RunService");local Lighting=game:GetService("Lighting")
local F=require(game:GetService("ReplicatedStorage"):WaitForChild("Northlight"):WaitForChild("Field"))
local V,CF,rot,rad,hex=Vector3.new,CFrame.new,CFrame.Angles,math.rad,Color3.fromHex
local sin,cos,pi,clamp,floor=math.sin,math.cos,math.pi,math.clamp,math.floor
local cam=workspace.CurrentCamera
local stage=Instance.new("Folder");stage.Name="BeamShotStage";stage.Parent=workspace
local rng=Random.new(7)
local function smooth(a,b,x) x=clamp((x-a)/(b-a),0,1);return x*x*(3-2*x) end
local function lerp(a,b,x) return a+(b-a)*x end
local function pop(x) if x<=0 then return 0 end;x=math.min(x,1);local c=2.2;return 1+(c+1)*(x-1)^3+c*(x-1)^2 end
local function part(par,size,cf,col,o)
    local p=Instance.new("Part");p.Anchored=true;p.CanCollide=false;p.CanTouch=false;p.CanQuery=false;p.CastShadow=false
    p.TopSurface=Enum.SurfaceType.Smooth;p.BottomSurface=Enum.SurfaceType.Smooth;p.Material=Enum.Material.SmoothPlastic
    p.Color=typeof(col)=="string" and hex(col) or col;p.Size=size
    if o then for k,v in pairs(o) do p[k]=v end end
    p.CFrame=cf;p.Parent=par;return p
end
local NEON={Material=Enum.Material.Neon}
local BALL={Shape=Enum.PartType.Ball}

-- look ---------------------------------------------------------------
Lighting.Brightness=2.05;Lighting.ClockTime=13.6;Lighting.GlobalShadows=true;Lighting.FogEnd=100000;Lighting.Ambient=hex("8C86A8");Lighting.OutdoorAmbient=hex("A8A6C4")
for _,o in ipairs(Lighting:GetChildren()) do if o:IsA("PostEffect") or o:IsA("Atmosphere") then o:Destroy() end end
local function fx(c,t) local o=Instance.new(c);for k,v in pairs(t) do o[k]=v end;o.Parent=Lighting;return o end
fx("ColorCorrectionEffect",{Saturation=.16,Contrast=.08})
local bloom=fx("BloomEffect",{Intensity=.32,Size=20,Threshold=1.3})
local blur=fx("BlurEffect",{Size=0})
fx("Atmosphere",{Density=.17,Offset=.1,Color=hex("CDE9FF"),Decay=hex("9CC8FF"),Haze=.6})

-- worlds -------------------------------------------------------------
local LEN=300
local Z={ -- name, ground, ground 2, lane, wall, wall 2, sign, prop
{"Lantern Meadow","6CE04A","58C93C","FFD75E","E9A23B","C97A2B","FF4F4F","lamp"},{"Candy Kingdom","FF9AD0","FF7DBE","FFF3C9","F25BA8","C43C8C","A64BFF","lolly"},
{"Toy Town","FFD23F","F9B92B","FF6B5E","3E8BFF","2B66D9","FF5B4A","blocks"},{"Mushroom Marsh","4FBF6B","3DA45B","F2E2B0","9B5B3D","7A422B","E8433F","shroom"},
{"Frost Peak","D8F6FF","B9EAFF","7FD3FF","6FB4F2","4C8BDC","2F7BFF","ice"},{"Crystal Caves","8E6BFF","7550EE","D9C6FF","5A35C9","4325A3","FF5BE1","ice"},
{"Coral Cove","37D7D0","23BDBB","FFE6A8","FF7F6E","E05A5F","1597C9","coral"},{"Haunted Hollow","5C4B8A","4B3B75","C7F25B","3A2A5E","2A1D49","7CFF4F","grave"},
{"Pumpkin Patch","F58A2E","DE7420","FFE27A","8A4B2A","6B371D","57C94A","pumpkin"},{"Neon Arcade","2B1F6B","221757","FF4FD8","17103F","2EE6FF","21E6FF","neon"},
{"Lava Forge","E8472F","C93622","FFC04A","5A2A36","3E1B28","FFB02E","rock"},{"Cloud Castle","BFE8FF","A5DBFF","FFFFFF","F4FBFF","CFE4FF","6FA8FF","cloud"},
{"Midnight Carnival","3B2A9C","2F2183","FFD84A","E0428F","F5F0FF","FF3D8B","lolly"},{"Clockwork City","D7A35A","BF8A45","6E4A2D","8B5A34","5F3B22","2FB5A0","gear"},
{"Bubble Lagoon","5AC8FF","41B2F0","FFF6D6","2E8BE0","1F6CC0","FF9F43","bubble"},{"Sunset Savanna","FFB347","F59A2D","FFE9B0","D9643A","B84A2B","9B3FD1","tree"},
{"Rainbow Ridge","9BEF6B","7FDB55","FF8AD4","FFD84A","5AC8FF","A64BFF","lolly"},{"Robot Ruins","9AA7B8","8694A8","FF7A45","5D6B80","455064","35D0FF","gear"},
{"Jelly Jungle","3FCF8E","2CB678","FFB3E6","1F8F6A","16704F","FF62B0","shroom"},{"Moonlight Manor","4B57B8","3D489F","E9E4FF","2E3580","232963","B08CFF","grave"},
{"Starfall Galaxy","6A3DF0","5A2FDB","B79CFF","3A2BD6","2B1FB0","FFC93D","planet"}}
local N=#Z
local function sign(p,face,l1,l2,col)
    local g=Instance.new("SurfaceGui");g.Face=face;g.CanvasSize=Vector2.new(1100,240);g.LightInfluence=0;g.MaxDistance=5000;g.Parent=p
    for i,s in ipairs({l1,l2}) do
        local t=Instance.new("TextLabel");t.BackgroundTransparency=1;t.Font=Enum.Font.FredokaOne;t.TextScaled=true;t.TextColor3=i==1 and hex("FFF6D8") or Color3.new(1,1,1);t.Text=s
        t.Size=i==1 and UDim2.fromScale(1,.27) or UDim2.fromScale(.96,.66);t.Position=i==1 and UDim2.fromScale(0,.04) or UDim2.fromScale(.02,.3);t.Parent=g
        local k=Instance.new("UIStroke");k.Thickness=i==1 and 5 or 9;k.Color=hex("2A1748");k.Parent=t
    end
end
local prop={}
function prop.tree(f,p,s,z) part(f,V(2,9,2)*s,CF(p+V(0,4.5*s,0)),"8A5530");part(f,V(9,6,9)*s,CF(p+V(0,11*s,0)),z[3]);part(f,V(6,5,6)*s,CF(p+V(0,15*s,0)),"7FE05A") end
function prop.lamp(f,p,s,z) part(f,V(1,11,1)*s,CF(p+V(0,5.5*s,0)),"4A2E78");part(f,V(3.4,4,3.4)*s,CF(p+V(0,12.5*s,0)),"FFE58A",NEON);part(f,V(4.4,1,4.4)*s,CF(p+V(0,15*s,0)),"4A2E78") end
function prop.lolly(f,p,s,z) part(f,V(1,12,1)*s,CF(p+V(0,6*s,0)),"FFFFFF");part(f,V(2.2,9,9)*s,CF(p+V(0,15*s,0))*rot(0,pi/2,0),z[7],{Shape=Enum.PartType.Cylinder});part(f,V(2.6,5,5)*s,CF(p+V(0,15*s,0))*rot(0,pi/2,0),"FFFFFF",{Shape=Enum.PartType.Cylinder}) end
function prop.blocks(f,p,s,z) part(f,V(7,7,7)*s,CF(p+V(0,3.5*s,0))*rot(0,.3,0),z[7]);part(f,V(6,6,6)*s,CF(p+V(1,10*s,0))*rot(0,-.4,0),"3E8BFF");part(f,V(4,4,4)*s,CF(p+V(0,15*s,0))*rot(0,.7,0),"57D163") end
function prop.shroom(f,p,s,z) part(f,V(3,8,3)*s,CF(p+V(0,4*s,0)),"FFF1D6");part(f,V(11,4,11)*s,CF(p+V(0,9.5*s,0)),z[7]);part(f,V(7,3,7)*s,CF(p+V(0,12.5*s,0)),z[7]);part(f,V(2.4,.6,2.4)*s,CF(p+V(2,14*s,2)),"FFFFFF") end
function prop.ice(f,p,s,z) part(f,V(4,17,4)*s,CF(p+V(0,7*s,0))*rot(0,.7,.12),"9FE8FF",{Transparency=.12});part(f,V(3,11,3)*s,CF(p+V(4*s,4*s,0))*rot(0,.2,-.35),"D6F7FF");part(f,V(3,9,3)*s,CF(p+V(-4*s,3*s,1))*rot(0,.4,.4),z[7]) end
function prop.coral(f,p,s,z) for i=-1,1 do part(f,V(2.2,11+2*i,2.2)*s,CF(p+V(i*3*s,5*s,0))*rot(0,0,-i*.3),i==0 and "FF5D8F" or "FFA24D") end end
function prop.grave(f,p,s,z) part(f,V(6,8,2)*s,CF(p+V(0,4*s,0))*rot(0,0,.06),"A9A4C9");part(f,V(4,2,2)*s,CF(p+V(0,8.8*s,0))*rot(0,0,.06),"A9A4C9");part(f,V(1,3.6,2.3)*s,CF(p+V(0,5*s,.1)),z[7],NEON) end
function prop.pumpkin(f,p,s,z) part(f,V(9,7,8)*s,CF(p+V(0,3.5*s,0)),"FF8A24");part(f,V(5,7.3,8.4)*s,CF(p+V(0,3.5*s,0)),"FFA047");part(f,V(1.4,3,1.4)*s,CF(p+V(0,8*s,0)),"4DB14A");part(f,V(1.6,1.6,.5)*s,CF(p+V(-1.8*s,4.4*s,4.2*s)),"FFF07A",NEON);part(f,V(1.6,1.6,.5)*s,CF(p+V(1.8*s,4.4*s,4.2*s)),"FFF07A",NEON) end
function prop.neon(f,p,s,z) part(f,V(5,15,5)*s,CF(p+V(0,7.5*s,0)),"120B33");part(f,V(5.3,1,5.3)*s,CF(p+V(0,5*s,0)),"FF4FD8",NEON);part(f,V(5.3,1,5.3)*s,CF(p+V(0,10*s,0)),"2EE6FF",NEON) end
function prop.rock(f,p,s,z) part(f,V(9,8,8)*s,CF(p+V(0,3*s,0))*rot(.2,.5,.1),"4B2430");part(f,V(5,12,5)*s,CF(p+V(2,5*s,-2))*rot(0,.2,-.15),"3A1A26");part(f,V(9.3,1.2,8.3)*s,CF(p+V(0,3*s,0))*rot(.2,.5,.1),"FF8A24",NEON) end
function prop.cloud(f,p,s,z) for i=-1,1 do part(f,V(8,8,8)*s*(i==0 and 1.3 or 1),CF(p+V(i*6*s,5*s,0)),"FFFFFF",BALL) end end
function prop.gear(f,p,s,z) part(f,V(2,12,12)*s,CF(p+V(0,7*s,0))*rot(0,pi/2,0),"F2B544",{Shape=Enum.PartType.Cylinder});for i=0,3 do part(f,V(2.6,15,2.4)*s,CF(p+V(0,7*s,0))*rot(0,0,i*pi/4),"D99A2E") end;part(f,V(3,4,4)*s,CF(p+V(0,7*s,0))*rot(0,pi/2,0),"5F3B22",{Shape=Enum.PartType.Cylinder}) end
function prop.bubble(f,p,s,z) part(f,V(9,9,9)*s,CF(p+V(0,8*s,0)),"C9F4FF",{Shape=Enum.PartType.Ball,Transparency=.35});part(f,V(5,5,5)*s,CF(p+V(5*s,14*s,2)),"FFC2EA",{Shape=Enum.PartType.Ball,Transparency=.3}) end
function prop.planet(f,p,s,z) local c=p+V(0,12*s,0);part(f,V(9,9,9)*s,CF(c),"FFB84D",BALL);part(f,V(.6,17,17)*s,CF(c)*rot(.3,0,1.2),"8CF0FF",{Shape=Enum.PartType.Cylinder,Transparency=.15,Material=Enum.Material.Neon}) end

local bodies={}
local function ghost(id,scale,par)
    local m=Instance.new("Model");m.Name=F.names[id] or id;local rows={}
    for _,r in ipairs(F.shapes[id]) do
        local c=CF(r[2],r[3],-r[4])*rot(0,rad(r[10]),0)*rot(0,0,-rad(r[9]))*rot(rad(r[11]),0,0);local s=V(r[5],r[6],r[7]);local o
        if r[12]>0 then o={Shape=Enum.PartType.Cylinder};s=V(s.Z,s.Y,s.X);c=c*rot(0,pi/2,0) end
        table.insert(rows,{p=part(m,s*scale,CF(),r[8],o),c=c,s=s,k=r[1],x=r[2]})
    end
    m.Parent=par;return {m=m,rows=rows,s=scale,flip=id=="E01"}
end
local function pose(g,cf,scale,armL,armR,stretch)
    stretch=stretch or 1
    if g.s~=scale or g.st~=stretch then for _,r in ipairs(g.rows) do r.p.Size=V(r.s.X,r.s.Y,r.s.Z)*scale end;g.s=scale;g.st=stretch end
    local ps,cs={},{}
    for i,r in ipairs(g.rows) do
        local c=r.c
        if r.k=="Paw" or r.k=="Wave" then
            local sd=r.x<0 and -1 or 1;local a=sd<0 and armL or armR
            if a then c=CF(sd*1.75*(g.flip and 1 or .25),a*2.1+.5,-1.1*(g.flip and 1 or .2))*c end
        end
        ps[i]=r.p;cs[i]=cf*(CF(c.Position*V(scale/math.sqrt(stretch),scale*stretch,scale/math.sqrt(stretch)))*c.Rotation)
    end
    workspace:BulkMoveTo(ps,cs,Enum.BulkMoveMode.FireCFrameChanged)
end

local small={"G01","G02","G04","G05","G07","G09","G13","G14","G16","G19","G22"}
for i,z in ipairs(Z) do
    local f=Instance.new("Folder");f.Name=z[1];f.Parent=stage
    local z0=-(i-1)*LEN;local len=i==N and 420 or LEN;local mid=z0-len/2
    part(f,V(150,4,len),CF(0,-2,mid),z[2])
    for k=0,5 do part(f,V(150,.12,len/12),CF(0,.02,z0-(k*2+1)*len/12),z[3]) end
    part(f,V(18,.3,len),CF(0,.1,mid),z[4]);part(f,V(1.2,.5,len),CF(-9.6,.15,mid),"FFFFFF");part(f,V(1.2,.5,len),CF(9.6,.15,mid),"FFFFFF")
    for k=0,4 do part(f,V(1.3,.4,len/11),CF(0,.18,z0-(k*2+1)*len/10),"FFFFFF") end
    for sd=-1,1,2 do
        for k=0,5 do
            local zz=z0-(k+.5)*len/6;local h=rng:NextInteger(14,24)
            part(f,V(24,h,len/6),CF(sd*(70+rng:NextInteger(-3,3)),h/2,zz),z[5],{CastShadow=true});part(f,V(25,2.4,len/6+.2),CF(sd*(70+rng:NextInteger(-3,1)),h+1.2,zz),k%2==0 and z[2] or z[7])
            local h2=rng:NextInteger(30,46);part(f,V(30,h2,len/6),CF(sd*98,h2/2,zz),z[6]);part(f,V(31,3,len/6),CF(sd*98,h2+1.5,zz),z[2])
        end
        for k=0,4 do prop[z[8]](f,V(sd*(29+rng:NextInteger(0,18)),0,z0-24-k*(len-40)/5-rng:NextInteger(0,14)),rng:NextNumber(.75,1.35),z) end
        if i<N then local g=ghost(small[rng:NextInteger(1,#small)],2.3,f);pose(g,CF(sd*20,5.4,z0-rng:NextInteger(90,220))*rot(0,-sd*.5,0),2.3) end
    end
    -- gate
    local gz=i==1 and -34 or z0
    for sd=-1,1,2 do part(f,V(8,46,8),CF(sd*30,23,gz),z[5],{CastShadow=true});for k=0,3 do part(f,V(8.6,2.4,8.6),CF(sd*30,7+k*11,gz),z[7]) end;part(f,V(10,4,10),CF(sd*30,47,gz),z[7]) end
    local b=part(f,V(70,15,6),CF(0,43,gz),z[7]);part(f,V(72,2,7),CF(0,51,gz),"FFF1B8");part(f,V(72,2,7),CF(0,35,gz),"FFF1B8")
    sign(b,Enum.NormalId.Back,"ZONE "..i,string.upper(z[1]))
end
-- behind the start line
part(stage,V(300,4,220),CF(0,-2,110),"6CE04A");part(stage,V(300,.2,40),CF(0,.03,20),"F3B23C")
part(stage,V(150,.5,2),CF(0,.2,0),"FFFFFF");part(stage,V(150,.5,2),CF(0,.2,40),"FFFFFF")
for i=-7,7 do prop.tree(stage,V(i*17+rng:NextInteger(-4,4),0,92+rng:NextInteger(-8,14)),1.5,{[3]="2FA84F"}) end
for i=-9,9 do part(stage,V(13,9,7),CF(i*13,4.5,74),i%2==0 and "38B24D" or "49C85C") end
do local g=ghost("G05",5,stage);pose(g,CF(26,12,62)*rot(0,pi-.3,0),5);local b=ghost("G19",3.6,stage);pose(b,CF(-30,8.5,60)*rot(0,pi+.35,0),3.6) end
for i=1,26 do local c=V(rng:NextInteger(-420,420),rng:NextInteger(110,190),-rng:NextInteger(-200,N*LEN+600));for k=-1,1 do part(stage,V(34,22,26)*(k==0 and 1.35 or 1),CF(c+V(k*22,0,0)),"FFFFFF",BALL) end end

-- photographer and camera ---------------------------------------------
local man=Instance.new("Folder");man.Parent=stage;local mp={}
local function limb(n,s,c) mp[n]=part(man,s,CF(),c,{CastShadow=true}) end
limb("torso",V(2.1,2.1,1.1),"3FA7FF");limb("belt",V(2.2,.35,1.2),"22305E");limb("head",V(1.5,1.4,1.4),"FFD2A6");limb("hair",V(1.75,.75,1.7),"5B2FD6");limb("brim",V(1.6,.22,.9),"7C4DFF")
limb("eyeL",V(.2,.42,.1),"241B4B");limb("eyeR",V(.2,.42,.1),"241B4B");limb("la",V(.95,2.1,.95),"FFD2A6");limb("ra",V(.95,2.1,.95),"FFD2A6");limb("ls",V(1.05,.9,1.05),"3FA7FF");limb("rs",V(1.05,.9,1.05),"3FA7FF")
limb("ll",V(1,2,1),"2B3C78");limb("rl",V(1,2,1),"2B3C78");limb("lf",V(1.05,.5,1.3),"FFFFFF");limb("rf",V(1.05,.5,1.3),"FFFFFF")
local function person(c,la,ra,leg,tilt)
    local b=c*CF(0,2,0)*rot(tilt or 0,0,0)
    local h=b*CF(0,2.85,0);mp.torso.CFrame=b*CF(0,1.05,0);mp.belt.CFrame=b*CF(0,.15,0);mp.head.CFrame=h;mp.hair.CFrame=h*CF(0,.65,.05);mp.brim.CFrame=h*CF(0,.45,-1.1);mp.eyeL.CFrame=h*CF(-.33,.02,-.7);mp.eyeR.CFrame=h*CF(.33,.02,-.7)
    local l=b*CF(-1.55,1.8,0)*la;local r=b*CF(1.55,1.8,0)*ra
    mp.la.CFrame=l*CF(0,-.8,0);mp.ls.CFrame=l*CF(0,-.2,0);mp.ra.CFrame=r*CF(0,-.8,0);mp.rs.CFrame=r*CF(0,-.2,0)
    local p=c*CF(-.55,2,0)*rot(leg,0,0);local q=c*CF(.55,2,0)*rot(-leg,0,0);mp.ll.CFrame=p*CF(0,-1,0);mp.lf.CFrame=p*CF(0,-1.8,-.15);mp.rl.CFrame=q*CF(0,-1,0);mp.rf.CFrame=q*CF(0,-1.8,-.15)
end
local cp={};local cm=Instance.new("Folder");cm.Parent=stage
local function piece(s,c,col,o) table.insert(cp,{p=part(cm,s,CF(),col,o),s=s,c=c}) end
local CY={Shape=Enum.PartType.Cylinder};local CN={Shape=Enum.PartType.Cylinder,Material=Enum.Material.Neon}
piece(V(3.4,2.2,1.3),CF(0,0,0),"743DEC");piece(V(3.5,.6,1.4),CF(0,.95,0),"F6F1FF");piece(V(3.5,.3,1.4),CF(0,-1,0),"4E22B8");piece(V(1.2,.6,1.1),CF(0,1.5,0),"4E22B8")
piece(V(.8,.42,.2),CF(-1.15,.92,-.72),"FFF6C2",NEON);piece(V(.5,.35,.5),CF(1.15,1.4,0),"FF4F5E");piece(V(.9,2,2),CF(0,-.1,-.85)*rot(0,pi/2,0),"F6F1FF",CY);piece(V(1.2,1.65,1.65),CF(0,-.1,-.95)*rot(0,pi/2,0),"2A1748",CY)
piece(V(1.3,1.3,1.3),CF(0,-.1,-1)*rot(0,pi/2,0),"FFD84A",CN);piece(V(1.4,.8,.8),CF(0,-.1,-1)*rot(0,pi/2,0),"FFFFFF",CN);piece(V(.35,.35,.2),CF(1.3,.35,-.7),"25ECD5",NEON)
local camS=0
local function camera(cf,s) if s~=camS then camS=s;for _,q in ipairs(cp) do q.p.Size=q.s*s end end;for _,q in ipairs(cp) do q.p.CFrame=cf*(CF(q.c.Position*s)*q.c.Rotation) end end

-- light ----------------------------------------------------------------
local light=Instance.new("Folder");light.Parent=stage
local FAR=CF(0,-900,0)
local outer,inner,core={},{},nil
for i=1,2 do outer[i]=part(light,V(1,1,1),FAR,"FFD23F",{Shape=Enum.PartType.Cylinder,Material=Enum.Material.Neon,Transparency=.68});inner[i]=part(light,V(1,1,1),FAR,"FFFDF0",{Shape=Enum.PartType.Cylinder,Material=Enum.Material.Neon}) end
core=part(light,V(5,5,5),FAR,"FFFFFF",{Shape=Enum.PartType.Ball,Material=Enum.Material.Neon})
local halo=part(light,V(8,8,8),FAR,"FFC928",{Shape=Enum.PartType.Ball,Material=Enum.Material.Neon,Transparency=.6})
local iris={};for i=1,8 do iris[i]=part(light,V(3.6,1.25,.9),FAR,i%2==0 and "5A22D6" or "12CDB8") end
local rim={};for i=1,16 do rim[i]=part(light,V(2,.6,1.1),FAR,"FFB400") end
local ring={};for i=1,48 do ring[i]=part(light,V(1,1,1),FAR,"FFE98A",{Material=Enum.Material.Neon,Transparency=.2}) end
local spark={};for i=1,70 do spark[i]=part(light,V(1,1,1),FAR,i%3==0 and "FFFFFF" or "FFD23F",NEON) end
local ray={};for i=1,18 do ray[i]=part(light,V(1,1,1),FAR,"FFFFFF",{Material=Enum.Material.Neon,Transparency=.45}) end
local disc=part(light,V(.3,1,1),FAR,"FFE14A",{Shape=Enum.PartType.Cylinder,Material=Enum.Material.Neon,Transparency=.25})
local lamp=Instance.new("PointLight");lamp.Range=40;lamp.Brightness=1.6;lamp.Color=hex("FFE08A");lamp.Parent=core
local function hide(t) for _,p in ipairs(t) do p.CFrame=FAR end end
local function beam(a,b,w)
    local d=b-a;local L=d.Magnitude;if L<.2 or w<=0 then hide(outer);hide(inner);return end
    if L>3000 then a=b-d.Unit*3000;L=3000;d=b-a end
    for i=1,2 do local c=CFrame.lookAt(a+d*((i-.5)/2),b)*rot(0,pi/2,0);outer[i].Size=V(L/2,w*2.1,w*2.1);inner[i].Size=V(L/2+.1,w,w);outer[i].CFrame=c;inner[i].CFrame=c end
end
local function orb(p,s,t,face)
    if s<=0 then core.CFrame=FAR;halo.CFrame=FAR;hide(iris);hide(rim);return end
    core.Size=V(3.4,3.4,3.4)*s;halo.Size=V(5.4,5.4,5.4)*s*(1+.06*sin(t*30));core.CFrame=CF(p);halo.CFrame=CF(p)
    local b=CF(p)*(face or CF())*rot(.35*sin(t*3.1),.5*sin(t*2.3),0)
    for i,q in ipairs(iris) do q.Size=V(3.6,1.5,1.4)*s;q.CFrame=b*rot(0,0,t*9+i*pi/4)*CF(3.1*s,0,0)*rot(0,0,1.0) end
    for i,q in ipairs(rim) do q.Size=V(2.05,.8,1.5)*s;q.CFrame=b*rot(0,0,-t*5+i*pi/8)*CF(0,4.9*s,0) end
end
local function rings(k,c,r,th,n) for i=1,16 do local q=ring[(k-1)*16+i];if r<=0 then q.CFrame=FAR else q.Size=V(r*.42,th,th);q.CFrame=c*rot(0,0,i*pi/8)*CF(0,r,0) end end end

-- screen ---------------------------------------------------------------
local gui=Instance.new("ScreenGui");gui.Name="BeamShot";gui.IgnoreGuiInset=true;gui.ResetOnSpawn=false;gui.DisplayOrder=50;gui.Parent=Players.LocalPlayer:WaitForChild("PlayerGui")
local function frame(o,par) local f=Instance.new("Frame");f.BorderSizePixel=0;for k,v in pairs(o) do f[k]=v end;f.Parent=par or gui;return f end
local streak={};for i=1,34 do streak[i]=frame({AnchorPoint=Vector2.new(.5,.5),BackgroundColor3=Color3.new(1,1,1),ZIndex=2}) end
local tint=frame({Size=UDim2.fromScale(1,1),BackgroundTransparency=1,ZIndex=3})
local function text(x,y,w,h,col,st,z,th)
    local t=Instance.new("TextLabel");t.AnchorPoint=Vector2.new(.5,.5);t.Position=UDim2.fromScale(x,y);t.Size=UDim2.fromScale(w,h);t.BackgroundTransparency=1;t.Font=Enum.Font.FredokaOne;t.TextScaled=true;t.TextColor3=hex(col);t.Text="";t.ZIndex=z or 5;t.Parent=gui
    local k=Instance.new("UIStroke");k.Thickness=th or 4;k.Color=hex(st);k.Parent=t;local s=Instance.new("UIScale");s.Parent=t;return {t=t,k=k,s=s}
end
local band=frame({AnchorPoint=Vector2.new(.5,.5),Position=UDim2.fromScale(.5,.225),Size=UDim2.fromScale(.46,.066),BackgroundColor3=hex("3A2F4A"),ZIndex=4,Visible=false})
do local g=Instance.new("UIGradient");g.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,1),NumberSequenceKeypoint.new(.25,.35),NumberSequenceKeypoint.new(.75,.35),NumberSequenceKeypoint.new(1,1)});g.Parent=band end
local count=text(.5,.12,.4,.13,"FFFFFF","3A3048",6,6);local zone=text(.5,.225,.5,.058,"FFFFFF","2A2036",6,3)
local title=text(.5,.865,.86,.125,"FFB62E","7A3E0A",6,5);local sub=text(.5,.955,.6,.052,"FFD75E","6B3A0A",6,3)
local word=text(.5,.8,.8,.12,"FFC83D","6B3A0A",7,5);local odds=text(.5,.13,.5,.09,"FFFFFF","2A1748",6,4)
local name=text(.5,.1,.92,.13,"FFFFFF","2A1748",7,6);local rarity=text(.5,.2,.4,.06,"FFD23F","6B3A0A",7,3);local pay=text(.5,.865,.5,.075,"5DFF5A","14531A",7,4)
local call=text(.12,.45,.3,.12,"FFE23F","5A3A00",7,5)
local corner={};for i=1,8 do corner[i]=frame({AnchorPoint=Vector2.new(.5,.5),BackgroundColor3=Color3.new(1,1,1),ZIndex=6});local k=Instance.new("UIStroke");k.Color=hex("2A1748");k.Thickness=2;k.Parent=corner[i] end
local flash=frame({Size=UDim2.fromScale(1,1),BackgroundTransparency=1,ZIndex=9,BackgroundColor3=Color3.new(1,1,1)})
local shoot=Instance.new("TextButton");shoot.AnchorPoint=Vector2.new(.5,.5);shoot.Position=UDim2.fromScale(.5,.84);shoot.Size=UDim2.fromOffset(230,74);shoot.Text="SHOOT!";shoot.Font=Enum.Font.FredokaOne;shoot.TextSize=38;shoot.TextColor3=Color3.new(1,1,1);shoot.BackgroundColor3=hex("FF4F5E");shoot.ZIndex=10;shoot.Parent=gui
do local c=Instance.new("UICorner");c.CornerRadius=UDim.new(0,20);c.Parent=shoot;local k=Instance.new("UIStroke");k.Thickness=5;k.Color=hex("2A1748");k.ApplyStrokeMode=Enum.ApplyStrokeMode.Border;k.Parent=shoot end
local function put(o,s,scale,a) o.t.Text=s;o.s.Scale=scale or 1;a=a or 0;o.t.TextTransparency=a;o.k.Transparency=a end
local function lines(t,a,r0) local vp=cam.ViewportSize;local R=vp.Magnitude/2
    for i,f in ipairs(streak) do
        if a<=0 then f.Visible=false else
        local j=floor(t*24)+i*37;local u=(sin(j*12.9898)*43758.5453)%1;local w=(sin(j*78.233)*12543.21)%1
        local an=(i+u)/#streak*2*pi;local L=R*(.18+.42*w);local r=R*(r0 or .52)+L/2+R*.2*u
        f.Visible=w<.35+a;f.Size=UDim2.fromOffset(L,2+3*u);f.Position=UDim2.new(.5,cos(an)*r,.46,sin(an)*r);f.Rotation=math.deg(an);f.BackgroundTransparency=1-a*(.5+.5*w) end
    end end
local function brackets(a,size,cx,cy) local vp=cam.ViewportSize
    for i=1,8 do local f=corner[i];f.Visible=a>0;if a>0 then local sx=i<=4 and -1 or 1;local sy=(i-1)%4<2 and -1 or 1;local hz=i%2==0;local L=size*.28;local th=math.max(5,size*.03)
        f.Size=UDim2.fromOffset(hz and L or th,hz and th or L);f.Position=UDim2.new(cx,sx*size/2-(hz and sx*L/2 or 0)+(hz and sx*th/2 or 0),cy,sy*size/2-(hz and 0 or sy*L/2)+(hz and 0 or sy*th/2));f.BackgroundTransparency=1-a end end end

-- shots ----------------------------------------------------------------
local SHOT={
{d=6120,id="E01",name="GOLDEN GHOST KING",rar="Legendary",odd="1 in 630",pay="+$9.4B/s",size=5.2,st={{"SHINY","FFE23F"},{"SHINY HUGE","5DFF4A"},{"SHINY HUGE COSMIC","FFA02E"},{"SHINY HUGE COSMIC SHADOW","EE9BFF"},{"LEGENDARY!","FFE23F"}}},
{d=1460,id="G09",name="ICE QUEEN",rar="Epic",odd="1 in 85",pay="+$4.1M/s",size=4.6,st={{"SHINY","FFE23F"},{"SHINY HUGE","5DFF4A"},{"EPIC!","EE9BFF"}}},
{d=560,id="G21",name="SUGAR QUEEN",rar="Rare",odd="1 in 20",pay="+$90K/s",size=4.4,st={{"SHINY","FFE23F"},{"RARE!","4FB8FF"}}}}
for i,s in ipairs(SHOT) do s.g=ghost(s.id,s.size,stage);s.fl=clamp(1.9+s.d/1750,1.6,5.4);s.shadow=Instance.new("Highlight");s.shadow.Adornee=s.g.m;s.shadow.FillColor=hex("0E0A18");s.shadow.FillTransparency=0;s.shadow.OutlineColor=hex("FFE98A");s.shadow.OutlineTransparency=0;s.shadow.DepthMode=Enum.HighlightDepthMode.Occluded;s.shadow.Enabled=false;s.shadow.Parent=stage end
do -- arena wall behind the far landing spot
    local z0=-6120-120;for x=-6,6 do for y=0,7 do part(stage,V(15.5,11.5,8+((x*3+y*5)%4)*2),CF(x*15.5,y*11.5+5,z0),(x+y)%2==0 and "3A2BD6" or "5B4BF2") end end
    for i=1,7 do prop.planet(stage,V((i%2==0 and 1 or -1)*(34+i*3),2+i*2,-6120-20-i*9),.8+i*.08,Z[N]) end
end
local GOLD,WHITE=hex("FFD21F"),Color3.new(1,1,1)
for _,s in ipairs(SHOT) do pose(s.g,FAR,s.size) end;local current
local function shot(S,t)
    local L=4.1;local I=L+S.fl;local E=I+13.7+(#S.st-5)*.85;local g=S.g;local gz=-S.d;local home=V(0,S.size*2.05,gz)
    local gy=0;local stretch=1+.03*sin(t*5);local gs=S.size;local al,ar=.05*sin(t*4),-.05*sin(t*4);local gyaw=0
    if current~=S then if current then pose(current.g,FAR,current.size);current.shadow.Enabled=false end;current=S end;local fa,fc,ta,tc=0,WHITE,0,GOLD;local la,lr=0,.52;local bw=0;local fov=70;local cf
    for _,o in ipairs({count,zone,title,sub,word,odds,name,rarity,pay,call}) do o.t.Text="" end
    band.Visible=false;brackets(0,0,.5,.5);hide(ray);hide(spark);rings(1,FAR,0);rings(2,FAR,0);rings(3,FAR,0);disc.CFrame=FAR;orb(nil,0);beam(V(),V(),0);S.shadow.Enabled=false;blur.Size=0
    word.t.Rotation=0;word.t.Position=UDim2.fromScale(.5,.8);call.t.Rotation=-8
    local muzzle=V(1.2,5.2,-4)
    if t<L+.6 then -- the wind up
        local spin=smooth(2,L-.1,t)*pi*2*5;local body,la1,ra1,leg=CF(0,0,lerp(16,4,smooth(0,.6,t))),rot(0,0,-.2),rot(0,0,.2),0
        local cs,cc=.8,nil
        if t<.6 then leg=sin(t*26)*.9;la1=rot(-leg,0,-.1);ra1=rot(1.3,0,.1);cc=body*CF(1.3,3.6,-2.2)
            cf=CF(0,10,34)*rot(-.12,0,0);put(word,"STEP ON THE LINE",1+.03*sin(t*20));word.t.Position=UDim2.fromScale(.5,.42);word.t.TextColor3=WHITE
        elseif t<2 then
            body=CF(0,0,4);local k=t-.6;local up=k<.75 and sin(clamp(k/.75,0,1)*pi)*6 or math.abs(sin((k-.75)*9))*1.1*math.exp(-(k-.75)*4)
            cs=1.35;la1=rot(0,0,-1.1-up*.2);ra1=rot(0,0,1.1+up*.2);cc=body*CF(0,6.9+up,0)*rot(k<.75 and k*pi*2/.75 or 0,0,.12*sin(k*18));if k>.75 then body=body*CF(0,0,0)*rot(0,0,.08*sin(k*22)*math.exp(-(k-.75)*3)) end
            cf=CFrame.lookAt(V(2,6,-13+k*1.2),V(0,5.6,4));if k>.75 then word.t.TextColor3=hex("FFC83D");put(word,"BONK!",pop((k-.75)/.18));word.t.Rotation=-4 end
        else
            local k=smooth(2,L-.15,t);local a=pi*(1-smooth(2,3.35,t));cs=lerp(1.35,1.75,k);body=CF(0,0,4)*rot(0,spin,0)
            la1=rot(1.35,0,-.25);ra1=rot(1.45,0,.25);cc=body*CF(0,4.6,-3.1-cs*.55)*rot(.12*sin(t*9),0,.15*sin(t*7))
            local r=lerp(18,22,k);cf=CFrame.lookAt(V(sin(a)*r,lerp(6,8.5,k),4+cos(a)*r),V(0,5,-2))
            for i=1,70 do local u=(i*.618+t*1.7)%1;local an=i*2.4+t*7;local rr=(1-u)*13+1.5;spark[i].Size=V(.5,.5,.5)*(k*(1.4*u+.3));spark[i].CFrame=CF(cc.Position)*CF(cos(an)*rr,sin(i*1.7)*5*(1-u)+rr*.25*sin(an*.7),sin(an)*rr)*rot(an,an,0) end
            disc.Size=V(.3,11*k,11*k);disc.CFrame=CF(0,.3,4)*rot(0,0,pi/2)
            local b=cc*CF(0,-.1*cs,-1.7*cs);core.Size=V(1,1,1)*(k*2.6);core.CFrame=b;halo.Size=V(1,1,1)*(k*5.5*(1+.1*sin(t*40)));halo.CFrame=b;fov=lerp(70,62,k)
            ta=.12*k
        end
        if t>=L-.15 then body=CF(0,0,4);la1=rot(1.45,0,.15);ra1=rot(1.45,0,-.15);local kick=math.exp(-(t-L+.15)*6);cs=1.75;cc=CF(0,5,-.6+kick*1.6)*rot(kick*.3,0,0);cf=CFrame.lookAt(V(0,9,27),V(0,8,-30));fov=62+smooth(L-.15,L+.1,t)*20;disc.CFrame=FAR;hide(spark) end
        muzzle=cc.Position+V(0,0,-3);person(body,la1,ra1,leg);camera(cc,cs)
    end
    if t>=L-.15 and t<I+.55 then -- the flight
        fa=math.max(fa,.95*(1-smooth(L-.12,L+.2,t)));ta=.45*(1-smooth(L+.1,L+.75,t));tc=GOLD
        local u=clamp((t-L)/S.fl,0,1);local d=S.d*(u*.295+u*u*.705);local prev=S.d;local now=t-L
        local hp=V(4.5*sin(now*1.15)+smooth(2.5,5,now)*3.5,7+1.6*sin(now*2.1),4-math.max(0,d)-2);local w=1.25+.2*sin(t*50)
        local zi=clamp(floor(d/LEN)+1,1,N);local since=(d-(zi-1)*LEN)/LEN
        if t<I then
            if t>L then beam(V(0,5,-1),hp,w*.8);orb(hp,.95,t) end
            for k=1,3 do local off=((now*3+k/3)%1);rings(k,CF(hp.X*(1-off*.05),hp.Y,hp.Z+off*46),1.5+off*4.5,.22*(1-off)+.03) end
            for i=1,70 do local o=((i*.618+now*(1.1+i%5*.2))%1);local an=i*2.4;local r=1.5+o*7;spark[i].Size=V(.22,.22,2.2)*(1-o*.8);spark[i].CFrame=CF(hp+V(cos(an)*r,sin(an)*r*.8,o*34)) end
            local follow=smooth(L+.05,L+.55,t);local ch=V(hp.X*.45,12.2,hp.Z+23);local look=V(hp.X*.25,10.5,hp.Z-60)
            local a=CFrame.lookAt(V(0,9,27),V(0,8,-30));local b=CFrame.lookAt(ch,look)*rot(0,0,.035*sin(now*1.7));cf=a:Lerp(b,follow)
            fov=lerp(82,86+7*sin(now*4.2)+13*math.exp(-since*7),follow);la=clamp(.35+.55*sin(now*5.3)+u*.3,0,.95)*follow;if t<L+.25 then la=.9;lr=.35 end
            blur.Size=1.5*u
            put(count,tostring(floor(math.max(0,d))),1+.07*math.exp(-since*8));if t>L+.2 then band.Visible=true;zone.t.TextColor3=hex(Z[zi][7]):Lerp(WHITE,.25);put(zone,Z[zi][1],lerp(1.25,1,smooth(0,.12,since))) end
        else -- it lands
            local k=t-I;local zn=clamp(floor(S.d/LEN)+1,1,N);fov=68;cf=CFrame.lookAt(V(-9,8,gz+36),V(1,9.5,gz));cf=cf*CF(sin(t*90)*.35*math.exp(-k*3),cos(t*77)*.3*math.exp(-k*3),0)
            local q=smooth(.02,.42,k);local st=V(-7,8.4,gz+29);local p=st:Lerp(home,q);if k>.04 then beam(st+V(-1,-1,60),p,1.3);orb(p,k<.42 and .95 or .95+1.6*math.sin(clamp((k-.42)/.13,0,1)*pi/2),t) end
            put(count,tostring(S.d),1+.35*math.exp(-k*9));band.Visible=true;zone.t.TextColor3=hex(Z[zn][7]);put(zone,Z[zn][1])
        end
    end
    if t>=I+.42 then -- the hit and the catch
        local k=t-I-.42
        if k<2.6 then
            local side=k>1.35;bw=1.15*(1-smooth(2.0,2.6,k))*(1+.12*sin(t*45));fa=.85*(1-smooth(0,.22,k));fc=hex("FFF4B8")
            beam(V(side and 0 or -9,side and 9 or 6,gz+(side and 400 or 95)),home+V(0,0,S.size*1.2),bw);orb(home+V(0,0,S.size*1.35),bw*(side and .6 or .95),t)
            for j=1,3 do local o=clamp((k-j*.09)/.8,0,1);if o>0 and o<1 then rings(j,CF(home+V(0,0,S.size))*rot(0,0,j),o*32,1.6*(1-o)) end end
            for i=1,70 do local o=clamp(k/(.7+i%7*.12),0,1);local an=i*2.4;local up=(i%9-3)*.35;if o<1 then spark[i].Size=V(1,1,1)*(1.7*(1-o));spark[i].CFrame=CF(home+V(cos(an)*o*36,up*o*26-o*o*8,S.size+sin(an)*o*20))*rot(an+t*8,an,t*9) end end
            gy=0;stretch=1+.22*sin(k*20)*math.exp(-k*3.2);al=.75+.12*sin(t*22);ar=.75-.12*sin(t*22);gyaw=sin(k*26)*.16*math.exp(-k*1.6)
            if side then cf=CFrame.lookAt(V(-25,12,gz+33),V(4,11,gz+7));fov=72 else cf=CFrame.lookAt(V(-7+k*3,9,gz+33-k*3),V(0,10,gz));fov=66;cf=cf*CF(sin(t*90)*.6*math.exp(-k*4),cos(t*77)*.6*math.exp(-k*4),0) end
            if not side and k<1.0 then put(count,tostring(S.d));band.Visible=true;local zn=clamp(floor(S.d/LEN)+1,1,N);zone.t.TextColor3=hex(Z[zn][7]);put(zone,Z[zn][1]) end
            if side then put(word,"DIRECT HIT!",pop((k-1.35)/.2));word.t.TextColor3=hex("FFC83D");word.t.Position=UDim2.fromScale(.5,.2);word.t.Rotation=-3 end
        elseif k<5.0 then
            local q=smooth(2.6,4.6,k);cf=CFrame.lookAt(V(lerp(-10,3,q),lerp(7,10,q),gz+lerp(46,29,q)),V(0,lerp(9,11,q),gz));al=.2+.3*sin(t*6);ar=.7+.35*sin(t*13);brackets(smooth(2.6,3,k),cam.ViewportSize.Y*lerp(1.0,.62,pop((k-2.7)/1.2)),.5,.46);gyaw=.12*sin(t*3)
            if k>3.3 then put(word,"SAY CHEESE!",pop((k-3.3)/.2));word.t.TextColor3=WHITE;word.t.Position=UDim2.fromScale(.5,.78) end
        elseif k<7.45 then
            local n=clamp(floor((k-5)/.6)+1,1,4);local q=(k-5)-(n-1)*.6;local A={V(0,10,24),V(-13,8,21),V(12,15,22),V(0,9,30)};cf=CFrame.lookAt(V(A[n].X,A[n].Y,gz+A[n].Z-q*3),V(0,10.5,gz));fa=.9*(1-smooth(0,.2,q));fc=WHITE
            al=({.9,.1,.9,.8})[n];ar=({.1,.9,.9,.8})[n];gyaw=({.2,-.35,.3,0})[n];stretch=1+.12*math.exp(-q*7)*sin(q*30);brackets(1,cam.ViewportSize.Y*(.66+.08*math.exp(-q*9)),.5,.46)
            word.t.TextColor3=hex("FFC83D");put(word,n<4 and ("SNAP! "):rep(n):sub(1,-2) or "GOTCHA!",n<4 and 1+.25*math.exp(-q*10) or pop(q/.18));word.t.Rotation=(n%2==0 and 3 or -3)
        elseif k<8.2 then
            cf=CFrame.lookAt(V(4,10,gz+58),V(0,10,gz));al=.9+.1*sin(t*14);ar=al;gy=math.abs(sin(t*9))*2;word.t.TextColor3=WHITE;put(word,S.d.." STUDS   +"..floor(S.d/2).." COINS",pop((k-7.45)/.2))
        elseif t<E then
            S.shadow.Enabled=true;local q=k-8.2;local n=q<.7 and 0 or math.min(#S.st,floor((q-.7)/.86)+1);local e=n==0 and q or q-.7-(n-1)*.86;local col=n==0 and WHITE or hex(S.st[n][2])
            gs=S.size*(1+.12*math.min(n,3));cf=CFrame.lookAt(V(0,10,gz+(n==0 and 46 or 42)-12*math.exp(-e*5)*(n>0 and 1 or 0)+n*1.5),V(0,11+n*.6,gz));al=({[0]=0,.35,.1,.8,.35,.7})[n];ar=({[0]=0,.35,1,.8,.35,.7})[n];stretch=1+.1*math.exp(-e*6)*sin(e*28)
            if n>0 then ta=.84*(1-smooth(.03,.42,e));tc=col;la=.9*(1-smooth(0,.4,e));lr=.3;S.shadow.OutlineColor=col end
            for i,r in ipairs(ray) do local w=(i%2==0 and 2.6 or 1.4);r.Size=V(w,30+n*3,.2);r.Transparency=.4+.2*sin(t*4+i);r.CFrame=CF(0,home.Y+2,gz-S.size*2)*rot(0,0,i*pi/9+t*.35)*CF(0,19+n,0) end
            local sy={"!","@","#","$","%","&","?"};local r="";local j=floor(t*16);for i=1,2+math.min(3,n) do r=r..sy[(j*7+i*i*3+i)%7+1] end;odds.t.TextColor3=n>0 and col:Lerp(WHITE,.2) or WHITE;put(odds,"[1 in "..r.."]")
            if n>0 then local last=n==#S.st;local lab=last and S.st[n-1][1] or S.st[n][1];word.t.TextColor3=last and hex(S.st[n-1][2]) or col;word.t.Position=UDim2.fromScale(.5,.83);put(word,lab,.72*(1+.5*math.exp(-e*8)));call.t.TextColor3=col;local wd=S.st[n][1]:match("(%S+)$");call.t.Position=UDim2.fromScale(n%2==0 and .85 or .15,.42);call.t.Rotation=n%2==0 and 8 or -8;put(call,wd:gsub("!","").."!",pop(e/.2)) end
        else
            local q=t-E;gs=S.size*1.36;fa=1-smooth(.12,.6,q);fc=WHITE;cf=CFrame.lookAt(V(3*sin(q*.4),12,gz+57-q*1.2),V(0,13.5,gz));al=.95+.12*sin(t*7);ar=.95-.12*sin(t*7);gy=math.abs(sin(t*5))*1.2
            for i,r in ipairs(ray) do r.Size=V(i%2==0 and 2.6 or 1.4,34,.2);r.Transparency=.55+.15*sin(t*4+i);r.CFrame=CF(0,home.Y+3,gz-S.size*2)*rot(0,0,i*pi/9+t*.35)*CF(0,22,0) end
            for i=1,70 do local o=((i*.37+q*.32)%1);spark[i].Size=V(.8,.8,.8);spark[i].CFrame=CF(cos(i*2.4)*(10+i%14*2),36-o*40,gz+sin(i*2.4)*14+4)*rot(t*4+i,t*3,i) end
            put(name,S.name:sub(1,floor(clamp((q-.45)/.6,0,1)*#S.name)));if q>1.1 then put(rarity,S.rar,pop((q-1.1)/.2));rarity.t.TextColor3=hex(S.st[#S.st][2]) end
            odds.t.TextColor3=hex(S.st[#S.st-1][2]);odds.t.Position=UDim2.fromScale(.5,.265);put(odds,"["..S.odd.."]",.62);word.t.TextColor3=hex(S.st[#S.st-1][2]);word.t.Position=UDim2.fromScale(.5,.775);put(word,S.st[#S.st-1][1],.7);if q>1.45 then put(pay,S.pay,pop((q-1.45)/.2)) end
        end
        if t<E then odds.t.Position=UDim2.fromScale(.5,.13) end
    end
    local T1=I+.42
    if t>L+.15 and t<T1+4.9 and not (t>T1+1.35 and t<T1+1.36) then local q=smooth(L+.15,L+.45,t);title.t.Position=UDim2.fromScale(.5,lerp(1.1,.865,q));if t<T1+3.3 then put(title,"SUPER LUCKY SNAP!") end end
    if t>L+.45 then put(sub,"10 TRIES, YOU GET THE BEST!") end
    pose(g,CF(0,S.size*2.05*(gs/S.size)+gy,gz)*rot(0,gyaw,0),gs,al,ar,stretch)
    tint.BackgroundColor3=tc;tint.BackgroundTransparency=1-ta;flash.BackgroundColor3=fc;flash.BackgroundTransparency=1-fa;lines(t,la,lr)
    cam.CameraType=Enum.CameraType.Scriptable;if cf then cam.CFrame=cf end;cam.FieldOfView=fov
    return t<E+2.9
end

-- play it --------------------------------------------------------------
Players.LocalPlayer.CharacterAdded:Connect(function(c) task.wait();c.Parent=nil end);if Players.LocalPlayer.Character then Players.LocalPlayer.Character.Parent=nil end
game:GetService("StarterGui"):SetCoreGuiEnabled(Enum.CoreGuiType.All,false)
local which,start=1,nil
local function go() if start then return end;start=os.clock();shoot.Visible=false end
shoot.Activated:Connect(go)
workspace:SetAttribute("Scrub",-1);workspace:SetAttribute("Fire",0);workspace:SetAttribute("Shot",1)
workspace:GetAttributeChangedSignal("Fire"):Connect(function() which=clamp(workspace:GetAttribute("Shot"),1,#SHOT);go() end)
Run:BindToRenderStep("BeamShot",Enum.RenderPriority.Camera.Value+1,function()
    local s=workspace:GetAttribute("Scrub")
    if s>=0 then shoot.Visible=false;shot(SHOT[clamp(workspace:GetAttribute("Shot"),1,#SHOT)],s);return end
    if start then if not shot(SHOT[which],os.clock()-start) then start=nil;which=which%#SHOT+1;workspace:SetAttribute("Done",os.clock()) end
    else shot(SHOT[which],0);word.t.Text="";shoot.Visible=true end
end)
workspace:SetAttribute("Ready",true)
