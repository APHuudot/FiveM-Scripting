Config = {}

-- Debug tulosteet (client & server)
Config.Debug = true

-- Tehtävät (V1: yksi demo-tehtävä)
Config.Tasks = {
    runway_aid = {
        label = 'LSIA: Kiitotie-avustus (demo)',
        -- Koordinaatit: kiitotien alue (muokkaa halutessasi)
        coords = vector3(-1037.6, -2734.2, 20.1),
        radius = 3.0,
        rewardPoints = 10
    }
}

-- Marker-asetukset (kevyt)
Config.Marker = {
    drawDistance = 40.0
}
