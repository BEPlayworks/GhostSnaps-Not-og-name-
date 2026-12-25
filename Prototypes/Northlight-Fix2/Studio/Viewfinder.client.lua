-- Northlight motion and pacing lab. Local art and aim. Server chooses results.
local player=game:GetService("Players").LocalPlayer
local input=game:GetService("UserInputService")
local run=game:GetService("RunService")
local bin=game:GetService("ReplicatedStorage"):WaitForChild("Northlight")
local R=require(bin:WaitForChild("Rules"))
local F=require(bin:WaitForChild("Field"))
local remote=bin:WaitForChild("Photograph")
local pg=player:WaitForChild("PlayerGui")
local V,CF,rot,rad=Vector3.new,CFrame.new,CFrame.Angles,math.rad
local xy,uv,px=Vector2.new,UDim2.fromScale,UDim2.fromOffset
local col=Color3.fromHex
local function spawnObject(ty,parent,item)
    local o=Instance.new(ty)
    for k,v in pairs(item) do o[k]=v end
    o.Parent=parent
    return o
end
local gui=spawnObject("ScreenGui",pg,{Name="NorthlightTest",DisplayOrder=30,ResetOnSpawn=false,IgnoreGuiInset=true})
local stage=spawnObject("Folder",workspace,{Name="PersonalPhotoLane"})
local center=xy(.5,.5)
local ink,white,mint,sun,pink=col("1B123E"),col("FFFDF3"),col("4CFFD1"),col("FFDD5B"),col("FF6579")
while not workspace.CurrentCamera do run.RenderStepped:Wait() end
local cam=workspace.CurrentCamera
local origin=V(0,19,0)
local oldType,oldFov=cam.CameraType,cam.FieldOfView
local cx,cy=0,-.18
local aimX,aimY=cx,cy
local zoom,wantZoom=1,1
local hold=nil -- Fix 3: the spot to keep under the cursor while the wheel zooms
local running=true
local cons={}
local function on(sig,fn) table.insert(cons,sig:Connect(fn)) end
local function bindCamera()
    cam=workspace.CurrentCamera
    if cam then cam.CameraType=Enum.CameraType.Scriptable end
end
bindCamera()
on(workspace:GetPropertyChangedSignal("CurrentCamera"),bindCamera)
local fx={}
for name,id in pairs(R.audio) do
    if type(id)=="number" and id>0 then
        fx[name]=spawnObject("Sound",gui,{Name=name,SoundId="rbxassetid://"..id,Volume=name=="Afterglow" and .21 or .56,Looped=name=="Afterglow"})
    end
end
local function play(name)
    if fx[name] then fx[name]:Play() end
end
play("Afterglow")
local function round(o,n)
    spawnObject("UICorner",o,{CornerRadius=UDim.new(0,n or 11)})
    spawnObject("UIStroke",o,{Thickness=2,Color=ink,ApplyStrokeMode=Enum.ApplyStrokeMode.Border})
end
local function label(x,y,w,h,str,bg,fg,button)
    local o=spawnObject(button and "TextButton" or "TextLabel",gui,{AnchorPoint=center,Position=uv(x,y),Size=px(w,h),Text=str,BackgroundTransparency=bg and 0 or 1,BackgroundColor3=bg or ink,TextColor3=fg or white,TextStrokeTransparency=bg and 1 or .1,TextStrokeColor3=ink,Font=Enum.Font.FredokaOne,TextScaled=true,BorderSizePixel=0})
    spawnObject("UITextSizeConstraint",o,{MaxTextSize=math.max(14,math.floor(h*.54))})
    if bg then round(o) end
    return o
end
local meter=label(.5,.12,262,45,"LUCKY SNAP    0 / 3",col("6134BF"))
local pips={}
for i=1,3 do
    pips[i]=spawnObject("Frame",meter,{Size=uv(.288,.096),Position=uv(.044+(i-1)*.312,.855),BackgroundColor3=ink,BorderSizePixel=0})
