-- tasks[id] = { id=1, title='...', desc='...', maakunta='uusimaa', createdAt=..., createdBy=src, status='open'/'claimed'/'closed', claimedBy=src|nil }
local tasks = {}
local nextId = 1

local function addTask(t)
  if not t then return nil end
  if nextId > 1000000 then nextId = 1 end

  local id = nextId
  nextId = nextId + 1

  tasks[id] = {
    id = id,
    title = t.title or 'Tehtävä',
    desc = t.desc or '',
    maakunta = t.maakunta or Config.DefaultMaakunta,
    createdAt = t.createdAt or os.time(),
    createdBy = t.createdBy,
    status = 'open',
    claimedBy = nil
  }
  return tasks[id]
end

local function getTask(id)
  return tasks[id]
end

local function listTasks(filter)
  filter = filter or {}
  local out = {}
  for id, t in pairs(tasks) do
    if filter.status and t.status ~= filter.status then goto continue end
    if filter.maakunta and t.maakunta ~= filter.maakunta then goto continue end
    out[#out+1] = t
    ::continue::
  end
  table.sort(out, function(a,b) return a.id < b.id end)
  return out
end

local function claimTask(id, src)
  local t = tasks[id]
  if not t then return false, 'not_found' end
  if t.status ~= 'open' then return false, 'not_open' end
  t.status = 'claimed'
  t.claimedBy = src
  return true, t
end

local function closeTask(id, src)
  local t = tasks[id]
  if not t then return false, 'not_found' end
  t.status = 'closed'
  return true, t
end

return {
  addTask = addTask,
  getTask = getTask,
  listTasks = listTasks,
  claimTask = claimTask,
  closeTask = closeTask
}
