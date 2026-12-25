local Develop=(function()
-- ModuleScript "Develop". One presentation layer per client. Never grants anything.
-- local reel = require(...).new(screenGui, makePortrait, albumAnchor, onFinish)
-- makePortrait(frame, info) returns an ImageLabel or ViewportFrame.
local RS = game:GetService("RunService")
local GuiService = game:GetService("GuiService")
local Input = game:GetService("UserInputService")
local M = {}
local rgb, u = Color3.fromRGB, UDim2.fromScale
local function ui(k,p,props)
    local o=Instance.new(k)
    for a,v in pairs(props) do o[a]=v end
    o.Parent=p
    return o
end
local function edge(o,r)
    ui("UICorner",o,{CornerRadius=UDim.new(0,r)})
end
local function line(p,y,h,txt,col)
    local l=ui("TextLabel",p,{Position=u(.04,y), Size=u(.92,h), Font=Enum.Font.FredokaOne,
        TextColor3=col, TextScaled=true,Text=txt,BackgroundTransparency=1,ZIndex=29})
    ui("UITextSizeConstraint",l,{MaxTextSize=32,MinTextSize=9})
    return l
end
local tiers={Common=rgb(111,234,214),Rare=rgb(76,174,255),Epic=rgb(188,113,255),Legendary=rgb(255,197,60)}
local finishes={Shiny=rgb(76,241,255),Golden=rgb(255,189,41),Rainbow=rgb(255,98,175)}
function M.new(host,makePortrait,album,done)
    local api,queue,conns={},{},{}
    local busy,dead,skip,layer=false,false,false,nil
    local function animate(info)
        local special=info.rarity=="Epic" or info.rarity=="Legendary" or finishes[info.variant]~=nil
        local color=finishes[info.variant] or tiers[info.rarity] or tiers.Common
        local ink=rgb(34,24,73)
        local w,h=host.AbsoluteSize.X,host.AbsoluteSize.Y
        local height=math.min(398,h*.78,w*.96)
        local width=height*.77
        layer=ui("Frame",host,{Name="GS_Develop",Size=u(1,1),BackgroundTransparency=1,ZIndex=24})
        local card=ui("Frame",layer,{AnchorPoint=Vector2.new(.5,.5),Position=u(.5,.46),Size=UDim2.fromOffset(width,height),
            BackgroundColor3=rgb(255,249,255),ZIndex=25})
        edge(card,15)
        ui("UIStroke",card,{Thickness=4,Color=ink})
        local scale=ui("UIScale",card,{Scale=.76})
        local field=ui("Frame",card,{Position=u(.045,.035),Size=u(.91,.67),BackgroundColor3=color,ClipsDescendants=true,ZIndex=26})
        edge(field,9)
        ui("UIGradient",field,{Rotation=75,Color=ColorSequence.new(Color3.new(1,1,1),rgb(85,57,143))})
        local bars={}
        for i=1,12 do
            bars[i]=ui("Frame",field,{AnchorPoint=Vector2.new(.5,.5),Position=u(.5,.5),Size=u(.046,1.5),
                BackgroundColor3=Color3.new(1,1,1),BorderSizePixel=0,BackgroundTransparency=.85,ZIndex=27,Rotation=i*15})
        end
        local pic=makePortrait(field,info)
        pic.ZIndex=28
        pic.BackgroundTransparency=1
        pic.Position=u(.03,.03)
        pic.Size=u(.94,.94)
        pic.ImageColor3=ink
        local name=line(card,.723,.096,info.name or "",ink)
        local finish=info.variant~="Normal" and info.variant or ""
        local rarity=line(card,.828,.062,(finish and finish~="" and finish.."  /  " or "")..(info.rarity or ""),rgb(100,50,170))
        local detail=info.preview and "STUDY   /   NO REWARD" or ((info.isNew and "NEW   •   " or "").."+"..tostring(info.bonus or 0).." coins   •   "..tostring(info.earns or 0).."/s")
        local gain=line(card,.906,.055,detail,rgb(28,117,95))
        local skipBtn=ui("TextButton",layer,{AnchorPoint=Vector2.new(.5,1),Position=u(.5,.994),Size=UDim2.fromOffset(108,44),
            Text="Skip",Font=Enum.Font.FredokaOne,TextSize=18,TextColor3=Color3.new(1,1,1),BackgroundColor3=ink,ZIndex=32})
        edge(skipBtn,16)
        skipBtn.Activated:Connect(function() skip=true end)
        local t0=os.clock()
        while not dead and layer and layer.Parent and host.Parent do
            local slow=GuiService.ReducedMotionEnabled or api.reduced
            local length=slow and .68 or (special and 1.72 or 1.05)
            local t=(os.clock()-t0)/length
            if t>=1 or skip then break end
            local show=slow or t>=.30
            name.Visible=show
            rarity.Visible=show
            gain.Visible=show
            pic.ImageColor3=show and Color3.new(1,1,1) or ink
            local exit=math.clamp((t-.78)/.22,0,1)
            if slow then
                scale.Scale=1
                card.Rotation=0
                card.Position=u(.5,.46)
                card.BackgroundTransparency=exit
                pic.ImageTransparency=exit
                for _,bar in ipairs(bars) do bar.Visible=false end
            else
                local rise=math.min(1,t/.22)
                local pop=math.sin(math.clamp((t-.30)*5,0,1)*math.pi)
                scale.Scale=(1-.3*(1-rise)^3+pop*.065)*(1-.9*exit)
                card.Rotation=-3*(1-exit)+6*(1-rise)
                for i,bar in ipairs(bars) do bar.Rotation=i*15+t*20 end
                local destination=u(.82,.15)
                if album and album.Parent and album.Visible then
                    local delta=album.AbsolutePosition+album.AbsoluteSize*.5-host.AbsolutePosition
                    destination=UDim2.fromOffset(delta.X,delta.Y)
                end
                card.Position=u(.5,.46):Lerp(destination,exit*exit)
            end
            RS.RenderStepped:Wait()
        end
    end
    function api:Push(info)
        if dead then return end
        -- If captures outpace the animation, present the newest pending result.
        -- Server awards and album updates never wait for the UI.
        queue[1]=info
        if busy then return end
        busy=true
        task.spawn(function()
            while not dead and queue[1] do
                local current=table.remove(queue,1)
                skip=false
                local ok,err=pcall(animate,current)
                if layer then layer:Destroy() layer=nil end
                if not ok then warn("GS presentation",err) end
                if done and not dead then
                    local success,why=pcall(done,current,not not skip,ok)
                    if not success then warn(why) end
                end
            end
            busy=false
        end)
    end
    function api:Destroy()
        if dead then return end
        dead=true
        for _,c in ipairs(conns) do c:Disconnect() end
        if layer then layer:Destroy() layer=nil end
        table.clear(queue)
    end
    conns[1]=Input.InputBegan:Connect(function(key,handled)
        if busy and not handled and (key.KeyCode==Enum.KeyCode.ButtonB or key.KeyCode==Enum.KeyCode.Space) then skip=true end
    end)
    conns[2]=host.Destroying:Connect(function() api:Destroy() end)
    return api
end
return M

end)()
local shapes={
G01={
{"Spirit",0,2.52,0,3.54,2.54,2.34,"EBF5FF",0,0,0,0},
{"Spirit",0,3.9,0,3.02,0.37,1.97,"EBF5FF",0,0,0,0},
{"Spirit",0,1.31,0,3.68,0.49,2.39,"B8E5FF",0,0,0,0},
{"Spirit",-1.27,0.8,-0.02,0.89,0.72,2.18,"B8E5FF",0,0,0,0},
{"Spirit",0.0,0.93,-0.02,0.89,0.56,2.18,"B8E5FF",0,0,0,0},
{"Spirit",1.27,0.8,-0.02,0.89,0.72,2.18,"B8E5FF",0,0,0,0},
{"Eyes",-0.73,2.86,1.217,0.51,0.78,0.18,"241B4B",0,0,0,0},
{"Eyes",-0.815,3.04,1.322,0.208,0.213,0.048,"FFFAFF",0,0,0,0},
{"Eyes",-0.638,2.64,1.322,0.1,0.1,0.048,"A595FF",0,0,0,0},
{"Eyes",-0.79,3.448,1.219,0.61,0.14,0.13,"241B4B",-16,0,0,0},
{"Spirit",-1.19,2.35,1.208,0.52,0.19,0.14,"FF7098",0,0,0,0},
{"Spirit",-0.184,2.45,1.244,0.14,0.16,0.13,"241B4B",0,0,0,0},
{"Eyes",0.73,2.86,1.217,0.51,0.78,0.18,"241B4B",0,0,0,0},
{"Eyes",0.645,3.04,1.322,0.208,0.213,0.048,"FFFAFF",0,0,0,0},
{"Eyes",0.822,2.64,1.322,0.1,0.1,0.048,"A595FF",0,0,0,0},
{"Eyes",0.79,3.448,1.219,0.61,0.14,0.13,"241B4B",10,0,0,0},
{"Spirit",1.19,2.35,1.208,0.52,0.19,0.14,"FF7098",0,0,0,0},
{"Spirit",0.184,2.45,1.244,0.14,0.16,0.13,"241B4B",0,0,0,0},
{"Spirit",0,2.36,1.25,0.31,0.146,0.14,"241B4B",0,0,0,0},
{"Paw",-2.26,1.92,0.68,0.85,0.84,0.91,"EBF5FF",-9,0,0,0},
{"Paw",-1.89,1.98,0.97,0.34,0.37,0.52,"EBF5FF",-9,0,0,0},
{"Wave",2.26,2.97,0.68,0.85,0.84,0.91,"EBF5FF",9,0,0,0},
{"Wave",1.89,3.03,0.97,0.34,0.37,0.52,"EBF5FF",9,0,0,0},
{"Wave",1.98,3.45,0.68,0.24,0.33,0.62,"EBF5FF",8,0,0,0},
{"Wave",2.26,3.45,0.68,0.24,0.4,0.62,"EBF5FF",8,0,0,0},
{"Wave",2.54,3.45,0.68,0.24,0.33,0.62,"EBF5FF",8,0,0,0},
{"Spirit",-0.75,1.87,1.245,0.14,0.89,0.15,"743DEC",-52,0,0,0},
{"Spirit",0.75,1.87,1.245,0.14,0.89,0.15,"743DEC",52,0,0,0},
{"Spirit",0,1.48,1.49,1.64,0.98,0.61,"241B4B",0,0,0,0},
{"Spirit",0,1.47,1.84,1.55,0.72,0.12,"743DEC",0,0,0,0},
{"Spirit",-0.52,2.03,1.55,0.35,0.16,0.34,"FFBD27",0,0,0,0},
{"Spirit",0.055,1.48,1.95,0.96,0.96,0.16,"25ECD5",0,0,0,16},
{"Spirit",0.055,1.48,2.07,0.77,0.77,0.16,"241B4B",0,0,0,16},
{"Spirit",0.055,1.48,2.19,0.59,0.59,0.16,"3966ED",0,0,0,16},
{"Spirit",-0.035,1.57,2.28,0.16,0.16,0.045,"FFFAFF",0,0,0,0},
{"Spirit",1.53,1.66,1.23,0.16,0.16,0.1,"FFFAFF",45,0,0,0},
},
E01={
{"Spirit",0,2.52,0,3.54,2.54,2.34,"FFDA62",0,0,0,0},
{"Spirit",0,3.9,0,3.02,0.37,1.97,"FFDA62",0,0,0,0},
{"Spirit",0,1.31,0,3.68,0.49,2.39,"FFB127",0,0,0,0},
{"Spirit",-1.27,0.8,-0.02,0.89,0.72,2.18,"FFB127",0,0,0,0},
{"Spirit",0.0,0.93,-0.02,0.89,0.56,2.18,"FFB127",0,0,0,0},
{"Spirit",1.27,0.8,-0.02,0.89,0.72,2.18,"FFB127",0,0,0,0},
{"Eyes",-0.73,2.86,1.217,0.51,0.78,0.18,"241B4B",0,0,0,0},
{"Eyes",-0.815,3.04,1.322,0.208,0.213,0.048,"FFFAFF",0,0,0,0},
{"Eyes",-0.638,2.64,1.322,0.1,0.1,0.048,"A595FF",0,0,0,0},
{"Eyes",-0.79,3.448,1.219,0.61,0.14,0.13,"241B4B",22,0,0,0},
{"Spirit",-1.19,2.35,1.208,0.52,0.19,0.14,"FF7098",0,0,0,0},
{"Spirit",-0.184,2.45,1.244,0.14,0.16,0.13,"241B4B",0,0,0,0},
{"Eyes",0.73,2.86,1.217,0.51,0.78,0.18,"241B4B",0,0,0,0},
{"Eyes",0.645,3.04,1.322,0.208,0.213,0.048,"FFFAFF",0,0,0,0},
{"Eyes",0.822,2.64,1.322,0.1,0.1,0.048,"A595FF",0,0,0,0},
{"Eyes",0.79,3.448,1.219,0.61,0.14,0.13,"241B4B",-22,0,0,0},
{"Spirit",1.19,2.35,1.208,0.52,0.19,0.14,"FF7098",0,0,0,0},
{"Spirit",0.184,2.45,1.244,0.14,0.16,0.13,"241B4B",0,0,0,0},
{"Spirit",0,2.36,1.25,0.31,0.146,0.14,"241B4B",0,0,0,0},
{"Paw",-0.86,1.57,1.63,0.85,0.84,0.91,"FFBD27",-9,0,0,0},
{"Paw",-0.49,1.63,1.92,0.34,0.37,0.52,"FFBD27",-9,0,0,0},
{"Paw",-0.86,1.22,1.63,0.93,0.2,0.96,"743DEC",0,0,0,0},
{"Wave",0.86,1.57,1.63,0.85,0.84,0.91,"FFBD27",9,0,0,0},
{"Wave",0.49,1.63,1.92,0.34,0.37,0.52,"FFBD27",9,0,0,0},
{"Wave",0.86,1.22,1.63,0.93,0.2,0.96,"743DEC",0,0,0,0},
{"Spirit",0,4.13,0.1,3,0.39,0.99,"FFBD27",0,0,0,0},
{"Spirit",-1.24,4.8,0.08,0.44,1.24,0.85,"FFBD27",-14,0,0,0},
{"Spirit",-1.3838,5.41,0.08,0.31,0.31,0.6,"FFF384",31,0,0,0},
{"Spirit",-0.62,4.725,0.08,0.44,1.09,0.85,"FFBD27",-7,0,0,0},
{"Spirit",-0.6832,5.26,0.08,0.31,0.31,0.6,"FFF384",38,0,0,0},
{"Spirit",0.0,4.91,0.08,0.44,1.46,0.85,"FFBD27",0,0,0,0},
{"Spirit",0.0,5.63,0.08,0.31,0.31,0.6,"FFF384",45,0,0,0},
{"Spirit",0.62,4.725,0.08,0.44,1.09,0.85,"FFBD27",7,0,0,0},
{"Spirit",0.6832,5.26,0.08,0.31,0.31,0.6,"FFF384",52,0,0,0},
{"Spirit",1.24,4.8,0.08,0.44,1.24,0.85,"FFBD27",14,0,0,0},
{"Spirit",1.3838,5.41,0.08,0.31,0.31,0.6,"FFF384",59,0,0,0},
{"Spirit",0,4.31,0.65,0.47,0.47,0.16,"241B4B",45,0,0,0},
{"Spirit",0,4.31,0.73,0.3713,0.3713,0.12,"FC3954",45,0,0,0},
{"Spirit",-0.04,4.4,0.81,0.1,0.1,0.05,"FFFAFF",45,0,0,0},
{"Spirit",0,1.81,-0.98,3.88,2.93,1.07,"743DEC",0,0,0,0},
{"Spirit",-1.47,1.78,1.04,0.69,0.58,0.59,"743DEC",27,0,0,0},
{"Spirit",1.47,1.78,1.04,0.69,0.58,0.59,"743DEC",-27,0,0,0},
},
X01={
{"Spirit",0,2.52,0,3.54,2.54,2.34,"FFEDC8",0,0,0,0},
{"Spirit",0,3.9,0,3.02,0.37,1.97,"FFEDC8",0,0,0,0},
{"Spirit",0,1.31,0,3.68,0.49,2.39,"CF7D41",0,0,0,0},
{"Spirit",-1.27,0.8,-0.02,0.89,0.72,2.18,"CF7D41",0,0,0,0},
{"Spirit",0.0,0.93,-0.02,0.89,0.56,2.18,"CF7D41",0,0,0,0},
{"Spirit",1.27,0.8,-0.02,0.89,0.72,2.18,"CF7D41",0,0,0,0},
{"Eyes",-0.73,2.86,1.217,0.51,0.78,0.18,"241B4B",0,0,0,0},
{"Eyes",-0.815,3.04,1.322,0.208,0.213,0.048,"FFFAFF",0,0,0,0},
{"Eyes",-0.638,2.64,1.322,0.1,0.1,0.048,"A595FF",0,0,0,0},
{"Eyes",-0.79,3.448,1.219,0.61,0.14,0.13,"241B4B",-16,0,0,0},
{"Spirit",-1.19,2.35,1.208,0.52,0.19,0.14,"FF7098",0,0,0,0},
{"Spirit",-0.184,2.45,1.244,0.14,0.16,0.13,"241B4B",0,0,0,0},
{"Eyes",0.73,2.86,1.217,0.51,0.78,0.18,"241B4B",0,0,0,0},
{"Eyes",0.645,3.04,1.322,0.208,0.213,0.048,"FFFAFF",0,0,0,0},
{"Eyes",0.822,2.64,1.322,0.1,0.1,0.048,"A595FF",0,0,0,0},
{"Eyes",0.79,3.448,1.219,0.61,0.14,0.13,"241B4B",10,0,0,0},
{"Spirit",1.19,2.35,1.208,0.52,0.19,0.14,"FF7098",0,0,0,0},
{"Spirit",0.184,2.45,1.244,0.14,0.16,0.13,"241B4B",0,0,0,0},
{"Spirit",0,2.36,1.25,0.31,0.146,0.14,"241B4B",0,0,0,0},
{"Paw",-2.26,1.92,0.68,0.85,0.84,0.91,"FFEDC8",-9,0,0,0},
{"Paw",-1.89,1.98,0.97,0.34,0.37,0.52,"FFEDC8",-9,0,0,0},
{"Wave",2.26,2.97,0.68,0.85,0.84,0.91,"FFEDC8",9,0,0,0},
{"Wave",1.89,3.03,0.97,0.34,0.37,0.52,"FFEDC8",9,0,0,0},
{"Wave",1.98,3.45,0.68,0.24,0.33,0.62,"FFEDC8",8,0,0,0},
{"Wave",2.26,3.45,0.68,0.24,0.4,0.62,"FFEDC8",8,0,0,0},
{"Wave",2.54,3.45,0.68,0.24,0.33,0.62,"FFEDC8",8,0,0,0},
{"Hat",0,4.06,0,4.49,0.22,2.69,"98502D",0,0,0,0},
{"Hat",0,4.67,0,2.63,1.15,1.97,"98502D",0,0,0,0},
{"Hat",0,4.39,0,2.71,0.32,2.02,"FC3954",0,0,0,0},
{"Spirit",0,1.84,1.22,3.5,0.42,0.37,"FC3954",0,0,0,0},
{"Spirit",-1.08,1.38,1.31,0.61,0.9,0.26,"7E2357",-14,0,0,0},
{"Spirit",0,1.68,1.52,0.88,0.88,0.155,"241B4B",0,0,0,10},
{"Spirit",0,1.68,1.614,0.78,0.78,0.113,"FFBD27",0,0,0,10},
{"Spirit",0.0,1.89,1.694,0.178,0.222,0.102,"FFF384",45,0,0,0},
{"Spirit",0.1997,1.7449,1.694,0.178,0.222,0.102,"FFF384",117,0,0,0},
{"Spirit",0.1234,1.5101,1.694,0.178,0.222,0.102,"FFF384",189,0,0,0},
{"Spirit",-0.1234,1.5101,1.694,0.178,0.222,0.102,"FFF384",261,0,0,0},
{"Spirit",-0.1997,1.7449,1.694,0.178,0.222,0.102,"FFF384",333,0,0,0},
{"Spirit",0,1.68,1.742,0.31,0.31,0.084,"FFF384",0,0,0,10},
{"Spirit",0,1.68,1.8,0.2,0.2,0.076,"743DEC",0,0,0,10},
{"Spirit",0.06,4.54,1.07,0.36,0.36,0.16,"241B4B",45,0,0,0},
{"Spirit",0.06,4.54,1.15,0.2844,0.2844,0.12,"FFBD27",45,0,0,0},
{"Spirit",0.02,4.63,1.23,0.1,0.1,0.05,"FFFAFF",45,0,0,0},
},
}
-- LocalScript in StarterPlayer > StarterPlayerScripts. Private blank Baseplate only.
-- Local viewport study. Makes no requests, world changes or persistent awards.
local Run=game:GetService("RunService")
if not Run:IsStudio() then return end
local player=game:GetService("Players").LocalPlayer
local pg=player:WaitForChild("PlayerGui")
if pg:FindFirstChild("GhostSnapsTrial") then return end
local Input=game:GetService("UserInputService")
local GS=game:GetService("GuiService")
local Replicated=game:GetService("ReplicatedStorage")
local rgb,v,c,ang,u=Color3.fromRGB,Vector3.new,CFrame.new,CFrame.Angles,UDim2.fromScale
local rad=math.rad
local function make(k,p,t)
    local o=Instance.new(k)
    for a,b in pairs(t) do o[a]=b end
    o.Parent=p
    return o
