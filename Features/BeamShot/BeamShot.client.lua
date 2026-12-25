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

-- cast and world ------------------------------------------------------
local Kit=require(script:WaitForChild("Kit"));local Cast=require(script:WaitForChild("Cast"));local World=require(script:WaitForChild("World"));local LEN,Z=World.LEN,World.Z;local N=#Z
local ghost=function(id,scale,par) return Cast.ghost(id,scale,par) end;local pose=Cast.pose
local tick2=World.build(stage);local person=Cast.person(stage);local camera=Cast.camera(stage)

-- light ----------------------------------------------------------------
local light=Instance.new("Folder");light.Parent=stage
local FAR=CF(0,-900,0)
local outer,inner,core={},{},nil
for i=1,2 do outer[i]=part(light,V(1,1,1),FAR,"FFD23F",{Shape=Enum.PartType.Cylinder,Material=Enum.Material.Neon,Transparency=.68});inner[i]=part(light,V(1,1,1),FAR,"FFFDF0",{Shape=Enum.PartType.Cylinder,Material=Enum.Material.Neon}) end
core=part(light,V(5,5,5),FAR,"FFFFFF",{Shape=Enum.PartType.Ball,Material=Enum.Material.Neon})
local halo=part(light,V(8,8,8),FAR,"FFC928",{Shape=Enum.PartType.Ball,Material=Enum.Material.Neon,Transparency=.6})
local iris={};for i=1,8 do iris[i]=Kit.part(light,"leaf",V(1,1,1),FAR,i%2==0 and "7B3BFF" or "FFFFFF") end
local rim={Kit.part(light,"ring",V(1,1,1),FAR,"FFC21F",{Reflectance=.1}),Kit.part(light,"ring",V(1,1,1),FAR,"25ECD5",NEON),Kit.part(light,"gear",V(1,1,1),FAR,"5A22D6"),Kit.part(light,"burst",V(1,1,1),FAR,"FFE98A",{Material=Enum.Material.Neon,Transparency=.35})}
local ring={};for i=1,3 do ring[i]=Kit.part(light,"hoop",V(1,1,1),FAR,"FFF0A8",{Material=Enum.Material.Neon,Transparency=.25}) end
local spark={};for i=1,70 do spark[i]=part(light,V(1,1,1),FAR,i%3==0 and "FFFFFF" or "FFD23F",NEON) end
local ray={};for i=1,18 do ray[i]=part(light,V(1,1,1),FAR,"FFFFFF",{Material=Enum.Material.Neon,Transparency=.45}) end
local disc=part(light,V(.3,1,1),FAR,"FFE14A",{Shape=Enum.PartType.Cylinder,Material=Enum.Material.Neon,Transparency=.25})
local lamp=Instance.new("PointLight");lamp.Range=30;lamp.Brightness=.7;lamp.Color=hex("FFE08A");lamp.Parent=core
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
    for i,q in ipairs(iris) do q.Size=V(1.7,3.1,.7)*s;q.CFrame=b*rot(0,0,t*7+i*pi/4)*CF(2.55*s,0,.2*s)*rot(0,0,.75) end
    local U=rot(pi/2,0,0);rim[1].Size=V(9.4,1.9,9.4)*s;rim[1].CFrame=b*U;rim[2].Size=V(5.2,.8,5.2)*s;rim[2].CFrame=b*CF(0,0,.55*s)*U;rim[3].Size=V(10.8,10.8,.9)*s;rim[3].CFrame=b*CF(0,0,-.3*s)*rot(0,0,-t*4);rim[4].Size=V(7.4,7.4,.3)*s*(1+.1*sin(t*26));rim[4].CFrame=b*CF(0,0,-.9*s)*rot(0,0,t*3)
