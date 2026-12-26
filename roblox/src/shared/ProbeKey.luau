-- Shift+P also switches Studio's free camera, hiding the cockpit.
local shifted = {E="fragilePlayer",Y="fragileBots",V="timer",H="localH",F="botF",G="deckF",B="island",Q="pinIsland"}
local slow = {J=true,K=true,L=true,X=true,Z=true}
return function(key,shift)
    if not shift then return if key=="Q" then "duel" else key end
    return shifted[key] or (if slow[key] then "slow"..key else nil)
end