end
local mode=label(.5,.23,285,32,"Tap a ghost to take a photo",ink,white)
local score=label(.5,.89,336,42,"",ink,mint)
local toast=label(.5,.73,420,54,"",nil,sun)
local desc=label(.5,.79,420,35,"",nil,white)
local plus=label(.91,.43,52,48,"+",ink,mint,true)
local minus=label(.91,.60,52,48,"−",ink,white,true)
local motion=label(.10,.42,94,38,"Motion on",ink,white,true)
local music=label(.10,.56,94,38,fx.Afterglow and "Music on" or "Audio info",ink,white,true)
local skip=label(.81,.72,96,40,"Skip",white,ink,true)
skip.Visible=false
local stars={}
for i=1,24 do
    local s=spawnObject("Frame",gui,{AnchorPoint=center,BackgroundColor3=({white,mint,sun})[1+i%3],Visible=false,BorderSizePixel=0})
    stars[i]=s
end
local corners={}
for _,h in ipairs({-1,1}) do
    for _,v in ipairs({-1,1}) do
        for j=0,1 do
            local o=spawnObject("Frame",gui,{AnchorPoint=center,Size=j==0 and px(23,4) or px(4,23),BackgroundColor3=white,BorderSizePixel=0})
            spawnObject("UIStroke",o,{Color=ink,Thickness=1.5})
            table.insert(corners,{o,h,v,j})
        end
    end
end
local function build(row,parent,world)
    local cf=CF(row[2],row[3],-row[4])*rot(0,rad(row[10]),0)*rot(0,0,-rad(row[9]))*rot(rad(row[11]),0,0)
    local size=V(row[5],row[6],row[7])
    local o=spawnObject("Part",nil,{Name=row[1],Anchored=true,CanCollide=false,CanTouch=false,CanQuery=false,Color=col(row[8]),Material=Enum.Material.SmoothPlastic,TopSurface=Enum.SurfaceType.Smooth,BottomSurface=Enum.SurfaceType.Smooth,CastShadow=world})
    if row[12]>0 then
        o.Shape=Enum.PartType.Cylinder
        size=V(size.Z,size.Y,size.X)
        cf=cf*rot(0,math.pi/2,0)
    end
    o.Size=size;o.CFrame=cf;o.Parent=parent
    return o
end
for _,row in ipairs(F.env) do build(row,stage,true) end
local ghosts={}
for i,path in ipairs(F.paths) do
    local a=spawnObject("Model",stage,{Name=F.names[path[1]]})
    for _,row in ipairs(F.shapes[path[1]]) do build(row,a,false) end
    a.WorldPivot=CF()
    a:ScaleTo(path[5])
    ghosts[i]={model=a,path=path,pos=V(path[2],path[3],-path[4]),gone=0}
end
local function makePulse()
    local p=spawnObject("Model",nil,{Name="Iris"})
    for j=1,20 do
        local cf=rot(0,0,j*math.pi/10)*CF(0,1.15,0)
        spawnObject("Part",p,{Anchored=true,CanCollide=false,CanQuery=false,CanTouch=false,CastShadow=false,Size=V(.36,.13,.16),CFrame=cf,Material=Enum.Material.Neon,Color=j%4==1 and sun or mint})
    end
    spawnObject("Part",p,{Anchored=true,CanCollide=false,CanQuery=false,CanTouch=false,Shape=Enum.PartType.Ball,Size=V(.65,.65,.65),CFrame=CF(),Material=Enum.Material.Neon,Color=white})
    p.WorldPivot=CF()
    return p
end
local pulse=makePulse()
local function hideBackgroundSubjects()
    for _,g in ipairs(ghosts) do
        g.model.Parent=nil
    end
end
local total,rank,seq=0,1,0
local active,pending,reduced=nil,false,false
pcall(function() reduced=game:GetService("GuiService").ReducedMotionEnabled==true end)
if reduced then motion.Text="Reduced" end
local pointer,drag,down,startAt,travel,touch=nil,nil,nil,0,0,nil
local toastEnd,modeEnd=0,0
local function feedback(str,sec)
    mode.TextColor3=white;mode.Text=str;modeEnd=os.clock()+sec
