VDNotify={}
function VDNotify.Show(msg) TriggerEvent('vorp:TipRight',tostring(msg),Config.NotificationDuration) end
