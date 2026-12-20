local c=dofile("src/shared/Contract.lua")
local seen={}
for i=0,15 do
    local spec=c.roll(i)
    local key=spec.objective..spec.target..spec.hazard..spec.modifier
    assert(not seen[key])
    seen[key]=true
    local r=c.begin(spec,0)
    assert(c.step(r,1,"extract",true)=="search")
    assert(c.step(r,2,"catch",false)=="search")
    assert(c.step(r,3,"catch",true)=="returning")
    assert(c.step(r,4,"extract",false)=="returning")
    assert(c.step(r,5,"extract",true)=="won")
    assert(c.step(r,100,"tick")=="won")
    r=c.begin(spec,0)
    assert(c.step(r,r.deadline,"catch",true)=="lost")
    assert(c.step(r,100,"extract",true)=="lost")
end
assert(not pcall(c.begin,{},0))
print("All 16 contract configurations passed")
