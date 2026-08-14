Mortality={}
function Mortality.Expire(source,r,d)
  if r.medically_dead==1 or r.medically_dead==true then return end
  if Config.TerminalDeath.RequireRPDeath then
    if r.death_pending~=1 and r.death_pending~=true then r.death_pending=true;r.current_stage=4;r.last_processed_at=VDUtils.Now();Persistence.Save(r);Persistence.Log(r.character_id,nil,'death_pending',r.disease_id,{deadline=r.death_deadline});TriggerEvent('vorp_diseases:server:terminalStage',source,r.character_id,r.disease_id);VorpAdapter.Notify(source,VDUtils.L('death_pending'));DiseaseManager.Sync(source) end
  else Mortality.Finalize(source,r,d,nil) end
end
function Mortality.Finalize(source,r,d,actor)
  r.medically_dead=true;r.death_pending=false;r.current_stage=4;r.last_processed_at=VDUtils.Now();Persistence.Save(r)
  Persistence.Log(r.character_id,actor,'character_death',r.disease_id,{deadline=r.death_deadline});TriggerEvent('vorp_diseases:server:terminalCharacterDeath',source,r.character_id,r.disease_id)
  if Config.TerminalDeath.AutoDeleteCharacter then local ok,err=VorpAdapter.DeleteExactCharacter(source,r.character_id);Persistence.Log(r.character_id,actor,'automatic_delete_attempt',r.disease_id,{success=ok,error=err}) end
  DiseaseManager.Sync(source); if Config.TerminalDeath.KickAfterDeath then DropPlayer(source,'Your character has died from a terminal illness.') end
end
function Mortality.Postpone(source,hours,actor)
  local cache,c=DiseaseManager.GetBySource(source); if not cache then return false end local changed=false
  for _,r in pairs(cache) do if r.death_deadline and not r.medically_dead then r.death_deadline=tonumber(r.death_deadline)+(tonumber(hours)*3600);r.death_pending=false;Persistence.Save(r);Persistence.Log(c.id,actor,'deadline_postponed',r.disease_id,{hours=hours,newDeadline=r.death_deadline});changed=true end end
  DiseaseManager.Sync(source); return changed
end
