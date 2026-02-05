print('[PL-VIRANOMAIS-BUNDLE] server.lua loaded')

local resources = {
    core = 'pl_viranomais_core',

    jobs = {
        'pl_viranomais_poliisi',
        'pl_viranomais_ensihoito',
        'pl_viranomais_pelastuslaitos'
    },

    extras = {
        'pl_viranomais_simulator',
        'pl_viranomais_kejo'   
    }
}


local function printLine(msg)
    print('^3[PL-VIRANOMAIS]^7 ' .. msg)
end

RegisterCommand('viranomais', function(source, args)
    -- if source ~= 0 and not IsPlayerAceAllowed(source, 'viranomais.restart') then
    --    printLine('^1Ei oikeuksia^7')
    --    return
    --end

    local action = args[1]

    -- ================= CHECK =================
    if action == 'check' then
        printLine('--- VIRANOMAIS CHECK ---')

        local coreState = GetResourceState(resources.core)
        if coreState == 'started' then
            printLine('^2CORE OK:^7 ' .. resources.core)
        elseif coreState == 'missing' then
            printLine('^1CORE PUUTTUU:^7 ' .. resources.core)
        else
            printLine('^1CORE EI KÄYNNISSÄ:^7 ' .. resources.core .. ' (' .. coreState .. ')')
        end

        printLine('--- JOBIT ---')
        for _, res in ipairs(resources.jobs) do
            local state = GetResourceState(res)
            if state == 'started' then
                printLine('^2OK:^7 ' .. res)
            elseif state == 'missing' then
                printLine('^1PUUTTUU:^7 ' .. res)
            else
                printLine('^3EI KÄYNNISSÄ:^7 ' .. res .. ' (' .. state .. ')')
            end
        end

        printLine('--- LISÄOSAT ---')
        for _, res in ipairs(resources.extras) do
            local state = GetResourceState(res)
            if state == 'started' then
                printLine('^2OK:^7 ' .. res)
            elseif state == 'missing' then
                printLine('^1PUUTTUU:^7 ' .. res)
            else
                printLine('^3EI KÄYNNISSÄ:^7 ' .. res .. ' (' .. state .. ')')
            end
        end

        printLine('--- CHECK VALMIS ---')
        return
    end

    -- ================= RESTART =================
    printLine('--- VIRANOMAIS RESTART ---')

    local function restartResource(res)
        if GetResourceState(res) ~= 'missing' then
            printLine('Restartataan: ' .. res)
            StopResource(res)
            Wait(200)
            StartResource(res)
        else
            printLine('^1Puuttuu: ' .. res .. '^7')
        end
    end

    restartResource(resources.core)

    for _, res in ipairs(resources.jobs) do
        restartResource(res)
    end

    for _, res in ipairs(resources.extras) do
        restartResource(res)
    end

    printLine('--- RESTART VALMIS ---')
end, false)
