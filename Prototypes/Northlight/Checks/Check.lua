-- Standalone test harness, conventional Lua 5.3+. Run in the kit root.
local R=dofile("Studio/Rules.lua")
local F=dofile("Studio/Field.lua")
local played=0
for n=0,999 do
 local rolls=0
 local result=R.commit(n,function(lo,hi)
    rolls=rolls+1;assert(lo==1 and hi==100);if rolls==5 then return 1 end;return 100
 end)
 assert(result.n==n+1 and result.charge==(n+1)%4)
 assert(result.lucky==(n%4==3))
 assert(rolls==(result.lucky and 10 or 1))
 assert(result.grade==(result.lucky and 4 or 1))
 assert(R.level(n+1)==result.tier)
end
assert(R.finish(1)==4 and R.finish(2)==3 and R.finish(7)==3 and R.finish(8)==2 and R.finish(25)==2 and R.finish(26)==1)
for i,s in ipairs(F.shapes.G01) do assert(#s==12) end
for _,s in ipairs(F.env) do assert(#s==12 and math.min(s[5],s[6],s[7])>0) end
assert(#F.env==1212 and #F.paths==21)
for _,row in ipairs(F.paths) do assert(F.shapes[row[1]] and F.names[row[1]]) end
for lens=1,8 do
  local mi,ma=999,0
  for i=0,900 do
    local n=0
    for j,row in ipairs(F.paths) do
       local x,y,d=R.xyz(row,j,i*.08)
       local dist=R.xyzDist(x,y,d)
       if dist<=R.range[lens] then n=n+1 end
    end
    mi=math.min(mi,n);ma=math.max(ma,n)
  end
  assert(mi>played and R.level(R.unlock[lens])==lens)
  played=ma
  print("Lens",lens,"reachable",mi,ma)
end
assert(played==#F.paths)
local now=100.0
local function sig()
    local e={c={}}
    function e:Connect(f)self.c[f]=1;return {Disconnect=function()self.c[f]=nil end} end
    function e:emit(...) for fn in pairs(self.c)do fn(...) end end
    return e
end
local vec={}
local function V(x,y,z) return setmetatable({X=x or 0,Y=y or 0,Z=z or 0},vec) end
function vec.__index(t,k)
 if k=="Dot" then return function(a,b)return a.X*b.X+a.Y*b.Y+a.Z*b.Z end end
 if k=="Magnitude" then return math.sqrt(t:Dot(t)) end
 if k=="Unit" then return t*(1/t.Magnitude) end
 if k=="Lerp" then return function(a,b,s)return a+(b-a)*s end end
end
vec.__add=function(a,b)return V(a.X+b.X,a.Y+b.Y,a.Z+b.Z) end
vec.__sub=function(a,b)return V(a.X-b.X,a.Y-b.Y,a.Z-b.Z) end
vec.__mul=function(a,b)if type(a)=="number" then a,b=b,a end;if type(b)=="table" then return a+b end;return V(a.X*b,a.Y*b,a.Z*b)end
typeof=function(a)return getmetatable(a)==vec and "Vector3" or type(a) end
Vector3={new=V};CFrame={new=function(a,b,c)if type(a)=="table" then return a end;return V(a,b,c)end,Angles=V,lookAt=function(a,b)return a end}
local function char()
 local root={Position=V(0,16,8)}
 return {Parent=true,FindFirstChild=function()return root end,WaitForChild=function()return root end,FindFirstChildOfClass=function()return {Health=100} end,PivotTo=function()end}
end
local me={Character=char(),CharacterAdded=sig(),CharacterRemoving=sig()}
local other={Character=char(),CharacterAdded=sig()}
local P={LocalPlayer=me,GetPlayers=function()return {me,other} end,PlayerAdded=sig(),PlayerRemoving=sig()}
local store={Rules=R,Field=F}
store.Northlight=store;function store:WaitForChild(n) assert(self[n],n);return self[n] end
local run={RenderStepped=sig()}
local input={InputBegan=sig(),InputChanged=sig(),InputEnded=sig()}
local services={Players=P,ReplicatedStorage=store,UserInputService=input,RunService=run}
game={GetService=function(_,n)assert(services[n],n);return services[n] end}
require=function(x)return x end
local remote
Random={new=function()return {NextInteger=function(_,a,b)return 4 end} end}
local all={}
local function instance(k)
 local o={Name=k,ClassName=k,Destroying=sig(),Activated=sig(),Visible=true}
 function o:PivotTo(cf)assert(cf) end
 function o:ScaleTo(v)assert(v>0)end
 function o:Destroy()self.Destroying:emit();self.Parent=nil end
 function o:Clone()return instance(self.ClassName) end
 if k=="RemoteFunction" then remote=o end
 table.insert(all,o)
 return o
end
Instance={new=instance}
workspace={GetServerTimeNow=function()return now end}
task={spawn=function(f,...)f(...)end}
dofile("Studio/Server.server.lua")
local function aim(i)
 local x,y,z=R.xyz(F.paths[i],i,now)
 return V(x,y-19,-z).Unit
end
local function snap(num,id,dir)
 return remote.OnServerInvoke(me,num,id,dir or aim(id))
end
local function count()return remote.OnServerInvoke(me,"status").n end
assert(count()==0 and snap(1,6).error=="Max range")
assert(snap(2,1,V(0,1,0)).error and snap(3,1,V(0/0,1,0)).error)
assert(snap(4,1).n==1 and not snap(4,1))
assert(snap(5,2).error and snap(6,3).error)
now=now+.8
assert(snap(7,1).error and count()==1)
assert(snap(8,2).n==2)
now=now+.8
local third=snap(9,3);assert(third.n==3 and third.up and third.charge==3)
now=now+.8
assert(snap(10,19).error and count()==3)
local fourth=snap(11,6)
assert(fourth.lucky and fourth.n==4 and fourth.finish=="Prism" and fourth.charge==0)
assert(count()==4 and remote.OnServerInvoke(other,"status").n==0)
P.PlayerRemoving:emit(me)
assert(not remote.OnServerInvoke(me,"status"))
P.PlayerAdded:emit(me)
assert(count()==0)
print("Server mock passed. Cooldown, replay, miss, NaN, range, charge retention, upgrade, lucky, player isolation and leave.")
-- Basic client lifecycle harness. No engine rendering, real pointers, transforms or network.
local target=1
local cam={CameraType='Custom',FieldOfView=70,ViewportSize=V(1024,720)}
function cam:ViewportPointToRay(x,y) return {Direction=aim(target)} end
workspace.CurrentCamera=cam
workspace.GetPropertyChangedSignal=function()return sig() end
input.GetMouseLocation=function()return V(512,360)end
os.clock=function()return now end
math.clamp=function(a,k,l)return math.max(k,math.min(l,a))end
math.atan2=math.atan
Enum=setmetatable({},{__index=function(t,k) t[k]=setmetatable({},{__index=function(_,k)return k end});return t[k] end})
store.Photograph=remote
function remote:InvokeServer(...)return self.OnServerInvoke(me,...)end
Vector2={new=V}
UDim={new=V}
UDim2={fromScale=function(x,y)return {X={Scale=x},Y={Scale=y}}end,fromOffset=V}
Color3={fromHex=function(c)return c end}
me.WaitForChild=function()return instance('PlayerGui')end
script=instance('LocalScript')
dofile("Studio/Viewfinder.client.lua")
local function tick(n)
 for _=1,n do now=now+1/30;run.RenderStepped:emit(1/30)end
end
local function shot(i)
 target=i;tick(1);input.InputBegan:emit({UserInputType='MouseButton1'},false)
end
tick(3)
for i=1,3 do shot(i);tick(22);assert(count()==i)end
shot(6);tick(68);assert(count()==4)
cam.ViewportSize=V(370,800)
for i=1,3 do shot(i);tick(22);assert(count()==4+i)end
shot(6);tick(10);input.InputBegan:emit({KeyCode="ButtonB"},false);tick(22);assert(count()==8)
for _,o in ipairs(all)do if o.Text=="Motion on" then o.Activated:emit();assert(o.Text=="Reduced") end end
shot(1);tick(18);assert(count()==9)
me.CharacterRemoving:emit()
script:Destroy();tick(1);assert(not next(run.RenderStepped.c) and cam.CameraType=="Custom")
print("Client mock passed. 9 shots, normal, Lucky, skip, viewport resize, reduced mode and teardown.")
