PLUtils = {}

function PLUtils.debug(msg)
    print('^3[KEJO]^7 ' .. msg)
end

function PLUtils.getPlayerJob(src)
    local xPlayer = ESX.GetPlayerFromId(src)
    if not xPlayer then return nil end
    return xPlayer.job.name
end
