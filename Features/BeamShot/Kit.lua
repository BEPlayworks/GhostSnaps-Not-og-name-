-- Kit: smooth shapes and stud textures made in code. Nothing is uploaded.
local A=game:GetService("AssetService");local K={};local V,CF,rot=Vector3.new,CFrame.new,CFrame.Angles
local sin,cos,pi,abs,floor,min,max=math.sin,math.cos,math.pi,math.abs,math.floor,math.min,math.max
local proto={}
local function build(name,fn) local m=A:CreateEditableMesh();fn(m);local _,c=A:CreateDataModelContentAsync(Content.fromObject(m));m:Destroy();local p=A:CreateMeshPartAsync(c)
    p.Anchored=true;p.CanCollide=false;p.CanTouch=false;p.CanQuery=false;p.CastShadow=false;p.Material=Enum.Material.SmoothPlastic;proto[name]=p end
local function flat(m,a,b,c) local n=(b-a):Cross(c-a);if n.Magnitude<1e-7 then return end;local id=m:AddNormal(n.Unit);local f=m:AddTriangle(m:AddVertex(a),m:AddVertex(b),m:AddVertex(c));m:SetFaceNormals(f,{id,id,id}) end
local function grid(m,P,N,hard)
    local R,C=#P,#P[1]
    if hard then for i=1,R-1 do for j=1,C do local k=j%C+1;flat(m,P[i][j],P[i][k],P[i+1][k]);flat(m,P[i][j],P[i+1][k],P[i+1][j]) end end;return end
    local v,n={},{}
    for i=1,R do v[i],n[i]={},{} for j=1,C do local p=P[i][j];local q=N and N[i][j]
        if not q then
            local du=P[i][j%C+1]-P[i][(j-2)%C+1];local up,dn=P[max(1,i-1)][j],P[min(R,i+1)][j]
            if (dn-p).Magnitude<1e-5 then dn=p elseif (up-p).Magnitude<1e-5 then up=p end
            q=du:Cross(dn-up);if q.Magnitude<1e-7 then local g=i<R/2 and 1 or -1;q=V(0,g,0) end;q=q.Unit
        end
        v[i][j]=m:AddVertex(p);n[i][j]=m:AddNormal(q) end end
    local function t(a,b,c,na,nb,nc,pa,pb,pc) if (pb-pa):Cross(pc-pa).Magnitude>1e-8 then m:SetFaceNormals(m:AddTriangle(a,b,c),{na,nb,nc}) end end
    for i=1,R-1 do for j=1,C do local k=j%C+1
        t(v[i][j],v[i][k],v[i+1][k],n[i][j],n[i][k],n[i+1][k],P[i][j],P[i][k],P[i+1][k]);t(v[i][j],v[i+1][k],v[i+1][j],n[i][j],n[i+1][k],n[i+1][j],P[i][j],P[i+1][k],P[i+1][j]) end end
end
local function rbox(m,r,k,at,size) at=at or V();size=size or V(1,1,1);local P,N={},{};local h=.5-r
    local function row(lat,sy,mid) local a,b={},{};for q=0,3 do local sx=(q==0 or q==3) and 1 or -1;local sz=q<2 and 1 or -1;for i=0,k do local u=(q+i/k)*pi/2;local n=V(cos(lat)*cos(u),sin(lat),cos(lat)*sin(u));local p=mid and V(0,sy*.5,0) or n*r+V(sx,sy,sz)*h;table.insert(a,at+p*size);table.insert(b,mid and V(0,sy,0) or n) end end;table.insert(P,a);table.insert(N,b) end
    row(pi/2,1,true);for i=0,k do row(pi/2*(1-i/k),1) end;for i=0,k do row(-pi/2*i/k,-1) end;row(-pi/2,-1,true);grid(m,P,N) end
