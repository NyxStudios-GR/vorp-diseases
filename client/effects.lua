VDEffects={Active={}}
local function chance(v) return v and math.random()<v end
function VDEffects.Tick(entry)
  local ped=PlayerPedId(); if not DoesEntityExist(ped) or IsEntityDead(ped) then return end local s=entry.symptoms or {}
  if chance(s.coughing) then TaskStartScenarioInPlace(ped,GetHashKey('WORLD_HUMAN_COUGHING'),3500,true,false,false,false) end
  if chance(s.vomiting) then TaskStartScenarioInPlace(ped,GetHashKey('WORLD_HUMAN_VOMIT'),4500,true,false,false,false) end
  if chance(s.fainting) then SetPedToRagdoll(ped,4000,5000,0,true,true,false) end
  if s.staminaPenalty then RestorePlayerStamina(PlayerId(),-math.min(.35,s.staminaPenalty*.15)) end
  if s.healthPenalty and chance(.15) then local hp=GetEntityHealth(ped);SetEntityHealth(ped,math.max(1,hp-math.ceil(s.healthPenalty*5))) end
  if chance(s.fever) then AnimpostfxPlay('PlayerDrunk01',1500,false) end
end
