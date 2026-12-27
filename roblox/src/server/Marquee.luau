-- Read the live roster without ever treating the spectators' mirrors as drivers.
local M={}
local teams={"LARANJA","AZUL","VERMELHO"}

function M.result(winner)
    if winner==0 then return "EMPATE" end
    if teams[winner] then return "VITÓRIA  /  "..teams[winner] end
end

function M.read(roster,public,checking,last,timeText)
    local out={phase="free",state="LIVRE",title="CINE  07",watch=false,
        detail=last and "ÚLTIMA RODADA    •    "..last or "PRÓXIMA SESSÃO    /    PÁTIO 07",
        viewers=0,pilots=0,life={}}
    for _,d in roster do
        if d.slot==0 then out.viewers+=1 else out.pilots+=1 end
    end
    local lead=roster[1]
    if not lead then
        if checking then
            out.phase,out.state="check","RESERVADO"
            out.title,out.detail="DUELO  1 × 1","CONFIRMANDO OS PILOTOS"
        elseif public>0 then
            out.title="FALTA UM RIVAL"
            out.detail="ENTRE NA FILA    /    DUELO  1 × 1"
        else
            out.hint="Sem transmissão. 1 para treinar ou 2 para duelar."
        end
        return out
    end
    local car=lead.car
    local phase,seconds=car:GetAttribute("Phase"),car:GetAttribute("Seconds") or 0
    local duel=car:GetAttribute("Versus")
    local mode=if duel then "DUELO  1 × 1" else "SOLO  +  2 BOTS"
    out.phase,out.state=phase or "grid","NA LARGADA"
    out.title,out.detail=mode,"PREPARANDO A PISTA"
    if phase=="countdown" then
        out.detail="LARGADA EM  "..seconds
    elseif phase=="result" then
        out.state="RESULTADO"
        out.title=M.result(car:GetAttribute("Winner")) or "FIM DE RODADA"
        out.detail="VOLTANDO AO CAIS EM  "..seconds.." s"
    elseif phase=="live" then
        out.state,out.watch="AO VIVO",true
        out.title=mode.."     /     "..timeText(seconds)
        out.detail=out.pilots..(if out.pilots==1 then " PILOTO" else " PILOTOS")
            .."     •     "..out.viewers..(if out.viewers==1 then " ESPECTADOR" else " ESPECTADORES")
        for i=1,if duel then 2 else 3 do
            local field=if i==1 and not duel then "Life" else ({"OrangeLife","BlueLife","RedLife"})[i]
            out.life[i]={name=teams[i],value=car:GetAttribute(field) or 0}
        end
    end
    return out
end

return M