local function lathe(m,prof,seg,o) o=o or {};local P={}
    for i,r in ipairs(prof) do P[i]={};for j=1,seg do local u=(j-1)/seg*2*pi;local c,s=cos(u),sin(u);local e=o.sq;local k=e and (abs(c)^e+abs(s)^e)^(-1/e) or 1;if o.rib then k=k*(1-o.dep*abs(sin(u*o.rib/2))^(o.pw or 4)) end
        local y=r[2];if o.y then y=y+o.y(u,i,#prof) end;P[i][j]=(o.at or V())+V(c*k*r[1],y,s*k*r[1]) end end
    grid(m,P,nil,o.hard) end
local function ball(m,at,r,seg,sc) local p={};for i=0,seg/2 do local a=pi*i/(seg/2);p[i+1]={r*sin(a),r*cos(a)*(sc or 1)} end;lathe(m,p,seg,{at=at}) end
local function spike(m,a,b,r,seg) local d=(b-a);local f=CFrame.lookAt(a,b,abs(d.Unit.Y)>.95 and V(1,0,0) or V(0,1,0));local q={};for j=1,seg do local u=j/seg*2*pi;q[j]=(f*CF(cos(u)*r,sin(u)*r,0)).Position end
    for j=1,seg do flat(m,q[j],b,q[j%seg+1]);flat(m,q[j%seg+1],a,q[j]) end end
local function extrude(m,poly,b,ins) local n=#poly;local function at(i,z,k) local p=poly[(i-1)%n+1];return V(p[1]*k,p[2]*k,z) end;local h=.5
    for i=1,n do flat(m,V(0,0,h),at(i,h,ins),at(i+1,h,ins));flat(m,V(0,0,-h),at(i+1,-h,ins),at(i,-h,ins))
        for _,s in ipairs({{h,ins,h-b,1},{h-b,1,b-h,1},{b-h,1,-h,ins}}) do local p,q,r,t=at(i,s[1],s[2]),at(i,s[3],s[4]),at(i+1,s[3],s[4]),at(i+1,s[1],s[2]);flat(m,p,q,r);flat(m,p,r,t) end end end
local function star(n,inn,ph) local t={};for i=0,2*n-1 do local a=i*pi/n+(ph or pi/2);local r=i%2==0 and .5 or inn;t[i+1]={cos(a)*r,sin(a)*r} end;return t end

build("box",function(m) rbox(m,.07,3) end);build("round",function(m) rbox(m,.17,4) end);build("soft",function(m) rbox(m,.32,5) end)
build("ball",function(m) ball(m,V(),.5,20) end)
build("cyl",function(m) lathe(m,{{0,.5},{.44,.5},{.44,.5},{.485,.485},{.5,.44},{.5,-.44},{.485,-.485},{.44,-.5},{.44,-.5},{0,-.5}},24) end)
build("cone",function(m) lathe(m,{{0,.5},{.03,.48},{.47,-.42},{.5,-.47},{.47,-.5},{.47,-.5},{0,-.5}},24) end)
build("cone6",function(m) lathe(m,{{0,.5},{.5,-.5},{0,-.5}},7,{hard=true}) end)
build("crystal",function(m) lathe(m,{{0,.5},{.36,.2},{.5,-.5},{0,-.5}},6,{hard=true}) end)
build("gem",function(m) lathe(m,{{0,.36},{.3,.36},{.5,.12},{0,-.5}},8,{hard=true}) end)
build("rock",function(m) local r=Random.new(3);local P={};for i=0,5 do P[i+1]={};local a=pi*i/5;for j=1,8 do local u=j/8*2*pi;local k=.5*(1-r:NextNumber()*.24);P[i+1][j]=i%5==0 and V(0,cos(a)*.5,0) or V(cos(u)*sin(a)*k,cos(a)*.5,sin(u)*sin(a)*k) end end;grid(m,P,nil,true) end)
for n,d in pairs({ring=.16,rope=.07,hoop=.022,donut=.3}) do build(n,function(m) local p={};local R=.5-d/2;for i=0,12 do local a=-i/12*2*pi;p[i+1]={R+cos(a)*d/2,sin(a)*d/2} end;local P={};for i,q in ipairs(p) do P[i]={};for j=1,32 do local u=j/32*2*pi;P[i][j]=V(cos(u)*q[1],q[2],sin(u)*q[1]) end end;grid(m,P) end) end
build("dome",function(m) local p={};for i=0,8 do local a=pi/2*i/8;p[i+1]={.5*sin(a),cos(a)-.5} end;table.insert(p,{.44,-.56});table.insert(p,{.2,-.42});table.insert(p,{0,-.4});lathe(m,p,24) end)
build("pumpkin",function(m) local p={};for i=0,14 do local a=pi*i/14;p[i+1]={.5*sin(a)^.75,.5*cos(a)*(1-.25*(1-sin(a))^2)} end;lathe(m,p,45,{rib=9,dep=.16,pw=.8}) end)
build("cup",function(m) lathe(m,{{0,.5},{.5,.5},{.5,.5},{.36,-.5},{.36,-.5},{0,-.5}},40,{rib=20,dep=.09,pw=1}) end)
build("puff",function(m) ball(m,V(0,.05,0),.34,16);for i=0,6 do local a=i*2*pi/7;ball(m,V(cos(a)*.25,-.08+(i%2)*.09,sin(a)*.25),.24,12) end;ball(m,V(.08,.24,.05),.24,12) end)
build("cloud",function(m) ball(m,V(0,.05,0),.3,16);ball(m,V(.25,-.04,.03),.21,14);ball(m,V(-.26,-.02,-.02),.23,14);ball(m,V(.42,-.12,0),.12,12);ball(m,V(-.43,-.12,0),.13,12);ball(m,V(.08,-.08,.16),.19,12) end)
build("swirl",function(m) for i=0,5 do ball(m,V(cos(i*1.6)*.04*(6-i)/6,-.32+i*.135,sin(i*1.6)*.04),.42-.066*i,16,.42) end;spike(m,V(0,.3,0),V(.05,.5,0),.09,8) end)
build("star",function(m) extrude(m,star(5,.24),.22,.72) end);build("spark",function(m) extrude(m,star(4,.15),.3,.6) end);build("burst",function(m) extrude(m,star(12,.4),.2,.85) end)
build("gear",function(m) local t={};for i=0,39 do local a=i/40*2*pi;local r=(i%5<2.5) and .5 or .39;t[i+1]={cos(a)*r,sin(a)*r} end;extrude(m,t,.12,.93) end)
build("heart",function(m) local t={};for i=0,23 do local a=-i/24*2*pi+pi;t[i+1]={.5*sin(a)^3,(13*cos(a)-5*cos(2*a)-2*cos(3*a)-cos(4*a))/32+.05} end;local u={};for i=#t,1,-1 do table.insert(u,t[i]) end;extrude(m,t[1][1]*t[2][2]-t[2][1]*t[1][2]>0 and t or u,.25,.8) end)
build("moon",function(m) local o={};for i=0,16 do local a=.75+i/16*(2*pi-1.5);o[i+1]={cos(a)*.5,sin(a)*.5} end;local n=#o;for i=1,n-1 do local function q(k,z) local p=o[k];return V(p[1],p[2],z) end;local function r(k,z) local p=o[k];local t=(k-1)/(n-1);return V(p[1]*.62+.24,p[2]*(.98-.24*sin(t*pi)),z) end
    flat(m,q(i,.5),q(i+1,.5),r(i+1,.5));flat(m,q(i,.5),r(i+1,.5),r(i,.5));flat(m,q(i+1,-.5),q(i,-.5),r(i,-.5));flat(m,q(i+1,-.5),r(i,-.5),r(i+1,-.5));flat(m,q(i,-.5),q(i+1,-.5),q(i+1,.5));flat(m,q(i,-.5),q(i+1,.5),q(i,.5));flat(m,r(i,.5),r(i+1,.5),r(i+1,-.5));flat(m,r(i,.5),r(i+1,-.5),r(i,-.5)) end end)
build("leaf",function(m) local t={};for i=0,15 do local a=i/16*2*pi;local w=.24*abs(sin(a))^.8*(sin(a)<0 and -1 or 1);t[i+1]={w*(1-.35*cos(a)),.5*cos(a)} end;local u={};for i=#t,1,-1 do table.insert(u,t[i]) end;extrude(m,u,.4,.6) end)
build("crown",function(m) local P={};local function row(r,y,up) local a={};for j=1,72 do local u=(j-1)/72*2*pi;local w=1-abs(((u*6/(2*pi))%1)*2-1);local h=up and w^1.35*.62 or 0;local k=1+.16*(y+h+.5);a[j]=V(cos(u)*r*k,y+h,sin(u)*r*k) end;table.insert(P,a) end;row(.36,-.5);row(.36,-.12,true);row(.36,-.12,true);row(.43,-.12,true);row(.43,-.12,true);row(.43,-.5);row(.43,-.5);row(.36,-.5);grid(m,P) end)
build("ghost",function(m) local p={{0,.5}};for i=1,12 do local a=pi/2*i/12;p[i+1]={.47*sin(a)^.62,.02+.48*cos(a)^.72} end;for _,q in ipairs({{.475,-.1},{.482,-.22},{.492,-.33},{.5,-.42},{.47,-.45},{.36,-.37},{0,-.34}}) do table.insert(p,q) end;lathe(m,p,56,{sq=3.1,y=function(u,i,n) return i>=n-4 and i<n-1 and -.075*cos(u*8) or 0 end}) end)
build("coat",function(m) lathe(m,{{.40,.5},{.44,.5},{.47,.3},{.49,0},{.5,-.3},{.5,-.5},{.5,-.5},{.4,-.5}},48,{sq=3.1}) end)
build("hair",function(m) ball(m,V(0,-.08,.02),.41,18);local r=Random.new(11);for i=1,26 do local u=i*2.4;local e=.1+1.25*((i*.618)%1);local d=V(cos(u)*cos(e),sin(e)*.95,sin(u)*cos(e));if not (d.Z<-.55 and d.Y<.45) then spike(m,d*.24+V(0,-.06,0),d*(.6+.16*r:NextNumber())+V(.07,-.03,.05),.17,6) end end;for i=-2,2 do spike(m,V(i*.13,.12,-.3),V(i*.16+.05,-.12,-.47),.1,6) end end)
build("drip",function(m) local r=Random.new(5);for i=0,15 do local h=({.3,.55,.8,.45,1,.35,.65,.5})[i%8+1]*(.8+.2*r:NextNumber());rbox(m,.1,1,V(-.5+(i+.5)/16,.5-h/2,0),V(1/16+.002,h,1)) end end)
build("tuft",function(m) for i=0,4 do local a=i*2*pi/5;spike(m,V(cos(a)*.12,-.5,sin(a)*.12),V(cos(a)*.4,.2+.3*((i*3)%5)/5,sin(a)*.4),.1,5) end end)
build("fan",function(m) local t={};for i=0,20 do local a=-.35+i/20*(pi+.7);local r=.5*(1-.09*abs(sin(i*pi/2.5)));t[i+1]={cos(a)*r,sin(a)*r-.1} end;table.insert(t,{0,-.5});extrude(m,t,.3,.75) end)

-- stud textures ---------------------------------------------------------
local tex={}
local function paint(name,S,fn) local b=buffer.create(S*S*4);for y=0,S-1 do for x=0,S-1 do local v=fn(x,y);local o=(y*S+x)*4;local c=v>0 and 255 or 0;buffer.writeu8(b,o,c);buffer.writeu8(b,o+1,c);buffer.writeu8(b,o+2,c);buffer.writeu8(b,o+3,min(255,floor(abs(v)*255))) end end
    local im=A:CreateEditableImage({Size=Vector2.new(S,S)});im:WritePixelsBuffer(Vector2.zero,Vector2.new(S,S),b);tex[name]=select(2,A:CreateDataModelContentAsync(Content.fromObject(im)));im:Destroy() end
local function bevel(x,y,a,b,w,l,d) if x<a or y<a or x>b or y>b then return 0 end;if min(x-a,y-a)<w and min(x-a,y-a)<=min(b-x,b-y) then return l elseif min(b-x,b-y)<w then return -d end;return 0 end
paint("floor",256,function(x,y) local tx,ty=floor(x/128),floor(y/128);local base=(tx+ty)%2==0 and -.1 or 0;local v=bevel(x%64,y%64,18,46,3,.2,.13);return v~=0 and v or base end)
paint("lane",128,function(x,y) local v=bevel(x%64,y%64,16,48,4,.32,.16);return v end)
do local r=Random.new(9);local t={};for i=0,63 do t[i]=r:NextNumber()<.3 and -.17 or r:NextNumber()<.35 and .13 or r:NextNumber()*-.07 end
paint("wall",256,function(x,y) local v=bevel(x%32,y%32,9,23,2,.17,.13);return v~=0 and v or t[floor(y/32)*8+floor(x/32)] end) end
paint("stripe",64,function(x,y) return (x+y)%64<32 and -.0 or .92 end)
paint("plaid",64,function(x,y) local a=(x%32<14 and .3 or 0)+(y%32<14 and .3 or 0);return a end)
function K.tex(p,name,face,su,sv,col) local t=Instance.new("Texture");t.TextureContent=tex[name];t.Face=face;t.StudsPerTileU=su;t.StudsPerTileV=sv or su;if col then t.Color3=col end;t.Parent=p;return t end

local hex=Color3.fromHex;local shape={Block=Enum.PartType.Block,Ball=Enum.PartType.Ball,Cylinder=Enum.PartType.Cylinder}
function K.part(par,kind,size,cf,col,o)
    local p;if proto[kind] then p=proto[kind]:Clone() else p=Instance.new("Part");p.Shape=shape[kind];p.Anchored=true;p.CanCollide=false;p.CanTouch=false;p.CanQuery=false;p.CastShadow=false;p.TopSurface=Enum.SurfaceType.Smooth;p.BottomSurface=Enum.SurfaceType.Smooth;p.Material=Enum.Material.SmoothPlastic end
    p.Color=typeof(col)=="string" and hex(col) or col;p.Size=size;if o then for k,v in pairs(o) do p[k]=v end end;p.CFrame=cf;p.Parent=par;return p
end
K.NEON={Material=Enum.Material.Neon};K.GLASS={Material=Enum.Material.Glass,Transparency=.35};K.SHINE={Reflectance=.12};K.SHADE={CastShadow=true}
return K
