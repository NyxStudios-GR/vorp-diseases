Infection={Rate={}}
function Infection.Expose(source,diseaseId,kind,intensity,context)
  local d=Config.Diseases[diseaseId]; local cache,c=DiseaseManager.GetBySource(source); intensity=VDUtils.Clamp(tonumber(intensity) or 1,0,10)
  if not d or not c or (cache and cache[diseaseId]) then return false,'invalid' end
  local tr=d.transmission[kind]; if not tr or not tr.enabled then return false,'unsupported' end
  local chance=(tr.infectionChance or 0)*intensity*Config.Infection.GlobalMultiplier
  local resistance=MySQL.single.await('SELECT multiplier,expires_at FROM character_disease_resistance WHERE character_id=? AND disease_id=?',{c.id,diseaseId})
  if resistance and (not resistance.expires_at or tonumber(resistance.expires_at)>VDUtils.Now()) then chance=chance*tonumber(resistance.multiplier) end
  if kind=='proximity' then
    local seconds=(context and tonumber(context.seconds)) or Config.Infection.ProximityCheckSeconds
    local delta=seconds/math.max(tr.requiredExposureSeconds or 600,1); local exp=Persistence.Exposure(c.id,diseaseId,delta)
    if tonumber(exp.exposure)<1 or VDUtils.Now()-tonumber(exp.last_roll_at)<Config.Infection.ExposureCooldownSeconds then return false,'accumulating' end
    chance=chance*tonumber(exp.exposure); Persistence.ResetExposure(c.id,diseaseId)
  end
  if VDUtils.Roll(chance) then return DiseaseManager.Contract(source,diseaseId,{type=kind,source=context and context.source,detail=context}) end
  return false,'not_infected'
end
function Infection.Wound(source,woundType,severity) severity=VDUtils.Clamp(tonumber(severity) or 1,0,5) local results={} for id,d in pairs(Config.Diseases) do if d.transmission.wound and d.transmission.wound.enabled then results[id]={Infection.Expose(source,id,'wound',severity,{woundType=woundType})} end end return results end
function Infection.Food(source,item,quality) local intensity=VDUtils.Clamp((100-(tonumber(quality) or 100))/25,0,4) local r={} if intensity<=0 then return r end for id,d in pairs(Config.Diseases) do if d.transmission.food and d.transmission.food.enabled then r[id]={Infection.Expose(source,id,'food',intensity,{item=item,quality=quality})} end end return r end
function Infection.AnimalBite(source,animal,severity) local r={} for id,d in pairs(Config.Diseases) do if d.transmission.animalBite and d.transmission.animalBite.enabled then r[id]={Infection.Expose(source,id,'animalBite',severity,{animal=animal})} end end return r end
RegisterNetEvent('vorp_diseases:server:proximityReport',function(targets)
  local src=source; local now=VDUtils.Now(); if Infection.Rate[src] and now-Infection.Rate[src]<Config.Infection.ReportRateLimitSeconds then return end Infection.Rate[src]=now
  if type(targets)~='table' or #targets>Config.Infection.MaxPairsPerReport then return end
  local reporterPed=GetPlayerPed(src); if reporterPed<=0 then return end
  for _,target in ipairs(targets) do target=tonumber(target); if target and target~=src and GetPlayerPed(target)>0 then
    local a,b=GetEntityCoords(reporterPed),GetEntityCoords(GetPlayerPed(target)); local dist=#(a-b)
    local cache=DiseaseManager.GetBySource(target)
    for id,r in pairs(cache or {}) do local d=Config.Diseases[id]; local tr=d and d.transmission.proximity
      if tr and tr.enabled and (r.contagious==1 or r.contagious==true) and dist<=tr.radius then Infection.Expose(src,id,'proximity',1,{source=target,seconds=Config.Infection.ProximityCheckSeconds}) end
    end
  end end
end)
