function notify(src, ntype, text)
    if Cfg.OxNotify then
        TriggerEvent('ox_lib:notify', src, { type = ntype, description = text })
    else
        TriggerEvent('NC.UI.ShowNotification', src, ntype, text)
    end
end