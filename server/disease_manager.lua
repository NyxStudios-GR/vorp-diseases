DiseaseManager={Cache={},Sources={}}
local function index(rows) local t={} for _,r in ipairs(rows) do t[r.disease_id]=r end return t end
function DiseaseManager.Load(source)
  local c=VorpAdapter.GetCharacter(source); if not c then return false end
  local old=DiseaseManager.Sources[source]; if old and old~=c.id then DiseaseManager.Cache[old]=nil end
  DiseaseManager.Cache[c.id]=index(Persistence.Load(c.id)); DiseaseManager.Sources[source]=c.id
  DiseaseManager.Process(source,c.id); DiseaseManager.Sync(source); return true
end
function DiseaseManager.GetBySource(source) local c=VorpAdapter.GetCharacter(source); if not c then return nil,nil end return DiseaseManager.Cache[c.id],c end
function DiseaseManager.Contract(source,diseaseId,context)
  local d=Config.Diseases[diseaseId]; local cache,c=DiseaseManager.GetBySource(source); if not d or not c then return false,'invalid' end
  if cache and cache[diseaseId] and not cache[diseaseId].recovered then return false,'exists' end
  local now=VDUtils.Now(); local inc=math.random(d.incubation.minHours,d.incubation.maxHours)*3600
  local terminal=d.terminal==true or (d.stages[4] and d.stages[4].terminal==true)
  local deadline=terminal and Config.TerminalDeath.Enabled and (now+((d.terminalDays or Config.TerminalDeath.DefaultRealDays)*86400)) or nil
  Persistence.Insert(c.id,diseaseId,{infected_at=now,incubation_ends_at=now+inc,terminal=terminal,death_deadline=deadline,metadata=context or {}})
  DiseaseManager.Cache[c.id]=index(Persistence.Load(c.id)); Persistence.Log(c.id,nil,'contracted',diseaseId,context)
  TriggerEvent('vorp_diseases:server:diseaseContracted',source,c.id,diseaseId,context); DiseaseManager.Sync(source); return true
end
function DiseaseManager.Remove(source,diseaseId,actor,reason)
  local cache,c=DiseaseManager.GetBySource(source); local r=cache and cache[diseaseId]; if not r then return false end
  r.recovered=true; r.last_processed_at=VDUtils.Now(); Persistence.Save(r); cache[diseaseId]=nil
  Persistence.Log(c.id,actor,'removed',diseaseId,{reason=reason}); TriggerEvent('vorp_diseases:server:diseaseRecovered',source,c.id,diseaseId); DiseaseManager.Sync(source); return true
end
function DiseaseManager.Process(source,charId)
  local cache=DiseaseManager.Cache[charId]; if not cache then return end local now=VDUtils.Now(); local recovered={}
  for id,r in pairs(cache) do
    local d=Config.Diseases[id]; if d and not r.medically_dead then
      if r.death_deadline and now>=tonumber(r.death_deadline) then Mortality.Expire(source,r,d) else
        local changed=false
        if r.current_stage==0 and now>=tonumber(r.incubation_ends_at) then r.current_stage=1;r.stage_started_at=r.incubation_ends_at;changed=true end
        while r.current_stage>0 and r.current_stage<4 do
          local stage=d.stages[r.current_stage]; local reduction=(d.treatment and d.treatment.progressionReduction or 0)*math.min(1,tonumber(r.treatment_progress) or 0)
          local duration=VDUtils.Hours(stage.durationHours)*(1+reduction)
          if now < tonumber(r.stage_started_at)+duration then break end
          r.stage_started_at=tonumber(r.stage_started_at)+duration; r.current_stage=r.current_stage+1; changed=true
          TriggerEvent('vorp_diseases:server:diseaseProgressed',source,charId,id,r.current_stage)
        end
        local final=d.stages[4]
        if r.current_stage==4 and final and final.durationHours and final.durationHours>0 and not r.terminal and now>=tonumber(r.stage_started_at)+VDUtils.Hours(final.durationHours) then
          r.recovered=true;r.last_processed_at=now;Persistence.Save(r);Persistence.Log(charId,nil,'natural_recovery',id,{});recovered[#recovered+1]=id;TriggerEvent('vorp_diseases:server:diseaseRecovered',source,charId,id)
        end
        local contagious=d.infectious and r.current_stage>=(d.transmission.proximity and d.transmission.proximity.contagiousFromStage or 1)
        if r.contagious~=(contagious and 1) and r.contagious~=contagious then r.contagious=contagious;changed=true end
        r.last_processed_at=now; if changed then Persistence.Save(r) end
      end
    end
  end
  for _,id in ipairs(recovered) do cache[id]=nil end
end
function DiseaseManager.ClientData(charId)
  local out={} for id,r in pairs(DiseaseManager.Cache[charId] or {}) do local d=Config.Diseases[id]; if d and not r.recovered then out[#out+1]={id=id,label=r.diagnosed==1 and d.label or nil,stage=tonumber(r.current_stage),symptoms=(d.stages[tonumber(r.current_stage)] or {}).symptoms or {},deathPending=r.death_pending==1,dead=r.medically_dead==1} end end return out
end
function DiseaseManager.Sync(source) local id=DiseaseManager.Sources[source]; if id then TriggerClientEvent('vorp_diseases:client:sync',source,DiseaseManager.ClientData(id)) end end
