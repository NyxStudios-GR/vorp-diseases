RegisterNetEvent('vorp_diseases:client:requestNearest',function()
  local me=PlayerPedId();local pos=GetEntityCoords(me);local best,dist=nil,Config.Doctor.ExamineDistance
  for _,p in ipairs(GetActivePlayers()) do if p~=PlayerId() then local d=#(pos-GetEntityCoords(GetPlayerPed(p)));if d<dist then best=GetPlayerServerId(p);dist=d end end end
  if best then TriggerServerEvent('vorp_diseases:server:examineNearest',best) else VDNotify.Show(VDUtils.L('no_patient')) end
end)
RegisterNetEvent('vorp_diseases:client:examination',function(report)
  if #report==0 then return VDNotify.Show('No significant findings.') end for _,r in ipairs(report) do local signs={} for k,v in pairs(r.symptoms or {}) do if v then signs[#signs+1]=k end end VDNotify.Show(('%s | Stage: %s | Signs: %s'):format(r.possible,r.stage,table.concat(signs,', '))) end
end)