end
local function update(n)
    total=n;rank=R.level(n)
    local k=n%4
    meter.Text=k==3 and "LUCKY SNAP   ON!" or "LUCKY SNAP    "..k.." / 3"
    meter.BackgroundColor3=k==3 and col("8D27CF") or col("5534AB")
    for j,pip in ipairs(pips) do pip.BackgroundColor3=k>=j and sun or ink end
    local nextAt=R.unlock[rank+1]
    score.Text="Lens "..rank.."   /   "..R.range[rank].." studs   ·   "..(nextAt and (nextAt-n).." to upgrade" or n.." photos")
end
update(0)
local function done()
    if not active then return end
    if active.hero then active.hero:Destroy() end
    if active.lucky then
        toast.Text=active.name.."  ·  "..active.finish;desc.Text=active.up and "New lens!  "..R.range[active.tier].." studs" or active.distance.." studs   ·   Photo "..active.n
        toastEnd=os.clock()+(active.up and 1.48 or .82)
    end
    pulse.Parent=nil;skip.Visible=false
    for _,s in ipairs(stars) do s.Visible=false end
    if fx.Rush then fx.Rush:Stop() end
    if fx.Afterglow then fx.Afterglow.Volume=.21 end
    active=nil
end
local function cleanup(removing)
    if not running then return end
    running=false
    for _,c in ipairs(cons) do c:Disconnect() end
    done();stage:Destroy();pulse:Destroy()
    for _,g in ipairs(ghosts) do if g.model.Parent==nil then g.model:Destroy() end end
    if cam then cam.CameraType=oldType;cam.FieldOfView=oldFov end
    if not removing then gui:Destroy() end
end
on(script.Destroying,function() cleanup(false) end)
on(gui.Destroying,function() cleanup(true) end)
on(player.CharacterRemoving,function() done();drag=nil;touch=nil;pointer=nil end)
-- Fix 3: find the camera angles that keep a spot in the world under one point on the screen.
local function aimFor(ray,at,sz,z)
    local t=math.tan(rad(sz.X<sz.Y and 36 or 23))/z/(sz.Y*.5)
    local x,y=(at.X-sz.X*.5)*t,(sz.Y*.5-at.Y)*t
    local n=math.sqrt(x*x+y*y+1)
    local f=1/n
    x=x*f;y=y*f
    local pitch=math.asin(math.clamp(ray.Y/math.sqrt(y*y+f*f),-1,1))-math.atan2(y,f)
    return math.atan2(ray.X,-ray.Z)-math.atan2(x,f*math.cos(pitch)-y*math.sin(pitch)),pitch
end
local function scale(d)
    if active then return end
    hold=nil
    wantZoom=math.clamp(wantZoom+d,1,R.zoom[rank])
    feedback(string.format("%.1fx  ·  %d studs",wantZoom,R.range[rank]),.8)
end
on(plus.Activated,function() scale(.5) end)
on(minus.Activated,function() scale(-.5) end)
on(motion.Activated,function() reduced=not reduced;motion.Text=reduced and "Reduced" or "Motion on";done() end)
on(music.Activated,function()
    if not fx.Afterglow then feedback("Audio awaits import",1);return end
    if fx.Afterglow.IsPlaying then fx.Afterglow:Pause();music.Text="Music off" else fx.Afterglow:Resume();music.Text="Music on" end
end)
on(skip.Activated,done)
local function pick(loc)
    local ray=cam:ViewportPointToRay(loc.X,loc.Y).Direction.Unit
    local best,idx=nil,nil
    for i,g in ipairs(ghosts) do
        if g.model.Parent then
            local v=g.pos-origin
            local d=v:Dot(ray)
            local err=(v-ray*d).Magnitude
            if d>0 and err<=g.path[5]*2.08 and (not best or d<best) then best=d;idx=i end
        end
    end
    return idx,ray
