Treatment={}
function Treatment.Apply(source,diseaseId,medicineId,doctorSource)
  local cache,c=DiseaseManager.GetBySource(source); local r=cache and cache[diseaseId]; local d=Config.Diseases[diseaseId]; local m=Config.Medicines[medicineId]
  if not r or not d or not m or not m.targets[diseaseId] or r.medically_dead==1 or r.death_pending==1 then return false,'invalid' end
  if doctorSource then local ok=VorpAdapter.IsDoctor(doctorSource); if not ok then return false,'not_doctor' end end
  local payer=doctorSource or source
  if Config.UseInventoryMedicines then if VorpAdapter.GetItemCount(payer,m.item)<1 or not VorpAdapter.RemoveItem(payer,m.item,1) then return false,'missing_item' end end
  r.treatment_progress=tonumber(r.treatment_progress or 0)+m.power; r.metadata=r.metadata or {}; r.metadata.symptomReduction=math.min(.8,(r.metadata.symptomReduction or 0)+m.power*.25)
  local treatment=d.treatment or {}; local cured=false
  if treatment.curable~=false and treatment.classification~='terminal' and r.treatment_progress>=(treatment.cureThreshold or 1) then cured=true
  elseif treatment.classification=='terminal' and Config.AllowRareTerminalCure and VDUtils.Roll(Config.RareCureChance) then cured=true end
  Persistence.Save(r); Persistence.Log(c.id,doctorSource and (VorpAdapter.GetCharacter(doctorSource) or {}).id,nil and '' or 'treated',diseaseId,{medicine=medicineId,cured=cured})
  if cured then DiseaseManager.Remove(source,diseaseId,doctorSource and (VorpAdapter.GetCharacter(doctorSource) or {}).id,'treatment') else DiseaseManager.Sync(source) end
  return true,cured
end
RegisterNetEvent('vorp_diseases:server:treat',function(target,diseaseId,medicineId)
  local src=source; target=tonumber(target) or src; if target~=src then local ok=VorpAdapter.IsDoctor(src); if not ok then return end local a,b=GetEntityCoords(GetPlayerPed(src)),GetEntityCoords(GetPlayerPed(target)); if #(a-b)>Config.Doctor.ExamineDistance then return end end
  local ok=Treatment.Apply(target,tostring(diseaseId),tostring(medicineId),target~=src and src or nil); VorpAdapter.Notify(src,VDUtils.L(ok and 'treatment' or 'treatment_failed'))
end)
