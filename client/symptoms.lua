VDSymptoms={Diseases={}}
RegisterNetEvent('vorp_diseases:client:sync',function(data) VDSymptoms.Diseases=type(data)=='table' and data or {} end)
CreateThread(function() while true do Wait(30000+math.random(0,20000)) for _,d in ipairs(VDSymptoms.Diseases) do if d.dead or d.deathPending then DisableControlAction(0,0x8FFC75D6,true) end VDEffects.Tick(d) end end end)
