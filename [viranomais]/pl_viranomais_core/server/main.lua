ESX = exports['es_extended']:getSharedObject()

local dutyState = {}

local function debug(msg)
    if Config.Debug then
        print('^3[PL-VIRANOMAIS]^7 ' .. msg)
    end
end

RegisterNetEvent('esx:playerLoaded', function(playerId, xPlayer)
    dutyState[playerId] = false
    debug(('Player %s loaded, duty=false'):format(playerId))
end)

RegisterNetEvent('esx:setJob', function(playerId, job)
    dutyState[playerId] = false
    debug(('Player %s job changed, duty reset'):format(playerId))
end)

AddEventHandler('playerDropped', function()
    dutyState[source] = nil
end)

RegisterCommand('duty', function(source)
    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer then return end

    if not IsViranomaisJob(xPlayer.job.name) then
        TriggerClientEvent('chat:addMessage', source, {
            args = { 'VIRANOMAIS', 'Et ole viranomainen.' }
        })
        return
    end

    dutyState[source] = not dutyState[source]
    debug(('Player %s duty=%s'):format(source, tostring(dutyState[source])))

    TriggerClientEvent('pl_viranomais_core:dutyChanged', source, dutyState[source])
end)

exports('GetDutyState', function(source)
    return dutyState[source] == true
end)
