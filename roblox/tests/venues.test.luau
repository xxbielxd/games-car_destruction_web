local h=require("../src/shared/Harbor")
local function free() return true end
assert(#h.entries==#h.destinations)
assert(not h.approach(0,free) and not h.approach(10,free) and not h.approach(2.5,free))
assert(not h.approach("2",free) and not h.approach(nil,free))
for site,v in h.entries do
    local x,z,dir=h.approach(site,free)
    assert(x==v.x and z==v.z and h.district(x,z)==site)
    assert(h.route(site,x,z,0,dir)==0)
    local seen,n={},0
    local function busy(a,b)
        n+=1
        assert(h.inBounds(a,b) and h.district(a,b)==site and not seen[a.."/"..b])
        seen[a.."/"..b]=true
        return false
    end
    assert(not h.approach(site,busy) and n==15)
    local a,b=h.approach(site,function(px,pz) return pz~=z and px~=x end)
    assert(math.abs(a-x)==5 and b==z-dir*6)
    if v.action then
        local address=h.destinations[site]
        assert(h.near(x,3,z,address[2],address[3]+4))
    end
end
assert(h.entries[2].action=="Solo" and h.entries[3].action=="Public" and h.entries[6].action=="Host")
assert(h.entries[7].south)
for site,terminal in {[1]={h.bays[1],1.31,-188},[4]={-160,7,-55},[7]={-220,2,198},[9]={220,1.7,228}} do
    local x,z,dir=h.approach(site,free)
    assert((terminal[1]-x)^2+(terminal[2]-3)^2+(terminal[3]-z)^2<=10^2)
    assert((terminal[3]-z)*dir>0)
end
for k,point in {{0,10},{-10,10},{-10,0},{-10,-10},{0,-10},{10,-10},{10,0},{10,10}} do
    local _,arrow=h.route(5,point[1],24+point[2],0,-1)
    assert(k==arrow)
end
local distance,arrow=h.route(5,3,20,0,1)
assert(distance==5 and arrow==2)
print("T20: nine entrances, obstructed arrivals, terminal reach and eight directions OK")