end
local function shoot(loc)
    if active then if active.lucky and os.clock()-active.t>.16 then done() end;return end
    if pending or not cam then return end
    local idx,dir=pick(loc)
    if not idx then feedback("Frame a ghost",.5);return end
    local ghost=ghosts[idx]
    if (ghost.pos-origin).Magnitude>R.range[rank] then feedback("Max range   ·   Upgrade lens",.8);return end
    seq=seq+1;pending=true;play("Shutter")
    task.spawn(function()
        local ok,out=pcall(function() return remote:InvokeServer(seq,idx,dir) end)
        pending=false
        if not running then return end
        if not ok or not out then feedback("Try again",.7);return end
        update(out.n)
        if out.error then feedback(out.error,.65);return end
        ghost.gone=out.untilAt;ghost.model.Parent=nil
        out.t=os.clock();out.name=F.names[ghost.path[1]]
        toast.Text=out.name.."  ·  "..out.finish
        desc.Text=out.up and "New lens!  "..R.range[out.tier].." studs" or out.distance.." studs   ·   Photo "..out.n
        toastEnd=out.t+(out.up and 1.48 or .85)
        if reduced then play("Develop");return end
        out.base=cam.CFrame;out.fov=cam.FieldOfView
        out.hero=ghost.model:Clone();out.hero.Parent=stage;out.hero:PivotTo(CF(out.pos))
        if out.lucky then
            hideBackgroundSubjects()
            out.tint=spawnObject("Highlight",out.hero,{Adornee=out.hero,Enabled=false,FillColor=ink,FillTransparency=0,OutlineColor=sun,OutlineTransparency=0})
            pulse.Parent=stage;skip.Visible=true;play("Rush")
            if fx.Afterglow then fx.Afterglow.Volume=.1 end
            toast.Text="";desc.Text=""
        end
        active=out
    end)
