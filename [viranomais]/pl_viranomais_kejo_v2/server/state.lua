-- Yksiköt = pelaajat (V1). Myöhemmin yksikkö = ajoneuvo/partio.
-- units[src] = { job='poliisi', duty=true/false, maakunta='uusimaa', callsign='P-1' (later) }
local units = {}

local function setUnit(src, data)
  units[src] = units[src] or {}
  for k,v in pairs(data) do
    units[src][k] = v
  end
end

local function getUnit(src)
  return units[src]
end

local function removeUnit(src)
  units[src] = nil
end

local function listUnits()
  local out = {}
  for src, u in pairs(units) do
    out[#out+1] = {
      src = src,
      job = u.job,
      duty = u.duty == true,
      maakunta = u.maakunta or Config.DefaultMaakunta
    }
  end
  return out
end

return {
  setUnit = setUnit,
  getUnit = getUnit,
  removeUnit = removeUnit,
  listUnits = listUnits
}
