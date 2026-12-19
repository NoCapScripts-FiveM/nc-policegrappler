function notify(src, ntype, text)
    if Cfg.OxNotify then
        TriggerClientEvent('ox_lib:notify', src, { type = ntype, description = text })
    else
        TriggerClientEvent('NC.UI.ShowNotification', src, ntype, text)
    end
end