Config = Config or {}

function IsViranomaisJob(jobName)
    if not jobName then
        return false
    end

    return Config.ViranomaisJobit and Config.ViranomaisJobit[jobName] == true
end
