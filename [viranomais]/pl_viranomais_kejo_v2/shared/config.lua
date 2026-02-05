Config = {}

-- Debug tulosteet (server + client)
Config.Debug = true

-- Komento KEJO:n avaamiseen
Config.Command = 'vokejo'

-- Sallitut viranomaisjobit
Config.AllowedJobs = {
  poliisi = true,
  ensihoito = true,
  pelastuslaitos = true
}

Config.AgencyLabels = {
  poliisi = 'Poliisi',
  ensihoito = 'Ensihoito',
  pelastuslaitos = 'Pelastuslaitos'
}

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

Config.TaskGenerator = {
  IntervalMs = 480000,
  MaxOpenPerJob = 16
}

Config.TaskCatalog = {
  poliisi = {
    {
      title = 'Häiriökäyttäytyminen ravintolassa',
      description = 'Ilmoitus häiriökäyttäytymisestä yökerhossa. Tarvitaan partio paikalle.',
      priority = 'B',
      locations = {
        vector3(-561.4, 281.2, 82.2),
        vector3(-1383.4, -592.7, 30.3),
        vector3(128.2, -1287.6, 29.3)
      }
    },
    {
      title = 'Liikenneonnettomuus',
      description = 'Kaksi ajoneuvoa kolaroinut. Liikenteen ohjaus ja tilannekartoitus.',
      priority = 'A',
      locations = {
        vector3(426.7, -1024.8, 28.7),
        vector3(1149.5, -777.2, 57.6),
        vector3(-753.6, -213.5, 37.2)
      }
    },
    {
      title = 'Kotihälytys',
      description = 'Hiljainen hälytys asuinalueelta. Tarkista kohde ja varmista turvallisuus.',
      priority = 'A',
      locations = {
        vector3(-174.8, 502.1, 137.4),
        vector3(1275.3, -1710.7, 54.8),
        vector3(-1119.9, -1491.3, 4.7)
      }
    }
  },
  ensihoito = {
    {
      title = 'Rintakipu',
      description = 'Potilas ilmoittaa rintakipua. Tarvitaan ensihoitoyksikkö.',
      priority = 'A',
      locations = {
        vector3(303.7, -589.4, 43.3),
        vector3(-813.8, -1231.4, 7.3),
        vector3(1152.6, -1527.9, 34.8)
      }
    },
    {
      title = 'Kaatuminen portaissa',
      description = 'Potilas kaatunut portaissa. Arvioi tilanne ja kuljeta tarvittaessa.',
      priority = 'B',
      locations = {
        vector3(-646.1, 32.4, 39.6),
        vector3(248.2, -1444.6, 29.0),
        vector3(-128.3, 1006.3, 235.7)
      }
    },
    {
      title = 'Työtapaturma',
      description = 'Ilmoitus työtapaturmasta rakennustyömaalla.',
      priority = 'A',
      locations = {
        vector3(-506.1, -1004.6, 23.5),
        vector3(926.2, -1564.4, 30.8),
        vector3(-171.8, -1113.3, 23.1)
      }
    }
  },
  pelastuslaitos = {
    {
      title = 'Rakennuspalo',
      description = 'Savuhavainto kerrostalosta. Sammutus ja savunpoisto.',
      priority = 'A',
      locations = {
        vector3(169.6, -1005.7, 29.3),
        vector3(-621.8, -920.4, 23.6),
        vector3(1200.5, -1469.1, 34.9)
      }
    },
    {
      title = 'Maastopalo',
      description = 'Pieni maastopalo ilmoitettu. Rajaa palo ja varmista ettei leviä.',
      priority = 'B',
      locations = {
        vector3(-445.9, 1597.6, 358.2),
        vector3(1999.4, 3052.7, 47.2),
        vector3(-1134.3, 4920.7, 219.1)
      }
    },
    {
      title = 'Pelastustehtävä vesistössä',
      description = 'Ilmoitus henkilöstä vedessä. Suorita pelastustoimet.',
      priority = 'A',
      locations = {
        vector3(-1608.2, -1163.7, 1.1),
        vector3(1518.2, 3783.8, 33.5),
        vector3(-806.8, 6655.2, 6.5)
      }
    }
  }
}
