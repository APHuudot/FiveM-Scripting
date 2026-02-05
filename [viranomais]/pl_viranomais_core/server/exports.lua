exports('IsViranomainen', function(source)
    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer then return false end
    return IsViranomaisJob(xPlayer.job.name)
end)

exports('IsOnDuty', function(source)
    return exports['pl_viranomais_core']:GetDutyState(source)
end)
