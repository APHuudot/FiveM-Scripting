local current = nil
local blip = nil

local function debug(msg)
    if Config.Debug then
        print('[PL-SIM] ' .. msg)
    end
end

local function clear()
    current = nil
    if blip then
        RemoveBlip(blip)
        blip = nil
    end
end

RegisterNetEvent('pl_viranomais_simulator:startTask', function(taskKey, coords, radius, label)
    clear()
    current = {
        key = taskKey,
        coords = coords,
        radius = radius or 3.0,
        label = label or taskKey
    }

    blip = AddBlipForCoord(coords.x, coords.y, coords.z)
    SetBlipSprite(blip, 1)
    SetBlipScale(blip, 0.9)
    SetBlipColour(blip, 3)
    SetBlipAsShortRange(blip, false)
    BeginTextCommandSetBlipName('STRING')
    AddTextComponentString('SIMU: ' .. current.label)
    EndTextCommandSetBlipName(blip)

    debug(('Task started %s'):format(taskKey))
end)

RegisterNetEvent('pl_viranomais_simulator:clearTask', function()
    clear()
    debug('Task cleared')
end)

-- Pieni 3D-teksti
local function DrawText3D(x, y, z, text)
    local onScreen, _x, _y = World3dToScreen2d(x, y, z)
    if not onScreen then return end
    SetTextScale(0.35, 0.35)
    SetTextFont(4)
    SetTextProportional(1)
    SetTextColour(255, 255, 255, 215)
    SetTextEntry('STRING')
    SetTextCentre(1)
    AddTextComponentString(text)
    DrawText(_x, _y)
end

CreateThread(function()
    while true do
        local sleep = 750

        if current then
            local ped = PlayerPedId()
            local p = GetEntityCoords(ped)
            local dist = #(p - current.coords)

            if dist < Config.Marker.drawDistance then
                sleep = 0
                DrawMarker(1, current.coords.x, current.coords.y, current.coords.z - 1.0,
                    0.0, 0.0, 0.0, 0.0, 0.0, 0.0,
                    1.2, 1.2, 1.0, 0, 170, 255, 160, false, true, 2, false, nil, nil, false)

                if dist < (current.radius + 2.0) then
                    DrawText3D(current.coords.x, current.coords.y, current.coords.z + 0.6, 'Paina ~g~E~s~ (suorita tehtävä)')
                    if IsControlJustReleased(0, 38) then -- E
                        TriggerServerEvent('pl_viranomais_simulator:taskComplete', current.key)
                        -- estä spämmi
                        Wait(500)
                    end
                end
            end
        end

        Wait(sleep)
    end
end)
