local function target(arg) local n=tonumber(arg); return n and GetPlayerName(n) and n or nil end
local function admin(src) if VorpAdapter.HasAce(src) then return true end VorpAdapter.Notify(src,VDUtils.L('no_permission'));return false end
RegisterCommand('health',function(src) if src>0 then TriggerClientEvent('vorp_diseases:client:health',src) end end,false)
RegisterCommand('examine',function(src,args)
  local ok,doc=VorpAdapter.IsDoctor(src); if not ok then return VorpAdapter.Notify(src,VDUtils.L('no_permission')) end local t=target(args[1]); if not t then return TriggerClientEvent('vorp_diseases:client:requestNearest',src) end
  local a,b=GetEntityCoords(GetPlayerPed(src)),GetEntityCoords(GetPlayerPed(t)); if #(a-b)>Config.Doctor.ExamineDistance then return VorpAdapter.Notify(src,VDUtils.L('no_patient')) end
  local cache=DiseaseManager.GetBySource(t); local report={}
  for id,r in pairs(cache or {}) do local d=Config.Diseases[id]; local accuracy=math.min(.95,Config.Doctor.BaseAccuracy+doc.grade*Config.Doctor.GradeBonus+r.current_stage*.1); local reveal=VDUtils.Roll(accuracy); if reveal then r.diagnosed=true;Persistence.Save(r);TriggerEvent('vorp_diseases:server:diseaseDiagnosed',t,(VorpAdapter.GetCharacter(t) or {}).id,id,src) end report[#report+1]={possible=reveal and d.label or 'Undetermined illness',stage=r.current_stage,symptoms=(d.stages[r.current_stage] or {}).symptoms or {}} end
  TriggerClientEvent('vorp_diseases:client:examination',src,report)
end,false)
RegisterNetEvent('vorp_diseases:server:examineNearest',function(t)
  local src=source; t=tonumber(t); local ok,doc=VorpAdapter.IsDoctor(src); if not ok or not t or not GetPlayerName(t) then return end
  local a,b=GetEntityCoords(GetPlayerPed(src)),GetEntityCoords(GetPlayerPed(t)); if #(a-b)>Config.Doctor.ExamineDistance then return end
  local cache=DiseaseManager.GetBySource(t); local report={}
  for id,r in pairs(cache or {}) do local d=Config.Diseases[id];local accuracy=math.min(.95,Config.Doctor.BaseAccuracy+doc.grade*Config.Doctor.GradeBonus+r.current_stage*.1);local reveal=VDUtils.Roll(accuracy);if reveal then r.diagnosed=true;Persistence.Save(r) end;report[#report+1]={possible=reveal and d.label or 'Undetermined illness',stage=r.current_stage,symptoms=(d.stages[r.current_stage] or {}).symptoms or {}} end
  TriggerClientEvent('vorp_diseases:client:examination',src,report)
end)
RegisterCommand('disease',function(src,args)
  if not admin(src) then return end local action=args[1]; if not action then return VorpAdapter.Notify(src,VDUtils.L('admin_help')) end
  local t=target(args[2]); local id=args[3]; local actor=src>0 and (VorpAdapter.GetCharacter(src) or {}).id or nil
  if action=='give' and t and Config.Diseases[id] then DiseaseManager.Contract(t,id,{admin=actor})
  elseif action=='remove' or action=='cure' then if t then DiseaseManager.Remove(t,id,actor,action) end
  elseif action=='list' and t then local cache=DiseaseManager.GetBySource(t); print(('[vorp_diseases] %s'):format(VDUtils.SafeJson(cache)))
  elseif action=='stage' and t and Config.Diseases[id] then local cache=DiseaseManager.GetBySource(t); local r=cache and cache[id]; local stage=tonumber(args[4]); if r and stage and stage>=0 and stage<=4 then r.current_stage=stage;r.stage_started_at=VDUtils.Now();Persistence.Save(r);DiseaseManager.Sync(t) end
  elseif action=='deadline' and t then local cache=DiseaseManager.GetBySource(t); for did,r in pairs(cache or {}) do if r.death_deadline then VorpAdapter.Notify(src,('%s: %s UTC'):format(did,os.date('!%Y-%m-%d %H:%M:%S',r.death_deadline))) end end
  elseif action=='postpone' and t then Mortality.Postpone(t,tonumber(args[3]) or 0,actor)
  elseif action=='finalizeDeath' and t then local cache=DiseaseManager.GetBySource(t); for did,r in pairs(cache or {}) do if r.death_pending==1 or r.death_pending==true then Mortality.Finalize(t,r,Config.Diseases[did],actor);break end end
  elseif action=='debug' then Config.Debug=not Config.Debug;print('[vorp_diseases] debug='..tostring(Config.Debug))
  elseif action=='test' and Config.Debug and t then local op=args[3]; if op=='infect' then DiseaseManager.Contract(t,args[4],{test=true}) elseif op=='advance' then local cache=DiseaseManager.GetBySource(t);for _,r in pairs(cache or {}) do r.stage_started_at=0;r.incubation_ends_at=0;Persistence.Save(r) end DiseaseManager.Process(t,(VorpAdapter.GetCharacter(t) or {}).id) elseif op=='deadline' then local cache=DiseaseManager.GetBySource(t);for _,r in pairs(cache or {}) do if r.death_deadline then r.death_deadline=VDUtils.Now()+(tonumber(args[4]) or 60);Persistence.Save(r) end end end
  else VorpAdapter.Notify(src,VDUtils.L('admin_help')) end
end,false)
