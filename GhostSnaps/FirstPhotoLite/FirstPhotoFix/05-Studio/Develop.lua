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
