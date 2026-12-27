local m=require("../src/server/Marquee")
local clock=require("../src/shared/Round").time
local function read(roster) return m.read(roster,0,false,nil,clock) end
assert(read({}).phase=="free" and read({}).hint:find("Sem transmissão"))
assert(not m.read({},1,false,nil,clock).hint)
assert(m.read({},1,false,nil,clock).title=="FALTA UM RIVAL")
assert(m.read({},2,true,nil,clock).phase=="check")
local car={Life=181,BlueLife=192,RedLife=0}
function car:GetAttribute(k) return self[k] end
local solo={{car=car}}
assert(read(solo).phase=="grid" and not read(solo).watch)
car.Phase,car.Seconds="countdown",3
assert(not read(solo).watch and read(solo).detail=="LARGADA EM  3")
car.Phase,car.Seconds="live",91
table.insert(solo,{slot=0})
local show=read(solo)
assert(show.watch and show.pilots==1 and show.viewers==1 and show.title:find("01:31"))
assert(show.detail:find("1 PILOTO ") and show.detail:find("1 ESPECTADOR$"))
assert(#show.life==3 and show.life[1].value==181 and show.life[3].value==0)
car.Versus,car.OrangeLife=true,94
local pair={{slot=1,car=car},{slot=2},{slot=0},{slot=0}}
show=read(pair)
assert(show.pilots==2 and show.viewers==2 and #show.life==2 and show.life[1].value==94)
assert(show.detail:find("2 PILOTOS") and show.detail:find("2 ESPECTADORES"))
car.Phase,car.Winner="result",2
show=read(pair)
assert(not show.watch and show.title:find("AZUL") and #show.life==0)
assert(m.read({},0,false,show.title,clock).detail:find("AZUL"))
assert(m.result(3):find("VERMELHO") and m.result(0)=="EMPATE" and not m.result(nil))
print("T20: live score, countdown, queue, pilots, spectators and last result OK")
