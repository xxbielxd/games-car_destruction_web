local feedback = require("../src/shared/Feedback")
local combat = require("../src/shared/Combat")
local probe = require("../src/server/CombatProbe")
assert(probe.allowed("Y") and probe.speed("Y") == 0)
assert(feedback.smoking(60,200) and not feedback.smoking(61,200) and not feedback.smoking(0,200))
for _=1,5 do
    local a,b = combat.car(),combat.car()
    assert(not feedback.eliminated(a))
    a.life,b.life = 10,10
    assert(combat.contact({},0,true,a,b,80,1,1).draw)
    assert(feedback.eliminated(a) and feedback.eliminated(b))
    assert(not feedback.eliminated(a) and not feedback.eliminated(b))
    assert(a.kills == 1 and b.kills == 1)
end
local count,amount,ttl = feedback.burst("hit",1,0)
assert(count > 0 and amount <= 0.13 and ttl <= 1)
assert(feedback.burst("hit",0.1,0)==0)
local sparks,far = feedback.burst("wreck",1,45)
assert(sparks > count and far == 0)
for i=1,sparks do
    local x,y,z,lifetime = feedback.spark(i)
    assert(x*x+z*z <= 24.01^2 and y > 10 and lifetime <= 0.4)
    assert(0.65+y*0.15-48*0.15^2 > 1.2)
end
assert(feedback.scrub(false,35,0)==0 and feedback.scrub(true,32,0)==1)
assert(feedback.scrub(true,-32,0)==1 and feedback.scrub(false,0,1)>0)
for _, hz in {30,60,120} do
    for i=0,hz do
        local x,y = feedback.vibration(i/hz,amount)
        assert(math.abs(x) <= amount and math.abs(y) <= amount)
        if i/hz >= 0.32 then assert(x==0 and y==0) end
    end
end
local result
for kills=0,2 do
    local session = {car={SetAttribute=function(_,_,text) result=text end},
        effectsTest={start=0,launched=true},player={stats={life=190,kills=kills}},
        bots={{stats={destroyed=true}},{stats={life=200}}}}
    probe.effects(session,4.3)
    assert((result=="T15 OK") == (kills==1) and not session.effectsTest)
end
print("T15: one burst per car, smoke, sound, falloff, damping and kill count OK")
