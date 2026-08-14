Config = {}
Config.Locale = 'en'
Config.Debug = false
Config.DebugTimeMultiplier = 1.0 -- ignored unless Debug=true; deadlines always use real UTC
Config.ProgressionCheckMinutes = 10
Config.CacheLoadDelaySeconds = 5
Config.Infection = {
  GlobalMultiplier = 1.0,
  ProximityCheckSeconds = 120,
  ExposureCooldownSeconds = 600,
  ExposureDecayPerHour = 0.08,
  MaxPairsPerReport = 32,
  ReportRateLimitSeconds = 90
}
Config.TerminalDeath = {
  Enabled = true, DefaultRealDays = 15, GraceHours = 12,
  AutoDeleteCharacter = false, KickAfterDeath = true,
  RequireRPDeath = true
}
Config.AllowRareTerminalCure = false
Config.RareCureChance = 0.005
Config.DoctorJobs = { doctor = true, medic = true }
Config.Doctor = { ExamineDistance = 3.0, BaseAccuracy = 0.55, GradeBonus = 0.05, CooldownSeconds = 5 }
Config.AdminAce = 'vorp_diseases.admin'
Config.Logging = { Console = true, Webhook = '' }
Config.AutoDelete = {
  -- Off by default. When enabled, this exact query runs only with the active character's charIdentifier.
  CharactersTable = 'characters', CharacterIdColumn = 'charidentifier',
  ConfirmationToken = 'I_UNDERSTAND_EXACT_CHARACTER_DELETE'
}
Config.WaterZones = {
  -- { name='example_swamp', coords=vector3(0.0,0.0,0.0), radius=50.0, diseases={ cholera=0.0002 } }
}
Config.UseInventoryMedicines = true
Config.NotificationDuration = 5000
