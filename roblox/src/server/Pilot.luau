-- A self-contained six-part driver. No downloaded mesh, outfit or animation required.
local at,v,rgb=CFrame.new,Vector3.new,Color3.fromRGB
local ink,white,glass=rgb(19,28,40),rgb(243,239,218),rgb(35,80,98)
local paints={rgb(255,90,26),rgb(19,195,175),rgb(255,173,35),rgb(61,134,249)}

return function(player,spawn)
    local model=Instance.new("Model")
    model.Name=player.Name
    local paint=paints[player.UserId%#paints+1]
    local function part(name,size,frame,color)
        local p=Instance.new("Part")
        p.Name,p.Size,p.CFrame,p.Color=name,size,frame,color
        p.CollisionGroup="CaisPilot"
        p.CanCollide,p.Parent=false,model
        return p
    end
    local function detail(parent,size,offset,color)
        local p=part("Trim",size,parent.CFrame*offset,color)
        p.Massless,p.CanQuery,p.CanTouch=true,false,false
        local w=Instance.new("WeldConstraint")
        w.Part0,w.Part1,w.Parent=parent,p,p
        return p
    end
    local function attach(parent,name,limb,c0,c1)
        local joint=Instance.new("Motor6D")
        joint.Name,joint.Part0,joint.Part1=name,parent,limb
        joint.C0,joint.C1,joint.Parent=c0,c1,parent
    end
    local root=part("HumanoidRootPart",v(2,2,1),spawn,ink)
    root.Transparency,root.RootPriority=1,127
    local torso=part("Torso",v(2,2,1),spawn,ink)
    torso.CanCollide=true
    attach(root,"RootJoint",torso,at(),at())
    detail(torso,v(2.04,0.57,1.05),at(0,0.67,0),paint)
    detail(torso,v(2.04,0.13,1.05),at(0,0.31,0),white)
    detail(torso,v(2.05,0.2,1.06),at(0,-0.75,0),paint)
    for i=1,3 do
        detail(torso,v(0.19,0.57,0.04),at((i-2)*0.31,-0.17,0.52)*CFrame.Angles(0,0,-0.28),if i==3 then paint else white)
    end
    local head=part("Head",v(1.58,1.43,1.49),spawn*at(0,1.75,0),white)
    attach(torso,"Neck",head,at(0,1,0),at(0,-0.75,0))
    detail(head,v(1.66,0.63,1.56),at(0,0.01,0),ink)
    detail(head,v(1.56,0.47,0.16),at(0,0.01,-0.8),glass)
    detail(head,v(1.32,0.06,0.03),at(0,0.15,-0.89),rgb(133,214,213))
    detail(head,v(1.44,0.17,1.38),at(0,0.74,0),white)
    detail(head,v(0.5,0.87,1.56),at(0,0.42,0),paint)
    detail(head,v(1.51,0.2,1.68),at(0,-0.48,0),paint)
    for _,s in {-1,1} do
        local side=if s==1 then "Right" else "Left"
        local arm=part(side.." Arm",v(0.92,2,1),spawn*at(s*1.5,0,0),paint)
        local leg=part(side.." Leg",v(0.97,2,1),spawn*at(s*0.5,-2,0),ink)
        attach(torso,side.." Shoulder",arm,at(s*1.5,0.8,0),at(0,0.8,0))
        attach(torso,side.." Hip",leg,at(s*0.5,-1,0),at(0,1,0))
        detail(arm,v(0.97,0.16,1.05),at(0,0.38,0),white)
        detail(arm,v(0.97,0.62,1.05),at(0,-0.67,0),ink)
        detail(leg,v(0.99,0.43,1.22),at(0,-0.78,-0.08),paint)
        detail(leg,v(0.1,1.32,0.22),at(s*0.49,0.16,0),white)
    end
    local hum=Instance.new("Humanoid")
    hum.RigType,hum.WalkSpeed=Enum.HumanoidRigType.R6,20
    hum.DisplayName,hum.NameDisplayDistance=player.DisplayName,55
    hum.HealthDisplayType=Enum.HumanoidHealthDisplayType.AlwaysOff
    hum.Parent=model
    model.PrimaryPart=root
    model:AddTag("CaisPilot")
    if player.Character then player.Character:Destroy() end
    model.Parent=workspace
    player.Character=model
end
