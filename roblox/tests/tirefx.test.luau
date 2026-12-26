local feedback = require("../src/shared/Feedback")
local drive = require("../src/shared/Drive")

for _,sign in {-1,1} do
    local function rate(v,slide,height)
        return feedback.dust(drive.sliding(v,sign*slide),sign*slide,height)
    end
    assert(rate(0,30,0)==0 and rate(-10,25,0)==0 and rate(90,9,0)==0)
    assert(rate(40,10,0)>0 and rate(40,10,0)<rate(80,30,0))
    assert(rate(90,50,0)<=32 and rate(90,50,0)==rate(90,100,0))
    assert(rate(80,30,0.6)==0 and rate(80,30,-0.6)==0)
    assert(rate(80,30,0.18)==rate(80,30,0))
end
assert(feedback.warning(60,200,nil,false)=="VIDA CRÍTICA   /   60 HP")
assert(feedback.warning(1,200,2,false) and feedback.warning(30,100,1,false))
assert(not feedback.warning(61,200,nil,false))
assert(not feedback.warning(0,200,1,false))
assert(not feedback.warning(50,200,0,false))
assert(not feedback.warning(50,200,1,true))
assert(not feedback.warning(31,100,2,false))
print("T08: lateral slip, wheel contact, dust cap and local warning OK")
