ESX = exports['es_extended']:getSharedObject()

local tasks = {}
local nextTaskId = 1
local unitState = {}

local function debug(msg)
  PLUtils.debug(msg)
end

local function coreOk()
  return GetResourceState('pl_viranomais_core') == 'started'
end

local function isAllowedJob(jobName)
  return jobName and Config.AllowedJobs and Config.AllowedJobs[jobName] == true
end

local function getPlayerJob(src)
  return PLUtils.getPlayerJob(src)
end

local function isOnDuty(src)
  if not coreOk() then
    return false
  end
  return exports['pl_viranomais_core']:IsOnDuty(src) == true
end

local function getMaakunta(src)
  return (unitState[src] and unitState[src].maakunta) or Config.DefaultMaakunta
end

local function setMaakunta(src, maakunta)
  unitState[src] = unitState[src] or {}
  unitState[src].maakunta = maakunta
end

local function makeTask(agencyKey)
  local catalog = Config.TaskCatalog[agencyKey]
  if not catalog or #catalog == 0 then
    return nil
  end

  local template = catalog[math.random(1, #catalog)]
  local location = template.locations[math.random(1, #template.locations)]
  local maakunta = Config.MAAKUNNAT[math.random(1, #Config.MAAKUNNAT)]

  local task = {
    id = nextTaskId,
    agency = agencyKey,
    agencyLabel = PLUtils.getAgencyLabel(agencyKey),
    title = template.title,
    description = template.description,
    priority = template.priority or 'C',
    status = 'open',
    maakunta = maakunta.key,
    maakuntaLabel = maakunta.label,
    coords = { x = location.x, y = location.y, z = location.z },
    createdAt = os.time(),
    claimedBy = nil,
    claimedAt = nil
  }

  nextTaskId = nextTaskId + 1
  return task
end

local function addTask(task)
  if not task then
    return
  end

  tasks[task.id] = task
  TriggerClientEvent('pl_viranomais_kejo:taskNew', -1, task)
end

local function getTasksSnapshot(jobName, src)
  local snapshot = {}
  for _, task in pairs(tasks) do
    if task.agency == jobName then
      table.insert(snapshot, task)
    end
  end

  table.sort(snapshot, function(a, b)
    return (a.createdAt or 0) > (b.createdAt or 0)
  end)

  return snapshot
end

local function countOpenTasks(jobName)
  local count = 0
  for _, task in pairs(tasks) do
    if task.agency == jobName and task.status == 'open' then
      count = count + 1
    end
  end
  return count
end

CreateThread(function()
  for jobName in pairs(Config.AllowedJobs) do
    if countOpenTasks(jobName) < Config.TaskGenerator.MaxOpenPerJob then
      addTask(makeTask(jobName))
    end
  end

  while true do
    Wait(Config.TaskGenerator.IntervalMs)

    for jobName in pairs(Config.AllowedJobs) do
      if countOpenTasks(jobName) < Config.TaskGenerator.MaxOpenPerJob then
        addTask(makeTask(jobName))
      end
    end
  end
end)

RegisterNetEvent('pl_viranomais_kejo:requestSnapshot', function()
  local src = source
  local jobName = getPlayerJob(src)
  if not isAllowedJob(jobName) then
    TriggerClientEvent('pl_viranomais_kejo:snapshot', src, {}, {
      job = jobName,
      jobLabel = PLUtils.getAgencyLabel(jobName),
      duty = false,
      maakunta = getMaakunta(src),
      maakunnat = Config.MAAKUNNAT
    })
    return
  end

  local payload = {
    job = jobName,
    jobLabel = PLUtils.getAgencyLabel(jobName),
    duty = isOnDuty(src),
    maakunta = getMaakunta(src),
    maakunnat = Config.MAAKUNNAT
  }

  TriggerClientEvent('pl_viranomais_kejo:snapshot', src, getTasksSnapshot(jobName, src), payload)
end)

RegisterNetEvent('pl_viranomais_kejo:setMaakunta', function(maakunta)
  local src = source
  local jobName = getPlayerJob(src)
  if not isAllowedJob(jobName) then
    return
  end

  for _, entry in ipairs(Config.MAAKUNNAT) do
    if entry.key == maakunta then
      setMaakunta(src, maakunta)
      TriggerClientEvent('pl_viranomais_kejo:maakuntaUpdated', src, maakunta)
      return
    end
  end
end)

RegisterNetEvent('pl_viranomais_kejo:claimTask', function(taskId)
  local src = source
  local jobName = getPlayerJob(src)
  local task = tasks[taskId]

  if not task or not isAllowedJob(jobName) then
    return
  end

  if task.agency ~= jobName then
    return
  end

  if not isOnDuty(src) then
    TriggerClientEvent('pl_viranomais_kejo:notify', src, 'Et ole työvuorossa.')
    return
  end

  if task.status ~= 'open' then
    return
  end

  if Config.Tasks.AllowClaimOnlySameMaakunta and task.maakunta ~= getMaakunta(src) then
    TriggerClientEvent('pl_viranomais_kejo:notify', src, 'Tehtävä on toisessa maakunnassa.')
    return
  end

  task.status = 'claimed'
  task.claimedBy = src
  task.claimedAt = os.time()
  TriggerClientEvent('pl_viranomais_kejo:taskUpdate', -1, task)
end)

RegisterNetEvent('pl_viranomais_kejo:completeTask', function(taskId)
  local src = source
  local jobName = getPlayerJob(src)
  local task = tasks[taskId]

  if not task or not isAllowedJob(jobName) then
    return
  end

  if task.agency ~= jobName then
    return
  end

  if task.status ~= 'claimed' or task.claimedBy ~= src then
    return
  end

  task.status = 'completed'
  TriggerClientEvent('pl_viranomais_kejo:taskUpdate', -1, task)
end)

RegisterNetEvent('pl_viranomais_kejo:cancelTask', function(taskId)
  local src = source
  local jobName = getPlayerJob(src)
  local task = tasks[taskId]

  if not task or not isAllowedJob(jobName) then
    return
  end

  if task.agency ~= jobName then
    return
  end

  if task.status == 'completed' then
    return
  end

  if task.claimedBy and task.claimedBy ~= src then
    return
  end

  task.status = 'cancelled'
  TriggerClientEvent('pl_viranomais_kejo:taskUpdate', -1, task)
end)

AddEventHandler('playerDropped', function()
  unitState[source] = nil
end)

debug('KEJO server main loaded')
