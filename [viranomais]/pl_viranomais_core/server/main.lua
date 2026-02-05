ESX = exports['es_extended']:getSharedObject()

local dutyState = {}

local function debug(msg)
    if Config.Debug then
        print('^3[PL-VIRANOMAIS]^7 ' .. msg)
    end
end

local function getJobName(src)
    local xPlayer = ESX.GetPlayerFromId(src)
    if not xPlayer or not xPlayer.job then
        return nil
    end
    return xPlayer.job.name
end

local function isViranomainen(src)
    return IsViranomaisJob(getJobName(src))
end

local function setDuty(src, state)
    dutyState[src] = state == true
    debug(('Player %s duty=%s'):format(src, tostring(dutyState[src])))
    TriggerClientEvent('pl_viranomais_core:dutyChanged', src, dutyState[src])
    return dutyState[src]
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

    setDuty(source, not dutyState[source])
end)

RegisterNetEvent('pl_viranomais_core:toggleDuty', function()
    local src = source
    if not isViranomainen(src) then
        TriggerClientEvent('chat:addMessage', src, {
            args = { 'VIRANOMAIS', 'Et ole viranomainen.' }
        })
        return
    end

    setDuty(src, not dutyState[src])
end)

RegisterNetEvent('pl_viranomais_core:setDuty', function(state)
    local src = source
    if not isViranomainen(src) then
        TriggerClientEvent('chat:addMessage', src, {
            args = { 'VIRANOMAIS', 'Et ole viranomainen.' }
        })
        return
    end

    setDuty(src, state == true)
end)

exports('GetDutyState', function(source)
    return dutyState[source] == true
end)

exports('IsOnDuty', function(source)
    return dutyState[source] == true
end)

exports('IsViranomainen', function(source)
    return isViranomainen(source)
end)

exports('ToggleDuty', function(source)
    return setDuty(source, not dutyState[source])
end)

exports('SetDuty', function(source, state)
    return setDuty(source, state)
end)