end
local M=Enum.UserInputType
local function mid() return cam.ViewportSize*.5 end
on(input.InputBegan,function(o,used)
    if used then return end
    local k=o.KeyCode
    if o.UserInputType==M.MouseButton1 then shoot(input:GetMouseLocation())
    elseif o.UserInputType==M.MouseButton2 then drag=input:GetMouseLocation()
    elseif o.UserInputType==M.Touch and not touch then
        touch=o;down=xy(o.Position.X,o.Position.Y);drag=down;travel=0;startAt=os.clock()
    elseif k==Enum.KeyCode.Space or k==Enum.KeyCode.ButtonR2 then shoot(mid())
    elseif k==Enum.KeyCode.ButtonB then done()
    elseif k==Enum.KeyCode.Q then hold=nil;wantZoom=1;aimX=0;aimY=-.18;pointer=nil
    elseif k==Enum.KeyCode.ButtonR1 then scale(.5)
    elseif k==Enum.KeyCode.ButtonL1 then scale(-.5) end
end)
local stick=xy(0,0)
on(input.InputChanged,function(o,used)
    if o.KeyCode==Enum.KeyCode.Thumbstick2 then stick=xy(o.Position.X,o.Position.Y);pointer=nil;return end
    if o.UserInputType==M.MouseWheel and not used then
        if active then return end
        local before=wantZoom
        scale(o.Position.Z*.5)
        -- Fix 3: at the zoom limit nothing changes, so the camera stays still.
        if wantZoom~=before then
            local pos=input:GetMouseLocation()
            hold={ray=cam:ViewportPointToRay(pos.X,pos.Y).Direction.Unit,at=pos}
        end
        return
    end
    local pos
    if o.UserInputType==M.MouseMovement then pos=input:GetMouseLocation();pointer=pos
    elseif o==touch then pos=xy(o.Position.X,o.Position.Y)
    else return end
    if drag and not active then
        hold=nil
        local delta=pos-drag;drag=pos;travel=travel+delta.Magnitude
        local factor=rad(cam.FieldOfView)/math.max(1,cam.ViewportSize.Y)
        aimX=aimX-delta.X*factor;aimY=aimY+delta.Y*factor
    end
end)
on(input.InputEnded,function(o)
    if o.UserInputType==M.MouseButton2 then drag=nil
    elseif o==touch then
        if travel<12 and os.clock()-startAt<.65 then shoot(down) end
        drag=nil;touch=nil
    elseif o.KeyCode==Enum.KeyCode.Thumbstick2 then stick=xy(0,0) end
end)
local function smooth(t) t=math.clamp(t,0,1);return t*t*(3-2*t) end
local function showReel(q,t)
    local k=ghosts[q.index].path[5]
    if not q.lucky then
        local a=math.min(1,t/.38)
        q.hero:PivotTo(CF(q.pos+V(0,k*.45*math.sin(math.pi*a),0))*rot(0,.25*math.sin(a*math.pi),0))
        q.hero:ScaleTo(k*(1+.1*math.sin(a*math.pi*2)-.96*smooth((a-.46)/.54)))
        if t>.14 and not q.chimed then q.chimed=true;play("Develop") end
        if t>.38 then done() end
        return
    end
    local v=smooth(t/.78)
    local u=smooth((t-1.88)/.24)
    local dest=q.pos+V(0,.25*k,0)
    local travelDir=(dest-origin).Unit
    local to=dest-travelDir*math.min(k*12.8,(dest-origin).Magnitude*.74)
    local focus=origin:Lerp(to,v)+V(k*math.sin(v*math.pi),k*1.2*math.sin(v*math.pi),0)
    local flip=smooth((t-.93)/.39)
    local c=CFrame.lookAt(focus,dest)
    cam.CFrame=q.base:Lerp(c,smooth(t/.13)):Lerp(q.base,u)
    local heroFov=cam.ViewportSize.X<cam.ViewportSize.Y and 69 or 39
    cam.FieldOfView=q.fov+(heroFov-q.fov)*smooth(t/.2)*(1-u)
    if t<.71 then
        pulse:PivotTo(CFrame.lookAt(focus:Lerp(dest,.2+.44*v),dest)*rot(0,0,t*6))
        mode.TextColor3=sun;mode.Text="LUCKY SNAP   ·   "..math.floor(q.distance*(t/.71)).." studs"
    else
        pulse.Parent=nil;mode.Text=t<1.18 and ("DEVELOPING   /   "..math.min(10,1+math.floor((t-.71)*22)).." of 10") or "BEST OF 10   ·   ONE PRINT"
    end
    q.tint.Enabled=t>=.78 and t<1.18
    local lift=math.sin(math.pi*math.clamp((t-.71)/.29,0,1))+.48*math.sin(math.pi*math.clamp((t-1.18)/.38,0,1))
    q.hero:PivotTo(CFrame.lookAt(q.pos+V(0,k*lift,0),q.pos+V(travelDir.X,0,travelDir.Z))*rot(0,2*math.pi*flip,0))
    if t>1.18 and not q.chimed then
        q.chimed=true;play("Develop");toast.Text=q.name.."  ·  "..q.finish
        desc.Text=q.up and "New lens!  "..R.range[q.tier].." studs" or q.distance.." studs   ·   Photo "..q.n;toastEnd=os.clock()+1.05
    end
    if t>=1.15 then
        local life=math.clamp((t-1.15)/.81,0,1)
        for n,star in ipairs(stars) do
            local angle=(n*2.3999)+life*.33
            local r=(.1+math.sin(life*1.5)*(.2+.045*(n%5)))
            local sz=(5+n%5*3)*math.sin(life*math.pi)
            star.Position=uv(.5+r*math.cos(angle)*math.min(1,cam.ViewportSize.Y/cam.ViewportSize.X),.46+r*math.sin(angle))
            star.Rotation=n*31+life*144
            star.Size=px(sz,.74*sz)
            star.Visible=life<1
        end
    end
    if t>=2.12 then done() end
