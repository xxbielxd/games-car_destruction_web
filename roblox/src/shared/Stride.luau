-- Opposite arm/leg swing, seated position and takeoff in radians.
return function(phase,speed,sitting,air)
    if sitting then return 1.48,1.48,0.67,0.67,0.04 end
    if air then return 0.36,-0.27,1.7,1.7,0 end
    local pace=math.clamp(speed/17,0,1)
    local step=math.sin(phase)*pace
    return step*0.78,-step*0.78,-step*0.72,step*0.72,-0.11*pace
end
