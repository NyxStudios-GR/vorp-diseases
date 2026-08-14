local function logConsole(msg) if Config.Logging.Console then print('[vorp_diseases] '..msg) end end
AddEventHandler('onResourceStart',function(resource) if resource~=GetCurrentResourceName() then return end math.randomseed(os.time()+GetGameTimer());CreateThread(function() Wait(2000) for _,p in ipairs(GetPlayers()) do DiseaseManager.Load(tonumber(p)) end end);logConsole('started') end)
AddEventHandler('playerDropped',function() local src=source;local id=DiseaseManager.Sources[src];if id then DiseaseManager.Cache[id]=nil end DiseaseManager.Sources[src]=nil;Infection.Rate[src]=nil end)
AddEventHandler('vorp:SelectedCharacter',function(source) SetTimeout(Config.CacheLoadDelaySeconds*1000,function() DiseaseManager.Load(tonumber(source)) end) end)
RegisterNetEvent('vorp_diseases:server:ready',function() DiseaseManager.Load(source) end)
CreateThread(function() while true do Wait(Config.ProgressionCheckMinutes*60000) for src,id in pairs(DiseaseManager.Sources) do DiseaseManager.Process(src,id);DiseaseManager.Sync(src) end end end)
function HasDisease(source,id) local c=DiseaseManager.GetBySource(tonumber(source));return c and c[id]~=nil or false end
function GetDiseases(source) local c=DiseaseManager.GetBySource(tonumber(source));return c or {} end
function ExposePlayer(source,id,kind,intensity,context) return Infection.Expose(tonumber(source),id,kind,intensity,context) end
function RegisterWound(source,woundType,severity) return Infection.Wound(tonumber(source),woundType,severity) end
function TreatDisease(source,id,medicine,doctor) return Treatment.Apply(tonumber(source),id,medicine,doctor and tonumber(doctor)) end
function IsTerminal(source) local c=DiseaseManager.GetBySource(tonumber(source));for _,r in pairs(c or {}) do if r.terminal==1 or r.terminal==true then return true end end return false end
function GetTerminalDeadline(source) local c=DiseaseManager.GetBySource(tonumber(source));local earliest=nil for _,r in pairs(c or {}) do if r.death_deadline and (not earliest or r.death_deadline<earliest) then earliest=r.death_deadline end end return earliest end
AddEventHandler('vorp_diseases:server:consumeFood',function(source,item,quality) Infection.Food(tonumber(source),item,quality) end)
AddEventHandler('vorp_diseases:server:registerWound',function(source,wound,severity) Infection.Wound(tonumber(source),wound,severity) end)
AddEventHandler('vorp_diseases:server:animalBite',function(source,animal,severity) Infection.AnimalBite(tonumber(source),animal,severity) end)
AddEventHandler('vorp_diseases:server:contaminatedWater',function(source,intensity) for id,d in pairs(Config.Diseases) do if d.transmission.water and d.transmission.water.enabled then Infection.Expose(tonumber(source),id,'water',intensity,{}) end end end)