end
local function round(o,r)
    make("UICorner",o,{CornerRadius=UDim.new(0,r)})
end
local gui=make("ScreenGui",pg,{Name="GhostSnapsTrial",ResetOnSpawn=false,DisplayOrder=52,ScreenInsets=Enum.ScreenInsets.CoreUISafeInsets,ZIndexBehavior=Enum.ZIndexBehavior.Global})
local ink=rgb(32,24,71)
local sky=make("Frame",gui,{Size=u(1,1),BackgroundColor3=rgb(255,255,255),BorderSizePixel=0})
make("UIGradient",sky,{Rotation=90,Color=ColorSequence.new(rgb(71,202,255),rgb(249,255,241))})
local function stage(p)
    local frame=make("ViewportFrame",p,{Size=u(1,1),BackgroundTransparency=1,Ambient=rgb(173,175,208),LightDirection=v(.52,-1,-.53),LightColor=rgb(255,245,218)})
    local world=make("WorldModel",frame,{})
    local cam=make("Camera",frame,{FieldOfView=36})
    frame.CurrentCamera=cam
    return frame,world,cam
end
local view,world,cam=stage(sky)
local function brick(root,cf,size,col,disc)
    local o=make("Part",root,{Anchored=true,Size=size,CFrame=cf,Color=col,CanQuery=false,CanTouch=false,CanCollide=false,Material=Enum.Material.SmoothPlastic})
    if disc then o.Shape=Enum.PartType.Cylinder end
    return o
