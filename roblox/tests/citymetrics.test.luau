local metrics=require("../src/client/CityMetrics")
local a=metrics.new("ORLA",{total=480,heap=5.4,objects=7200},true)
for _,dt in {0,-1,0/0,math.huge} do metrics.sample(a,dt,900,false,false) end
assert(metrics.summary(a,{total=500})==nil)
for i=1,20 do metrics.sample(a,if i==1 then 0.06 else 0.02,if i==6 then 96 else 35,i>2,i<8 or i>14) end
local result=metrics.summary(a,{total=485,heap=5.1,objects=7201})
for _,item in {"ORLA","0.44 s","20 quadros","45.5 FPS","p95 20.0 ms","pior 60.0 ms",
    "480.0 -> 485.0 MB","5.4 -> 5.1 MB","7200 -> 7201","96.0 studs/s","sem piso 2","C 2"} do
    assert(result:find(item,1,true),item)
end
local b=metrics.new("EMBARQUE",nil,false)
assert(metrics.usage({heap=1},{heap=2}):find("Luau 1.0 -> 2.0 MB",1,true))
metrics.sample(b,1/60,0,true,false)
local one=metrics.summary(b,nil)
assert(one:find("60.0 FPS",1,true) and one:find("indisponível",1,true) and one:find("sem piso 0",1,true))
print("T19: frame time percentile, slow frame, speed, support, camera switches and optional memory OK")
