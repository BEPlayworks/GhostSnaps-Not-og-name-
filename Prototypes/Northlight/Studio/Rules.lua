-- Test-place rules. Only the server calls commit, and only after validating a photo.
local R = {}
R.range={85,132,204,256,321,396,488,590}
R.zoom={2,3,4,5,6,7,8,9}
R.unlock={0,3,8,16,25,36,50,66} -- compressed for the playtest
R.prints={"Classic","Foil","Prism","Aurora"}
R.audio={Afterglow=0,Shutter=0,Rush=0,Develop=0} -- replace only with permitted Roblox audio IDs
function R.level(n)
    local rank=1
    for i,required in ipairs(R.unlock) do if n>=required then rank=i end end
    return rank
end
function R.xyz(row,i,t)
    local x=row[2]+row[6]*math.sin(1.20*t+(i-1)*2.37)
    local y=row[3]+.75*math.cos(2.6*t+i-1)
    return x,y,row[4]
end
function R.xyzDist(x,y,d)
    return math.sqrt(x*x+(y-19)^2+d*d)
end
function R.finish(roll)
    if roll<=1 then return 4 elseif roll<=7 then return 3 elseif roll<=25 then return 2 end
    return 1
end
function R.commit(total,randomInt)
    local lucky=total%4==3
    local grade=1
    for _=1,lucky and 10 or 1 do grade=math.max(grade,R.finish(randomInt(1,100))) end
    local n=total+1
    return {n=n,tier=R.level(n),charge=n%4,lucky=lucky,finish=R.prints[grade],grade=grade,up=R.level(total)~=R.level(n)}
end
return R
