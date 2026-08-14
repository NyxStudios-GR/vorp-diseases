Persistence={}
function Persistence.Load(charId)
  local rows=MySQL.query.await('SELECT * FROM character_diseases WHERE character_id=? AND recovered=0',{charId}) or {}
  for _,r in ipairs(rows) do r.metadata=type(r.metadata)=='string' and json.decode(r.metadata or '{}') or (r.metadata or {}) end
  return rows
end
function Persistence.Insert(charId,diseaseId,data)
  return MySQL.insert.await([[INSERT INTO character_diseases
   (character_id,disease_id,infected_at,incubation_ends_at,current_stage,stage_started_at,terminal,death_deadline,contagious,last_processed_at,metadata)
   VALUES (?,?,?,?,?,?,?,?,?,?,?) ON DUPLICATE KEY UPDATE recovered=0,medically_dead=0,death_pending=0,infected_at=VALUES(infected_at),incubation_ends_at=VALUES(incubation_ends_at),current_stage=0,stage_started_at=VALUES(stage_started_at),terminal=VALUES(terminal),death_deadline=VALUES(death_deadline),last_processed_at=VALUES(last_processed_at),metadata=VALUES(metadata)]],
   {charId,diseaseId,data.infected_at,data.incubation_ends_at,0,data.infected_at,data.terminal and 1 or 0,data.death_deadline,0,data.infected_at,VDUtils.SafeJson(data.metadata)})
end
function Persistence.Save(r)
  MySQL.update.await([[UPDATE character_diseases SET current_stage=?,stage_started_at=?,diagnosed=?,terminal=?,death_deadline=?,treatment_progress=?,recovered=?,medically_dead=?,death_pending=?,contagious=?,last_processed_at=?,metadata=? WHERE id=?]],
   {r.current_stage,r.stage_started_at,r.diagnosed and 1 or 0,r.terminal and 1 or 0,r.death_deadline,r.treatment_progress or 0,r.recovered and 1 or 0,r.medically_dead and 1 or 0,r.death_pending and 1 or 0,r.contagious and 1 or 0,r.last_processed_at,VDUtils.SafeJson(r.metadata or {}),r.id})
end
function Persistence.Exposure(charId,diseaseId,delta)
  local now=VDUtils.Now(); MySQL.insert.await([[INSERT INTO character_disease_exposure(character_id,disease_id,exposure,last_exposed_at,last_roll_at) VALUES(?,?,?,?,0)
   ON DUPLICATE KEY UPDATE exposure=LEAST(1.0,GREATEST(0,exposure+VALUES(exposure))),last_exposed_at=VALUES(last_exposed_at)]],{charId,diseaseId,delta,now})
  return MySQL.single.await('SELECT * FROM character_disease_exposure WHERE character_id=? AND disease_id=?',{charId,diseaseId})
end
function Persistence.ResetExposure(charId,diseaseId) MySQL.update.await('UPDATE character_disease_exposure SET exposure=0,last_roll_at=? WHERE character_id=? AND disease_id=?',{VDUtils.Now(),charId,diseaseId}) end
function Persistence.Log(charId,actor,action,disease,details)
  MySQL.insert('INSERT INTO character_disease_logs(character_id,actor_character_id,action,disease_id,details) VALUES(?,?,?,?,?)',{charId,actor,action,disease,VDUtils.SafeJson(details or {})})
end
