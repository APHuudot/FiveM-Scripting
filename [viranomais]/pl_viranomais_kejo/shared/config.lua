Config = {}

-- Debug tulosteet (server + client)
Config.Debug = true

-- Maakunnat (V1: lista, laajennetaan myöhemmin)
-- Nämä ovat KEJO:n "alueita". Tehtävät kohdistetaan maakuntaan.
Config.MAAKUNNAT = {
  { key = 'uusimaa',      label = 'Uusimaa' },
  { key = 'pirkanmaa',    label = 'Pirkanmaa' },
  { key = 'keski-suomi',  label = 'Keski-Suomi' },
  { key = 'pohjois-savo', label = 'Pohjois-Savo' },
  { key = 'pohjois-karjala', label = 'Pohjois-Karjala' },
  { key = 'varsinais-suomi', label = 'Varsinais-Suomi' },
  { key = 'pohjanmaa', label = 'Pohjanmaa' },
  { key = 'lappi', label = 'Lappi' }
}

-- Oletusmaakunta jos pelaaja ei ole valinnut
Config.DefaultMaakunta = 'uusimaa'

-- Tehtäväasetukset
Config.Tasks = {
  MaxOpenTasks = 100,
  AllowClaimOnlySameMaakunta = true
}
