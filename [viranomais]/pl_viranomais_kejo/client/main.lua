local ESX = exports['es_extended']:getSharedObject()

local isOpen = false
local playerJob = nil
local playerJobLabel = nil
local dutyState = false
local currentMaakunta = Config.DefaultMaakunta
local maakunnat = {}
local taskCache = {}

local function notify(msg, type)
  if lib and lib.notify then
    lib.notify({
      title = 'KEJO',
      description = msg,
      type = type or 'inform'
    })
  else
    TriggerEvent('chat:addMessage', { args = { 'KEJO', msg } })
  end
end

local function dprint(msg)
  if Config.Debug then
    print('[PL-KEJO] ' .. msg)
  end
end

local function isAllowedJob(jobName)
  return jobName and Config.AllowedJobs and Config.AllowedJobs[jobName] == true
end

local function getPlayerInfoPayload()
  return {
    job = playerJob,
    jobLabel = playerJobLabel or playerJob,
    duty = dutyState,
    maakunta = currentMaakunta,
    maakunnat = maakunnat,
    playerId = GetPlayerServerId(PlayerId()),
    playerName = GetPlayerName(PlayerId())
  }
end

local function setNui(state)
  isOpen = state
  SetNuiFocus(state, state)
  SendNUIMessage({
    type = state and 'open' or 'close',
    data = getPlayerInfoPayload(),
    tasks = taskCache
  })
end

local function refreshUi()
  if not isOpen then return end
  SendNUIMessage({
    type = 'update',
    data = getPlayerInfoPayload(),
    tasks = taskCache
  })
end

RegisterCommand(Config.Command, function()
  if not isAllowedJob(playerJob) then
    notify('KEJO on käytettävissä vain poliisille, ensihoidolle ja pelastuslaitokselle.', 'error')
    return
  end

  if isOpen then
    setNui(false)
  else
    TriggerServerEvent('pl_viranomais_kejo:requestSnapshot')
  end
end, false)

RegisterNetEvent('esx:playerLoaded', function(xPlayer)
  playerJob = xPlayer.job.name
  playerJobLabel = xPlayer.job.label
end)

RegisterNetEvent('esx:setJob', function(job)
  playerJob = job.name
  playerJobLabel = job.label
  refreshUi()
end)

RegisterNetEvent('pl_viranomais_core:dutyChanged', function(state)
  dutyState = state
  refreshUi()
end)

RegisterNetEvent('pl_viranomais_kejo:snapshot', function(tasks, info)
  taskCache = tasks or {}
  dutyState = info.duty == true
  currentMaakunta = info.maakunta or Config.DefaultMaakunta
  maakunnat = info.maakunnat or {}
  playerJob = info.job
  playerJobLabel = info.jobLabel

  setNui(true)
end)

RegisterNetEvent('pl_viranomais_kejo:taskNew', function(task)
  table.insert(taskCache, 1, task)
  refreshUi()
end)

RegisterNetEvent('pl_viranomais_kejo:taskUpdate', function(task)
  for i, entry in ipairs(taskCache) do
    if entry.id == task.id then
      taskCache[i] = task
      refreshUi()
      return
    end
  end
  table.insert(taskCache, 1, task)
  refreshUi()
end)

RegisterNetEvent('pl_viranomais_kejo:maakuntaUpdated', function(maakunta)
  currentMaakunta = maakunta
  refreshUi()
end)

RegisterNetEvent('pl_viranomais_kejo:notify', function(msg)
  notify(msg)
end)

RegisterNUICallback('close', function(_, cb)
  setNui(false)
  cb(true)
end)

RegisterNUICallback('toggleDuty', function(_, cb)
  TriggerServerEvent('pl_viranomais_core:toggleDuty')
  cb(true)
end)

RegisterNUICallback('setMaakunta', function(data, cb)
  if data and data.maakunta then
    TriggerServerEvent('pl_viranomais_kejo:setMaakunta', data.maakunta)
  end
  cb(true)
end)

RegisterNUICallback('claimTask', function(data, cb)
  if data and data.taskId then
    TriggerServerEvent('pl_viranomais_kejo:claimTask', data.taskId)
  end
  cb(true)
end)

RegisterNUICallback('completeTask', function(data, cb)
  if data and data.taskId then
    TriggerServerEvent('pl_viranomais_kejo:completeTask', data.taskId)
  end
  cb(true)
end)

RegisterNUICallback('cancelTask', function(data, cb)
  if data and data.taskId then
    TriggerServerEvent('pl_viranomais_kejo:cancelTask', data.taskId)
  end
  cb(true)
end)

CreateThread(function()
  while true do
    Wait(250)
    if isOpen then
      DisableControlAction(0, 1, true)
      DisableControlAction(0, 2, true)
      DisableControlAction(0, 142, true)
      DisableControlAction(0, 18, true)
      DisableControlAction(0, 322, true)
    else
      Wait(500)
    end
  end
end)

ESX.PlayerData = ESX.GetPlayerData() or {}
if ESX.PlayerData.job then
  playerJob = ESX.PlayerData.job.name
  playerJobLabel = ESX.PlayerData.job.label
end
