local function debug(msg)
    if Config.Debug then
        print('^3[PL-SIM]^7 ' .. msg)
    end
end

-- Yksi aktiivinen tehtävä per pelaaja (V1)
local activeTask = {}

-- Pieni apu: varmista että core on olemassa
local function coreOk()
    return GetResourceState('pl_viranomais_core') == 'started'
end

local function isViranomainen(src)
    if not coreOk() then return false end
    return exports['pl_viranomais_core']:IsViranomainen(src) == true
end

local function isOnDuty(src)
    if not coreOk() then return false end
    return exports['pl_viranomais_core']:IsOnDuty(src) == true
end

-- /simu start [task]
RegisterCommand('simu', function(source, args)
    local src = source
    if src == 0 then
        print('[PL-SIM] Tämä komento on tarkoitettu pelissä käytettäväksi.')
        return
    end

    local action = (args[1] or ''):lower()
    local taskKey = (args[2] or ''):lower()

    if action == '' or action == 'help' then
        TriggerClientEvent('chat:addMessage', src, { args = { 'SIMU', 'Komennot: /simu start runway_aid | /simu stop | /simu status' } })
        return
    end

    if action == 'status' then
        local t = activeTask[src]
        if t then
            TriggerClientEvent('chat:addMessage', src, { args = { 'SIMU', ('Aktiivinen tehtävä: %s'):format(t) } })
        else
            TriggerClientEvent('chat:addMessage', src, { args = { 'SIMU', 'Ei aktiivista tehtävää.' } })
        end
        return
    end

    if action == 'stop' then
        if activeTask[src] then
            activeTask[src] = nil
            TriggerClientEvent('pl_viranomais_simulator:clearTask', src)
            TriggerClientEvent('chat:addMessage', src, { args = { 'SIMU', 'Tehtävä lopetettu.' } })
        else
            TriggerClientEvent('chat:addMessage', src, { args = { 'SIMU', 'Ei aktiivista tehtävää lopetettavaksi.' } })
        end
        return
    end

    if action == 'start' then
        if not coreOk() then
            TriggerClientEvent('chat:addMessage', src, { args = { 'SIMU', 'Core ei ole käynnissä (pl_viranomais_core).' } })
            return
        end

        if not isViranomainen(src) then
            TriggerClientEvent('chat:addMessage', src, { args = { 'SIMU', 'Et ole viranomainen (job ei kelpaa).' } })
            return
        end

        if not isOnDuty(src) then
            TriggerClientEvent('chat:addMessage', src, { args = { 'SIMU', 'Et ole työssä. Aktivoi /duty ensin.' } })
            return
        end

        if activeTask[src] then
            TriggerClientEvent('chat:addMessage', src, { args = { 'SIMU', 'Sinulla on jo aktiivinen tehtävä. /simu stop' } })
            return
        end

        if taskKey == '' then
            taskKey = 'runway_aid'
        end

        local task = Config.Tasks[taskKey]
        if not task then
            TriggerClientEvent('chat:addMessage', src, { args = { 'SIMU', ('Tuntematon tehtävä: %s'):format(taskKey) } })
            return
        end

        activeTask[src] = taskKey
        debug(('Started task %s for player %s'):format(taskKey, src))
        TriggerClientEvent('pl_viranomais_simulator:startTask', src, taskKey, task.coords, task.radius, task.label)
        TriggerClientEvent('chat:addMessage', src, { args = { 'SIMU', ('Tehtävä aloitettu: %s'):format(task.label) } })
        return
    end

    TriggerClientEvent('chat:addMessage', src, { args = { 'SIMU', 'Tuntematon toiminto. /simu help' } })
end, false)

-- Client ilmoittaa kun tehtävä suoritettu
RegisterNetEvent('pl_viranomais_simulator:taskComplete', function(taskKey)
    local src = source
    if not taskKey or activeTask[src] ~= taskKey then
        debug(('Reject complete (mismatch) src=%s key=%s'):format(src, tostring(taskKey)))
        return
    end

    -- Turva: tarkista vielä duty
    if not isViranomainen(src) or not isOnDuty(src) then
        TriggerClientEvent('chat:addMessage', src, { args = { 'SIMU', 'Suoritus hylätty: et ole työssä/viranomainen.' } })
        activeTask[src] = nil
        TriggerClientEvent('pl_viranomais_simulator:clearTask', src)
        return
    end

    local task = Config.Tasks[taskKey]
    activeTask[src] = nil
    TriggerClientEvent('pl_viranomais_simulator:clearTask', src)

    local pts = (task and task.rewardPoints) or 0
    TriggerClientEvent('chat:addMessage', src, { args = { 'SIMU', ('Tehtävä valmis! Pisteet: +%d'):format(pts) } })

    -- V1: ei vielä tietokantaa. Vain debug + ilmoitus.
    debug(('Task complete %s src=%s reward=%s'):format(taskKey, src, pts))
end)

AddEventHandler('playerDropped', function()
    activeTask[source] = nil
end)
