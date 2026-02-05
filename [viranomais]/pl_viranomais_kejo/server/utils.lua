PLUtils = {}

function PLUtils.debug(msg)
    if Config.Debug then
        print('^3[KEJO]^7 ' .. msg)
    end
end

function PLUtils.getPlayerJob(src)
    local xPlayer = ESX.GetPlayerFromId(src)
    if not xPlayer then return nil end
    return xPlayer.job.name
end

function PLUtils.getAgencyLabel(jobName)
    return (Config.AgencyLabels and Config.AgencyLabels[jobName]) or jobName or 'Tuntematon'
end