end
local function rings(k,c,r,th) local q=ring[k];if r<=0 then q.CFrame=FAR else q.Size=V(r*2.1,math.max(.2,th),r*2.1);q.CFrame=c*rot(pi/2,0,0) end end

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
{d=6120,id="E01",name="GOLDEN GHOST KING",rar="Legendary",odd="1 in 630",pay="+$9.4B/s",size=4.1,st={{"SHINY","FFE23F"},{"SHINY HUGE","5DFF4A"},{"SHINY HUGE COSMIC","FFA02E"},{"SHINY HUGE COSMIC SHADOW","EE9BFF"},{"LEGENDARY!","FFE23F"}}},
{d=1460,id="G09",name="ICE QUEEN",rar="Epic",odd="1 in 85",pay="+$4.1M/s",size=4.1,st={{"SHINY","FFE23F"},{"SHINY HUGE","5DFF4A"},{"EPIC!","EE9BFF"}}},
{d=560,id="G21",name="SUGAR QUEEN",rar="Rare",odd="1 in 20",pay="+$90K/s",size=3.9,st={{"SHINY","FFE23F"},{"RARE!","4FB8FF"}}}}
for i,s in ipairs(SHOT) do s.g=ghost(s.id,s.size,stage);s.fl=clamp(1.9+s.d/1750,1.6,5.4);s.shadow=Cast.outline(s.g.m,"1B123E",stage);s.shadow.FillColor=hex("0E0A18") end;local function shade(s,on) s.shadow.FillTransparency=on and 0 or 1;s.shadow.OutlineColor=on and hex("FFE98A") or hex("1B123E") end
local GOLD,WHITE=hex("FFD21F"),Color3.new(1,1,1)
for _,s in ipairs(SHOT) do pose(s.g,FAR,s.size) end;local current
local function shot(S,t)
    local L=4.1;local I=L+S.fl;local E=I+13.7+(#S.st-5)*.85;local g=S.g;local gz=-S.d;local home=V(0,S.size*2.05,gz)
    local gy=0;local stretch=1+.03*sin(t*5);local gs=S.size;local al,ar=.05*sin(t*4),-.05*sin(t*4);local gyaw=0
    if current~=S then if current then pose(current.g,FAR,current.size);shade(current,false) end;current=S end;local fa,fc,ta,tc=0,WHITE,0,GOLD;local la,lr=0,.52;local bw=0;local fov=70;local cf
    for _,o in ipairs({count,zone,title,sub,word,odds,name,rarity,pay,call}) do o.t.Text="" end
    band.Visible=false;brackets(0,0,.5,.5);hide(ray);hide(spark);rings(1,FAR,0);rings(2,FAR,0);rings(3,FAR,0);disc.CFrame=FAR;orb(nil,0);beam(V(),V(),0);shade(S,false);blur.Size=0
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
            local b=cc*CF(0,-.1*cs,-1.7*cs);core.Size=V(1,1,1)*(k*1.5);core.CFrame=b;halo.Size=V(1,1,1)*(k*3*(1+.1*sin(t*40)));halo.CFrame=b;fov=lerp(70,62,k)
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
            for k=1,3 do local off=((now*3+k/3)%1);rings(k,CF(hp.X*(1-off*.05),hp.Y,hp.Z+off*17),4.6+off*3.2,.3) end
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
            beam(V(side and 0 or -9,side and 9 or 6,gz+(side and 400 or 95)),home+V(0,0,S.size*1.9),bw);orb(home+V(0,0,S.size*2.05),bw*(side and .6 or .95),t)
            for j=1,3 do local o=clamp((k-j*.09)/.8,0,1);if o>0 and o<1 then rings(j,CF(home+V(0,0,S.size))*rot(0,0,j),o*32,1.6*(1-o)) end end
            for i=1,70 do local o=clamp(k/(.7+i%7*.12),0,1);local an=i*2.4;local up=(i%9-3)*.35;if o<1 then spark[i].Size=V(1,1,1)*(1.7*(1-o));spark[i].CFrame=CF(home+V(cos(an)*o*36,up*o*26-o*o*8,S.size+sin(an)*o*20))*rot(an+t*8,an,t*9) end end
            gy=0;stretch=1+.22*sin(k*20)*math.exp(-k*3.2);al=.75+.12*sin(t*22);ar=.75-.12*sin(t*22);gyaw=sin(k*26)*.16*math.exp(-k*1.6)
            if side then cf=CFrame.lookAt(V(-25,14,gz+33),V(4,12,gz+7));fov=72 else cf=CFrame.lookAt(V(-7+k*3,9,gz+33-k*3),V(0,10,gz));fov=66;cf=cf*CF(sin(t*90)*.6*math.exp(-k*4),cos(t*77)*.6*math.exp(-k*4),0) end
            if not side and k<1.0 then put(count,tostring(S.d));band.Visible=true;local zn=clamp(floor(S.d/LEN)+1,1,N);zone.t.TextColor3=hex(Z[zn][7]);put(zone,Z[zn][1]) end
            if side then put(word,"DIRECT HIT!",pop((k-1.35)/.2));word.t.TextColor3=hex("FFC83D");word.t.Position=UDim2.fromScale(.5,.2);word.t.Rotation=-3 end
        elseif k<5.0 then
            local q=smooth(2.6,4.6,k);cf=CFrame.lookAt(V(lerp(-10,3,q),lerp(8,13,q),gz+lerp(48,30,q)),V(0,lerp(11,12.5,q),gz));al=.2+.3*sin(t*6);ar=.7+.35*sin(t*13);brackets(smooth(2.6,3,k),cam.ViewportSize.Y*lerp(1.0,.62,pop((k-2.7)/1.2)),.5,.46);gyaw=.12*sin(t*3)
            if k>3.3 then put(word,"SAY CHEESE!",pop((k-3.3)/.2));word.t.TextColor3=WHITE;word.t.Position=UDim2.fromScale(.5,.78) end
        elseif k<7.45 then
            local n=clamp(floor((k-5)/.6)+1,1,4);local q=(k-5)-(n-1)*.6;local A={V(0,13,25),V(-14,11,22),V(13,17,23),V(0,12,31)};cf=CFrame.lookAt(V(A[n].X,A[n].Y,gz+A[n].Z-q*3),V(0,12.5,gz));fa=.9*(1-smooth(0,.2,q));fc=WHITE
            al=({.9,.1,.9,.8})[n];ar=({.1,.9,.9,.8})[n];gyaw=({.2,-.35,.3,0})[n];stretch=1+.12*math.exp(-q*7)*sin(q*30);brackets(1,cam.ViewportSize.Y*(.66+.08*math.exp(-q*9)),.5,.46)
            word.t.TextColor3=hex("FFC83D");put(word,n<4 and ("SNAP! "):rep(n):sub(1,-2) or "GOTCHA!",n<4 and 1+.25*math.exp(-q*10) or pop(q/.18));word.t.Rotation=(n%2==0 and 3 or -3)
        elseif k<8.2 then
            cf=CFrame.lookAt(V(4,12,gz+56),V(0,12.5,gz));al=.9+.1*sin(t*14);ar=al;gy=math.abs(sin(t*9))*2;word.t.TextColor3=WHITE;put(word,S.d.." STUDS   +"..floor(S.d/2).." COINS",pop((k-7.45)/.2))
        elseif t<E then
            shade(S,true);local q=k-8.2;local n=q<.7 and 0 or math.min(#S.st,floor((q-.7)/.86)+1);local e=n==0 and q or q-.7-(n-1)*.86;local col=n==0 and WHITE or hex(S.st[n][2])
            gs=S.size*(1+.12*math.min(n,3));cf=CFrame.lookAt(V(0,10,gz+(n==0 and 46 or 42)-12*math.exp(-e*5)*(n>0 and 1 or 0)+n*1.5),V(0,12.5+n*.6,gz));al=({[0]=0,.35,.1,.8,.35,.7})[n];ar=({[0]=0,.35,1,.8,.35,.7})[n];stretch=1+.1*math.exp(-e*6)*sin(e*28)
            if n>0 then ta=.84*(1-smooth(.03,.42,e));tc=col;la=.9*(1-smooth(0,.4,e));lr=.3;S.shadow.OutlineColor=col end
            for i,r in ipairs(ray) do local w=(i%2==0 and 2.6 or 1.4);r.Size=V(w,30+n*3,.2);r.Transparency=.4+.2*sin(t*4+i);r.CFrame=CF(0,home.Y+2,gz-S.size*2)*rot(0,0,i*pi/9+t*.35)*CF(0,19+n,0) end
            local sy={"!","@","#","$","%","&","?"};local r="";local j=floor(t*16);for i=1,2+math.min(3,n) do r=r..sy[(j*7+i*i*3+i)%7+1] end;odds.t.TextColor3=n>0 and col:Lerp(WHITE,.2) or WHITE;put(odds,"[1 in "..r.."]")
            if n>0 then local last=n==#S.st;local lab=last and S.st[n-1][1] or S.st[n][1];word.t.TextColor3=last and hex(S.st[n-1][2]) or col;word.t.Position=UDim2.fromScale(.5,.83);put(word,lab,.72*(1+.5*math.exp(-e*8)));call.t.TextColor3=col;local wd=S.st[n][1]:match("(%S+)$");call.t.Position=UDim2.fromScale(n%2==0 and .85 or .15,.42);call.t.Rotation=n%2==0 and 8 or -8;put(call,wd:gsub("!","").."!",pop(e/.2)) end
        else
            local q=t-E;gs=S.size*1.36;fa=1-smooth(.12,.6,q);fc=WHITE;cf=CFrame.lookAt(V(3*sin(q*.4),12,gz+57-q*1.2),V(0,16.5,gz));al=.95+.12*sin(t*7);ar=.95-.12*sin(t*7);gy=math.abs(sin(t*5))*1.2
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
    cam.CameraType=Enum.CameraType.Scriptable;if cf then cam.CFrame=cf end;cam.FieldOfView=fov;tick2(t,cam.CFrame.Position.Z)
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
