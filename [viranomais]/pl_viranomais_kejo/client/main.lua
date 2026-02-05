local function dprint(msg)
  if Config.Debug then
    print('[PL-KEJO] ' .. msg)
  end
end

RegisterNetEvent('pl_viranomais_kejo:unitsSnapshot', function(units)
  dprint(('Units snapshot (%d):'):format(#units))
  for _, u in ipairs(units) do
    dprint((' - src=%s duty=%s maakunta=%s job=%s'):format(u.src, tostring(u.duty), tostring(u.maakunta), tostring(u.job)))
  end
end)

RegisterNetEvent('pl_viranomais_kejo:tasksSnapshot', function(tasks, filter)
  dprint(('Tasks snapshot (%d) filter=%s'):format(#tasks, json.encode(filter or {})))
  for _, t in ipairs(tasks) do
    dprint((' - #%d [%s] %s (maakunta=%s claimedBy=%s)'):format(t.id, t.status, t.title, t.maakunta, tostring(t.claimedBy)))
  end
end)

RegisterNetEvent('pl_viranomais_kejo:taskNew', function(task)
  dprint(('New task #%d maakunta=%s title=%s'):format(task.id, task.maakunta, task.title))
end)

RegisterNetEvent('pl_viranomais_kejo:taskUpdate', function(task)
  dprint(('Task update #%d status=%s claimedBy=%s'):format(task.id, task.status, tostring(task.claimedBy)))
end)
