VDUtils = {}
function VDUtils.Clamp(v,a,b) return math.max(a, math.min(b,v)) end
function VDUtils.Now() return os.time() end -- Unix epoch is timezone-independent UTC
function VDUtils.DeepCopy(t) if type(t)~='table' then return t end local n={} for k,v in pairs(t) do n[VDUtils.DeepCopy(k)]=VDUtils.DeepCopy(v) end return n end
function VDUtils.L(key) local l=Locales[Config.Locale] or Locales.en return l[key] or key end
function VDUtils.SafeJson(v) local ok,r=pcall(json.encode,v) return ok and r or '{}' end
function VDUtils.Roll(chance) return chance > 0 and math.random() < VDUtils.Clamp(chance,0,1) end
function VDUtils.Hours(h) return math.floor(h*3600) end
