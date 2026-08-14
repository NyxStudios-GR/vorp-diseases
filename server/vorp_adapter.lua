VorpAdapter = { Core = exports.vorp_core:GetCore() }
function VorpAdapter.GetCharacter(source)
  source=tonumber(source); if not source then return nil end
  local user=VorpAdapter.Core.getUser(source); if not user then return nil end
  local c=user.getUsedCharacter; if not c or not c.charIdentifier then return nil end
  return {id=tonumber(c.charIdentifier),identifier=c.identifier,job=c.job,grade=tonumber(c.jobGrade) or 0,group=c.group,firstname=c.firstname,lastname=c.lastname,raw=c,user=user}
end
function VorpAdapter.IsDoctor(source) local c=VorpAdapter.GetCharacter(source) return c and Config.DoctorJobs[c.job]==true,c end
function VorpAdapter.Notify(source,msg) VorpAdapter.Core.NotifyTip(source,tostring(msg),Config.NotificationDuration) end
function VorpAdapter.HasAce(source) return source==0 or IsPlayerAceAllowed(source,Config.AdminAce) end
function VorpAdapter.GetItemCount(source,item)
  local p=promise.new(); exports.vorp_inventory:getItemCount(source,function(n) p:resolve(tonumber(n) or 0) end,item,nil,nil); return Citizen.Await(p)
end
function VorpAdapter.RemoveItem(source,item,amount)
  local p=promise.new(); exports.vorp_inventory:subItem(source,item,amount,nil,function(ok) p:resolve(ok==true) end); return Citizen.Await(p)
end
function VorpAdapter.DeleteExactCharacter(source,charId)
  if not Config.TerminalDeath.AutoDeleteCharacter or Config.AutoDelete.ConfirmationToken~='I_UNDERSTAND_EXACT_CHARACTER_DELETE' then return false,'disabled' end
  local c=VorpAdapter.GetCharacter(source); if not c or c.id~=tonumber(charId) then return false,'identity_mismatch' end
  local tableName,column=Config.AutoDelete.CharactersTable,Config.AutoDelete.CharacterIdColumn
  if not tostring(tableName):match('^[%w_]+$') or not tostring(column):match('^[%w_]+$') then return false,'unsafe_config' end
  local affected=MySQL.update.await(('DELETE FROM `%s` WHERE `%s` = ? LIMIT 1'):format(tableName,column),{charId})
  return affected==1,affected==1 and nil or 'unexpected_affected_rows'
end
