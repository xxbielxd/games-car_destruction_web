local round = require("../src/shared/Round")
local combat = require("../src/shared/Combat")
for _,hz in {30,60,120} do
    local r = round.new(5)
    local count = {}
    for frame = 0,183*hz do
        local now = 5 + frame/hz
        local phase,s = round.clock(r,now)
        if frame < 3*hz then
            assert(phase == "countdown" and s == 3-math.floor(frame/hz))
            assert(not round.recover(r,now,200))
        else
            assert(phase == "live" and s == 183-math.floor(frame/hz))
            assert(round.recover(r,now,200) == (frame < 183*hz))
        end
        assert(not round.recover(r,now,0))
        count[phase] = (count[phase] or 0)+1
    end
    assert(count.live == 180*hz+1 and count.countdown == 3*hz)
    r.returnAt = 188+round.results
    assert(r.returnAt == 196)
    for frame=0,8*hz-1 do
        local phase,s = round.clock(r,188+frame/hz)
        assert(phase == "result" and s == 8-math.floor(frame/hz))
        assert(not round.recover(r,188+frame/hz,200))
    end
    assert(round.clock(r,196) == "reset" and round.clock(r,251) == "reset")
end
assert(round.time(180)=="03:00" and round.time(119)=="01:59" and round.time(0)=="00:00")
assert(round.recover(nil,0,1) and not round.recover(nil,0,0))

local p,b,r = combat.car(),combat.car(),combat.car()
local all = {p,b,r}
local function expect(expired,index,how)
    local winner,reason = round.decide(all,expired)
    assert(index == winner and reason == how)
end
expect(false,nil,nil)
expect(true,0,"tie")
r.kills,b.kills = 1,1
expect(true,0,"tie")
b.kills = 2
expect(true,2,"kills")
b.life = 199
expect(true,3,"kills")
r.life = 180
expect(true,1,"life")
assert(table.concat(round.standings(all),",") == "1,2,3")
-- A forfeit can leave the winner with less life or a higher slot number.
assert(table.concat(round.standings({p,b},2),",") == "2,1")
assert(table.concat(round.standings({p,p},2),",") == "2,1")
assert(table.concat(round.standings({p,p},0),",") == "1,2")
p.life = 0
expect(false,nil,nil) -- spectator, bots still racing
expect(true,2,"life")
r.life = 0
expect(false,2,"survivor")
p.life,b.life = 10,10
local hit = combat.contact({},5,true,p,b,80,1,1)
assert(hit.draw and b.kills > p.kills)
expect(false,0,"none")
expect(true,0,"none")
p.life = 1
expect(false,1,"survivor")
assert(round.decide({r,p},true) == 2)
assert(round.decide({},false) == 0)
local probe = require("../src/server/CombatProbe")
for _,key in {"fragileBots","fragilePlayer","timer"} do
    assert(probe.isRound(key) and not probe.allowed(key))
    local session = {player={stats=combat.car()},bots={{stats=combat.car()},{stats=combat.car()}},round=round.new(0)}
    probe.round(session,key)
    assert(session.player.stats.life == (if key == "fragilePlayer" then 1 else 200))
    for _,bot in session.bots do
        assert(bot.stats.life == (if key == "fragileBots" then 1 else 200))
    end
    assert((session.round.idleBots == true) == (key == "timer") and session.round.deadline == 183)
end
assert(not probe.isRound("Y") and not probe.isRound("start"))
local feedback = require("../src/shared/Feedback")
local function part(n)
    return {Transparency=n,IsA=function(_,name) return name == "BasePart" end}
end
local lamp,glass,roof = part(0),part(0.4),part(1)
local data = {}
local body = {GetDescendants=function() return {lamp,glass,roof,{IsA=function() return false end}} end}
for i=1,5 do
    feedback.hideWreck(body,data,0)
    feedback.hideWreck(body,data,0)
    assert(lamp.Transparency == 1 and glass.Transparency == 1)
    feedback.hideWreck(body,data,200)
    assert(lamp.Transparency == 0 and glass.Transparency == 0.4 and roof.Transparency == 1 and data.hidden == nil)
end
-- T06: the club removes ArenaCar before publishing the next Life.
-- Both the lobby and the next observer must inherit a visible shell.
for i=1,3 do
    feedback.hideWreck(body,data,0)
    feedback.restoreShell(data)
    feedback.restoreShell(data)
    assert(not data.hidden and lamp.Transparency==0 and glass.Transparency==0.4)
    data={}
    feedback.hideWreck(body,data,200)
    assert(lamp.Transparency==0 and glass.Transparency==0.4 and roof.Transparency==1)
end
print("T05/T06: countdown, recovery, results, spectator and shell after tag removal OK")
