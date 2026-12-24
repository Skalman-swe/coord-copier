local viewerEnabled = false
local currentEntity
local lastCoords
local lastHeading = 0.0


local function Notify(description)
    lib.notify({
        title = 'Coord Copier',
        description = description,
        type = 'success'
    })
end

local function Copy(text)
    lib.setClipboard(text)
    Notify('Copied to clipboard')
end


local function FormatVec3(v)
    return ('vec3(%.2f, %.2f, %.2f)'):format(v.x, v.y, v.z)
end

local function FormatVec4(v, h)
    return ('vec4(%.2f, %.2f, %.2f, %.2f)'):format(v.x, v.y, v.z, h)
end

local function FormatTable(v, h)
    return ('{ x = %.2f, y = %.2f, z = %.2f, h = %.2f }'):format(v.x, v.y, v.z, h)
end

local function FormatJson(v, h)
    return json.encode({ x = v.x, y = v.y, z = v.z, h = h }, { indent = true })
end

local function FormatRawVec3(v)
    return ('%.2f, %.2f, %.2f'):format(v.x, v.y, v.z)
end

local function FormatRawVec4(v, h)
    return ('%.2f, %.2f, %.2f, %.2f'):format(v.x, v.y, v.z, h)
end

local RAYCAST_FLAGS = 499 -- Intersect everything except peds and ragdolls.

local function RaycastFromCamera(dist)
    local camPos = GetGameplayCamCoord()
    local camRot = GetGameplayCamRot(2)
    local rotX = math.rad(camRot.x)
    local rotZ = math.rad(camRot.z)
    local cosX = math.abs(math.cos(rotX))
    local sinX = math.sin(rotX)
    local cosZ = math.cos(rotZ)
    local sinZ = math.sin(rotZ)
    local direction = vec3(-sinZ * cosX, cosZ * cosX, sinX)
    local dest = camPos + direction * dist

    local _, hit, endCoords, _, entity = GetShapeTestResult(StartShapeTestRay(
        camPos.x, camPos.y, camPos.z,
        dest.x, dest.y, dest.z,
        RAYCAST_FLAGS,
        PlayerPedId(),
        0
    ))

    return hit == 1, endCoords, entity
end

local function DrawTargetBall(coords)
    DrawMarker(
        28,
        coords.x, coords.y, coords.z,
        0.0, 0.0, 0.0, -- Direction (set to 0 for no directional effect)
        0.0, 0.0, 0.0, -- Direction (set to 0 for no directional effect)
        0.10, 0.10, 0.10, -- Size of the marker
        0, 180, 255, 220, -- Color 
        false, false, 1, false, nil, nil, false -- 
    )
end

local menuOpen = false

local copyFormats = {
    vec3 = function()
        return FormatVec3(lastCoords)
    end,
    vec4 = function()
        return FormatVec4(lastCoords, lastHeading)
    end,
    table = function()
        return FormatTable(lastCoords, lastHeading)
    end,
    json = function()
        return FormatJson(lastCoords, lastHeading)
    end,
    raw3 = function()
        return FormatRawVec3(lastCoords)
    end,
    raw4 = function()
        return FormatRawVec4(lastCoords, lastHeading)
    end,
    heading = function()
        return ('%.2f'):format(lastHeading)
    end
}

local function SendCoordinates(action)
    SendNUIMessage({
        action = action,
        coords = {
            x = lastCoords.x,
            y = lastCoords.y,
            z = lastCoords.z,
            h = lastHeading
        }
    })
end

local function CloseMenu()
    if not menuOpen then
        return
    end

    menuOpen = false
    SetNuiFocus(false, false)
    SendNUIMessage({ action = 'close' })
end

local function OpenMenu()
    if not viewerEnabled or not lastCoords then
        return
    end

    menuOpen = true
    SetNuiFocus(true, true)
    SendCoordinates('open')
end

RegisterNUICallback('close', function(_, cb)
    CloseMenu()
    cb({ ok = true })
end)

RegisterNUICallback('copy', function(data, cb)
    local formatter = type(data) == 'table' and copyFormats[data.format]
    if not formatter or not lastCoords then
        cb({ ok = false })
        return
    end

    Copy(formatter())
    cb({ ok = true })
end)

RegisterNUICallback('createZone', function(_, cb)
    if not lastCoords then
        cb({ ok = false })
        return
    end

    local coords = lastCoords
    local heading = lastHeading
    CloseMenu()

    local input = lib.inputDialog('Create ox_target (box)', {
        { type = 'input', label = 'Label', required = true }
    })

    if input then
        exports.ox_target:addBoxZone({
            coords = coords,
            size = vec3(1.0, 1.0, 1.0),
            rotation = heading,
            options = {
                {
                    label = input[1],
                    icon = 'fa-solid fa-location-dot',
                    onSelect = function()
                        lib.notify({ description = input[1] })
                    end
                }
            }
        })
    end

    if viewerEnabled and lastCoords then
        OpenMenu()
    end

    cb({ ok = true })
end)

RegisterNUICallback('stop', function(_, cb)
    viewerEnabled = false
    CloseMenu()
    lib.notify({
        title = 'Coord Copier',
        description = 'Closed'
    })
    cb({ ok = true })
end)

CreateThread(function()
    local lastMenuUpdate = 0

    while true do
        if viewerEnabled then
            DisableControlAction(0, 25, true)

            local hit, coords, entity = RaycastFromCamera(10.0)
            if hit then
                lastCoords = coords
                lastHeading = GetEntityHeading(PlayerPedId())
                currentEntity = entity ~= 0 and entity or nil

                DrawTargetBall(coords)

                if menuOpen and GetGameTimer() - lastMenuUpdate >= 100 then
                    SendCoordinates('update')
                    lastMenuUpdate = GetGameTimer()
                elseif not menuOpen and IsDisabledControlJustPressed(0, 25) then
                    OpenMenu()
                end
            end

            Wait(0)
        else
            Wait(500)
        end
    end
end)

local function ToggleCord()
    viewerEnabled = not viewerEnabled
    if not viewerEnabled then
        CloseMenu()
    end

    lib.notify({
        title =         'Coord Copier',
        description = viewerEnabled and 'Active' or 'Closed'
    })
end

RegisterCommand('cord', function()
    TriggerServerEvent('cord:checkPerms')
end)

RegisterNetEvent('cord:toggle', function()
    ToggleCord()
end)

RegisterKeyMapping(
    'cord',
    'Toggle Coord Copier',
    'keyboard',
    'F6'
)