end
local function build(root,key)
    local all={}
    local art=Replicated:FindFirstChild("GSArt")
    local src=art and art:FindFirstChild(key)
    if src and src:IsA("Model") and src:GetAttribute("TrialAligned")==true then
        -- Opt in only after aligning to the built-in 1:1 pose at the origin, facing +Z.
        local model=src:Clone()
        model:PivotTo(c())
        for _,part in ipairs(model:GetDescendants()) do
            if part:IsA("BasePart") then
                part.Anchored=true
                all[#all+1]={part,part.Name:gsub("^"..key.."_",""),part.CFrame,part.Size}
            end
        end
        model.Parent=root
    end
    if #all==0 then
        for _,a in ipairs(shapes[key]) do
            local cf=c(a[2],a[3],a[4])*ang(0,rad(a[10]),0)*ang(0,0,-rad(a[9]))*ang(rad(a[11]),0,0)
            local disc=a[12]>0
            local size=v(a[5],a[6],a[7])
            if disc then cf=cf*ang(0,math.pi/2,0) size=v(a[7],a[6],a[5]) end
            local o=brick(root,cf,size,Color3.fromHex(a[8]),disc)
            o.Name=key.."_"..a[1]
            all[#all+1]={o,a[1],cf,size}
        end
    end
    return all
end
local function pose(all,key,t,reduce)
    local wave=reduce and 0 or math.clamp((t-.19)/.8,0,1)
    local sway=math.sin(wave*math.pi)
    local base=c(0,reduce and 0 or .12*math.sin(t*2.8),0)
    local bow=(key=="E01") and (c(0,2,0)*ang(-sway*.21,0,0)*c(0,-2,0)) or c()
    local wrist=c(1.91,2.66,.68)*ang(0,0,.49*math.sin(3*math.pi*wave)*sway)*c(-1.91,-2.66,-.68)
    local tilt=c(0,4.06,0)*ang(0,0,sway*.2)*c(0,-4.06,0)
    local blink=reduce and 0 or math.max(0,1-math.abs(t-1.24)/.085)
    for _,p in ipairs(all) do
        local o,g,rest=p[1],p[2],p[3]
        local m=bow
        if key=="G01" and g=="Wave" then m=wrist end
        if key=="X01" and g=="Hat" then m=tilt end
        if key=="E01" and (g=="Paw" or g=="Wave") then m=c((g=="Paw" and -1 or 1)*1.32*sway,.36*sway,0) end
        if g=="Eyes" then o.Size=v(p[4].X,p[4].Y*(1-blink*.85),p[4].Z) end
        o.CFrame=base*m*rest
    end
end
local function landscape(x,y,z,w,h,d,col) brick(world,c(x,y,z),v(w,h,d),Color3.fromHex(col)) end
landscape(0,-.65,-4,120,1,55,"99E957")
landscape(0,-.11,-2,6,.08,32,"FFE39B")
for k=-1,1,2 do
    for i=0,4 do
        local x=k*(5.5+i*3.4)
        local z=-6-i*2
        landscape(x,2,z,6,6+i*1.6,8,"689F6A")
        landscape(x,5.1+i*.8,z,6.1,.84,8.2,"A3EF54")
        landscape(x,6.8+i*.8,z,1.13,3.2,1.13,"8F544E")
        landscape(x,8.6+i*.8,z,3.8,2.9,3.8,"3BC488")
        landscape(x,10.4+i*.8,z,2.3,1.8,2.3,"71DB74")
        landscape(x,.7,-1-i,1.3,1.7,.8,"958FCE")
        landscape(x,1.68,-1-i,.86,.37,.74,"B8B1E5")
    end
    landscape(k*4,7,-15,5,.86,2,"FFFFFF")
    landscape(k*5,7.65,-15,2.41,.75,1.8,"FFFFFF")
end
local function button(name,where,size,col,word,z)
    local obj=make("TextButton",gui,{Name=name,Position=where,AnchorPoint=Vector2.new(.5,.5),Size=size,BackgroundColor3=col,
        Text=word,TextColor3=Color3.new(1,1,1),Font=Enum.Font.FredokaOne,TextSize=17,ZIndex=z or 6})
    round(obj,15)
    make("UIStroke",obj,{Thickness=3,Color=ink,ApplyStrokeMode=Enum.ApplyStrokeMode.Border})
    return obj
end
local shutter=button("Shutter",u(.5,.874),UDim2.fromOffset(72,72),rgb(255,251,241),"")
round(shutter,60)
local body=make("Frame",shutter,{Position=u(.18,.29),Size=u(.64,.46),BackgroundColor3=ink,ZIndex=7})
round(body,7)
make("Frame",body,{Size=u(.34,.21),Position=u(.33,-.17),BackgroundColor3=ink,BorderSizePixel=0,ZIndex=8})
local dot=make("Frame",body,{Position=u(.265,.175),Size=u(.47,.65),BackgroundColor3=rgb(54,243,210),ZIndex=8})
round(dot,30)
local reticle=button("Focus",u(.5,.42),UDim2.fromOffset(160,160),ink,"",4)
reticle.BackgroundTransparency=1
reticle:FindFirstChildOfClass("UIStroke"):Destroy()
for k=0,1 do for j=0,1 do
    for a=0,1 do
        local seg=make("Frame",reticle,{Position=u(k,j),AnchorPoint=Vector2.new(k,j),Size=a==1 and UDim2.new(.14,0,0,5) or UDim2.new(0,5,.14,0),
            BackgroundColor3=Color3.new(1,1,1),BorderSizePixel=0,ZIndex=5})
        make("UIStroke",seg,{Thickness=1.5,Color=ink})
    end
end end
-- Keep the album and motion controls in a left-hand dock.
-- No changes to the player's list, Chat, or other CoreGui settings.
local album=button("Print",UDim2.fromOffset(67,33),UDim2.fromOffset(112,46),rgb(100,63,185),"Album   0")
local nextB=button("Next",UDim2.new(.5,102,.874,0),UDim2.fromOffset(92,46),ink,"Next")
local motion=button("Motion",UDim2.fromOffset(67,90),UDim2.fromOffset(112,46),ink,"Motion")
local restart=button("Retry",UDim2.new(.5,-102,.874,0),UDim2.fromOffset(92,46),ink,"Retry")
local report=make("TextLabel",gui,{AnchorPoint=Vector2.new(.5,.5),Size=u(.93,.07),Position=u(.5,.72),Text="",Font=Enum.Font.FredokaOne,
    TextColor3=Color3.new(1,1,1),TextStrokeTransparency=0,TextScaled=true,BackgroundTransparency=1,ZIndex=8})
make("UITextSizeConstraint",report,{MaxTextSize=20})
local samples={{key="G01",name="Boo",rarity="Common"},{key="X01",name="Cowboy Spirit",rarity="Concept"},{key="E01",name="Golden Ghost King",rarity="Legendary"}}
local subject,objects,studio,reel
local idx,ready,locked,startTime,first,attempts,missed=1,false,false,nil,nil,0,false
local function controls(on)
    for _,o in ipairs({album,nextB,restart,motion,report}) do o.Visible=on end
end
local function load(index)
    idx=index
    if subject then subject:Destroy() end
    subject=make("Model",world,{Name="Trial"})
    objects=build(subject,samples[idx].key)
    ready=false
    startTime=nil
    controls(first~=nil)
    reticle.Visible=true
    shutter.Visible=true
    pose(objects,samples[idx].key,0,true)
end
local function portrait(p,info)
    local f,w,cc=stage(p)
    build(w,info.key)
    cc.CFrame=CFrame.lookAt(v(3,3.9,11.8),v(0,2.4,0))
    return f
end
local function snapshot()
    if not ready or locked then return end
    local elapsed=os.clock()-startTime
    locked=true
    attempts=attempts+1
    if not first then
        first=elapsed
        print(string.format("[GS10] first photo %.2fs | within 10 = %s | intent needs human check",first,tostring(first<=10)))
    end
    local s=samples[idx]
    studio=s.name
    shutter.Visible=false reticle.Visible=false
    controls(false)
    reel:Push({name=s.name,rarity=s.rarity,variant="Normal",preview=true,key=s.key})
end
reel=Develop.new(gui,portrait,album,function()
    locked=false
    shutter.Visible=true reticle.Visible=true
    controls(true)
    album.Text="Album   "..attempts
    report.Text=string.format("First photo   %.2fs   /   %s",first,first<=10 and "within 10s" or "over 10s")
end)
local function advance()
    if not locked and first then load(idx%#samples+1) end
end
nextB.Activated:Connect(advance)
local function retry()
    if locked then return end
    attempts,first,missed=0,nil,false
    studio=nil
    load(1)
end
restart.Activated:Connect(retry)
album.Activated:Connect(function()
    if not locked and first then
        report.Text="Last print   /   "..(studio or "Boo")
    end
end)
motion.Activated:Connect(function()
    reel.reduced=not reel.reduced
    motion.Text=(reel.reduced or GS.ReducedMotionEnabled) and "Reduced" or "Motion"
end)
shutter.Activated:Connect(snapshot)
reticle.Activated:Connect(snapshot)
load(1)
local keyConn=Input.InputBegan:Connect(function(key,handled)
    if handled then return end
    local k=key.KeyCode
    if k==Enum.KeyCode.ButtonR2 or k==Enum.KeyCode.Return then snapshot()
    elseif k==Enum.KeyCode.ButtonX then advance()
    elseif k==Enum.KeyCode.ButtonY then retry() end
end)
local conn=Run.RenderStepped:Connect(function()
    local size=view.AbsoluteSize
    if math.min(size.X,size.Y)<1 then return end
    local now=os.clock()
    -- In compact portrait mode put both controls on one row above the viewfinder.
    local inline=size.X < 535 and size.Y > 375
    local nextMotion=inline and UDim2.fromOffset(190,33) or UDim2.fromOffset(67,90)
    if motion.Position~=nextMotion then motion.Position=nextMotion end
    local dist=math.max(16,12*size.Y/size.X)
    local center=2.42-dist*.16*math.tan(rad(18))
    cam.CFrame=CFrame.lookAt(v(0,center,dist),v(0,center,0))
    if not startTime then
        startTime=now
        ready=true
        if not first then print("[GS10] interactive now") end
    end
    local t=now-startTime
    local reduce=GS.ReducedMotionEnabled or reel.reduced
    local width=size.Y*6.15/(2*dist*math.tan(rad(18)))
    local factor=reduce and 1 or 1+.13*math.max(0,1-t/.32)
    reticle.Size=UDim2.fromOffset(width*factor,width*.82*factor)
    shutter.Position=u(.5,math.min(.874,1-40/size.Y))
    local pulse=reduce and 0 or 5*math.max(0,math.sin((t-.6)*4))
    local d=math.min(72+pulse,math.max(50,size.Y*.207))
    shutter.Size=UDim2.fromOffset(d,d)
    if not locked then pose(objects,samples[idx].key,t,reduce) end
    if t>=10 and not first and not missed then
        missed=true
        print("[GS10] timeout | no photo in first ten seconds")
    end
end)
gui.Destroying:Connect(function() conn:Disconnect() keyConn:Disconnect() reel:Destroy() end)
