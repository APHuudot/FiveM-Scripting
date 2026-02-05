RegisterNetEvent('pl_viranomais_core:dutyChanged', function(state)
    if state then
        print('[VIRANOMAIS] Olet nyt työssä')
    else
        print('[VIRANOMAIS] Olet nyt vapaalla')
    end
end)
