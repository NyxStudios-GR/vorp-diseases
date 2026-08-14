fx_version 'cerulean'
game 'rdr3'
lua54 'yes'
author 'Dekss / Developer'
description 'Persistent, server-authoritative disease system for VORP Core'
version '1.0.0'
rdr3_warning 'I acknowledge that this is a prerelease build of RedM, and I am aware my resources *will* become incompatible once RedM ships.'

shared_scripts {
  'config.lua', 'locales/en.lua', 'locales/el.lua',
  'shared/utils.lua', 'shared/diseases.lua', 'shared/medicines.lua'
}
client_scripts {
  'client/notifications.lua', 'client/effects.lua', 'client/symptoms.lua',
  'client/doctor.lua', 'client/main.lua'
}
server_scripts {
  '@oxmysql/lib/MySQL.lua', 'server/vorp_adapter.lua', 'server/persistence.lua',
  'server/disease_manager.lua', 'server/infection.lua', 'server/treatment.lua',
  'server/mortality.lua', 'server/commands.lua', 'server/main.lua'
}
dependencies { 'vorp_core', 'oxmysql' }

server_exports {
  'HasDisease', 'GetDiseases', 'ExposePlayer', 'RegisterWound',
  'TreatDisease', 'IsTerminal', 'GetTerminalDeadline'
}
