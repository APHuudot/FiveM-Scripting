-- EXPORTS muille resursseille (simulator / generator)
exports('RegisterTask', function(taskData)
  -- taskData: { title, desc, maakunta, createdBy }
  local t = Tasks.addTask(taskData or {})
  if t then
    KEJO_UTILS.dprint(('RegisterTask id=%s maakunta=%s title=%s'):format(t.id, t.maakunta, t.title))
    TriggerClientEvent('pl_viranomais_kejo:taskNew', -1, t)
  end
  return t
end)

exports('ListTasks', function(filter)
  return Tasks.listTasks(filter or {})
end)

exports('GetUnitState', function(src)
  return State.getUnit(src)
end)

exports('SetUnitMaakunta', function(src, maakuntaKey)
  State.setUnit(src, { maakunta = maakuntaKey })
  return true
end)
