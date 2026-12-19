-- Resource name guard: the script only initialises when the folder/resource
-- is named exactly "nc-policegrappler".
local REQUIRED_NAME = 'nc-policegrappler'
local current = GetCurrentResourceName()

NC_GRAPPLER_ALLOWED = (current == REQUIRED_NAME)

if not NC_GRAPPLER_ALLOWED then
    local msg = ('^1[%s]^7 Resource name is "%s" but must be "%s". Script will NOT start. Rename the resource folder back.')
        :format(REQUIRED_NAME, current, REQUIRED_NAME)
    print(msg)

    if IsDuplicityVersion() then
        CreateThread(function()
            Wait(0)
            StopResource(current)
        end)
    end
end
