-- Northlight: disposable, single-place server. No data stores, persistent items or commerce.
local P=game:GetService("Players")
local RS=game:GetService("ReplicatedStorage"):WaitForChild("Northlight")
local R=require(RS:WaitForChild("Rules"))
local F=require(RS:WaitForChild("Field"))
local V=Vector3.new
local A=V(0,19,0)
local data={}
local rng=Random.new()
local function roll(lo,hi) return rng:NextInteger(lo,hi) end
local function put(p)
    if data[p] then return end
    local function park(c)
        local root=c:WaitForChild("HumanoidRootPart",8)
        -- Fix 1: Roblox fires CharacterAdded before the character is in the world. Wait for that first.
        for _=1,240 do if c.Parent then break end;task.wait() end
        if root and c.Parent then root.Anchored=true;c:PivotTo(CFrame.new(0,16,8)) end
    end
    data[p]={last=-5,seen=0,count=0,times={}}
    p.CharacterAdded:Connect(park)
    if p.Character then task.spawn(park,p.Character) end
end
P.PlayerAdded:Connect(put)
P.PlayerRemoving:Connect(function(p) data[p]=nil end)
for _,p in ipairs(P:GetPlayers()) do put(p) end
local remote=Instance.new("RemoteFunction")
remote.Name="Photograph"
remote.OnServerInvoke=function(p,request,index,dir)
    local d=data[p]
    if not d then return nil end
    if request=="status" then return {n=d.count} end
    if type(request)~="number" or request%1~=0 or request<=d.seen or request>1e9 then return nil end
    d.seen=request
    local now=workspace:GetServerTimeNow()
    local function fail(message) return {error=message,n=d.count} end
    if now-d.last<.47 then return fail("Refocusing") end
    if type(index)~="number" or index%1~=0 or not F.paths[index] or typeof(dir)~="Vector3" or not (math.abs(dir.Magnitude-1)<.002) then return fail("Aim again") end
    local char=p.Character
    local root=char and char:FindFirstChild("HumanoidRootPart")
    local hum=char and char:FindFirstChildOfClass("Humanoid")
    if not (root and root.Anchored and hum and hum.Health>0 and (root.Position-V(0,16,8)).Magnitude<6) then return fail("Waiting for deck") end
    local row=F.paths[index]
    local x,y,z=R.xyz(row,index,now)
    local v=V(x,y,-z)-A
    if v.Magnitude>R.range[R.level(d.count)] then return fail("Max range") end
    if (d.times[index] or 0)>now then return fail("Find another ghost") end
    local depth=v:Dot(dir)
    if depth<=0 or (dir*depth-v).Magnitude>row[5]*2.1+1.6 then return fail("Frame the ghost") end
    -- All action is on a fixed, obstacle-free tripod lane. Enforce actor occlusion too.
    for j,r in ipairs(F.paths) do
        if j~=index and now>=(d.times[j] or 0) then
            local a,b,c=R.xyz(r,j,now)
            local u=V(a,b,-c)-A
            local s=u:Dot(dir)
            if s>0 and s<depth and (s*dir-u).Magnitude<1.62*r[5] then return fail("Another ghost is closer") end
        end
    end
    local out=R.commit(d.count,roll)
    d.count=out.n;d.last=now;d.times[index]=now+2.9
    out.untilAt=d.times[index];out.pos=v+A;out.index=index;out.distance=math.floor(v.Magnitude+.5)
    return out
end
remote.Parent=RS