end
local prev
on(run.RenderStepped,function(dt)
    if not running or not cam then return end
    local sz=cam.ViewportSize
    if sz.X<4 or sz.Y<4 then return end
    if prev~=sz then
        prev=sz
        local small=sz.X<640 or sz.Y<485
        meter.Size=px(math.min(sz.X*.54,260),small and 33 or 45)
        meter.Position=uv(.5,math.max(.113,59/sz.Y))
        mode.Position=uv(.5,meter.Position.Y.Scale+(small and 38 or 56)/sz.Y)
        mode.Size=px(math.min(sz.X*.7,286),small and 24 or 32)
        score.Size=px(math.min(sz.X*.76,336),small and 32 or 42)
        for _,o in ipairs({toast,desc}) do o.Size=px(math.min(sz.X*.72,430),small and 25 or (o==toast and 47 or 29)) end
        desc.Position=uv(.5,.73+(small and 26 or 39)/sz.Y)
        for _,o in ipairs({motion,music}) do o.Size=px(math.min(94,sz.X*.18),small and 31 or 38) end
        skip.Position=uv(.89,.68);skip.Size=px(math.min(96,sz.X*.19),35)
    end
    local now=workspace:GetServerTimeNow()
    local clock=os.clock()
    for i,g in ipairs(ghosts) do
        if now>=g.gone and not (active and active.lucky) then
            if not g.model.Parent then g.model.Parent=stage end
            local a,b,d=R.xyz(g.path,i,now)
            g.pos=V(a,b,-d)
            g.model:PivotTo(CF(g.pos)*rot(0,reduced and 0 or .15*math.sin(now*2+i),0))
        end
    end
    if clock>toastEnd then toast.Text="";desc.Text="" end
    local special=active and active.lucky
    for _,o in ipairs({meter,score,plus,minus,motion,music}) do o.Visible=not special end
    if special then
        for _,entry in ipairs(corners) do entry[1].Visible=false end
        showReel(active,clock-active.t);return
    end
    if active then showReel(active,clock-active.t) end
    if stick.Magnitude>.15 then hold=nil;aimX=aimX+stick.X*dt/zoom;aimY=aimY+stick.Y*dt/zoom end
    aimX=math.clamp(aimX,-.68,.68);aimY=math.clamp(aimY,-.55,.18)
    local s=reduced and 1 or 1-math.exp(-dt*15)
    zoom=zoom+(wantZoom-zoom)*s
    if hold then
        if math.abs(wantZoom-zoom)<.002 then zoom=wantZoom end
        aimX,aimY=aimFor(hold.ray,hold.at,sz,zoom)
        aimX=math.clamp(aimX,-.68,.68);aimY=math.clamp(aimY,-.55,.18)
        cx=aimX;cy=aimY
        if zoom==wantZoom then hold=nil end
    else
        cx=cx+(aimX-cx)*s;cy=cy+(aimY-cy)*s
    end
    cam.CameraType=Enum.CameraType.Scriptable
    cam.FieldOfView=math.deg(2*math.atan(math.tan(rad(sz.X<sz.Y and 36 or 23))/zoom))
    cam.CFrame=CF(origin)*rot(0,-cx,0)*rot(cy,0,0)
    local at=pointer or mid()
    local j=pick(at)
    local dist=j and (ghosts[j].pos-origin).Magnitude or 0
    local can=dist<=R.range[rank]
    if clock>modeEnd then
        if total==0 and not j then mode.Text="Tap a ghost to snap"
        elseif j then mode.Text=can and F.names[ghosts[j].path[1]].."  ·  "..math.ceil(dist).." studs" or "MAX RANGE  /  +"..math.ceil(dist-R.range[rank]).." needed"
        else mode.Text=string.format("%.1fx   /   Drag to pan",zoom) end
        mode.TextColor3=can and white or pink
    end
    for _,entry in ipairs(corners) do
        local o,x,y,l=entry[1],entry[2],entry[3],entry[4]
        o.Visible=true;o.Position=px(at.X+x*(l==0 and 24 or 34),at.Y+y*(l==0 and 34 or 24))
        o.BackgroundColor3=j and (can and mint or pink) or white
    end
end)
local ok,state=pcall(function() return remote:InvokeServer("status") end)
if ok and state and running then update(math.max(state.n,total)) end
